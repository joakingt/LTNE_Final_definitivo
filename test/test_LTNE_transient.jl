include("../src/parameters.jl")
include("../src/isotherms.jl")
include("../src/equations_of_state.jl")
include("../src/interphase_heat_transfer.jl")
include("../src/energy_balance_solid.jl")
include("../src/energy_balance_gas.jl")

# Reference conditions

P_ref = 5e6

Ts_initial = 281.0
Tg_initial = 281.0

dn_ads_ref = 0.01

H_ref = 861174.5483946515

# Simulation parameters

dt = 0.01
t_end = 1.0
# Adsorption properties

n_ads_ref = adsorption_MDA(
    P_ref, Ts_initial, n0_MDA, p0_MDA,
    α_MDA, β_MDA, m_MDA, R
)

dH_ref = isosteric_heat_MDA(
    P_ref, Ts_initial, n0_MDA, p0_MDA,
    α_MDA, β_MDA, m_MDA, R
)

# Gas density

ρ_ref = gas_density(
    P_ref, Tg_initial, R, M_H2
)

# Thermal capacities

Cs_ref = thermal_capacity_solid(
    mₛ, V, cₛ, n_ads_ref, M_H2, cᵥ
)

Cg_ref = thermal_capacity_gas(
    ε_b, ρ_ref, cᵥ
)

# Constant energy sources

Q_ads_ref = adsorption_heat(
    mₛ, V, dH_ref, dn_ads_ref
)

Q_flow_ref = inlet_heat(
    m_in, V, cₚ, T_H2, Tg_initial
)

τ_ref = thermal_equilibration_time(
    Cs_ref, Cg_ref, H_ref
)
# Implicit Euler time step

function implicit_LTNE_step(
    Ts, Tg, Cs, Cg, H,
    Q_ads, Q_flow, dt
)

    ΔT_old = Ts - Tg

    ΔT_new = (
        ΔT_old +
        dt * (Q_ads / Cs - Q_flow / Cg)
    ) / (
        1 + dt * H * (1 / Cs + 1 / Cg)
    )

    TE_new = (
        Cs * Ts + Cg * Tg +
        dt * (Q_ads + Q_flow)
    ) / (Cs + Cg)

    Ts_new = TE_new + Cg / (Cs + Cg) * ΔT_new

    Tg_new = TE_new - Cs / (Cs + Cg) * ΔT_new

    return Ts_new, Tg_new

end
# Transient simulation

function simulate_LTNE(
    Ts0, Tg0, Cs, Cg, H,
    Q_ads, Q_flow, dt, t_end
)

    time = collect(0.0:dt:t_end)

    Ts = zeros(length(time))
    Tg = zeros(length(time))

    Ts[1] = Ts0
    Tg[1] = Tg0

    for i in 2:length(time)

        Ts[i], Tg[i] = implicit_LTNE_step(
            Ts[i-1], Tg[i-1],
            Cs, Cg, H,
            Q_ads, Q_flow, dt
        )

    end

    return time, Ts, Tg

end


time, Ts, Tg = simulate_LTNE(
    Ts_initial, Tg_initial,
    Cs_ref, Cg_ref, H_ref,
    Q_ads_ref, Q_flow_ref,
    dt, t_end
)

ΔT = Ts .- Tg
# Analytical solution

ΔT_inf = τ_ref * (
    Q_ads_ref / Cs_ref -
    Q_flow_ref / Cg_ref
)

ΔT_exact = ΔT_inf .+ (
    Ts_initial - Tg_initial - ΔT_inf
) .* exp.(-time ./ τ_ref)

max_error = maximum(abs.(ΔT .- ΔT_exact))

println("Relaxation time: ", τ_ref, " s")

println("Final solid temperature: ", Ts[end], " K")

println("Final gas temperature: ", Tg[end], " K")

println("Final temperature difference: ", ΔT[end], " K")

println("Analytical final difference: ", ΔT_exact[end], " K")

println("Maximum numerical error: ", max_error, " K")

@assert isapprox(
    ΔT[end], ΔT_exact[end], atol=1e-8
)
# Global sensible energy verification

E_accumulated = (
    Cs_ref .* (Ts .- Ts_initial) .+
    Cg_ref .* (Tg .- Tg_initial)
)

E_supplied = (
    Q_ads_ref + Q_flow_ref
) .* time

energy_error = maximum(
    abs.(E_accumulated .- E_supplied)
)

println("Maximum energy residual: ", energy_error, " J/m³")

@assert energy_error < 1e-4

println("Transient LTNE tests passed.")
