include("../src/parameters.jl")
include("../src/isotherms.jl")
include("../src/equations_of_state.jl")
include("../src/mass_balance.jl")

# Test radial grid

r_test = range(0.0, R_T, length=101)

# Constant property verification

f_test = fill(281.0, length(r_test))

f_avg = cylindrical_average(f_test, r_test, R_T)

println("Cylindrical average: ", f_avg)

@assert isapprox(f_avg, 281.0)

# Initial conditions

ρ_g0 = gas_density(P₀, T_g0, R, M_H2)

n_ads0 = adsorption_MDA(
    P₀, T_s0, n0_MDA, p0_MDA,
    α_MDA, β_MDA, m_MDA, R
)

# Initial total hydrogen mass

m_total0 = total_hydrogen_mass(
    ρ_g0, n_ads0, ε_b, V, mₛ, M_H2
)

println("Initial total mass: ", m_total0 * 1000, " g")

# Case 1: No adsorption

dρ_case1 = gas_density_rate(
    m_in, 0.0, mₛ, M_H2, ε_b, V
)

println("Density rate without adsorption: ", dρ_case1)

# Case 2: Hydrogen adsorption

dn_ads_test = 0.01

dρ_case2 = gas_density_rate(
    m_in, dn_ads_test, mₛ, M_H2, ε_b, V
)

println("Density rate with adsorption: ", dρ_case2)

# Mass conservation verification

dm_g_dt = dρ_case2 * ε_b * V

dm_ads_dt = mₛ * M_H2 * dn_ads_test

mass_residual = m_in - dm_g_dt - dm_ads_dt

println("Mass balance residual: ", mass_residual)

@assert dρ_case1 > dρ_case2

@assert isapprox(mass_residual, 0.0, atol=1e-12)

println("Mass balance tests passed.")