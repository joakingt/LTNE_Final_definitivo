# ==========================================
# GAS ENERGY BALANCE - LTNE
# ==========================================

# Sensible heat contribution from inlet flow

function inlet_heat(m_flow, V, cₚ, T_in, T_g)

    Q_flow = (m_flow / V) .* cₚ .* (T_in .- T_g)

    return Q_flow

end
# Gas temperature rate

function gas_temperature_rate(
    C_g, Q_cond_g, Q_gs, Q_flow
)

    dT_g_dt = (
        Q_cond_g .+ Q_gs .+ Q_flow
    ) ./ C_g

    return dT_g_dt

end
# ==========================================
# SELECTABLE GAS ENERGY FORMULATION
# ==========================================

function gas_energy_capacity(
    ε_b, rho, cp, cv, energy_model
)

    if energy_model == "original"

        return ε_b .* rho .* cv

    elseif energy_model == "pressure"

        return ε_b .* rho .* cp

    else

        error("Unknown gas energy model")

    end

end


# Pressure work coefficient
# Q_pressure = coefficient * dP_dt

function pressure_work_coefficient(
    ε_b, energy_model
)

    if energy_model == "original"

        return 0.0

    elseif energy_model == "pressure"

        return ε_b

    else

        error("Unknown gas energy model")

    end

end


# Volumetric pressure work [W/m³]

function pressure_work(
    ε_b, dP_dt, energy_model
)

    coefficient = pressure_work_coefficient(
        ε_b, energy_model
    )

    return coefficient * dP_dt

end