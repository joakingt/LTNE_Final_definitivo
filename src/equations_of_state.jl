# ==========================================
# EQUATIONS OF STATE - HYDROGEN LTNE
# ==========================================

# Ideal gas density

function gas_density(P, T_g, R, M_H2)

    ρ_g = P .* M_H2 ./ (R .* T_g)

    return ρ_g

end
# Ideal gas pressure

function gas_pressure(ρ_g, T_g, R, M_H2)

    P = ρ_g .* R .* T_g ./ M_H2

    return P

end
# ==========================================
# REAL HYDROGEN EOS - NIST 2008
# Lemmon, Huber and Leachman
# ==========================================

const NIST_A = (
     0.05888460,
    -0.06136111,
    -0.002650473,
     0.002731125,
     0.001802374,
    -0.001150707,
     0.9588528e-4,
    -0.1109040e-6,
     0.1264403e-9
)

const NIST_B = (
    1.325, 1.87, 2.5,
    2.8, 2.938, 3.14,
    3.37, 3.75, 4.0
)

const NIST_C = (
    1.0, 1.0, 2.0,
    2.0, 2.42, 2.63,
    3.0, 4.0, 5.0
)

# Compressibility factor and derivatives
# P in Pa, T in K

function hydrogen_Z_partials(P, T)

    x = P / 1e6
    y = 100.0 / T

    Z = one(x + y)
    ZP = zero(Z)
    ZT = zero(Z)

    for i in eachindex(NIST_A)

        a = NIST_A[i]
        b = NIST_B[i]
        c = NIST_C[i]

        term = a * y^b * x^c

        Z += term

        ZP += a * y^b * c * x^(c-1) / 1e6

        ZT -= b * term / T

    end

    return Z, ZP, ZT

end


function hydrogen_Z(P, T)

    Z, _, _ = hydrogen_Z_partials(P, T)

    return Z

end


# Density and analytical partial derivatives
#
# A = partial rho / partial P
# B = partial rho / partial T

function hydrogen_density_partials(
    P, T, R, M_H2, eos_model
)

    if eos_model == "ideal"

        Z = 1.0
        ZP = 0.0
        ZT = 0.0

    elseif eos_model == "real"

        Z, ZP, ZT = hydrogen_Z_partials(P, T)

    else

        error("Unknown EOS model")

    end

    rho = P * M_H2 / (R * T * Z)

    A = M_H2 / (R * T * Z) -
        rho * ZP / Z

    B = -rho * (1.0/T + ZT/Z)

    return rho, A, B

end


# EOS selection - scalar or vector temperatures

function gas_density(P, Tg, R, M_H2, eos_model)

    if eos_model == "ideal"

        return gas_density(P, Tg, R, M_H2)

    elseif eos_model == "real"

        Z = hydrogen_Z.(P, Tg)

        return P .* M_H2 ./ (R .* Tg .* Z)

    else

        error("Unknown EOS model")

    end

end