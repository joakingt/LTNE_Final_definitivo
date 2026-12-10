include("../src/parameters.jl")
include("../src/isotherms.jl")
include("../src/interphase_heat_transfer.jl")
include("../src/energy_balance_solid.jl")

# Reference conditions

P_test = 5e6

T_s_test = 281.0

T_g_test = 280.99

dn_ads_test = 0.01

H_test = 861174.5483946515
# Adsorbed hydrogen

n_ads_test = adsorption_MDA(
    P_test, T_s_test, n0_MDA, p0_MDA,
    α_MDA, β_MDA, m_MDA, R
)

# Isosteric heat

dH_test = isosteric_heat_MDA(
    P_test, T_s_test, n0_MDA, p0_MDA,
    α_MDA, β_MDA, m_MDA, R
)

# Solid volumetric thermal capacity

Cs_test = thermal_capacity_solid(
    mₛ, V, cₛ, n_ads_test, M_H2, cᵥ
)

# Adsorption heat generation

Q_ads_test = adsorption_heat(
    mₛ, V, dH_test, dn_ads_test
)

# Interphase heat transfer

Q_gs_test = interphase_heat(
    T_s_test, T_g_test, H_test
)
dTs_case1 = solid_temperature_rate(
    Cs_test, 0.0, Q_ads_test, 0.0
)
dTs_case2 = solid_temperature_rate(
    Cs_test, 0.0, Q_ads_test, Q_gs_test
)
Q_cond_test = -1000.0

dTs_case3 = solid_temperature_rate(
    Cs_test, Q_cond_test, Q_ads_test, Q_gs_test
)
# Energy balance residual

energy_residual = Cs_test * dTs_case3 - (
    Q_cond_test + Q_ads_test - Q_gs_test
)

println("Solid thermal capacity: ", Cs_test)

println("Adsorption heat: ", Q_ads_test, " W/m³")

println("Interphase heat: ", Q_gs_test, " W/m³")

println("Case 1 temperature rate: ", dTs_case1, " K/s")

println("Case 2 temperature rate: ", dTs_case2, " K/s")

println("Case 3 temperature rate: ", dTs_case3, " K/s")

println("Energy balance residual: ", energy_residual)

# Physical verification

@assert dTs_case1 > dTs_case2 > dTs_case3

@assert Q_ads_test > 0

@assert Q_gs_test > 0

@assert isapprox(
    energy_residual, 0.0, atol=1e-8
)

# Desorption verification

@assert adsorption_heat(
    mₛ, V, dH_test, -0.01
) < 0

# Equilibrium verification

@assert solid_temperature_rate(
    Cs_test, 0.0, 0.0, 0.0
) == 0

println("Solid energy balance tests passed.")