include("../src/parameters.jl")
include("../src/isotherms.jl")
include("../src/interphase_heat_transfer.jl")

# Illustrative particle diameter

d_p_test = 2e-3

# Heat transfer coefficients

Re_test = reynolds_number(
    m_in, d_p_test, μ_g, A_cross
)

Pr_test = prandtl_number(cₚ, μ_g, k_g)

Nu_test = nusselt_Gunn(Re_test, Pr_test, ε_b)

h_test = heat_transfer_coefficient(
    Nu_test, k_g, d_p_test
)

a_test = interfacial_area(d_p_test, ε_b)

H_test = volumetric_coefficient(h_test, a_test)

# Initial gas density

ρ_g0 = P₀ * M_H2 / (R * T_g0)

# Initial adsorption

n_ads0 = adsorption_MDA(
    P₀, T_s0, n0_MDA, p0_MDA,
    α_MDA, β_MDA, m_MDA, R
)

# Thermal capacities

Cs_test = thermal_capacity_solid(
    mₛ, V, cₛ, n_ads0, M_H2, cᵥ
)

Cg_test = thermal_capacity_gas(
    ε_b, ρ_g0, cᵥ
)

# Thermal equilibration time

τ_test = thermal_equilibration_time(
    Cs_test, Cg_test, H_test
)

# Particle Biot number

Bi_test = biot_number(h_test, d_p_test, kₛ)

# Results

println("Solid thermal capacity: ", Cs_test)

println("Gas thermal capacity: ", Cg_test)

println("Equilibration time: ", τ_test, " s")

println("Biot number: ", Bi_test)

# Physical verification

@assert Cs_test > 0
@assert Cg_test > 0
@assert τ_test > 0
@assert Bi_test > 0

@assert isinf(
    thermal_equilibration_time(Cs_test, Cg_test, 0.0)
)

@assert isapprox(
    thermal_equilibration_time(Cs_test, Cg_test, 2 * H_test),
    τ_test / 2
)

println("Thermal equilibrium tests passed.")