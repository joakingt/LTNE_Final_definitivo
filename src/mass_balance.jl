# ==========================================
# MASS BALANCE - HYDROGEN LTNE
# ==========================================

# Cylindrical volume average

function cylindrical_average(f, r_span, R_T)

    @assert length(f) == length(r_span)
    @assert length(r_span) >= 2
    @assert isapprox(first(r_span), 0.0)
    @assert isapprox(last(r_span), R_T)
    @assert all(diff(r_span) .> 0)

    integral = 0.0

    for i in 1:(length(r_span) - 1)

        dr = r_span[i+1] - r_span[i]

        integral += (
            f[i] * r_span[i] +
            f[i+1] * r_span[i+1]
        ) * dr / 2

    end

    f_avg = 2 * integral / R_T^2

    return f_avg

end
# Free hydrogen mass

function gas_mass(ρ_avg, ε_b, V)

    m_g = ρ_avg * ε_b * V

    return m_g

end
# Adsorbed hydrogen mass

function adsorbed_mass(n_ads_avg, mₛ, M_H2)

    m_ads = n_ads_avg * mₛ * M_H2

    return m_ads

end
# Total stored hydrogen mass

function total_hydrogen_mass(
    ρ_avg, n_ads_avg, ε_b, V, mₛ, M_H2
)

    m_g = gas_mass(ρ_avg, ε_b, V)

    m_ads = adsorbed_mass(n_ads_avg, mₛ, M_H2)

    return m_g + m_ads

end
# Macroscopic mass balance

function gas_density_rate(
    m_flow, dn_ads_avg, mₛ, M_H2, ε_b, V
)

    dm_ads_dt = mₛ * M_H2 * dn_ads_avg

    dρ_avg_dt = (m_flow - dm_ads_dt) / (ε_b * V)

    return dρ_avg_dt

end
# ==========================================
# EXACT LOCAL IDEAL GAS PRESSURE CLOSURE
# ==========================================

function local_pressure_rate(
    P,
    Tg,
    dTg,
    drho_avg,
    r_span,
    R_T,
    R,
    M_H2
)

    R_specific = R / M_H2

    inv_T_avg = cylindrical_average(
        1.0 ./ Tg,
        r_span,
        R_T
    )

    temperature_rate_avg = cylindrical_average(
        dTg ./ Tg.^2,
        r_span,
        R_T
    )

    dP = (
        R_specific * drho_avg +
        P * temperature_rate_avg
    ) / inv_T_avg

    return dP

end
# Local ideal gas density averaged
# over the cylindrical bed

function local_average_density(
    P,
    Tg,
    r_span,
    R_T,
    R,
    M_H2
)

    rho_local = P .* M_H2 ./ (R .* Tg)

    return cylindrical_average(
        rho_local,
        r_span,
        R_T
    )

end
# ==========================================
# GENERALIZED LOCAL PRESSURE CLOSURE
# ==========================================

function local_pressure_rate(
    P, Tg, dTg, drho_avg,
    r_span, R_T, R, M_H2,
    eos_model
)

    if eos_model == "ideal"

        return local_pressure_rate(
            P, Tg, dTg, drho_avg,
            r_span, R_T, R, M_H2
        )

    end

    A = similar(Tg)
    B = similar(Tg)

    for i in eachindex(Tg)

        _, Ai, Bi = hydrogen_density_partials(
            P, Tg[i], R, M_H2, eos_model
        )

        A[i] = Ai
        B[i] = Bi

    end

    A_avg = cylindrical_average(
        A, r_span, R_T
    )

    BT_avg = cylindrical_average(
        B .* dTg, r_span, R_T
    )

    return (drho_avg - BT_avg) / A_avg

end