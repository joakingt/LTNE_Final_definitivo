include("../src/parameters.jl")
include("../src/coefficient_matrix.jl")
include("../src/energy_balance_wall.jl")
include("../src/boundary_conditions.jl")

# Radial grid

n_r_test, r_test, dr_test = radial_grid(
    R_T, 0.0005
)

# Wall conductance weights

w_s_test, w_g_test = wall_conductance_weights(
    k_s_eff, k_g_eff
)

# Boundary coefficients

h_sw_test, h_gw_test = wall_boundary_coefficients(
    k_wall, e, w_s_test, w_g_test
)

println("Solid-wall coefficient: ", h_sw_test)

println("Gas-wall coefficient: ", h_gw_test)
# Reference wall temperature

Tw_test = 283.0

a_s_test = 10.0
a_g_test = -5.0

# Manufactured temperature profiles

Ts_test = Tw_test .- a_s_test * (
    1 + 2*k_s_eff / (h_sw_test * R_T)
) .+ a_s_test .* (r_test ./ R_T).^2

Tg_test = Tw_test .- a_g_test * (
    1 + 2*k_g_eff / (h_gw_test * R_T)
) .+ a_g_test .* (r_test ./ R_T).^2
# Centre boundary residuals

res_center_s = center_symmetry_residual(Ts_test)

res_center_g = center_symmetry_residual(Tg_test)

println("Solid centre residual: ", res_center_s)

println("Gas centre residual: ", res_center_g)

@assert abs(res_center_s) < 1e-8

@assert abs(res_center_g) < 1e-8

println("Neumann boundary tests passed.")
# Wall boundary residuals

res_wall_s = wall_robin_residual(
    Ts_test, Tw_test,
    k_s_eff, h_sw_test, dr_test
)

res_wall_g = wall_robin_residual(
    Tg_test, Tw_test,
    k_g_eff, h_gw_test, dr_test
)

println("Solid wall residual: ", res_wall_s)

println("Gas wall residual: ", res_wall_g)

@assert abs(res_wall_s) < 1e-8

@assert abs(res_wall_g) < 1e-8

println("Robin boundary tests passed.")
# Conductive heat leaving each phase

Q_cond_s = boundary_conductive_heat(
    Ts_test, k_s_eff, Ai, dr_test
)

Q_cond_g = boundary_conductive_heat(
    Tg_test, k_g_eff, Ai, dr_test
)

# Heat received by the wall

Q_sw_test, Q_gw_test = bed_to_wall_heat(
    Ts_test[end], Tg_test[end], Tw_test,
    k_wall, Ai, e,
    w_s_test, w_g_test
)

# Interface energy residuals

res_energy_s = Q_cond_s - Q_sw_test

res_energy_g = Q_cond_g - Q_gw_test

println("Solid conductive heat: ", Q_cond_s, " W")

println("Gas conductive heat: ", Q_cond_g, " W")

println("Solid to wall heat: ", Q_sw_test, " W")

println("Gas to wall heat: ", Q_gw_test, " W")

println("Solid interface residual: ", res_energy_s)

println("Gas interface residual: ", res_energy_g)

@assert abs(res_energy_s) < 1e-7

@assert abs(res_energy_g) < 1e-7

println("Wall interface energy tests passed.")
# LTE boundary limit

T_LTE = Ts_test

h_LTE = k_wall / (e / 2)

res_LTE = wall_robin_residual(
    T_LTE, Tw_test, k_eff, h_LTE, dr_test
)

res_s_LTE = wall_robin_residual(
    T_LTE, Tw_test, k_s_eff, h_sw_test, dr_test
)

res_g_LTE = wall_robin_residual(
    T_LTE, Tw_test, k_g_eff, h_gw_test, dr_test
)

@assert isapprox(
    res_LTE, res_s_LTE, atol=1e-8
)

@assert isapprox(
    res_LTE, res_g_LTE, atol=1e-8
)

println("LTE boundary limit tests passed.")

println("All boundary condition tests passed.")
