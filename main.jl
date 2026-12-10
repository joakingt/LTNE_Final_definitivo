# ==========================================
# HYDROGEN ADSORPTION - LTNE SIMULATION
# ==========================================

using Sundials
using SciMLBase
using Plots

include("test/test_model.jl")
include("src/energy_diagnostics.jl")

# Simulation time

t_end_sim = isempty(ARGS) ? 1.0 : (
    lowercase(ARGS[1]) == "auto" ?
    t_f : parse(Float64, ARGS[1])
)

@assert isfinite(t_end_sim)
@assert t_end_sim >= 1.0

if case_name == "xiao_mof5"

    @assert t_end_sim <= t_f "Only the charging stage is implemented"

end

tspan_sim = (0.0, t_end_sim)

println("")
println("Selected case: ", case_name)
println("Simulation time: ", t_end_sim, " s")


# Differential-algebraic problem

prob = DAEProblem(
    adsorption_LTNE!,
    copy(du0),
    copy(u0),
    tspan_sim,
    p_model;
    differential_vars = differential_vars
)
# Output times

# Adaptive distribution of saved output times

save_times = sort!(unique(vcat(

    0.0,

    # Initial thermal transient
    10.0 .^ range(-6, -2, length=80),

    # First second
    collect(0.02:0.01:min(1.0, t_end_sim)),

    # Between 1 and 10 seconds
    collect(1.1:0.1:min(10.0, t_end_sim)),

    # Remaining filling period
    collect(11.0:1.0:t_end_sim),

    # Final time
    t_end_sim

)))

# Numerical solution

println("")
println("Starting LTNE simulation...")
rtol_sim = length(ARGS) >= 2 ?
    parse(Float64, ARGS[2]) : 1e-6

atol_sim = rtol_sim / 100

println("Relative tolerance: ", rtol_sim)
println("Absolute tolerance: ", atol_sim)
start_simulation = time_ns()
sol = solve(
    prob,
    IDA(linear_solver=:LapackDense);
    initializealg = SciMLBase.CheckInit(),
    reltol = rtol_sim,
    abstol = atol_sim,
    saveat = save_times,
    dense = true,
    maxiters = 100000
)
println("")
println("================================")
println("DAE DERIVATIVE STORAGE")
println("================================")

println("Saved times: ", length(sol.t))

println("Saved states: ", length(sol.u))

println("Saved derivatives: ", length(sol.du))

@assert length(sol.t) == length(sol.u)

@assert length(sol.du) == length(sol.u)

println("Derivative storage: PASSED")

println("================================")
elapsed_simulation = (
    time_ns() - start_simulation
) / 1e9

println(
    "Computational time: ",
    elapsed_simulation,
    " seconds"
)

println("Solver return code: ", sol.retcode)

println("Final simulation time: ", sol.t[end])

println("Saved time points: ", length(sol.t))

@assert SciMLBase.successful_retcode(sol)

@assert isapprox(
    sol.t[end], t_end_sim,
    atol=1e-10
)
# Extract solution variables

time = sol.t

Ts = [state[idx.Ts] for state in sol.u]

Tg = [state[idx.Tg] for state in sol.u]

na = [state[idx.na] for state in sol.u]

rho = [state[idx.rho] for state in sol.u]

rho_avg = [state[idx.rho_avg] for state in sol.u]

P = [state[idx.P] for state in sol.u]

Tw = [state[idx.Tw] for state in sol.u]
# Volume-averaged temperatures

Ts_avg = [
    cylindrical_average(T, r_test, R_T)
    for T in Ts
]

Tg_avg = [
    cylindrical_average(T, r_test, R_T)
    for T in Tg
]

# Average adsorption

na_avg = [
    cylindrical_average(q, r_test, R_T)
    for q in na
]
# Local thermal differences

ΔT_profiles = [
    Ts[i] .- Tg[i]
    for i in eachindex(time)
]

# Maximum local absolute difference at each time

ΔT_max = [
    maximum(abs.(dT))
    for dT in ΔT_profiles
]

# Average thermal difference

ΔT_avg = Ts_avg .- Tg_avg

# Location of maximum thermal difference

i_max = argmax(ΔT_max)

j_max = argmax(abs.(ΔT_profiles[i_max]))
# Total hydrogen mass using legacy mass balance

m_total = [
    total_hydrogen_mass(
        rho_avg[i],
        na_avg[i],
        ε_b, V,
        p_model.m_mass,
        M_H2
    )
    for i in eachindex(time)
]

# Theoretical accumulated mass

m_expected = m_total[1] .+ m_in .* time

# Mass conservation error

mass_error = m_total .- m_expected

max_mass_error = maximum(abs.(mass_error))
# Actual volume average of local gas densities

rho_avg_local = [
    cylindrical_average(r, r_test, R_T)
    for r in rho
]

# Density closure discrepancy

density_error = rho_avg .- rho_avg_local

max_density_error = maximum(abs.(density_error))
println("")
println("====================================")
println("LTNE SIMULATION RESULTS")
println("====================================")

println("Final time: ", time[end], " s")

println("Initial pressure: ", P[1], " Pa")

println("Final pressure: ", P[end], " Pa")

println("Final solid average temperature: ",
    Ts_avg[end], " K"
)

println("Final gas average temperature: ",
    Tg_avg[end], " K"
)

println("Final wall temperature: ",
    Tw[end], " K"
)

println("Final average adsorption: ",
    na_avg[end], " mol/kg"
)

println("Maximum local temperature difference: ",
    ΔT_max[i_max], " K"
)

println("Time of maximum temperature difference: ",
    time[i_max], " s"
)

println("Radial position of maximum difference: ",
    r_test[j_max]*1000, " mm"
)

println("Final average temperature difference: ",
    ΔT_avg[end], " K"
)

println("Initial hydrogen mass: ",
    m_total[1]*1000, " g"
)

println("Final hydrogen mass: ",
    m_total[end]*1000, " g"
)

println("Expected final hydrogen mass: ",
    m_expected[end]*1000, " g"
)

println("Maximum mass conservation error: ",
    max_mass_error, " kg"
)

println("Maximum density closure error: ",
    max_density_error, " kg/m³"
)

println("====================================")
println("Simulation completed.")
# Additional LTNE indicators

max_average_difference = maximum(abs.(ΔT_avg))

i_avg_max = argmax(abs.(ΔT_avg))

max_relative_mass_error = (
    max_mass_error / (m_in * time[end])
) * 100

println("")
println("ADDITIONAL LTNE INDICATORS")

println("Maximum average temperature difference: ",
    max_average_difference, " K"
)

println("Time of maximum average difference: ",
    time[i_avg_max], " s"
)

println("Maximum gas temperature: ",
    maximum(maximum(T) for T in Tg), " K"
)

println("Maximum solid temperature: ",
    maximum(maximum(T) for T in Ts), " K"
)

println("Relative mass conservation error: ",
    max_relative_mass_error, " %"
)
# ==========================================
# SPATIAL THERMAL INDICATORS
# ==========================================

# Radial temperature spread

ΔTs_radial = [
    maximum(T) - minimum(T)
    for T in Ts
]

ΔTg_radial = [
    maximum(T) - minimum(T)
    for T in Tg
]

# Centre-to-wall temperature difference

ΔTs_center_wall = [
    T[1] - T[end]
    for T in Ts
]

ΔTg_center_wall = [
    T[1] - T[end]
    for T in Tg
]

println("")
println("SPATIAL THERMAL INDICATORS")

println("Maximum solid radial temperature spread: ",
    maximum(ΔTs_radial), " K"
)

println("Maximum gas radial temperature spread: ",
    maximum(ΔTg_radial), " K"
)

println("Final solid centre-to-wall difference: ",
    ΔTs_center_wall[end], " K"
)

println("Final gas centre-to-wall difference: ",
    ΔTg_center_wall[end], " K"
)

println("Final solid centre temperature: ",
    Ts[end][1], " K"
)

println("Final gas centre temperature: ",
    Tg[end][1], " K"
)

println("Final solid boundary temperature: ",
    Ts[end][end], " K"
)

println("Final gas boundary temperature: ",
    Tg[end][end], " K"
)
# Mass calculated using local gas densities

m_total_local = [
    total_hydrogen_mass(
        rho_avg_local[i],
        na_avg[i],
        ε_b, V,
        p_model.m_mass,
        M_H2
    )
    for i in eachindex(time)
]

mass_error_local = m_total_local .- m_expected

println("")
println("ADDITIONAL MASS CONSERVATION CHECK")

println("Maximum local-density mass error: ",
    maximum(abs.(mass_error_local)), " kg"
)

println("Relative local-density mass error: ",
    maximum(abs.(mass_error_local)) /
    (m_in * time[end]) * 100, " %"
)
# ==========================================
# EXPORT SIMULATION RESULTS
# ==========================================

output_dir = abspath(
    get(
        ENV,
        "LTNE_OUTPUT_DIR",
        joinpath(@__DIR__, "outputs")
    )
)

mkpath(output_dir)


run_name = "LTNE_$(case_name)_$(t_end_sim)s_tol_$(rtol_sim)_N$(n_r_test)_H$(H_factor)_K$(conductivity_model)_HT$(interphase_model)_E$(gas_energy_model)_R$(resistance_model)"
# Wall resistance identification

run_name *= "_W$(wall_model)"

if wall_model == "contact"

    run_name *= "_FS$(F_wall_s)_FG$(F_wall_g)"

end
run_name *= "_PC$(pressure_closure)"

run_name *= "_ADV$(advection_model)"
run_name *= "_EOS$(eos_model)"
summary_file = joinpath(
    output_dir,
    run_name * "_summary.csv"
)

open(summary_file, "w") do io

    println(io, join([
        "time_s",
        "pressure_Pa",
        "Ts_avg_K",
        "Tg_avg_K",
        "Tw_K",
        "adsorption_avg_mol_kg",
        "rho_avg_kg_m3",
        "rho_local_avg_kg_m3",
        "deltaT_avg_K",
        "deltaT_max_K",
        "Ts_radial_spread_K",
        "Tg_radial_spread_K",
        "mass_total_kg",
        "mass_expected_kg",
        "mass_local_kg"
    ], ","))

    for i in eachindex(time)

        println(io, join([
            time[i],
            P[i],
            Ts_avg[i],
            Tg_avg[i],
            Tw[i],
            na_avg[i],
            rho_avg[i],
            rho_avg_local[i],
            ΔT_avg[i],
            ΔT_max[i],
            ΔTs_radial[i],
            ΔTg_radial[i],
            m_total[i],
            m_expected[i],
            m_total_local[i]
        ], ","))

    end

end

println("Summary exported to: ", summary_file)
# Export spatial profiles

profiles_file = joinpath(
    output_dir,
    run_name * "_profiles.csv"
)

open(profiles_file, "w") do io

    println(io, join([
        "time_s",
        "radius_m",
        "Ts_K",
        "Tg_K",
        "deltaT_K",
        "adsorption_mol_kg",
        "rho_kg_m3"
    ], ","))

    for i in eachindex(time)

        for j in eachindex(r_test)

            println(io, join([
                time[i],
                r_test[j],
                Ts[i][j],
                Tg[i][j],
                Ts[i][j] - Tg[i][j],
                na[i][j],
                rho[i][j]
            ], ","))

        end

    end

end

println("Radial profiles exported to: ", profiles_file)

println("Export completed.")
if eos_model == "real"

    println("")
    println("================================")
    println("REAL GAS INDICATORS")
    println("================================")

    Z_initial = hydrogen_Z(
        P[1], Tg[1][1]
    )

    Z_final = hydrogen_Z.(
        P[end], Tg[end]
    )

    println("Initial Z: ", Z_initial)

    println("Final minimum Z: ", minimum(Z_final))

    println("Final maximum Z: ", maximum(Z_final))

    println("================================")

end

# ==========================================
# ENERGY DIAGNOSTICS
# ==========================================

energy_history = export_energy_diagnostics(
    sol,
    p_model,
    output_dir,
    run_name
)
if advection_model == "radial"

    export_advection_diagnostics(
        sol,
        p_model,
        output_dir,
        run_name
    )

end

include("scripts/graficar.jl")
# ==========================================
# AUTOMATIC EXPERIMENTAL VALIDATION
# ==========================================

if case_name == "ax21" && sol.t[end] >= 1042.0 - 1e-6

    include(joinpath(
        @__DIR__, "src", "validation.jl"
    ))

    run_validation(
        sol,
        p_model,
        case_name,
        run_name;
        output_dir = output_dir
    )

end