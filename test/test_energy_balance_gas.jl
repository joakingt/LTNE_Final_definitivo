include("../src/parameters.jl")
include("../src/isotherms.jl")
include("../src/interphase_heat_transfer.jl")
include("../src/equations_of_state.jl")
include("../src/energy_balance_solid.jl")
include("../src/energy_balance_gas.jl")

# Reference conditions

P_test = 5e6

T_s_test = 281.0
T_g_test = 280.99

dn_ads_test = 0.01

H_test = 861174.5483946515
# Gas density

ρ_test = gas_density(
    P_test, T_g_test, R, M_H2
)

# Gas thermal capacity

Cg_test = thermal_capacity_gas(
    ε_b, ρ_test, cᵥ
)

# Interphase heat transfer

Q_gs_test = interphase_heat(
    T_s_test, T_g_test, H_test
)

# Inlet heat contribution

Q_flow_test = inlet_heat(
    m_in, V, cₚ, T_H2, T_g_test
)

println("Gas density: ", ρ_test, " kg/m³")

println("Gas thermal capacity: ", Cg_test)

println("Interphase heat: ", Q_gs_test, " W/m³")

println("Inlet heat: ", Q_flow_test, " W/m³")
# Case 1: Interphase heat transfer only

dTg_case1 = gas_temperature_rate(
    Cg_test, 0.0, Q_gs_test, 0.0
)

# Case 2: Interphase and inlet heat

dTg_case2 = gas_temperature_rate(
    Cg_test, 0.0, Q_gs_test, Q_flow_test
)

# Case 3: Including conduction

Q_cond_g_test = -200.0

dTg_case3 = gas_temperature_rate(
    Cg_test, Q_cond_g_test,
    Q_gs_test, Q_flow_test
)

println("Case 1 gas temperature rate: ", dTg_case1)

println("Case 2 gas temperature rate: ", dTg_case2)

println("Case 3 gas temperature rate: ", dTg_case3)

@assert dTg_case2 > dTg_case3 > dTg_case1

@assert gas_temperature_rate(
    Cg_test, 0.0, 0.0, 0.0
) == 0

println("Gas energy balance tests passed.")
# Solid phase properties

n_ads_test = adsorption_MDA(
    P_test, T_s_test, n0_MDA, p0_MDA,
    α_MDA, β_MDA, m_MDA, R
)

dH_test = isosteric_heat_MDA(
    P_test, T_s_test, n0_MDA, p0_MDA,
    α_MDA, β_MDA, m_MDA, R
)

Cs_test = thermal_capacity_solid(
    mₛ, V, cₛ, n_ads_test, M_H2, cᵥ
)

Q_ads_test = adsorption_heat(
    mₛ, V, dH_test, dn_ads_test
)

Q_cond_s_test = -1000.0

# Solid temperature rate

dTs_test = solid_temperature_rate(
    Cs_test, Q_cond_s_test,
    Q_ads_test, Q_gs_test
)

# Gas temperature rate

dTg_test = dTg_case3

# Combined sensible energy accumulation

Q_accumulation = (
    Cs_test * dTs_test +
    Cg_test * dTg_test
)

# Combined source terms

Q_sources = (
    Q_cond_s_test +
    Q_cond_g_test +
    Q_ads_test +
    Q_flow_test
)

# Coupled energy residual

energy_residual = Q_accumulation - Q_sources

println("Coupled solid temperature rate: ", dTs_test)

println("Coupled gas temperature rate: ", dTg_test)

println("Combined energy accumulation: ", Q_accumulation)

println("Combined energy sources: ", Q_sources)

println("Coupled energy residual: ", energy_residual)

@assert isapprox(
    energy_residual, 0.0, atol=1e-8
)

println("Coupled LTNE energy tests passed.")