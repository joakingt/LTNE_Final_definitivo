# ==========================================
# SOLID ENERGY BALANCE - LTNE
# ==========================================

# Volumetric heat generation by adsorption

function adsorption_heat(mₛ, V, dH, dn_ads_dt)

    Q_ads = (mₛ / V) .* dH .* dn_ads_dt

    return Q_ads

end
# Solid temperature rate

function solid_temperature_rate(
    C_s, Q_cond_s, Q_ads, Q_gs
)

    dT_s_dt = (
        Q_cond_s .+ Q_ads .- Q_gs
    ) ./ C_s

    return dT_s_dt

end
