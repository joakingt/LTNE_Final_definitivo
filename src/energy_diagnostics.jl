# ==========================================
# ENERGY DIAGNOSTICS - LTNE
# ==========================================

# Nodal control volumes

function nodal_volumes(r_span, R_T, V)

    n_r = length(r_span)

    L = V / (π * R_T^2)

    faces = zeros(n_r + 1)

    faces[1] = 0.0
    faces[end] = R_T

    for i in 2:n_r

        faces[i] = (
            r_span[i-1] + r_span[i]
        ) / 2

    end

    V_nodes = π * L .* (
        faces[2:end].^2 .-
        faces[1:end-1].^2
    )

    @assert all(V_nodes .> 0)

    @assert isapprox(
        sum(V_nodes), V,
        rtol=1e-12
    )

    return V_nodes

end


# Integrate volumetric heat sources

function integrate_power(Q_vol, V_nodes)

    @assert length(Q_vol) == length(V_nodes)

    return sum(Q_vol .* V_nodes)

end
# ==========================================
# LOCAL ENERGY TERMS
# ==========================================

function energy_snapshot(u, du, p, V_nodes)
    idx = p.idx

    # State variables

    Ts = u[idx.Ts]
    Tg = u[idx.Tg]

    na = u[idx.na]

    rho = u[idx.rho]
    rho_avg = u[idx.rho_avg]

    P = u[idx.P]
    Tw = u[idx.Tw]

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

    # Radial conduction

    Q_cond_s = radial_conduction(
        p.A_s, Ts
    )

    Q_cond_g = radial_conduction(
        p.A_g, Tg
    )

    # Interphase heat transfer

    Q_gs = interphase_heat(
        Ts, Tg, p.H_gs
    )

    # Inlet sensible heat

    Q_flow = inlet_heat(
        p.m_flow, p.V,
        p.cp, p.T_in, Tg
    )

    # Wall heat transfer

    # Wall heat transfer

    Q_sw, Q_gw = bed_to_wall_heat(
        Ts[end],
        Tg[end],
        Tw,
        p.Ai,
        p.h_sw,
        p.h_gw
    )

    # Independent wall flux reconstruction

    Q_sw_boundary = boundary_conductive_heat(
        Ts,
        p.k_s_eff,
        p.Ai,
        p.dr
    )

    Q_gw_boundary = boundary_conductive_heat(
        Tg,
        p.k_g_eff,
        p.Ai,
        p.dr
    )

    # Robin boundary flux closure

    residual_wall_s = Q_sw_boundary - Q_sw

    residual_wall_g = Q_gw_boundary - Q_gw

    # Wall to ambient heat transfer

    Q_amb = wall_to_ambient_heat(
        Tw, p.T_air,
        p.k_wall, p.Ao,
        p.e, p.U
    )

        # ==========================================
        # DERIVATIVES FROM DAE SOLUTION
        # ==========================================

        dP = du[idx.P]

        dTw = du[idx.Tw]

        dTs = copy(du[idx.Ts])

        dTg = copy(du[idx.Tg])

        # Boundary temperature derivatives

        β_s = 2 * p.dr * p.h_sw / p.k_s_eff

        β_g = 2 * p.dr * p.h_gw / p.k_g_eff

        apply_rate_boundaries!(
            dTs, dTw, β_s
        )

        apply_rate_boundaries!(
            dTg, dTw, β_g
        )

        # Isotherm partial derivatives

        qP, qT = adsorption_MDA_partials(
            P, Ts,
            p.n0, p.p0,
            p.α, p.β, p.m, p.R
        )

        # Isosteric heat

        dH = isosteric_heat_MDA(
            P, Ts,
            p.n0, p.p0,
            p.α, p.β, p.m, p.R
        )

    # Adsorption rate

    dna = adsorption_rate(
        qP, qT, dP, dTs
    )
    # ==========================================
    # ADVECTIVE ENERGY DIAGNOSTICS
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

        J_r = adv.J_r

        v_r = adv.v_r

    else

        Q_adv = zeros(length(Tg))

        J_r = zeros(length(Tg))

        v_r = zeros(length(Tg))

    end

    # Adsorption heat

    Q_ads = adsorption_heat(
        p.m_s, p.V, dH, dna
    )

    # Thermal accumulation terms

    Q_store_s = Cs .* dTs

    Q_store_g = Cg .* dTg

    Q_store_w = (
        p.m_wall * p.c_wall * dTw
    )

    # Potential pressure work
    # Diagnostic only - NOT included in model

    Q_pressure_est = fill(
        p.ε_b * dP,
        length(Ts)
    )
    # Pressure work actually included in model

    Q_pressure_used = fill(

        pressure_work(
            p.ε_b,
            dP,
            p.gas_energy_model
        ),

        length(Ts)

    )


    # Local volumetric terms [W/m³]

    nodal = (

        Q_ads = Q_ads,

        Q_gs = Q_gs,

        Q_flow = Q_flow,

        Q_adv = Q_adv,

        Q_cond_s = Q_cond_s,

        Q_cond_g = Q_cond_g,

        Q_store_s = Q_store_s,

        Q_store_g = Q_store_g,

        Q_pressure_used = Q_pressure_used,

        Q_pressure_est = Q_pressure_est

    )

    # Integrate over tank volume [W]

    integral(x) = integrate_power(
        x, V_nodes
    )

    Q_ads_total = integral(Q_ads)

    Q_gs_total = integral(Q_gs)

    Q_flow_total = integral(Q_flow)

    Q_adv_total = integral(Q_adv)

    Q_cond_s_total = integral(Q_cond_s)

    Q_cond_g_total = integral(Q_cond_g)

    Q_store_s_total = integral(Q_store_s)

    Q_store_g_total = integral(Q_store_g)

    Q_pressure_total = integral(
        Q_pressure_est
    )
    Q_pressure_used_total = integral(
        Q_pressure_used
    )
    # Separate positive and negative
    # interphase heat transfer

    Q_s_to_g = integral(
        max.(Q_gs, 0.0)
    )

    Q_g_to_s = integral(
        max.(-Q_gs, 0.0)
    )

    # Wall conduction closure

    residual_cond_s = (
        Q_cond_s_total + Q_sw
    )

    residual_cond_g = (
        Q_cond_g_total + Q_gw
    )

    # Global modeled temperature balance

    residual_energy = (
    Q_store_s_total
    + Q_store_g_total
    + Q_store_w
    - Q_ads_total
    - Q_flow_total
    - Q_pressure_used_total
    - Q_adv_total
    + Q_amb
    )

    totals = (
        residual_wall_s = residual_wall_s,

        residual_wall_g = residual_wall_g,

        Q_ads = Q_ads_total,

        Q_gs = Q_gs_total,

        Q_s_to_g = Q_s_to_g,

        Q_g_to_s = Q_g_to_s,

        Q_flow = Q_flow_total,

        Q_adv = Q_adv_total,

        Q_cond_s = Q_cond_s_total,

        Q_cond_g = Q_cond_g_total,

        Q_sw = Q_sw,

        Q_gw = Q_gw,

        Q_amb = Q_amb,

        Q_store_s = Q_store_s_total,

        Q_store_g = Q_store_g_total,

        Q_store_w = Q_store_w,

        Q_pressure_est = Q_pressure_total,

        Q_pressure_used = Q_pressure_used_total,

        residual_cond_s = residual_cond_s,

        residual_cond_g = residual_cond_g,

        residual_energy = residual_energy

    )

    return (
        nodal = nodal,
        totals = totals,
        dP = dP,
        dTs = dTs,
        dTg = dTg,
        dTw = dTw
    )

end

# ==========================================
# EXPORT ENERGY DIAGNOSTICS
# ==========================================

function export_energy_diagnostics(
    sol, p, output_dir, run_name
)

    V_nodes = nodal_volumes(
        p.r_span, p.R_T, p.V
    )

    energy_file = joinpath(
        output_dir,
        run_name * "_energy.csv"
    )

    energy_profiles_file = joinpath(
        output_dir,
        run_name * "_energy_profiles.csv"
    )

    @assert hasproperty(sol, :du)
    @assert sol.du !== nothing
    @assert length(sol.du) == length(sol.u)

    first_result = energy_snapshot(
        sol.u[1],
        sol.du[1],
        p,
        V_nodes
    )

    total_names = keys(
        first_result.totals
    )

    nodal_names = keys(
        first_result.nodal
    )

    history = []

    open(energy_file, "w") do io

        println(io, join(vcat(

            ["time_s"],

            [string(k, "_W")
             for k in total_names]

        ), ","))

        open(energy_profiles_file, "w") do io_p

            println(io_p, join(vcat(

                [
                    "time_s",
                    "radius_m",
                    "node_volume_m3",
                    "bed_fraction"
                ],

                [string(k, "_W_m3")
                 for k in nodal_names],

                [string(k, "_W")
                 for k in nodal_names]

            ), ","))

            for i in eachindex(sol.t)

                result = energy_snapshot(
                    sol.u[i],
                    sol.du[i],
                    p,
                    V_nodes
                )
                push!(
                    history,
                    result.totals
                )

                println(io, join(vcat(

                    [sol.t[i]],

                    collect(
                        values(result.totals)
                    )

                ), ","))

                for j in eachindex(V_nodes)

                    q_local = [
                        q[j]
                        for q in values(result.nodal)
                    ]

                    q_node = (
                        q_local .* V_nodes[j]
                    )

                    println(io_p, join(vcat(

                        [
                            sol.t[i],
                            p.r_span[j],
                            V_nodes[j],
                            V_nodes[j] / p.V
                        ],

                        q_local,

                        q_node

                    ), ","))

                end

            end

        end

    end

    # Time-integrated energy [J]

    function cumulative_energy(name)

        q = [
            getproperty(h, name)
            for h in history
        ]

        return sum(

            (q[1:end-1] .+ q[2:end]) ./ 2
            .* diff(sol.t)

        )

    end

    println("")
    println("================================")
    println("ENERGY DIAGNOSTICS")
    println("================================")

    println("Total nodal volume: ",
        sum(V_nodes), " m³"
    )

    println("Minimum node volume: ",
        minimum(V_nodes), " m³"
    )

    println("Maximum node volume: ",
        maximum(V_nodes), " m³"
    )

    println("")
    println("FINAL THERMAL POWERS [W]")

    for name in total_names

        println(
            name, ": ",
            getproperty(history[end], name)
        )

    end

    println("")
    println("CUMULATIVE ENERGY [J]")

    for name in total_names

        println(
            name, ": ",
            cumulative_energy(name)
        )

    end

    println("")
    println("Maximum energy balance residual: ",

        maximum(
            abs(h.residual_energy)
            for h in history
        ),

        " W"

    )

    println("")
    println("Energy exported to: ",
        energy_file
    )

    println("Energy profiles exported to: ",
        energy_profiles_file
    )

    println("================================")

    return history

end