# ==========================================
# WALL ENERGY BALANCE - LTNE
# ==========================================

# Wall conductance distribution

function wall_conductance_weights(k_s_eff, k_g_eff)

    @assert k_s_eff >= 0
    @assert k_g_eff >= 0
    @assert k_s_eff + k_g_eff > 0

    k_total = k_s_eff + k_g_eff

    w_s = k_s_eff / k_total

    w_g = k_g_eff / k_total

    return w_s, w_g

end
# Heat transfer from solid and gas to wall

function bed_to_wall_heat(
    T_s, T_g, T_wall,
    k_wall, Ai, e,
    w_s, w_g
)

    G_wall = k_wall * Ai / (e / 2)

    Q_sw = w_s * G_wall * (T_s - T_wall)

    Q_gw = w_g * G_wall * (T_g - T_wall)

    return Q_sw, Q_gw

end
# Bed-wall heat transfer using effective
# phase-specific heat transfer coefficients

function bed_to_wall_heat(
    T_s, T_g, T_wall,
    Ai, h_sw, h_gw
)

    Q_sw = Ai * h_sw * (T_s - T_wall)

    Q_gw = Ai * h_gw * (T_g - T_wall)

    return Q_sw, Q_gw

end
# Heat transfer from wall to ambient

function wall_to_ambient_heat(
    T_wall, T_air, k_wall, Ao, e, U
)

    if U == 0
        return 0.0
    end

    R_ext = e / (2 * k_wall) + 1 / U

    Q_amb = Ao * (T_wall - T_air) / R_ext

    return Q_amb

end
# Wall temperature rate

function wall_temperature_rate(
    m_wall, c_wall, Q_sw, Q_gw, Q_amb
)

    C_wall = m_wall * c_wall

    dT_wall_dt = (
        Q_sw + Q_gw - Q_amb
    ) / C_wall

    return dT_wall_dt

end
