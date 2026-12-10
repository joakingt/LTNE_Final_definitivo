include("../src/parameters.jl")
include("../src/isotherms.jl")

# Initial adsorption

n_ads0 = adsorption_MDA(
    P₀, T_s0, n0_MDA, p0_MDA,
    α_MDA, β_MDA, m_MDA, R
)

println("Initial adsorption: ", n_ads0, " mol/kg")

# Adsorption at different temperatures

n_test = adsorption_MDA(
    5e6, [281.0, 301.0], n0_MDA, p0_MDA,
    α_MDA, β_MDA, m_MDA, R
)

println("Adsorption at 5 MPa: ", n_test)

# Physical verification

@assert n_ads0 >= 0
@assert n_test[1] > n_test[2]

println("Isotherm tests passed.")
# Isosteric heat verification

dH_initial = isosteric_heat_MDA(
    P₀, T_s0, n0_MDA, p0_MDA,
    α_MDA, β_MDA, m_MDA, R
)

dH_test = isosteric_heat_MDA(
    [5e6, 10e6], 281.0, n0_MDA, p0_MDA,
    α_MDA, β_MDA, m_MDA, R
)

println("Initial isosteric heat: ", dH_initial, " J/mol")

println("Isosteric heat at 5 MPa: ", dH_test[1], " J/mol")

println("Isosteric heat at 10 MPa: ", dH_test[2], " J/mol")

# Physical verification

@assert dH_initial > 0
@assert dH_test[1] > dH_test[2] > 0

println("Isosteric heat tests passed.")