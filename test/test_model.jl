include("test_initial_conditions.jl")
include("../src/Advection.jl")
include("../src/model.jl")
# Radial conduction matrices

A_s = radial_conduction_matrix(
    r_test, k_s_eff
)

A_g = radial_conduction_matrix(
    r_test, k_g_eff
)

# Wall coefficients already calculated
# in test_initial_conditions.jl

@assert h_sw > 0

@assert h_gw > 0

# Case-specific particle diameter

d_p_model = d_p

# Dimensionless numbers

Re_model = reynolds_number(
    m_in, d_p_model, μ_g, A_cross
)

Pr_model = prandtl_number(
    cₚ, μ_g, k_g
)

# Interphase heat transfer correlation

interphase_model = length(ARGS) >= 7 ?
    lowercase(ARGS[7]) : "gunn"

@assert interphase_model in (
    "gunn", "wakao", "nuske"
) "Use gunn, wakao or nuske"

# Correlation validity warning

if interphase_model in ("wakao", "nuske")

    if !(15.0 <= Re_model <= 8500.0)

        @warn "Wakao correlation outside original Reynolds range" Re_model

    end

end

# Select Nusselt correlation

Nu_model = nusselt_interphase(
    Re_model,
    Pr_model,
    ε_b,
    interphase_model
)

# Interfacial heat transfer

# ==========================================
# INTERPHASE HEAT TRANSFER COEFFICIENT
# ==========================================

if interphase_model == "nuske"

    # Empirical fitting parameter

    f_e_Nuske = 0.5

    # Characteristic length

    L_ch_Nuske = d_p_model

    # Harmonic mean conductivity

    k_harmonic_Nuske =
        harmonic_thermal_conductivity(
            k_g, kₛ
        )

    # Nuske interphase heat transfer

    h_gs_model = heat_transfer_Nuske(
        Nu_model,
        k_g,
        kₛ,
        L_ch_Nuske;
        f_e = f_e_Nuske
    )

    println("")
    println("================================")
    println("NUSKE INTERPHASE MODEL")
    println("================================")

    println("Reynolds: ", Re_model)
    println("Prandtl: ", Pr_model)
    println("Nusselt: ", Nu_model)

    println("Fitting parameter: ", f_e_Nuske)

    println("Characteristic length: ",
        L_ch_Nuske, " m"
    )

    println("Harmonic conductivity: ",
        k_harmonic_Nuske, " W/m/K"
    )

    println("Nuske h_gs: ",
        h_gs_model, " W/m²/K"
    )

    println("================================")

else

    h_gs_model = heat_transfer_coefficient(
        Nu_model,
        k_g,
        d_p_model
    )

end

a_gs_model = interfacial_area(
    d_p_model, ε_b
)

# ==========================================
# INTRAPARTICLE RESISTANCE SELECTION
# ==========================================

resistance_model = length(ARGS) >= 9 ?
    lowercase(ARGS[9]) : "none"

@assert resistance_model in (
    "none", "internal"
) "Use none or internal"

if interphase_model == "nuske" &&
   resistance_model == "internal"

    @warn "Nuske already considers both phase conductivities. Additional intraparticle resistance is an unvalidated sensitivity case."

end

# Provisional particle thermal conductivity

k_particle_model = kₛ

# Effective interphase coefficient

h_gs_eff_model = effective_interphase_coefficient(
    h_gs_model,
    d_p_model,
    k_particle_model,
    resistance_model
)

# Volumetric coefficient without internal resistance

H_gs_original = volumetric_coefficient(
    h_gs_model, a_gs_model
)

# Volumetric coefficient with selected resistance

H_gs_model = volumetric_coefficient(
    h_gs_eff_model, a_gs_model
)
# Interphase heat transfer sensitivity factor

H_factor = length(ARGS) >= 4 ?
    parse(Float64, ARGS[4]) : 1.0

@assert H_factor > 0

H_gs_model = H_gs_model * H_factor

println("")
println("================================")
println("INTERPHASE HEAT TRANSFER")
println("================================")

println("Correlation: ", interphase_model)

println("Reynolds: ", Re_model)
println("Prandtl: ", Pr_model)
println("Nusselt: ", Nu_model)

println("Particle diameter: ", d_p_model, " m")

println("h_gs: ", h_gs_model, " W/m²/K")

println("a_gs: ", a_gs_model, " m²/m³")

println("Original H_gs: ",
    h_gs_model * a_gs_model,
    " W/m³/K"
)

println("H_factor: ", H_factor)

println("Effective H_gs: ",
    H_gs_model, " W/m³/K"
)

println("Particle Biot number: ",
    biot_number(
        h_gs_model,
        d_p_model,
        kₛ
    )
)

println("================================")
println("")
println("================================")
println("INTRAPARTICLE THERMAL RESISTANCE")
println("================================")

println("Resistance model: ", resistance_model)

println("Particle conductivity: ",
    k_particle_model, " W/m/K"
)

println("Original h_gs: ",
    h_gs_model, " W/m²/K"
)

println("Effective h_gs: ",
    h_gs_eff_model, " W/m²/K"
)

println("Original H_gs: ",
    H_gs_original, " W/m³/K"
)

println("Effective H_gs before H_factor: ",
    h_gs_eff_model * a_gs_model, " W/m³/K"
)

println("Final H_gs: ",
    H_gs_model, " W/m³/K"
)

println("Resistance reduction (%): ",
    100.0 * (
        1.0 - h_gs_eff_model / h_gs_model
    )
)

println("External Biot number: ",
    biot_number(
        h_gs_model,
        d_p_model,
        k_particle_model
    )
)

println("================================")

# Complete model parameters

p_model = (

    # State indices

    idx = idx,

    # Geometry

    R_T = R_T,
    r_span = r_test,
    dr = dr_test,
    V = V,
    Ai = Ai,
    Ao = Ao,
    e = e,

    # Conduction matrices

    A_s = A_s,
    A_g = A_g,

    # Adsorbent

    m_s = mₛ,
    m_mass = mₛ_legacy,
    c_s = cₛ,
    ε_b = ε_b,
    k_s_eff = k_s_eff,

    # Hydrogen

    R = R,
    M_H2 = M_H2,
    cp = cₚ,
    cv = cᵥ,
    k_g_eff = k_g_eff,
    gas_energy_model = gas_energy_model,
    pressure_closure = pressure_closure,
    advection_model = advection_model,
    eos_model = eos_model,

    # MDA isotherm

    n0 = n0_MDA,
    p0 = p0_MDA,
    α = α_MDA,
    β = β_MDA,
    m = m_MDA,

    # Interphase heat transfer

    H_gs = H_gs_model,

    # Wall properties

    k_wall = k_wall,
    m_wall = m_wall,
    c_wall = c_wall,

    w_s = w_s,
    w_g = w_g,

    h_sw = h_sw,
    h_gw = h_gw,

    # Operating conditions

    m_flow = m_in,
    T_in = T_H2,
    T_air = T_air,
    U = U

)
# Initial DAE residual

res = zeros(length(u0))

adsorption_LTNE!(
    res, du0, u0, p_model, 0.0
)

println("")
println("====================================")
println("COMPLETE LTNE MODEL VERIFICATION")
println("====================================")

println("Number of equations: ", length(res))

println("H_gs: ", H_gs_model)

println("Maximum solid residual: ",
    maximum(abs.(res[idx.Ts]))
)

println("Maximum gas residual: ",
    maximum(abs.(res[idx.Tg]))
)

println("Maximum adsorption residual: ",
    maximum(abs.(res[idx.na]))
)

println("Mass balance residual: ",
    res[idx.rho_avg]
)

println("Pressure residual: ",
    res[idx.P]
)

println("Maximum local density residual: ",
    maximum(abs.(res[idx.rho]))
)

println("Wall energy residual: ",
    res[idx.Tw]
)

println("Maximum absolute DAE residual: ",
    maximum(abs.(res))
)
# Initial consistency verification

@assert all(isfinite, res)

@assert maximum(abs.(res[idx.Ts])) < 1e-6

@assert maximum(abs.(res[idx.Tg])) < 1e-6

@assert maximum(abs.(res[idx.na])) < 1e-8

@assert abs(res[idx.rho_avg]) < 1e-10

@assert abs(res[idx.P]) < 1e-6

@assert maximum(abs.(res[idx.rho])) < 1e-6

@assert abs(res[idx.Tw]) < 1e-8

println("Initial DAE consistency tests passed.")
# Algebraic derivative independence

du_modified = copy(du0)

du_modified[.!differential_vars] .= 123.0

res_modified = zeros(length(u0))

adsorption_LTNE!(
    res_modified,
    du_modified,
    u0,
    p_model,
    0.0
)

algebraic_error = maximum(
    abs.(res_modified .- res)
)

println(
    "Algebraic derivative dependence: ",
    algebraic_error
)

@assert algebraic_error < 1e-10

println("Algebraic derivative tests passed.")

println("All complete LTNE model tests passed.")
