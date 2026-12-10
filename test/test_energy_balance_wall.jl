include("../src/parameters.jl")
include("../src/energy_balance_wall.jl")

# Reference temperatures

Ts_test = 285.0
Tg_test = 284.0
Tw_test = 283.0

# Conductance weights

w_s_test, w_g_test = wall_conductance_weights(
    k_s_eff, k_g_eff
)

println("Solid conductance weight: ", w_s_test)

println("Gas conductance weight: ", w_g_test)

@assert isapprox(w_s_test + w_g_test, 1.0)
# Heat transfer from bed to wall

Q_sw_test, Q_gw_test = bed_to_wall_heat(
    Ts_test, Tg_test, Tw_test,
    k_wall, Ai, e,
    w_s_test, w_g_test
)

# Heat transfer from wall to ambient

Q_amb_test = wall_to_ambient_heat(
    Tw_test, T_air, k_wall, Ao, e, U
)

# Wall temperature rate

dTw_test = wall_temperature_rate(
    m_wall, c_wall,
    Q_sw_test, Q_gw_test, Q_amb_test
)

println("Solid to wall heat: ", Q_sw_test, " W")

println("Gas to wall heat: ", Q_gw_test, " W")

println("Wall to ambient heat: ", Q_amb_test, " W")

println("Wall temperature rate: ", dTw_test, " K/s")
# Wall energy balance residual

energy_residual = m_wall * c_wall * dTw_test - (
    Q_sw_test + Q_gw_test - Q_amb_test
)

println("Wall energy residual: ", energy_residual)

@assert isapprox(
    energy_residual, 0.0, atol=1e-10
)

@assert Q_sw_test > 0

@assert Q_gw_test > 0

@assert Q_amb_test > 0

@assert dTw_test > 0

println("Wall energy balance tests passed.")
# LTE limit verification

T_LTE = 285.0

Q_sw_LTE, Q_gw_LTE = bed_to_wall_heat(
    T_LTE, T_LTE, Tw_test,
    k_wall, Ai, e,
    w_s_test, w_g_test
)

Q_total_LTNE = Q_sw_LTE + Q_gw_LTE

# Original model

Q_bed_original = (
    k_wall * Ai / (e / 2)
) * (T_LTE - Tw_test)

println("Combined LTNE wall heat: ", Q_total_LTNE)

println("Original LTE wall heat: ", Q_bed_original)

@assert isapprox(
    Q_total_LTNE, Q_bed_original
)

println("LTE wall limit tests passed.")
# Adiabatic external boundary

Q_adiabatic = wall_to_ambient_heat(
    Tw_test, T_air, k_wall, Ao, e, 0.0
)

@assert Q_adiabatic == 0.0

# Full thermal equilibrium

Qs_eq, Qg_eq = bed_to_wall_heat(
    281.0, 281.0, 281.0,
    k_wall, Ai, e,
    w_s_test, w_g_test
)

Qa_eq = wall_to_ambient_heat(
    281.0, 281.0, k_wall, Ao, e, U
)

@assert wall_temperature_rate(
    m_wall, c_wall, Qs_eq, Qg_eq, Qa_eq
) == 0.0

println("All wall tests passed.")
