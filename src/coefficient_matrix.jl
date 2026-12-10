# ==========================================
# RADIAL DISCRETIZATION - LTNE
# ==========================================

using SparseArrays

# Radial grid

function radial_grid(R_T, dr_requested)

    @assert R_T > 0
    @assert dr_requested > 0

    n_r = floor(Int, R_T / dr_requested) + 1

    @assert n_r >= 3

    r_span = range(0.0, R_T, length=n_r)

    dr_actual = step(r_span)

    return n_r, r_span, dr_actual

end
# Radial conduction matrix

function radial_conduction_matrix(
    r_span, k_eff;
    dr_stencil=step(r_span)
)

    n_r = length(r_span)

    @assert n_r >= 3
    @assert k_eff >= 0
    @assert dr_stencil > 0

    dr = dr_stencil

    A = spzeros(Float64, n_r, n_r)

    for i in 2:(n_r - 1)

        r_i = r_span[i]

        A[i, i-1] = (
            k_eff / dr^2 -
            k_eff / (2 * r_i * dr)
        )

        A[i, i] = -2 * k_eff / dr^2

        A[i, i+1] = (
            k_eff / dr^2 +
            k_eff / (2 * r_i * dr)
        )

    end

    return A

end
# Volumetric radial heat conduction

# Numerically stable radial heat conduction

function radial_conduction(A, T)

    n_r = length(T)

    @assert size(A) == (n_r, n_r)

    Q_cond = zeros(eltype(T), n_r)

    for i in 2:(n_r - 1)

        ΔT_left = T[i-1] - T[i]

        ΔT_right = T[i+1] - T[i]

        Q_cond[i] = (
            A[i, i-1] * ΔT_left +
            A[i, i+1] * ΔT_right
        )

    end

    return Q_cond

end
