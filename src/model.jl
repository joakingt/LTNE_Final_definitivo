# ==========================================
# HYDROGEN ADSORPTION MODEL - LTNE
# ==========================================

function adsorption_LTNE!(out, du, u, p, t)

    idx = p.idx

    # State variables

    Ts = u[idx.Ts]
    Tg = u[idx.Tg]

    na = u[idx.na]

    rho_avg = u[idx.rho_avg]

    P = u[idx.P]

    rho = u[idx.rho]

    Tw = u[idx.Tw]

    # Time derivatives

    dTs = copy(du[idx.Ts])
    dTg = copy(du[idx.Tg])

    drho_avg = du[idx.rho_avg]

    dP = du[idx.P]

    dTw = du[idx.Tw]
        # Boundary temperature derivatives

    β_s = 2*p.dr*p.h_sw / p.k_s_eff

    β_g = 2*p.dr*p.h_gw / p.k_g_eff

    apply_rate_boundaries!(
        dTs, dTw, β_s
    )

    apply_rate_boundaries!(
        dTg, dTw, β_g
    )
        # Equilibrium adsorption

    na_eq = adsorption_MDA(
        P, Ts,
        p.n0, p.p0, p.α, p.β, p.m, p.R
    )

    # Isotherm partial derivatives

    qP, qT = adsorption_MDA_partials(
        P, Ts,
        p.n0, p.p0, p.α, p.β, p.m, p.R
    )

    # Adsorption rate

    dna = adsorption_rate(
        qP, qT, dP, dTs
    )

    # Isosteric heat

    dH = isosteric_heat_MDA(
        P, Ts,
        p.n0, p.p0, p.α, p.β, p.m, p.R
    )

    # Volumetric thermal capacities

    Cs = thermal_capacity_solid(
        p.m_s, p.V, p.c_s,
        na, p.M_H2, p.cv
    )

    Cg = gas_energy_capacity(
        p.ε_b,
        rho,
        p.cp,
        p.cv,
        p.gas_energy_model
    )
        # Radial heat conduction

    Q_cond_s = radial_conduction(
        p.A_s, Ts
    )

    Q_cond_g = radial_conduction(
        p.A_g, Tg
    )

    # Adsorption heat generation

    Q_ads = adsorption_heat(
        p.m_s, p.V, dH, dna
    )

    # Gas-solid heat transfer

    Q_gs = interphase_heat(
        Ts, Tg, p.H_gs
    )

    # Inlet heat contribution

    Q_flow = inlet_heat(
        p.m_flow, p.V, p.cp, p.T_in, Tg
    )

    # Solid temperature rate

    dTs_model = solid_temperature_rate(
        Cs, Q_cond_s, Q_ads, Q_gs
    )

    #  Pressure work contribution

    Q_pressure = pressure_work(
        p.ε_b,
        dP,
        p.gas_energy_model
    )

    # ==========================================
    # RADIAL ADVECTIVE ENERGY TRANSPORT
    # ==========================================

    if p.advection_model == "radial"

        adv = radial_advection_terms(
            Tg,
            rho,
            P,
            dTg,
            dP,
            dna,
            p
        )

        Q_adv = adv.Q_adv

    else

        Q_adv = zeros(eltype(Tg), length(Tg))

    end

    # Gas temperature rate

    dTg_model = gas_temperature_rate(
        Cg,
        Q_cond_g,
        Q_gs,
        Q_flow .+ Q_pressure .+ Q_adv
    )
    # Energy balance residuals

    out[idx.Ts] .= dTs .- dTs_model

    out[idx.Tg] .= dTg .- dTg_model
        # Solid centre boundary

    out[first(idx.Ts)] = center_symmetry_residual(
        Ts
    )

    # Gas centre boundary

    out[first(idx.Tg)] = center_symmetry_residual(
        Tg
    )

    # Solid-wall boundary

    out[last(idx.Ts)] = wall_robin_residual(
        Ts, Tw,
        p.k_s_eff, p.h_sw, p.dr
    )

    # Gas-wall boundary

    out[last(idx.Tg)] = wall_robin_residual(
        Tg, Tw,
        p.k_g_eff, p.h_gw, p.dr
    )
        # Algebraic adsorption equation

    out[idx.na] .= na .- na_eq

    # Average adsorption rate

    dna_avg = cylindrical_average(
        dna, p.r_span, p.R_T
    )

    # Macroscopic mass balance

    drho_model = gas_density_rate(
        p.m_flow, dna_avg,
        p.m_mass, p.M_H2,
        p.ε_b, p.V
    )

    out[idx.rho_avg] = (
        drho_avg - drho_model
    )

    # Average gas temperature

    Tg_avg = cylindrical_average(
        Tg, p.r_span, p.R_T
    )

    # Average gas temperature rate

    dTg_avg = cylindrical_average(
        dTg, p.r_span, p.R_T
    )

    # ==========================================
    # PRESSURE EVOLUTION
    # ==========================================

    if p.pressure_closure == "legacy"

        dP_model = p.R / p.M_H2 * (
            drho_avg*Tg_avg +
            rho_avg*dTg_avg
        )

    elseif p.pressure_closure == "local"

        dP_model = local_pressure_rate(
            P,
            Tg,
            dTg,
            drho_avg,
            p.r_span,
            p.R_T,
            p.R,
            p.M_H2,
            p.eos_model
        )

    else

        error("Unknown pressure closure model")

    end

    out[idx.P] = dP - dP_model

    # ==========================================
    # LOCAL EQUATION OF STATE CONSTRAINTS
    # ==========================================

    P_local = gas_pressure(
        rho, Tg, p.R, p.M_H2
    )

    if p.eos_model == "real"

        Z_local = hydrogen_Z.(P, Tg)

        P_local = Z_local .* P_local

    end

    out[idx.rho] .= P .- P_local

    # Heat transferred from the bed to the wall
    # Including selected contact resistance

    Q_sw, Q_gw = bed_to_wall_heat(
        Ts[end],
        Tg[end],
        Tw,
        p.Ai,
        p.h_sw,
        p.h_gw
    )

    # Heat transferred to the ambient

    Q_amb = wall_to_ambient_heat(
        Tw, p.T_air,
        p.k_wall, p.Ao, p.e, p.U
    )

    # Wall energy balance

    dTw_model = wall_temperature_rate(
        p.m_wall, p.c_wall,
        Q_sw, Q_gw, Q_amb
    )

    out[idx.Tw] = dTw - dTw_model

    return nothing

end
