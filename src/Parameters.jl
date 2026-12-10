# ==========================================
# PARAMETERS - HYDROGEN ADSORPTION LTNE
# ==========================================
# Case selection

case_name = length(ARGS) >= 6 ?
    lowercase(ARGS[6]) : "ax21"

@assert case_name in ("ax21", "xiao_mof5") "Use ax21 or xiao_mof5"
# 1. Tank geometry

V = 2.4946e-3 # Internal volume [m³]

if case_name == "ax21"

    L = 0.4

elseif case_name == "xiao_mof5"

    L = V / (π * 0.0469^2)

end

e = 0.0508 - 0.0469 # Wall thickness [m]
# Derived geometric parameters

R_T = sqrt(V / (π * L))

Ai = 2 * π * R_T * L

Ao = 2 * π * (R_T + e) * L
# 2. Adsorbent properties

if case_name == "ax21"

    # Original activated carbon

    ρₛ = 517.6
    cₛ = 825.0
    mₛ = 0.671
    kₛ = 0.646
    ε_b = 0.49
    d_p = 2e-3

elseif case_name == "xiao_mof5"

    # Xiao et al. (2013)
    # Compacted MOF-5

    cₛ = 760.0
    mₛ = 0.7491
    kₛ = 0.088
    ε_b = 0.4447
    d_p = 2e-3

    # Particle density calculated from
    # adsorbent mass and bed porosity

    ρₛ = mₛ / ((1 - ε_b) * V)

end
# Derived bed properties

V_g = ε_b * V

V_s = (1 - ε_b) * V

ρ_bulk = mₛ / V
# Mass consistency verification

mₛ_calc = ρₛ * V_s

error_mass = abs(mₛ_calc - mₛ) / mₛ * 100


C_carbon = ρ_bulk * cₛ

# 3. Hydrogen properties

cₚ = 14700.0     # Specific heat at constant pressure [J/kg·K]
cᵥ = 10134.0     # Specific heat at constant volume [J/kg·K]
M_H2 = 2.0159e-3 # Molar mass [kg/mol]
R = 8.314        # Universal gas constant [J/mol·K]
k_g = 0.206      # Thermal conductivity [W/m·K]
# Derived hydrogen properties

R_H2 = R / M_H2
γ = cₚ / cᵥ
# Thermodynamic consistency verification

R_mayer = cₚ - cᵥ

error_mayer = abs(R_mayer - R_H2) / R_H2 * 100

# Effective thermal conductivity

include(joinpath(@__DIR__, "thermal_conductivity.jl"))

# Conductivity model selection

conductivity_model = length(ARGS) >= 5 ?
    lowercase(ARGS[5]) : "parallel"

@assert conductivity_model in ("parallel", "zs")

# Original phase conductivities

k_s_eff_original = (1 - ε_b) * kₛ
k_g_eff_original = ε_b * k_g

k_eff_parallel = conductivity_parallel(
    kₛ, k_g, ε_b
)

# Select effective conductivity model

if conductivity_model == "parallel"

    k_eff_target = k_eff_parallel

elseif conductivity_model == "zs"

    k_eff_target = conductivity_ZS(
        kₛ, k_g, ε_b
    )

end

# Proportional distribution between phases

k_factor = k_eff_target / k_eff_parallel

k_s_eff = k_factor * k_s_eff_original
k_g_eff = k_factor * k_g_eff_original

k_eff = k_s_eff + k_g_eff

println("================================")
println("THERMAL CONDUCTIVITY MODEL")
println("================================")

println("Model: ", conductivity_model)
println("Solid effective conductivity: ", k_s_eff)
println("Gas effective conductivity: ", k_g_eff)
println("Total effective conductivity: ", k_eff)
println("Conductivity factor: ", k_factor)
# 4. Tank wall properties

m_wall = 3.714 # Wall mass [kg]
c_wall = 468.0 # Specific heat capacity [J/kg·K]
k_wall = 13.0  # Thermal conductivity [W/m·K]
# Derived wall properties

C_wall = m_wall * c_wall
# Thermal resistance per unit area

R_wall_half = e / (2 * k_wall)
# 5. Operational conditions
# 5. Operational conditions

if case_name == "ax21"

    # Original experimental case

    T₀ = 281.0
    T_air = 282.5
    T_H2 = 297.6

    P₀ = 0.033e6

    m_in = 2.023e-5

    t_f = 1042.0

elseif case_name == "xiao_mof5"

    # Xiao et al. (2013)
    # Compacted MOF-5 charging stage

    T₀ = 302.0
    T_air = 302.0
    T_H2 = 301.7

    P₀ = 0.03208e6

    m_in = 2.048e-5

    t_f = 953.0

end

U = 36.0

t₀ = 0.0

tspan = (t₀, t_f)
# LTNE initial temperatures

T_g0 = T₀       # Initial gas temperature [K]
T_s0 = T₀       # Initial solid temperature [K]
T_wall0 = T₀    # Initial wall temperature [K]
# Total hydrogen injected during charging

m_in_total = m_in * (t_f - t₀)

n_in_total = m_in_total / M_H2
# Equivalent external heat transfer coefficient

U_ext = U / (1 + U * R_wall_half)
# 6. Modified Dubinin-Astakhov parameters
# 6. Modified Dubinin-Astakhov parameters

if case_name == "ax21"

    # Activated carbon

    n0_MDA = 71.6
    p0_MDA = 1470e6
    α_MDA = 3080.0
    β_MDA = 18.9

elseif case_name == "xiao_mof5"

    # Compacted MOF-5
    # Xiao et al. (2013), Table 1

    n0_MDA = 139.6
    p0_MDA = 1605e6
    α_MDA = 2123.0
    β_MDA = 19.6

end

m_MDA = 2.0

# 7. LTNE parameters
# 7. LTNE parameters

if case_name == "ax21"

    μ_g = 8.6e-6

elseif case_name == "xiao_mof5"

    μ_g = 8.411e-6

end

A_cross = π * R_T^2
# ==========================================
# CASE VERIFICATION
# ==========================================

println("")
println("================================")
println("SELECTED SIMULATION CASE")
println("================================")

println("Case: ", case_name)

println("Tank volume: ", V, " m³")
println("Tank length: ", L, " m")
println("Tank radius: ", R_T, " m")

println("Adsorbent mass: ", mₛ, " kg")
println("Particle density: ", ρₛ, " kg/m³")
println("Bed density: ", ρ_bulk, " kg/m³")
println("Bed porosity: ", ε_b)
println("Particle diameter: ", d_p, " m")

println("Solid thermal conductivity: ", kₛ, " W/m/K")
println("Solid heat capacity: ", cₛ, " J/kg/K")

println("Initial temperature: ", T₀, " K")
println("Coolant temperature: ", T_air, " K")
println("Inlet temperature: ", T_H2, " K")

println("Initial pressure: ", P₀, " Pa")
println("Mass flow rate: ", m_in, " kg/s")
println("Charging time: ", t_f, " s")

println("MDA n_max: ", n0_MDA)
println("MDA p_0: ", p0_MDA)
println("MDA alpha: ", α_MDA)
println("MDA beta: ", β_MDA)

println("Mass consistency error: ", error_mass, " %")

println("================================")
# ==========================================
# GAS ENERGY MODEL SELECTION
# ==========================================

gas_energy_model = length(ARGS) >= 8 ?
    lowercase(ARGS[8]) : "original"

@assert gas_energy_model in (
    "original", "pressure"
) "Use original or pressure"

println("")
println("================================")
println("GAS ENERGY MODEL")
println("================================")

println("Energy model: ", gas_energy_model)

println("Pressure work enabled: ",
    gas_energy_model == "pressure"
)

println("Gas thermal capacity basis: ",
    gas_energy_model == "pressure" ? "cp" : "cv"
)

println("================================")
# ==========================================
# BED-WALL CONTACT MODEL
# ==========================================

wall_model = lowercase(
    get(ENV, "LTNE_WALL_MODEL", "original")
)

@assert wall_model in (
    "original",
    "contact",
    "yagi_kunii"
)

# Independent contact sensitivity factors

F_wall_s = parse(
    Float64,
    get(ENV, "LTNE_WALL_FS", "1.0")
)

F_wall_g = parse(
    Float64,
    get(ENV, "LTNE_WALL_FG", "1.0")
)

@assert isfinite(F_wall_s) && F_wall_s > 0

@assert isfinite(F_wall_g) && F_wall_g > 0

# Apparent contact heat transfer coefficients
# Referenced to total internal wall area

h_contact_s = F_wall_s * k_s_eff / d_p

h_contact_g = F_wall_g * k_g_eff / d_p
# ==========================================
# PRESSURE CLOSURE MODEL
# ==========================================

pressure_closure = lowercase(
    get(
        ENV,
        "LTNE_PRESSURE_CLOSURE",
        "legacy"
    )
)

@assert pressure_closure in (
    "legacy",
    "local"
)

println("")
println("================================")
println("PRESSURE CLOSURE MODEL")
println("================================")
println("Pressure closure: ", pressure_closure)
println("================================")
# ==========================================
# ADVECTIVE TRANSPORT MODEL
# ==========================================

advection_model = lowercase(
    get(
        ENV,
        "LTNE_ADVECTION_MODEL",
        "none"
    )
)

@assert advection_model in (
    "none",
    "radial"
)

println("")
println("================================")
println("ADVECTIVE TRANSPORT MODEL")
println("================================")
println("Advection model: ", advection_model)
println("================================")
# Radial advection requires consistent
# local and global mass conservation

if advection_model == "radial"

    @assert pressure_closure == "local" """
    Radial advection requires the local
    pressure closure.
    """

    if gas_energy_model == "original"

        @warn """
        Advection with the original gas
        energy balance is a sensitivity case.
        """

    end

end
# ==========================================
# EQUATION OF STATE SELECTION
# ==========================================

eos_model = lowercase(
    get(ENV, "LTNE_EOS_MODEL", "ideal")
)

@assert eos_model in ("ideal", "real")

if eos_model == "real"

    @assert pressure_closure == "local"

    @assert advection_model == "none" """
    Real EOS currently requires advection
    to be disabled.
    """

end

println("")
println("================================")
println("HYDROGEN EQUATION OF STATE")
println("================================")
println("EOS model: ", eos_model)
println("================================")