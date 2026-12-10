# ==========================================
# INTERPHASE HEAT TRANSFER - LTNE
# ==========================================

# Specific interfacial area

function interfacial_area(d_p, ε_b)

    @assert d_p > 0
    @assert 0 < ε_b < 1

    a_gs = 6 * (1 - ε_b) / d_p

    return a_gs

end
# Volumetric heat transfer coefficient

function volumetric_coefficient(h_gs, a_gs)

    @assert h_gs >= 0
    @assert a_gs >= 0

    return h_gs * a_gs

end
# Interphase heat transfer

function interphase_heat(T_s, T_g, H_gs)

    Q_gs = H_gs .* (T_s .- T_g)

    return Q_gs

end
# Particle Reynolds number

function reynolds_number(m_flow, d_p, μ_g, A_cross)

    Re = abs(m_flow) * d_p / (μ_g * A_cross)

    return Re

end
# Prandtl number

function prandtl_number(cₚ, μ_g, k_g)

    Pr = cₚ * μ_g / k_g

    return Pr

end
# Gunn correlation (1978)

function nusselt_Gunn(Re, Pr, ε_b)

    @assert Re >= 0
    @assert Pr > 0
    @assert 0.35 <= ε_b <= 1.0

    term1 = (7 - 10*ε_b + 5*ε_b^2) *
            (1 + 0.7*Re^0.2*Pr^(1/3))

    term2 = (1.33 - 2.4*ε_b + 1.2*ε_b^2) *
            Re^0.7 * Pr^(1/3)

    Nu = term1 + term2

    return Nu

end
# Wakao, Kaguei and Funazkri (1979)

function nusselt_Wakao(Re, Pr)

    @assert Re >= 0
    @assert Pr > 0

    Nu = 2.0 + 1.1 * Re^0.6 * Pr^(1/3)

    return Nu

end
# Selectable interphase heat transfer correlation

function nusselt_interphase(
    Re, Pr, ε_b, correlation
)

    if correlation == "gunn"

        return nusselt_Gunn(
            Re, Pr, ε_b
        )

    elseif correlation == "wakao"

        return nusselt_Wakao(
            Re, Pr
        )

    elseif correlation == "nuske"

        return nusselt_Wakao(
            Re, Pr
        )

    else

        error(
            "Unknown interphase correlation: $correlation"
        )

    end

end

# Gas-solid heat transfer coefficient

function heat_transfer_coefficient(Nu, k_g, d_p)

    @assert d_p > 0

    h_gs = Nu * k_g / d_p

    return h_gs

end
# Volumetric thermal capacities

function thermal_capacity_solid(mₛ, V, cₛ, n_ads, M_H2, cᵥ)

    C_s = (mₛ / V) .* (cₛ .+ n_ads .* M_H2 .* cᵥ)

    return C_s

end


function thermal_capacity_gas(ε_b, ρ_g, cᵥ)

    C_g = ε_b .* ρ_g .* cᵥ

    return C_g

end
# Interphase thermal equilibration time

function thermal_equilibration_time(C_s, C_g, H_gs)

    @assert C_s > 0
    @assert C_g > 0
    @assert H_gs >= 0

    if H_gs == 0
        return Inf
    end

    τ = (C_s * C_g) / (H_gs * (C_s + C_g))

    return τ

end
# Particle Biot number

function biot_number(h_gs, d_p, k_particle)

    @assert h_gs >= 0
    @assert d_p > 0
    @assert k_particle > 0

    L_c = d_p / 6

    Bi = h_gs * L_c / k_particle

    return Bi

end
# ==========================================
# INTRAPARTICLE THERMAL RESISTANCE
# ==========================================

function intraparticle_thermal_resistance(
    d_p, k_particle
)

    @assert d_p > 0
    @assert k_particle > 0

    R_internal = d_p / (10.0 * k_particle)

    return R_internal

end

function effective_interphase_coefficient(
    h_gs, d_p, k_particle, resistance_model
)

    @assert h_gs >= 0

    if resistance_model == "none"

        return h_gs

    elseif resistance_model == "internal"

        if h_gs == 0.0
            return 0.0
        end

        R_external = 1.0 / h_gs

        R_internal = intraparticle_thermal_resistance(
            d_p, k_particle
        )

        h_eff = 1.0 / (
            R_external + R_internal
        )

        return h_eff

    else

        error("Unknown thermal resistance model")

    end

end
# ==========================================
# NUSKE INTERPHASE HEAT TRANSFER
# ==========================================

function harmonic_thermal_conductivity(k_g, k_s)

    @assert k_g > 0
    @assert k_s > 0

    return 2.0 * k_g * k_s / (k_g + k_s)

end


function heat_transfer_Nuske(
    Nu, k_g, k_s, L_ch;
    f_e = 0.5
)

    @assert Nu >= 0
    @assert L_ch > 0
    @assert f_e > 0

    k_harmonic = harmonic_thermal_conductivity(
        k_g, k_s
    )

    h_gs = f_e * Nu * k_harmonic / L_ch

    return h_gs

end