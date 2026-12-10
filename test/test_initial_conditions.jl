include("../src/Parameters.jl")
include("../src/isotherms.jl")
include("../src/equations_of_state.jl")
include("../src/mass_balance.jl")
include("../src/interphase_heat_transfer.jl")
include("../src/energy_balance_solid.jl")
include("../src/energy_balance_gas.jl")
include("../src/energy_balance_wall.jl")
include("../src/coefficient_matrix.jl")
include("../src/boundary_conditions.jl")
include("../src/initial_conditions.jl")
# Radial grid

# Configurable radial grid

dr_requested = length(ARGS) >= 3 ?
    parse(Float64, ARGS[3]) : 0.0005

n_r_test, r_test, dr_test = radial_grid(
    R_T, dr_requested
)

println("Requested radial spacing: ", dr_requested)
println("Actual radial spacing: ", dr_test)
println("Number of radial nodes: ", n_r_test)

# Initial state

u0, differential_vars, idx = initial_state_LTNE(
    n_r_test, T₀, P₀, R, M_H2,
    n0_MDA, p0_MDA, α_MDA, β_MDA, m_MDA,
    eos_model
)

println("Number of state variables: ", length(u0))

println("Differential variables: ", count(identity, differential_vars))

println("Algebraic variables: ", count(!, differential_vars))

println("Initial pressure: ", u0[idx.P])

println("Initial gas density: ", u0[idx.rho_avg])

println("Initial adsorption: ", u0[first(idx.na)])

@assert length(u0) == 4*n_r_test + 3

@assert count(identity, differential_vars) == 2*n_r_test - 1

@assert count(!, differential_vars) == 2*n_r_test + 4
# Initial adsorption and density

na0 = u0[first(idx.na)]

rho0 = u0[idx.rho_avg]

# Thermal capacities

Cs0 = thermal_capacity_solid(
    mₛ, V, cₛ, na0, M_H2, cᵥ
)

Cg0 = gas_energy_capacity(
    ε_b,
    rho0,
    cₚ,
    cᵥ,
    gas_energy_model
)

# Isotherm derivatives

qP, qT = adsorption_MDA_partials(
    P₀, T₀, n0_MDA, p0_MDA,
    α_MDA, β_MDA, m_MDA, R
)

# Isosteric heat

dH0 = isosteric_heat_MDA(
    P₀, T₀, n0_MDA, p0_MDA,
    α_MDA, β_MDA, m_MDA, R
)

S0 = (mₛ / V) * dH0

# Inlet heat contribution

Qflow0 = inlet_heat(
    m_in, V, cₚ, T_H2, T₀
)

# Initial wall temperature derivative

Qamb0 = wall_to_ambient_heat(
    T₀, T_air, k_wall, Ao, e, U
)

dTw0 = wall_temperature_rate(
    m_wall, c_wall, 0.0, 0.0, Qamb0
)

# ==========================================
# PHASE-SPECIFIC WALL BOUNDARIES
# ==========================================

w_s, w_g = wall_conductance_weights(
    k_s_eff, k_g_eff
)
# ==========================================
# YAGI-KUNII WALL MODEL SELECTION
# ==========================================

if wall_model == "yagi_kunii"
    # Dimensionless numbers for wall heat transfer

    Re_wall = reynolds_number(
        m_in, d_p, μ_g, A_cross
    )

    Pr_wall = prandtl_number(
        cₚ, μ_g, k_g
    )

    h_contact_s, h_contact_g = yagi_kunii_wall(
        Re_wall,
        Pr_wall,
        k_g,
        k_s_eff,
        k_g_eff,
        d_p,
        2.0 * R_T
    )

    println("")
    println("================================")
    println("YAGI-KUNII WALL MODEL")
    println("================================")

    println("Reynolds: ", Re_wall)

    println("Prandtl: ", Pr_wall)

    println("Tank to particle diameter ratio: ",
        2.0 * R_T / d_p
    )

    println("Solid contact coefficient: ",
        h_contact_s, " W/m²/K"
    )

    println("Gas contact coefficient: ",
        h_contact_g, " W/m²/K"
    )

    println("Total contact coefficient: ",
        h_contact_s + h_contact_g, " W/m²/K"
    )

    println("================================")

end
h_sw, h_gw = wall_contact_coefficients(
    k_wall, e,
    w_s, w_g,
    h_contact_s, h_contact_g,
    wall_model
)

# Solid Robin coefficient

β_s = 2.0 * dr_test * h_sw / k_s_eff

# Gas Robin coefficient

β_g = 2.0 * dr_test * h_gw / k_g_eff

println("")
println("================================")
println("BED-WALL THERMAL RESISTANCE")
println("================================")

println("Wall model: ", wall_model)

println("Solid contact factor: ", F_wall_s)

println("Gas contact factor: ", F_wall_g)

println("Solid contact coefficient: ",
    h_contact_s, " W/m²/K"
)

println("Gas contact coefficient: ",
    h_contact_g, " W/m²/K"
)

println("Effective h_sw: ",
    h_sw, " W/m²/K"
)

println("Effective h_gw: ",
    h_gw, " W/m²/K"
)

println("Total wall coefficient: ",
    h_sw + h_gw, " W/m²/K"
)

println("Solid Robin coefficient: ", β_s)

println("Gas Robin coefficient: ", β_g)

println("================================")
mₛ_legacy = ρₛ * (1 - ε_b) * V

p_init = (
    Cs = Cs0,
    Cg = Cg0,
    gas_energy_model = gas_energy_model,
    eos_model = eos_model,
    S = S0,
    qP = qP,
    qT = qT,
    Qflow = Qflow0,
    dTw = dTw0,
    β_s = β_s,

    β_g = β_g,    R = R,
    M_H2 = M_H2,
    ε_b = ε_b,
    V = V,
    m_mass = mₛ_legacy,
    m_flow = m_in
)

du0 = initial_derivatives_uniform(
    u0, idx, r_test, R_T, p_init
)

println("Initial pressure rate: ", du0[idx.P], " Pa/s")

println("Initial solid centre rate: ", du0[first(idx.Ts)], " K/s")

println("Initial gas centre rate: ", du0[first(idx.Tg)], " K/s")

println("Initial wall temperature rate: ", du0[idx.Tw], " K/s")

println("Initial average density rate: ", du0[idx.rho_avg])
# Initial adsorption derivative

dna0 = du0[idx.na]

# Initial mass balance residual

dna_avg = cylindrical_average(
    dna0, r_test, R_T
)

mass_residual = (
    ε_b*V*du0[idx.rho_avg]
    + mₛ_legacy*M_H2*dna_avg
    - m_in
)

# Initial solid energy residual

solid_residual = maximum(abs.(
    Cs0 .* du0[idx.Ts][2:end-1]
    .- S0 .* dna0[2:end-1]
))

# Initial gas energy residual

Qpressure0 = pressure_work(
    ε_b,
    du0[idx.P],
    gas_energy_model
)

gas_residual = maximum(abs.(
    Cg0 .* du0[idx.Tg][2:end-1]
    .- Qflow0
    .- Qpressure0
))

println("Initial pressure work: ",
    Qpressure0, " W/m³"
)

println("Initial total pressure power: ",
    Qpressure0 * V, " W"
)

# Initial pressure equation residual

dTg_avg = cylindrical_average(
    du0[idx.Tg], r_test, R_T
)

pressure_residual = du0[idx.P] -
    local_pressure_rate(
        u0[idx.P],
        u0[idx.Tg],
        du0[idx.Tg],
        du0[idx.rho_avg],
        r_test,
        R_T,
        R,
        M_H2,
        eos_model
    )

# Boundary derivative verification

@assert abs(center_symmetry_residual(
    du0[idx.Ts]
)) < 1e-8

@assert abs(center_symmetry_residual(
    du0[idx.Tg]
)) < 1e-8

# Physical verification

@assert qP > 0
@assert qT < 0

@assert all(isfinite, u0)
@assert all(isfinite, du0)

@assert abs(mass_residual) < 1e-12
@assert solid_residual < 1e-6
@assert gas_residual < 1e-6
@assert abs(pressure_residual) < 1e-6

println("Initial mass residual: ", mass_residual)

println("Initial solid energy residual: ", solid_residual)

println("Initial gas energy residual: ", gas_residual)

println("Initial pressure residual: ", pressure_residual)

println("Initial condition tests passed.")
