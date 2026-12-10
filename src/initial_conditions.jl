# ==========================================
# INITIAL CONDITIONS - LTNE
# ==========================================

# State vector indices

function state_indices(n_r)

    return (
        Ts = 1:n_r,
        Tg = n_r+1:2*n_r,
        na = 2*n_r+1:3*n_r,
        rho_avg = 3*n_r+1,
        P = 3*n_r+2,
        rho = 3*n_r+3:4*n_r+2,
        Tw = 4*n_r+3
    )

end
# Initial state vector

function initial_state_LTNE(
    n_r, T0, P0, R, M_H2,
    n0, p0, α, β, m,
    eos_model = "ideal"
)

    @assert n_r >= 4

    idx = state_indices(n_r)

    Ts0 = fill(T0, n_r)
    Tg0 = fill(T0, n_r)

    na0 = adsorption_MDA(
        P0, Ts0, n0, p0, α, β, m, R
    )

    rho0 = gas_density(
    P0, Tg0, R, M_H2, eos_model
    )

    rho_avg0 = rho0[1]

    Tw0 = T0

    u0 = vcat(
        Ts0,
        Tg0,
        na0,
        rho_avg0,
        P0,
        rho0,
        Tw0
    )

    # Differential and algebraic variables

    differential_vars = trues(length(u0))

    # Temperature boundary conditions

    differential_vars[first(idx.Ts)] = false
    differential_vars[last(idx.Ts)] = false

    differential_vars[first(idx.Tg)] = false
    differential_vars[last(idx.Tg)] = false

    # Algebraic adsorption and local density

    differential_vars[idx.na] .= false
    differential_vars[idx.rho] .= false

    return u0, differential_vars, idx

end
# Time derivative of boundary conditions

function apply_rate_boundaries!(
    dT_dt, dTw_dt, β_wall
)

    # Centre symmetry

    dT_dt[1] = (
        4*dT_dt[2] - dT_dt[3]
    ) / 3

    # Wall Robin condition

    dT_dt[end] = (
        4*dT_dt[end-1]
        - dT_dt[end-2]
        + β_wall*dTw_dt
    ) / (3 + β_wall)

    return dT_dt

end
# Consistent initial derivatives
# Valid for uniform initial temperatures

function initial_derivatives_uniform(
    u0, idx, r_span, R_T, p
)

    n_r = length(r_span)

    T0 = u0[first(idx.Tg)]
    P0 = u0[idx.P]
    rho0 = u0[idx.rho_avg]

    # Solid temperature rate: a*dP_dt + b

    a = fill(
        p.S*p.qP / (p.Cs - p.S*p.qT),
        n_r
    )

    b = zeros(n_r)

    apply_rate_boundaries!(
        a, 0.0, p.β_s
    )

    apply_rate_boundaries!(
        b, p.dTw, p.β_s
    )

    # Initial gas temperature rate
    # Gas temperature rate:
    # dTg = a_g*dP + b_g

    pressure_coeff = pressure_work_coefficient(
        p.ε_b,
        p.gas_energy_model
    )

    a_g = fill(
        pressure_coeff / p.Cg,
        n_r
    )

    b_g = fill(
        p.Qflow / p.Cg,
        n_r
    )

    apply_rate_boundaries!(
        a_g, 0.0, p.β_g
    )

    apply_rate_boundaries!(
        b_g, p.dTw, p.β_g
    )

    # Radial averages

    a_avg = cylindrical_average(a, r_span, R_T)
    b_avg = cylindrical_average(b, r_span, R_T)

    a_g_avg = cylindrical_average(
    a_g, r_span, R_T
    )

    b_g_avg = cylindrical_average(
        b_g, r_span, R_T
    )

    # ==========================================
    # INITIAL PRESSURE DERIVATIVE
    # IDEAL OR REAL GAS
    # ==========================================

    eos_init = hasproperty(p, :eos_model) ?
        p.eos_model : "ideal"

    _, A0, B0 = hydrogen_density_partials(
        P0, T0, p.R, p.M_H2, eos_init
    )

    D = p.ε_b * p.V

    K = p.m_mass * p.M_H2

    numerator = (
        p.m_flow - K*p.qT*b_avg
    ) / D - B0*b_g_avg

    denominator = (
        A0
        + B0*a_g_avg
        + (K/D)*(p.qP + p.qT*a_avg)
    )

    @assert isfinite(denominator)
    @assert abs(denominator) > 1e-12

    dP = numerator / denominator

# Reconstruct gas temperature derivative

dTg = a_g .* dP .+ b_g

    # Solid temperature derivative

    dTs = a .* dP .+ b

    # Adsorption derivative

    dna = adsorption_rate(
        p.qP, p.qT, dP, dTs
    )

    dna_avg = cylindrical_average(
        dna, r_span, R_T
    )

    # Average gas density derivative

    drho_avg = gas_density_rate(
        p.m_flow, dna_avg,
        p.m_mass, p.M_H2,
        p.ε_b, p.V
    )

    # Local gas density derivative

    drho = A0*dP .+ B0 .* dTg

    # Assemble initial derivative vector

    du0 = zeros(length(u0))

    du0[idx.Ts] .= dTs
    du0[idx.Tg] .= dTg
    du0[idx.na] .= dna

    du0[idx.rho_avg] = drho_avg
    du0[idx.P] = dP

    du0[idx.rho] .= drho

    du0[idx.Tw] = p.dTw

    return du0

end