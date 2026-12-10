include("../src/parameters.jl")
include("../src/interphase_heat_transfer.jl")

# Illustrative test parameters

d_p_test = 2e-3
h_gs_test = 100.0

# Interfacial area

a_test = interfacial_area(d_p_test, ε_b)

# Volumetric coefficient

H_test = volumetric_coefficient(h_gs_test, a_test)

# Heat transfer verification

Q_test = interphase_heat(300.0, 290.0, H_test)

println("Interfacial area: ", a_test, " m²/m³")

println("Volumetric coefficient: ", H_test, " W/m³·K")

println("Interphase heat: ", Q_test, " W/m³")

# Physical tests

@assert isapprox(a_test, 1530.0)
@assert isapprox(H_test, 153000.0)
@assert Q_test > 0

@assert interphase_heat(290.0, 300.0, H_test) < 0

@assert interphase_heat(300.0, 300.0, H_test) == 0

@assert interphase_heat(300.0, 290.0, 0.0) == 0

println("Interphase heat transfer tests passed.")
# Dimensionless numbers

Re_test = reynolds_number(
    m_in, d_p_test, μ_g, A_cross
)

Pr_test = prandtl_number(cₚ, μ_g, k_g)

Nu_test = nusselt_Gunn(Re_test, Pr_test, ε_b)

# Heat transfer coefficients

h_Gunn = heat_transfer_coefficient(
    Nu_test, k_g, d_p_test
)

H_Gunn = volumetric_coefficient(h_Gunn, a_test)

println("Reynolds: ", Re_test)
println("Prandtl: ", Pr_test)
println("Nusselt Gunn: ", Nu_test)
println("h_gs Gunn: ", h_Gunn, " W/m²·K")
println("H_gs Gunn: ", H_Gunn, " W/m³·K")

# Zero-flow verification

Nu_static = nusselt_Gunn(0.0, Pr_test, ε_b)

println("Nusselt without flow: ", Nu_static)

@assert Re_test > 0
@assert Pr_test > 0
@assert Nu_test > Nu_static > 0

println("Gunn correlation tests passed.")