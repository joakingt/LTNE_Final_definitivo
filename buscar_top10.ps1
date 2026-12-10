$ErrorActionPreference = "Stop"

# ==========================================
# SEARCH CONFIGURATION
# ==========================================

$project = $PSScriptRoot

Set-Location $project

$keep = 10
$dr = "0.0003744"
$rtol = "1e-8"

$julia = (
    Get-Command julia -CommandType Application |
    Select-Object -First 1
).Source

$stamp = Get-Date -Format "yyyyMMdd_HHmmss"

$root = Join-Path $project "outputs\Busqueda_AX21_N120_$stamp"

$bestDir = Join-Path $root "TOP10"

$historyPath = Join-Path $root "historial_completo.csv"

$rankingPath = Join-Path $root "ranking_top10.csv"

New-Item -ItemType Directory -Path $bestDir -Force |
    Out-Null

# ==========================================
# PHYSICAL MODELS
# ==========================================

$conductivities = @("parallel", "zs")

$interphaseModels = @("gunn", "wakao", "nuske")

$energyModels = @("original", "pressure")

$resistanceModels = @("none", "internal")

$wallModels = @("original", "contact", "yagi_kunii")

# Compatible pressure/advection/EOS combinations

$flowCases = @(
    @{
        PC = "legacy"
        ADV = "none"
        EOS = "ideal"
    },
    @{
        PC = "local"
        ADV = "none"
        EOS = "ideal"
    },
    @{
        PC = "local"
        ADV = "radial"
        EOS = "ideal"
    },
    @{
        PC = "local"
        ADV = "none"
        EOS = "real"
    }
)

$total = (
    $conductivities.Count *
    $interphaseModels.Count *
    $energyModels.Count *
    $resistanceModels.Count *
    $wallModels.Count *
    $flowCases.Count
)

$counter = 0

$kept = @()

# ==========================================
# ENVIRONMENT VARIABLES
# ==========================================

$envKeys = @(
    "LTNE_WALL_MODEL",
    "LTNE_WALL_FS",
    "LTNE_WALL_FG",
    "LTNE_PRESSURE_CLOSURE",
    "LTNE_ADVECTION_MODEL",
    "LTNE_EOS_MODEL",
    "LTNE_OUTPUT_DIR"
)

$savedEnv = @{}

foreach ($key in $envKeys) {

    $savedEnv[$key] = [Environment]::GetEnvironmentVariable(
        $key, "Process"
    )

}

$env:LTNE_WALL_FS = "1.0"
$env:LTNE_WALL_FG = "1.0"

# ==========================================
# CSV NUMBER CONVERSION
# ==========================================

function Read-Number($value) {

    return [double]::Parse(
        [string]$value,
        [System.Globalization.CultureInfo]::InvariantCulture
    )

}

# ==========================================
# EXHAUSTIVE SEARCH
# ==========================================

try {

    foreach ($k in $conductivities) {

    foreach ($ht in $interphaseModels) {

    foreach ($energy in $energyModels) {

    foreach ($resistance in $resistanceModels) {

    foreach ($wall in $wallModels) {

    foreach ($flow in $flowCases) {

        $counter++

        $pc = $flow.PC
        $adv = $flow.ADV
        $eos = $flow.EOS

        $id = "SIM_{0:D3}" -f $counter

        $candidate = Join-Path $root "_candidate_$id"

        New-Item -ItemType Directory `
            -Path $candidate -Force | Out-Null

        $env:LTNE_WALL_MODEL = $wall
        $env:LTNE_PRESSURE_CLOSURE = $pc
        $env:LTNE_ADVECTION_MODEL = $adv
        $env:LTNE_EOS_MODEL = $eos
        $env:LTNE_OUTPUT_DIR = $candidate

        $row = [PSCustomObject]@{

            ID = $id

            Nodes = 120

            Conductivity = $k

            Interphase = $ht

            Energy = $energy

            Resistance = $resistance

            Wall = $wall

            PressureClosure = $pc

            Advection = $adv

            EOS = $eos

            RMSE_T = $null

            RMSE_P = $null

            Improvement = $null

            Status = "FAILED"

            Error = ""

        }

        Write-Host "`n================================"

        Write-Host "SIMULATION $counter / $total"

        Write-Host "ID: $id"

        Write-Host "K: $k | HT: $ht"

        Write-Host "Energy: $energy"

        Write-Host "Resistance: $resistance"

        Write-Host "Wall: $wall"

        Write-Host "PC: $pc | ADV: $adv | EOS: $eos"

        Write-Host "================================"

        Write-Progress `
            -Activity "AX21 exhaustive search" `
            -Status "$counter / $total" `
            -PercentComplete (100 * $counter / $total)

        $stdout = Join-Path $candidate "console.log"

        $stderr = Join-Path $candidate "errors.log"

        try {

            # ==============================
            # RUN JULIA
            # ==============================

            $jargs = @(
                "--project=.",
                ".\main.jl",
                "auto",
                $rtol,
                $dr,
                "1.0",
                $k,
                "ax21",
                $ht,
                $energy,
                $resistance
            )

            $process = Start-Process `
                -FilePath $julia `
                -ArgumentList $jargs `
                -WorkingDirectory $project `
                -RedirectStandardOutput $stdout `
                -RedirectStandardError $stderr `
                -NoNewWindow `
                -Wait `
                -PassThru

            if ($process.ExitCode -ne 0) {

                throw "Julia exit code: $($process.ExitCode)"

            }

            # ==============================
            # CHECK NODE NUMBER
            # ==============================

            $nodeCheck = Select-String `
                -LiteralPath $stdout `
                -Pattern "Number of radial nodes: 120\s*$"

            if (-not $nodeCheck) {

                throw "Incorrect number of radial nodes"

            }

            $solverCheck = Select-String `
                -LiteralPath $stdout `
                -SimpleMatch "Solver return code: Success"

            if (-not $solverCheck) {

                throw "Solver did not report success"

            }

            # ==============================
            # FIND VALIDATION RESULTS
            # ==============================

            $thermalFiles = @(
                Get-ChildItem `
                    -LiteralPath $candidate `
                    -Recurse `
                    -File `
                    -Filter "thermal_comparison.csv"
            )

            $metricsFiles = @(
                Get-ChildItem `
                    -LiteralPath $candidate `
                    -Recurse `
                    -File `
                    -Filter "metrics.csv"
            )

            if ($thermalFiles.Count -ne 1) {

                throw "Missing or duplicated thermal comparison"

            }

            if ($metricsFiles.Count -ne 1) {

                throw "Missing or duplicated metrics file"

            }

            $thermal = Import-Csv `
                -LiteralPath $thermalFiles[0].FullName

            $metrics = Import-Csv `
                -LiteralPath $metricsFiles[0].FullName

            $thermalLTNE = @(
                $thermal |
                Where-Object { $_.model -eq "LTNE" }
            )

            $pressureLTNE = @(
                $metrics |
                Where-Object {
                    $_.model -eq "LTNE" -and
                    $_.variable -eq "P"
                }
            )

            if (
                $thermalLTNE.Count -ne 1 -or
                $pressureLTNE.Count -ne 1
            ) {

                throw "Invalid validation metrics"

            }

            # Verify six reference points per variable

            foreach ($variable in @(
                "P",
                "T_center",
                "T_middle",
                "T_wall"
            )) {

                $check = @(
                    $metrics |
                    Where-Object {
                        $_.model -eq "LTNE" -and
                        $_.variable -eq $variable
                    }
                )

                if (
                    $check.Count -ne 1 -or
                    [int]$check[0].N -ne 6
                ) {

                    throw "Incomplete validation: $variable"

                }

            }

            $row.RMSE_T = Read-Number $thermalLTNE[0].RMSE_K

            $row.RMSE_P = Read-Number $pressureLTNE[0].RMSE

            $row.Improvement = Read-Number `
                $thermalLTNE[0].improvement_pct

            if (
                [double]::IsNaN($row.RMSE_T) -or
                [double]::IsInfinity($row.RMSE_T) -or
                [double]::IsNaN($row.RMSE_P) -or
                [double]::IsInfinity($row.RMSE_P)
            ) {

                throw "Non-finite RMSE"

            }

            $row.Status = "OK"

        }

        catch {

            $details = ""

            if (Test-Path -LiteralPath $stderr) {

                $details = (
                    Get-Content -LiteralPath $stderr -Tail 8
                ) -join " "

            }

            $row.Error = "$($_.Exception.Message) $details"

            Write-Host "SIMULATION FAILED" `
                -ForegroundColor Red

            Write-Host $row.Error

        }

        # ==============================
        # KEEP COMPLETE COMPACT HISTORY
        # ==============================

        $row | Export-Csv `
            -LiteralPath $historyPath `
            -NoTypeInformation `
            -Append `
            -Encoding UTF8

        # ==============================
        # TOP 10 SELECTION
        # ==============================

        if ($row.Status -eq "OK") {

            Write-Host (
                "Thermal RMSE: {0:F6} K" -f $row.RMSE_T
            )

            Write-Host (
                "Pressure RMSE: {0:F6} MPa" -f $row.RMSE_P
            )

            Write-Host (
                "Improvement: {0:F3} %" -f $row.Improvement
            )

            $ranked = @(
                ($kept + @($row)) |
                Sort-Object RMSE_T, RMSE_P, ID |
                Select-Object -First $keep
            )

            if ($ranked.ID -contains $id) {

                $destination = Join-Path $bestDir $id

                Move-Item `
                    -LiteralPath $candidate `
                    -Destination $destination

                Write-Host "ENTERED TOP 10" `
                    -ForegroundColor Green

                # Remove previous models displaced from top 10

                foreach ($old in $kept) {

                    if ($ranked.ID -notcontains $old.ID) {

                        $oldPath = Join-Path $bestDir $old.ID

                        Remove-Item `
                            -LiteralPath $oldPath `
                            -Recurse `
                            -Force

                        Write-Host "Removed: $($old.ID)"

                    }

                }

                $kept = $ranked

            }

            else {

                Remove-Item `
                    -LiteralPath $candidate `
                    -Recurse `
                    -Force

                Write-Host "DISCARDED" `
                    -ForegroundColor Yellow

            }

            # Updated ranking after every successful simulation

            $kept | Export-Csv `
                -LiteralPath $rankingPath `
                -NoTypeInformation `
                -Encoding UTF8

        }

        else {

            # Delete unsuccessful simulation files

            Remove-Item `
                -LiteralPath $candidate `
                -Recurse `
                -Force

        }

        # ==============================
        # DISPLAY CURRENT RANKING
        # ==============================

        if ($kept.Count -gt 0) {

            Write-Host "`nCURRENT TOP 10"

            $kept |
                Select-Object `
                    ID,
                    Conductivity,
                    Interphase,
                    Energy,
                    Resistance,
                    Wall,
                    EOS,
                    RMSE_T,
                    RMSE_P |
                Format-Table -AutoSize |
                Out-Host

        }

    }
    }
    }
    }
    }
    }

}

finally {

    # Restore original environment variables

    foreach ($key in $envKeys) {

        if ($null -eq $savedEnv[$key]) {

            Remove-Item "Env:$key" `
                -ErrorAction SilentlyContinue

        }

        else {

            Set-Item "Env:$key" $savedEnv[$key]

        }

    }

    Write-Progress `
        -Activity "AX21 exhaustive search" `
        -Completed

    Write-Host "`n================================"

    Write-Host "SEARCH FINISHED OR INTERRUPTED"

    Write-Host "Configurations started: $counter"

    Write-Host "Results: $root"

    Write-Host "================================"

}