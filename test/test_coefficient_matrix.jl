include("../src/parameters.jl")
include("../src/coefficient_matrix.jl")

# Test radial grid

dr_test = 0.0005

n_r_test, r_test, dr_actual_test = radial_grid(
    R_T, dr_test
)

println("Number of radial nodes: ", n_r_test)

println("Requested dr: ", dr_test, " m")

println("Actual dr: ", dr_actual_test, " m")

# Solid conduction matrix

A_s = radial_conduction_matrix(
    r_test, k_s_eff
)

# Gas conduction matrix

A_g = radial_conduction_matrix(
    r_test, k_g_eff
)

# LTE conduction matrix

A_LTE = radial_conduction_matrix(
    r_test, k_eff
)

println("Matrix dimensions: ", size(A_s))

println("Nonzero matrix entries: ", nnz(A_s))
# Constant temperature test

T_uniform = fill(281.0, n_r_test)

Q_uniform_s = radial_conduction(A_s, T_uniform)

Q_uniform_g = radial_conduction(A_g, T_uniform)

error_uniform_s = maximum(
    abs.(Q_uniform_s[2:end-1])
)

error_uniform_g = maximum(
    abs.(Q_uniform_g[2:end-1])
)

println("Uniform solid conduction error: ", error_uniform_s)

println("Uniform gas conduction error: ", error_uniform_g)

@assert error_uniform_s < 1e-5

@assert error_uniform_g < 1e-5

println("Uniform temperature tests passed.")
# Quadratic temperature profile

T_quad = 281.0 .+ 10.0 .* (
    r_test ./ R_T
).^2

Q_quad_s = radial_conduction(A_s, T_quad)

Q_quad_g = radial_conduction(A_g, T_quad)

# Analytical solution

Q_exact_s = 40 * k_s_eff / R_T^2

Q_exact_g = 40 * k_g_eff / R_T^2

error_quad_s = maximum(
    abs.(Q_quad_s[2:end-1] .- Q_exact_s)
)

error_quad_g = maximum(
    abs.(Q_quad_g[2:end-1] .- Q_exact_g)
)

println("Analytical solid conduction: ", Q_exact_s)

println("Analytical gas conduction: ", Q_exact_g)

println("Quadratic solid error: ", error_quad_s)

println("Quadratic gas error: ", error_quad_g)

@assert error_quad_s < 1e-5

@assert error_quad_g < 1e-5

println("Quadratic temperature tests passed.")
# LTE limit verification

Q_LTE = radial_conduction(A_LTE, T_quad)

Q_combined = Q_quad_s .+ Q_quad_g

error_LTE = maximum(
    abs.(Q_combined .- Q_LTE)
)

println("LTE conduction: ", Q_LTE[2])

println("Combined LTNE conduction: ", Q_combined[2])

println("LTE recovery error: ", error_LTE)

@assert error_LTE < 1e-5

println("LTE conduction limit tests passed.")
# Decreasing quadratic temperature profile

T_decreasing = 291.0 .- 10.0 .* (
    r_test ./ R_T
).^2

Q_decreasing = radial_conduction(
    A_s, T_decreasing
)

@assert all(Q_decreasing[2:end-1] .< 0)

println("All radial conduction tests passed.")
