# Effective thermal conductivity models

function conductivity_parallel(k_s, k_g, ε_b)

    @assert k_s > 0
    @assert k_g > 0
    @assert 0 < ε_b < 1

    return (1 - ε_b) * k_s + ε_b * k_g

end


function conductivity_series(k_s, k_g, ε_b)

    @assert k_s > 0
    @assert k_g > 0
    @assert 0 < ε_b < 1

    return 1 / (
        (1 - ε_b) / k_s + ε_b / k_g
    )

end


function conductivity_ZS(
    k_s, k_g, ε_b; C_f = 1.25
)

    @assert k_s > 0
    @assert k_g > 0
    @assert 0 < ε_b < 1
    @assert C_f > 0

    κ = k_s / k_g

    if isapprox(κ, 1.0; rtol = 1e-12)
        return k_g
    end

    B = C_f * (
        (1 - ε_b) / ε_b
    )^(10 / 9)

    D = 1 - B / κ

    @assert abs(D) > 1e-4 "Near singularity in ZS"

    λ_c = (2 / D) * (
        ((1 - 1 / κ) * B / D^2) *
        log(κ / B) -
        (B - 1) / D -
        (B + 1) / 2
    )

    k_eff = k_g * (
        1 - sqrt(1 - ε_b) +
        sqrt(1 - ε_b) * λ_c
    )

    return k_eff

end
