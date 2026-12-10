# ==========================================
# ADSORPTION ISOTHERMS
# ==========================================

# Modified Dubinin-Astakhov isotherm

function adsorption_MDA(P, T, n0, p0, α, β, m, R)

    A = R .* T .* log.(p0 ./ P)

    E = α .+ β .* T

    n_ads = n0 .* exp.(-(A ./ E).^m)

    return n_ads

end
# Isosteric heat of adsorption

function isosteric_heat_MDA(P, T, n0, p0, α, β, m, R)

    n_ads = adsorption_MDA(P, T, n0, p0, α, β, m, R)

    dH = α .* (log.(n0 ./ n_ads)).^(1 / m)

    return dH

end
# Analytical derivatives of MDA isotherm

function adsorption_MDA_partials(
    P, T, n0, p0, α, β, m, R
)

    E = α .+ β .* T

    x = R .* T .* log.(p0 ./ P) ./ E

    n_ads = adsorption_MDA(
        P, T, n0, p0, α, β, m, R
    )

    common = n_ads .* m .* x.^(m-1)

    dn_dP = common .* (
        R .* T ./ (P .* E)
    )

    dn_dT = -common .* (
        R .* α .* log.(p0 ./ P) ./ E.^2
    )

    return dn_dP, dn_dT

end
# Total time derivative of adsorption

function adsorption_rate(
    dn_dP, dn_dT, dP_dt, dTs_dt
)

    dn_dt = (
        dn_dP .* dP_dt .+
        dn_dT .* dTs_dt
    )

    return dn_dt

end
