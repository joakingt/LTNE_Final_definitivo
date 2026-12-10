using Test

include("../src/mass_balance.jl")
include("../src/advection.jl")

println("")
println("================================")
println("LOCAL PRESSURE CLOSURE TEST")
println("================================")

R_test = 8.314462618
M_test = 0.002016

R_tank = 0.04455490551202202

r = range(
    0.0, R_tank,
    length = 571
)

n = length(r)

P_test = 33000.0

@testset "Local pressure closure" begin

    # TEST 1
    # Recover original formulation
    # for uniform temperature

    T = fill(281.0, n)
    dT = fill(0.05, n)

    drho_avg = 0.01

    R_specific = R_test / M_test

    rho_avg = P_test / (
        R_specific * 281.0
    )

    dP_original = R_specific * (
        drho_avg * 281.0 +
        rho_avg * 0.05
    )

    dP_local = local_pressure_rate(
        P_test, T, dT, drho_avg,
        r, R_tank, R_test, M_test
    )

    @test isapprox(
        dP_original,
        dP_local;
        rtol = 1e-10
    )

    println("Uniform temperature limit: PASSED")


    # TEST 2
    # Non-uniform temperature

    T = 281.0 .+ 10.0 .* (
        r ./ R_tank
    ).^2

    dT = 0.02 .+ 0.01 .* (
        r ./ R_tank
    ).^2

    rho = P_test ./ (
        R_specific .* T
    )

    dP_local = local_pressure_rate(
        P_test, T, dT, drho_avg,
        r, R_tank, R_test, M_test
    )

    drho_local = local_gas_density_rate(
        rho, T, P_test, dT, dP_local
    )

    drho_reconstructed = cylindrical_average(
        drho_local,
        r,
        R_tank
    )

    @test isapprox(
        drho_reconstructed,
        drho_avg;
        rtol = 1e-10
    )

    println("Non-uniform temperature: PASSED")


    # TEST 3
    # Radial mass flux at impermeable wall

    p_test = (
        m_flow = 2.023e-5,
        V = 0.0024946,
        m_mass = 0.671,
        M_H2 = M_test,
        ε_b = 0.49
    )

    dna = fill(0.003, n)

    dna_avg = cylindrical_average(
        dna, r, R_tank
    )

    drho_avg = gas_density_rate(
        p_test.m_flow,
        dna_avg,
        p_test.m_mass,
        p_test.M_H2,
        p_test.ε_b,
        p_test.V
    )

    dP_local = local_pressure_rate(
        P_test, T, dT, drho_avg,
        r, R_tank, R_test, M_test
    )

    drho_local = local_gas_density_rate(
        rho, T, P_test, dT, dP_local
    )

    S_net = radial_flow_source(
        drho_local,
        dna,
        p_test
    )

    J_r = radial_mass_flux(
        r,
        S_net
    )

    @test abs(J_r[end]) < 1e-10

    println("Impermeable wall condition: PASSED")

    println("Wall mass flux: ", J_r[end])

    println(
        "Maximum internal mass flux: ",
        maximum(abs.(J_r))
    )

end

println("")
println("All local pressure tests passed.")