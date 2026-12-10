include("../src/parameters.jl")

using Test

k_parallel = conductivity_parallel(
    kₛ, k_g, ε_b
)

k_series = conductivity_series(
    kₛ, k_g, ε_b
)

k_ZS = conductivity_ZS(
    kₛ, k_g, ε_b
)

println("================================")
println("THERMAL CONDUCTIVITY VERIFICATION")
println("================================")

println("Parallel: ", k_parallel)
println("Series: ", k_series)
println("Zehner-Schlünder: ", k_ZS)

println(
    "Conductivity reduction (%): ",
    100 * (1 - k_ZS / k_parallel)
)

@test isapprox(
    k_parallel, 0.4304;
    atol = 1e-10
)

@test isapprox(
    k_ZS, 0.3669440619;
    atol = 1e-8
)

@test k_series <= k_ZS <= k_parallel

@test isapprox(
    conductivity_ZS(0.2, 0.2, 0.49),
    0.2;
    atol = 1e-10
)

println("All conductivity tests passed.")