using Test

include("../src/equations_of_state.jl")
include("../src/mass_balance.jl")

@testset "NIST hydrogen real gas EOS" begin

    R = 8.314472
    M = 0.00201588

    # Published NIST validation points

    @test isapprox(
        hydrogen_Z(1e6, 200.0),
        1.00675450;
        atol=1e-8
    )

    @test isapprox(
        hydrogen_Z(10e6, 300.0),
        1.05985282;
        atol=1e-8
    )

    @test isapprox(
        hydrogen_Z(50e6, 400.0),
        1.24304763;
        atol=1e-8
    )

    # Published molar density converted to kg/m3

    rho = gas_density(
        10e6, 300.0, R, M, "real"
    )

    @test isapprox(
        rho,
        3.78267048 * 1000 * M;
        rtol=1e-8
    )

    # Verify analytical density derivatives

    P = 9e6
    T = 295.0

    _, A, B = hydrogen_density_partials(
        P, T, R, M, "real"
    )

    hP = 100.0
    hT = 0.01

    A_num = (
        gas_density(P+hP, T, R, M, "real") -
        gas_density(P-hP, T, R, M, "real")
    ) / (2*hP)

    B_num = (
        gas_density(P, T+hT, R, M, "real") -
        gas_density(P, T-hT, R, M, "real")
    ) / (2*hT)

    @test isapprox(A, A_num; rtol=1e-6)

    @test isapprox(B, B_num; rtol=1e-6)

    # Ideal gas limit

    @test isapprox(
        hydrogen_Z(0.0, 300.0),
        1.0
    )

    println("Z at 10 MPa and 300 K: ",
        hydrogen_Z(10e6, 300.0))

    println("Real gas density: ", rho)

    println("All real gas tests completed.")

end