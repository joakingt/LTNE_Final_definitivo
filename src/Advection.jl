# ==========================================
# ADVECTIVE TRANSPORT - HYDROGEN LTNE
# ==========================================

# Local gas density rate - ideal gas

function local_gas_density_rate(
    rho, Tg, P, dTg, dP
)

    return rho .* (
        dP / P .- dTg ./ Tg
    )

end


# Radial mass flux reconstructed
# from the local continuity equation
#
# J_r: kg/m²/s

function radial_mass_flux(
    r_span, S_net
)

    n = length(r_span)

    @assert length(S_net) == n

    J_r = zeros(eltype(S_net), n)

    integral = zero(eltype(S_net))

    # Symmetry at the centre

    J_r[1] = 0.0

    for i in 2:n

        dr = r_span[i] - r_span[i-1]

        integral += 0.5 * dr * (
            r_span[i-1] * S_net[i-1] +
            r_span[i] * S_net[i]
        )

        J_r[i] = integral / r_span[i]

    end

    return J_r

end


# Net local mass source

function radial_flow_source(
    drho, dna, p
)

    S_in = p.m_flow / p.V

    S_ads = (
        p.m_mass / p.V
    ) .* p.M_H2 .* dna

    S_storage = p.ε_b .* drho

    return S_in .- S_ads .- S_storage

end


# Radial advective energy contribution
# First-order upwind scheme
#
# Q_adv: W/m³

function radial_advective_heat(
    Tg, J_r, r_span, cp
)

    n = length(Tg)

    Q_adv = zeros(
        promote_type(eltype(Tg), eltype(J_r)),
        n
    )

    for i in 2:(n-1)

        if J_r[i] >= 0.0

            dTdr = (
                Tg[i] - Tg[i-1]
            ) / (
                r_span[i] - r_span[i-1]
            )

        else

            dTdr = (
                Tg[i+1] - Tg[i]
            ) / (
                r_span[i+1] - r_span[i]
            )

        end

        Q_adv[i] = -cp * J_r[i] * dTdr

    end

    return Q_adv

end
# ==========================================
# COMPLETE RADIAL ADVECTION TERMS
# ==========================================

function radial_advection_terms(
    Tg, rho, P,
    dTg, dP, dna,
    p
)

    # Local gas density rate

    drho = local_gas_density_rate(
        rho, Tg, P, dTg, dP
    )

    # Local mass redistribution

    S_net = radial_flow_source(
        drho, dna, p
    )

    # Radial mass flux

    J_r = radial_mass_flux(
        p.r_span,
        S_net
    )

    # Superficial radial velocity

    v_r = J_r ./ rho

    # Advective energy contribution

    Q_adv = radial_advective_heat(
        Tg,
        J_r,
        p.r_span,
        p.cp
    )

    return (
        drho = drho,
        S_net = S_net,
        J_r = J_r,
        v_r = v_r,
        Q_adv = Q_adv
    )

end
# ==========================================
# RADIAL FLOW DIAGNOSTICS
# ==========================================

function export_advection_diagnostics(
    sol, p, output_dir, run_name
)

    filename = joinpath(
        output_dir,
        run_name * "_advection.csv"
    )

    idx = p.idx

    max_flux = 0.0
    max_velocity = 0.0
    max_advection = 0.0
    max_wall_flux = 0.0

    β_s = 2 * p.dr * p.h_sw / p.k_s_eff

    β_g = 2 * p.dr * p.h_gw / p.k_g_eff

    V_nodes = nodal_volumes(
        p.r_span, p.R_T, p.V
    )

    open(filename, "w") do io

        println(io, join([
            "time_s",
            "max_J_kg_m2_s",
            "max_velocity_m_s",
            "max_Q_adv_W_m3",
            "Q_adv_total_W",
            "J_wall_kg_m2_s",
            "wall_mass_residual_kg_s",
            "gas_energy_residual_W_m3"
        ], ","))

        for i in eachindex(sol.t)

            u = sol.u[i]

            du = sol.du[i]

            Ts = u[idx.Ts]

            Tg = u[idx.Tg]

            rho = u[idx.rho]

            P = u[idx.P]

            dP = du[idx.P]

            dTw = du[idx.Tw]

            dTs = copy(du[idx.Ts])

            dTg = copy(du[idx.Tg])

            apply_rate_boundaries!(
                dTs, dTw, β_s
            )

            apply_rate_boundaries!(
                dTg, dTw, β_g
            )

            qP, qT = adsorption_MDA_partials(
                P, Ts,
                p.n0, p.p0,
                p.α, p.β, p.m, p.R
            )

            dna = adsorption_rate(
                qP, qT, dP, dTs
            )

            adv = radial_advection_terms(
                Tg, rho, P,
                dTg, dP, dna,
                p
            )

            J_max = maximum(abs.(adv.J_r))

            v_max = maximum(abs.(adv.v_r))

            Q_max = maximum(abs.(adv.Q_adv))

            J_wall = adv.J_r[end]

            Q_total = integrate_power(
                adv.Q_adv, V_nodes
            )

            wall_mass_residual = (
                2 * p.V / p.R_T
            ) * J_wall

            # Independent local gas balance check

            Cg = gas_energy_capacity(
                p.ε_b, rho, p.cp, p.cv,
                p.gas_energy_model
            )

            Q_cond_g = radial_conduction(
                p.A_g, Tg
            )

            Q_gs = interphase_heat(
                Ts, Tg, p.H_gs
            )

            Q_flow = inlet_heat(
                p.m_flow, p.V,
                p.cp, p.T_in, Tg
            )

            Q_pressure = pressure_work(
                p.ε_b, dP,
                p.gas_energy_model
            )

            gas_residual = (
                Cg .* dTg
                .- Q_cond_g
                .- Q_gs
                .- Q_flow
                .- Q_pressure
                .- adv.Q_adv
            )

            gas_residual_max = maximum(
                abs.(gas_residual[2:end-1])
            )

            max_flux = max(max_flux, J_max)

            max_velocity = max(
                max_velocity, v_max
            )

            max_advection = max(
                max_advection, Q_max
            )

            max_wall_flux = max(
                max_wall_flux,
                abs(J_wall)
            )

            println(io, join([
                sol.t[i],
                J_max,
                v_max,
                Q_max,
                Q_total,
                J_wall,
                wall_mass_residual,
                gas_residual_max
            ], ","))

        end

    end

    println("")
    println("================================")
    println("RADIAL ADVECTION DIAGNOSTICS")
    println("================================")

    println("Maximum radial mass flux: ",
        max_flux, " kg/m²/s")

    println("Maximum radial velocity: ",
        max_velocity, " m/s")

    println("Maximum advective heat: ",
        max_advection, " W/m³")

    println("Maximum wall mass flux: ",
        max_wall_flux, " kg/m²/s")

    println("Advection exported to: ",
        filename)

    println("================================")

    return filename

end