include("../src/parameters.jl")
include("../src/isotherms.jl")
include("../src/equations_of_state.jl")

# Initial gas density

ρ_g0 = gas_density(P₀, T_g0, R, M_H2)

# Recover initial pressure

P_test = gas_pressure(ρ_g0, T_g0, R, M_H2)

# Initial adsorption

n_ads0 = adsorption_MDA(
    P₀, T_s0, n0_MDA, p0_MDA,
    α_MDA, β_MDA, m_MDA, R
)

# Initial hydrogen masses

m_g0 = ρ_g0 * ε_b * V

m_ads0 = n_ads0 * mₛ * M_H2

m_total0 = m_g0 + m_ads0

println("Initial gas density: ", ρ_g0, " kg/m³")

println("Recovered pressure: ", P_test, " Pa")

println("Initial gas mass: ", m_g0 * 1000, " g")

println("Initial adsorbed mass: ", m_ads0 * 1000, " g")

println("Initial total mass: ", m_total0 * 1000, " g")

# Vector temperature verification

ρ_test = gas_density(
    5e6, [281.0, 301.0], R, M_H2
)

println("Gas densities at 5 MPa: ", ρ_test)

# Physical verification

@assert ρ_g0 > 0

@assert isapprox(P_test, P₀)

@assert ρ_test[1] > ρ_test[2] > 0

@assert m_total0 > 0

println("Equation of state tests passed.")