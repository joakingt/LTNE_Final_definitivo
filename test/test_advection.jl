using Test

include("../src/advection.jl")

println("")
println("================================")
println("ADVECTIVE TRANSPORT VERIFICATION")
println("================================")

R_tank = 0.04455490551202202

r = range(
    0.0, R_tank,
    length = 571
)

n = length(r)

cp_test = 14700.0


@testset "Radial advection" begin

    # TEST 1
    # Zero mass source

    S_zero = zeros(n)

    J_zero = radial_mass_flux(r, S_zero)

    @test all(iszero, J_zero)

    println("Zero mass source: PASSED")


    # TEST 2
    # Analytical cylindrical mass flux
    #
    # For constant S:
    # J(r) = S*r/2

    S_constant = fill(0.01, n)

    J_constant = radial_mass_flux(
        r, S_constant
    )

    J_exact = 0.01 .* r ./ 2

    @test maximum(
        abs.(J_constant .- J_exact)
    ) < 1e-12

    println("Analytical mass flux: PASSED")


    # TEST 3
    # Uniform temperature

    T_uniform = fill(281.0, n)

    Q_uniform = radial_advective_heat(
        T_uniform,
        J_constant,
        r,
        cp_test
    )

    @test all(iszero, Q_uniform)

    println("Uniform temperature: PASSED")


    # TEST 4
    # Linear temperature profile

    T_linear = 281.0 .+ 100.0 .* r

    Q_linear = radial_advective_heat(
        T_linear,
        J_constant,
        r,
        cp_test
    )

    Q_exact = (
        -cp_test .* J_constant .* 100.0
    )

    @test isapprox(
        Q_linear[2:end-1],
        Q_exact[2:end-1];
        rtol = 1e-8,
        atol = 1e-8
    )

    println("Outward advection: PASSED")


    # TEST 5
    # Reverse flow direction

    Q_reverse = radial_advective_heat(
        T_linear,
        -J_constant,
        r,
        cp_test
    )

    @test isapprox(
        Q_reverse[2:end-1],
        -Q_exact[2:end-1];
        rtol = 1e-8,
        atol = 1e-8
    )

    println("Inward advection: PASSED")

end

println("")
println("All advection tests passed.")