# ==========================================
# LTNE SIMULATION - PLOTS
# ==========================================

using Plots

gr()

# Output folder

plot_dir = joinpath(
    output_dir,
    run_name * "_plots"
)

mkpath(plot_dir)

# General plot style

default(
    size = (1100, 650),
    dpi = 300,
    linewidth = 2,
    framestyle = :box,
    grid = true,
    fontfamily = "Arial",
    guidefontsize = 12,
    tickfontsize = 10,
    legendfontsize = 10,
    titlefontsize = 14
)

println("")
println("Generating LTNE plots...")
# ==========================================
# PLOT 1 - AVERAGE TEMPERATURES
# ==========================================

fig1 = plot(
    time, Ts_avg,
    label = "Solid",
    color = :red,
    xlabel = "Time (s)",
    ylabel = "Temperature (K)",
    title = "Average temperature evolution"
)

plot!(
    fig1, time, Tg_avg,
    label = "Gas",
    color = :blue,
    linestyle = :dash
)

plot!(
    fig1, time, Tw,
    label = "Wall",
    color = :black
)

hline!(
    fig1, [T_air],
    label = "Ambient",
    color = :gray,
    linestyle = :dot
)

savefig(
    fig1,
    joinpath(plot_dir, "01_temperatures.png")
)
# ==========================================
# PLOT 2 - LTNE TEMPERATURE DIFFERENCE
# ==========================================

fig2 = plot(
    time, 1000 .* ΔT_avg,
    label = "Average Ts - Tg",
    color = :blue,
    xlabel = "Time (s)",
    ylabel = "Temperature difference (mK)",
    title = "Gas-solid thermal non-equilibrium"
)

plot!(
    fig2, time, 1000 .* ΔT_max,
    label = "Maximum local absolute difference",
    color = :red,
    linestyle = :dash
)

hline!(
    fig2, [0.0],
    label = "",
    color = :black,
    linestyle = :dot
)

savefig(
    fig2,
    joinpath(plot_dir, "02_LTNE_difference.png")
)
# ==========================================
# PLOT 3 - RADIAL TEMPERATURE PROFILES
# ==========================================

selected_times = [
    0.0,
    0.1 * t_end_sim,
    0.3 * t_end_sim,
    0.6 * t_end_sim,
    t_end_sim
]

selected_indices = unique([
    argmin(abs.(time .- t))
    for t in selected_times
])

plot_colors = palette(
    :viridis,
    length(selected_indices)
)

fig3 = plot(
    xlabel = "Radial position (mm)",
    ylabel = "Temperature (K)",
    title = "Radial temperature profiles",
    legend = :bottomleft
)

for (j, i) in enumerate(selected_indices)

    plot!(
        fig3,
        r_test .* 1000,
        Ts[i],
        label = "Solid - $(round(time[i], digits=2)) s",
        color = plot_colors[j]
    )

    plot!(
        fig3,
        r_test .* 1000,
        Tg[i],
        label = "Gas - $(round(time[i], digits=2)) s",
        color = plot_colors[j],
        linestyle = :dash
    )

end

savefig(
    fig3,
    joinpath(plot_dir, "03_radial_profiles.png")
)
# ==========================================
# PLOT 4 - LTNE HEATMAP
# ==========================================

heatmap_indices = findall(
    t -> t >= 0.01,
    time
)

ΔT_matrix = hcat(
    ΔT_profiles[heatmap_indices]...
)

ΔT_matrix_mK = 1000 .* ΔT_matrix

color_limit = max(
    maximum(abs.(ΔT_matrix_mK)),
    1e-12
)

fig4 = heatmap(
    time[heatmap_indices],
    r_test .* 1000,
    ΔT_matrix_mK,
    xlabel = "Time (s)",
    ylabel = "Radial position (mm)",
    title = "Spatial-temporal LTNE distribution",
    color = :RdBu,
    clims = (-color_limit, color_limit),
    colorbar_title = "Ts - Tg (mK)"
)

savefig(
    fig4,
    joinpath(plot_dir, "04_LTNE_heatmap.png")
)
# ==========================================
# PLOT 5 - PRESSURE EVOLUTION
# ==========================================

fig5 = plot(
    time,
    P ./ 1e6,
    label = "LTNE model",
    color = :blue,
    xlabel = "Time (s)",
    ylabel = "Pressure (MPa)",
    title = "Hydrogen tank pressure"
)

savefig(
    fig5,
    joinpath(plot_dir, "05_pressure.png")
)
# ==========================================
# PLOT 6 - HYDROGEN ADSORPTION
# ==========================================

fig6 = plot(
    time,
    na_avg,
    label = "Average adsorption",
    color = :green,
    xlabel = "Time (s)",
    ylabel = "Adsorption (mol/kg)",
    title = "Hydrogen adsorption evolution"
)

savefig(
    fig6,
    joinpath(plot_dir, "06_adsorption.png")
)
# ==========================================
# PLOT 7 - INITIAL THERMAL TRANSIENT
# ==========================================

early_indices = findall(
    t -> 0.0 < t <= 0.01,
    time
)

fig7 = plot(
    time[early_indices],
    1000 .* ΔT_avg[early_indices],
    label = "Average Ts - Tg",
    color = :blue,
    xscale = :log10,
    xlabel = "Time (s)",
    ylabel = "Temperature difference (mK)",
    title = "Initial LTNE transient"
)

plot!(
    fig7,
    time[early_indices],
    1000 .* ΔT_max[early_indices],
    label = "Maximum local difference",
    color = :red,
    linestyle = :dash
)

hline!(
    fig7, [0.0],
    label = "",
    color = :black,
    linestyle = :dot
)

savefig(
    fig7,
    joinpath(plot_dir, "07_initial_transient.png")
)
# ==========================================
# PLOT 8 - MASS CONSERVATION
# ==========================================

fig8 = plot(
    time,
    mass_error .* 1e6,
    label = "Macroscopic mass balance",
    color = :blue,
    xlabel = "Time (s)",
    ylabel = "Mass error (mg)",
    title = "Mass conservation verification"
)

plot!(
    fig8,
    time,
    mass_error_local .* 1e6,
    label = "Local gas densities",
    color = :red,
    linestyle = :dash
)

savefig(
    fig8,
    joinpath(plot_dir, "08_mass_error.png")
)
# ==========================================
# PLOT 9 - HYDROGEN MASS DISTRIBUTION
# ==========================================

m_gas_plot = rho_avg .* ε_b .* V

m_ads_plot = na_avg .* p_model.m_mass .* M_H2

fig9 = plot(
    time,
    m_gas_plot .* 1000,
    label = "Free hydrogen",
    color = :blue,
    xlabel = "Time (s)",
    ylabel = "Hydrogen mass (g)",
    title = "Hydrogen mass distribution"
)

plot!(
    fig9,
    time,
    m_ads_plot .* 1000,
    label = "Adsorbed hydrogen",
    color = :red
)

plot!(
    fig9,
    time,
    m_total .* 1000,
    label = "Total hydrogen",
    color = :black,
    linestyle = :dash
)

savefig(
    fig9,
    joinpath(plot_dir, "09_hydrogen_mass.png")
)
# ==========================================
# PLOT 10 - RADIAL TEMPERATURE SPREAD
# ==========================================

fig10 = plot(
    time,
    ΔTs_radial,
    label = "Solid",
    color = :red,
    xlabel = "Time (s)",
    ylabel = "Temperature spread (K)",
    title = "Radial thermal gradients"
)

plot!(
    fig10,
    time,
    ΔTg_radial,
    label = "Gas",
    color = :blue,
    linestyle = :dash
)

savefig(
    fig10,
    joinpath(plot_dir, "10_radial_gradients.png")
)
# ==========================================
# GENERAL RESULTS DASHBOARD
# ==========================================

dashboard = plot(
    fig1,
    fig2,
    fig5,
    fig6,
    fig9,
    fig10,
    layout = (3, 2),
    size = (1800, 1500),
    dpi = 300,
    plot_title = "Hydrogen Adsorption - LTNE Model"
)

savefig(
    dashboard,
    joinpath(plot_dir, "00_dashboard.png")
)

# Display when running interactively

if isinteractive()

    display(dashboard)

end

println("")
println("All plots generated successfully.")
println("Plot directory: ", plot_dir)
