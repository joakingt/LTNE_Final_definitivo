# ==========================================
# AUTOMATIC MODEL VALIDATION
# ==========================================

using Plots

function read_validation_csv(path)

    content = read(path, String)

    # Remove legacy EOF and BOM characters

    content = replace(
        content,
        '\x1a' => "",
        '\ufeff' => ""
    )

    lines = split(content, '\n')

    rows = [
        parse.(Float64, strip.(split(line, ',')))
        for line in lines[2:end]
        if !isempty(strip(line))
    ]

    @assert !isempty(rows) "Empty CSV: $path"

    data = permutedims(hcat(rows...))

    return data

end
# ==========================================
# LINEAR INTERPOLATION
# ==========================================

function validation_interp(x, y, t)

    @assert length(x) == length(y)
    @assert first(x) <= t <= last(x)

    j = searchsortedlast(x, t)

    if j == length(x)
        return y[end]
    end

    return y[j] +
        (y[j+1] - y[j]) *
        (t - x[j]) /
        (x[j+1] - x[j])

end
# ==========================================
# VALIDATION ERROR METRICS
# ==========================================

function validation_metrics(pred, ref)

    @assert length(pred) == length(ref)

    n = length(ref)

    errors = pred .- ref

    rmse = sqrt(sum(abs2, errors) / n)

    mae = sum(abs.(errors)) / n

    valid = abs.(ref) .> 1e-12

    mape = any(valid) ?
        100 * sum(abs.(
            errors[valid] ./ ref[valid]
        )) / count(valid) : NaN

    bias = sum(errors) / n

    return (
        RMSE = rmse,
        MAE = mae,
        MAPE = mape,
        Bias = bias,
        N = n
    )

end
# ==========================================
# EXTRACT LTNE VALIDATION VARIABLES
# ==========================================

function validation_LTNE(sol, p)

    idx = p.idx

    time = collect(sol.t)

    r = collect(p.r_span)

    P = Float64[]

    T_center = Float64[]
    T_middle = Float64[]
    T_wall = Float64[]
    T_boundary = Float64[]
    T_thermal = Float64[]

    for u in sol.u

        Ts = u[idx.Ts]

        Tg = u[idx.Tg]

        na = u[idx.na]

        rho = u[idx.rho]

        T_mean = (Ts .+ Tg) ./ 2

        push!(P, u[idx.P] / 1e6)

        push!(T_center, T_mean[1])

        push!(T_middle,
            validation_interp(
                r, T_mean, p.R_T/2
            )
        )

        push!(T_wall, u[idx.Tw])

        push!(T_boundary, T_mean[end])

        # Thermal average for comparison with Xiao

        Cs = (p.m_mass / p.V) .* (
            p.c_s .+ na .* p.M_H2 .* p.cp
        )

        Cg = p.ε_b .* rho .* p.cp

        T_avg = cylindrical_average(
            Cs .* Ts .+ Cg .* Tg,
            r, p.R_T
        ) / cylindrical_average(
            Cs .+ Cg,
            r, p.R_T
        )

        push!(T_thermal, T_avg)

    end

    return (
        time = time,
        P = P,
        T_center = T_center,
        T_middle = T_middle,
        T_wall = T_wall,
        T_boundary = T_boundary,
        T_thermal = T_thermal
    )

end
# ==========================================
# READ ORIGINAL HUERTA LTE RESULTS
# ==========================================

function validation_Huerta(folder)

    profile_path = joinpath(
        folder,
        "charge_temperature_profiles.csv"
    )

    series_path = joinpath(
        folder,
        "charge_timeseries_data.csv"
    )

    header = split(
        readline(profile_path), ','
    )

    time_T = [
        parse(Float64,
            replace(
                replace(strip(h), "t_" => ""),
                "s" => ""
            )
        )
        for h in header[2:end]
    ]

    profiles = read_validation_csv(
        profile_path
    )

    series = read_validation_csv(
        series_path
    )

    r = profiles[:, 1]

    T_center = profiles[1, 2:end]

    T_middle = [
        validation_interp(
            r,
            profiles[:, j],
            r[end]/2
        )
        for j in 2:size(profiles, 2)
    ]

    return (
        time_T = time_T,
        time_P = series[:, 1],
        P = series[:, 2] ./ 1e6,
        T_center = T_center,
        T_middle = T_middle,
        T_wall = series[:, 4]
    )

end
# ==========================================
# COMPARE MODEL WITH REFERENCE
# ==========================================

function compare_validation(
    time,
    prediction,
    reference_time,
    reference_values
)

    valid = findall(
        t -> first(time) <= t <= last(time),
        reference_time
    )

    t_ref = reference_time[valid]

    y_ref = reference_values[valid]

    @assert !isempty(t_ref)

    y_pred = [
        validation_interp(
            time, prediction, t
        )
        for t in t_ref
    ]

    return (
        time = t_ref,
        prediction = y_pred,
        reference = y_ref,
        metrics = validation_metrics(
            y_pred, y_ref
        )
    )

end


function validation_print(
    name, metrics, unit
)

    println("")
    println(name)

    println("RMSE: ", metrics.RMSE, " ", unit)

    println("MAE: ", metrics.MAE, " ", unit)

    println("MAPE: ", metrics.MAPE, " %")

    println("Bias: ", metrics.Bias, " ", unit)

    println("Points: ", metrics.N)

end
# ==========================================
# AX21 VALIDATION
# ==========================================

function validate_AX21(sol, p, data_dir, dest)

    ltne = validation_LTNE(sol, p)

    huerta = validation_Huerta(
        joinpath(data_dir, "huerta_lte")
    )

    experiments = joinpath(
        data_dir, "ax21_experimental"
    )

    files = Dict(
        "P" => "xiao_pressure_finite_element.csv",
        "T_center" => "xiao_center_temp_finite_element.csv",
        "T_middle" => "xiao_middle_temp_finite_element.csv",
        "T_wall" => "xiao_wall_temp_finite_element.csv"
    )

    errors_LTNE = Float64[]
    errors_Huerta = Float64[]

    mkpath(dest)

    open(joinpath(dest, "metrics.csv"), "w") do io

        println(io,
            "model,variable,unit,RMSE,MAE,MAPE,Bias,N"
        )

        for variable in (
            "P", "T_center", "T_middle", "T_wall"
        )

            data = read_validation_csv(
                joinpath(experiments, files[variable])
            )

            t_exp = data[:, 1]
            y_exp = data[:, 2]

            y_ltne = getproperty(
                ltne, Symbol(variable)
            )

            y_huerta = getproperty(
                huerta, Symbol(variable)
            )

            t_huerta = variable in ("P", "T_wall") ?
                huerta.time_P : huerta.time_T

            unit = variable == "P" ? "MPa" : "K"

            lower = max(
                first(ltne.time), first(t_huerta)
            )

            upper = min(
                last(ltne.time), last(t_huerta)
            )

            valid = findall(
                t -> lower <= t <= upper,
                t_exp
            )

            t_exp = t_exp[valid]
            y_exp = y_exp[valid]

            result_LTNE = compare_validation(
                ltne.time, y_ltne,
                t_exp, y_exp
            )

            result_Huerta = compare_validation(
                t_huerta, y_huerta,
                t_exp, y_exp
            )

            for (name, result) in (
                ("LTNE", result_LTNE),
                ("Huerta_LTE", result_Huerta)
            )

                m = result.metrics

                validation_print(
                    "$name - $variable",
                    m, unit
                )

                println(io, join([
                    name,
                    variable,
                    unit,
                    m.RMSE,
                    m.MAE,
                    m.MAPE,
                    m.Bias,
                    m.N
                ], ","))

            end

            if variable != "P"

                append!(
                    errors_LTNE,
                    result_LTNE.prediction .-
                    result_LTNE.reference
                )

                append!(
                    errors_Huerta,
                    result_Huerta.prediction .-
                    result_Huerta.reference
                )

            end

            plt = plot(
                ltne.time,
                y_ltne;
                label = "LTNE",
                linewidth = 2,
                xlabel = "Time (s)",
                ylabel = "$variable ($unit)",
                title = "AX21 - $variable"
            )

            plot!(
                plt,
                t_huerta,
                y_huerta;
                label = "Huerta LTE",
                linestyle = :dash,
                linewidth = 2
            )

            scatter!(
                plt,
                t_exp,
                y_exp;
                label = "Xiao - Reference",
                markersize = 5
            )

            savefig(
                plt,
                joinpath(dest, "$variable.png")
            )

        end

    end

    RMSE_LTNE = sqrt(
        sum(abs2, errors_LTNE) /
        length(errors_LTNE)
    )

    RMSE_Huerta = sqrt(
        sum(abs2, errors_Huerta) /
        length(errors_Huerta)
    )

    improvement = 100 * (
        1 - RMSE_LTNE/RMSE_Huerta
    )

    println("")
    println("================================")
    println("GLOBAL THERMAL VALIDATION")
    println("================================")

    println("Huerta RMSE: ", RMSE_Huerta, " K")
    println("LTNE RMSE: ", RMSE_LTNE, " K")
    println("Improvement: ", improvement, " %")

    println("================================")

    open(
        joinpath(dest, "thermal_comparison.csv"),
        "w"
    ) do io

        println(io,
            "model,RMSE_K,improvement_pct"
        )

        println(io,
            "Huerta,$RMSE_Huerta,0.0"
        )

        println(io,
            "LTNE,$RMSE_LTNE,$improvement"
        )

    end

end
function run_validation(
    sol, p, case_name, run_name;
    output_dir = "outputs"
)

    if case_name != "ax21"
        return nothing
    end

    data_dir = joinpath(
        @__DIR__, "..", "validation_data"
    )

    dest = joinpath(
        output_dir,
        "validation",
        run_name
    )

    println("")
    println("================================")
    println("AUTOMATIC AX21 VALIDATION")
    println("================================")

    validate_AX21(
        sol, p, data_dir, dest
    )

    println("")
    println("Validation exported to: ", dest)

end