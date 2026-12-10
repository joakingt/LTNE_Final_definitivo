# ==========================================
# BOUNDARY CONDITIONS - LTNE
# ==========================================

# Neumann boundary condition at r = 0

function center_symmetry_residual(T)

    @assert length(T) >= 3

    residual = -3*T[1] + 4*T[2] - T[3]

    return residual

end
# Phase-wall heat transfer coefficients

function wall_boundary_coefficients(
    k_wall, e, w_s, w_g
)

    h_wall = k_wall / (e / 2)

    h_sw = w_s * h_wall

    h_gw = w_g * h_wall

    return h_sw, h_gw

end
# ==========================================
# BED-WALL THERMAL CONTACT RESISTANCE
# ==========================================

function wall_contact_coefficients(
    k_wall, e,
    w_s, w_g,
    h_contact_s, h_contact_g,
    wall_model
)

    @assert k_wall > 0
    @assert e > 0

    @assert w_s > 0
    @assert w_g > 0

    @assert isapprox(w_s + w_g, 1.0)

    if wall_model == "original"

        return wall_boundary_coefficients(
            k_wall, e, w_s, w_g
        )

    elseif wall_model in ("contact", "yagi_kunii")
        @assert h_contact_s > 0
        @assert h_contact_g > 0

        # Half-wall resistance per unit area

        R_wall = e / (2.0 * k_wall)

        # Solid-wall resistance

        R_sw = (
            1.0 / h_contact_s
            + R_wall / w_s
        )

        # Gas-wall resistance

        R_gw = (
            1.0 / h_contact_g
            + R_wall / w_g
        )

        h_sw = 1.0 / R_sw

        h_gw = 1.0 / R_gw

        return h_sw, h_gw

    else

        error("Unknown wall model: $wall_model")

    end

end

# Robin boundary condition at r = R_T

function wall_robin_residual(
    T, T_wall, k_eff, h_w, dr
)

    β_wall = 2 * dr * h_w / k_eff

    residual = (
        (3 + β_wall) * T[end]
        - 4 * T[end-1]
        + T[end-2]
        - β_wall * T_wall
    )

    return residual

end
# Conductive heat flow at the wall

function boundary_conductive_heat(
    T, k_eff, Ai, dr
)

    dT_dr = (
        3*T[end]
        - 4*T[end-1]
        + T[end-2]
    ) / (2 * dr)

    Q_wall = -k_eff * Ai * dT_dr

    return Q_wall

end
# ==========================================
# YAGI-KUNII WALL HEAT TRANSFER
# ==========================================

function yagi_kunii_wall(
    Re_p, Pr,
    k_g,
    k_s_eff, k_g_eff,
    d_p, D_tank
)

    @assert Re_p >= 0
    @assert Pr > 0
    @assert k_g > 0
    @assert k_s_eff > 0
    @assert k_g_eff > 0
    @assert d_p > 0
    @assert D_tank > d_p

    N = D_tank / d_p

    # Geometrical contribution

    C_wall = 1.3 + 5.0 / N

    # Stagnant conduction

    h_s_static = C_wall * k_s_eff / d_p

    h_g_static = C_wall * k_g_eff / d_p

    # Flow-dependent contribution

    Nu_star = 0.3 * Pr^(1/3) * Re_p^0.75

    Nu_m = 0.054 * Pr * Re_p

    Nu_flow = if Re_p == 0.0
        0.0
    else
        Nu_star * Nu_m / (Nu_star + Nu_m)
    end

    h_flow = Nu_flow * k_g / d_p

    # LTNE phase-specific closure

    h_contact_s = h_s_static

    h_contact_g = h_g_static + h_flow

    return h_contact_s, h_contact_g

end