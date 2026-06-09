# Universal Joy Color - Maximally flexible multiparadigm color type
# Provides abstract color types with runtime/colorspace polymorphism

module UniversalColorModule

using Colors

export AbstractJoyColorant, AbstractJoyColor, AbstractJoyAlpha, AbstractJoySpectral
export JoyRGB, JoyHSV, JoyLab, JoyGray, JoyRGBA, JoySpectral, UniversalJoyColor
export JoyColorSpace, JoySRGB, JoyP3, JoyRec2020, JoySpectralSpace, JoyCustomSpace
export JoyRuntime, JoyCPU, JoyCUDA, JoyMetal, JoyAMDGPU, JoyoneAPI, JoyTPU
export JoyEval, JoyEager, JoyLazy, JoySymbolic
export joy_color, joy_rgb, joy_hsv, joy_hash, joy_fingerprint, joy_verify_spi
export to_runtime, to_colorspace, to_precision, to_eval
export materialize, defer, force, joy_mix, joy_complement

# ═══════════════════════════════════════════════════════════════════════════
# Abstract Color Type Hierarchy
# ═══════════════════════════════════════════════════════════════════════════

abstract type AbstractJoyColorant end
abstract type AbstractJoyColor <: AbstractJoyColorant end
abstract type AbstractJoyAlpha <: AbstractJoyColorant end
abstract type AbstractJoySpectral <: AbstractJoyColorant end

# ═══════════════════════════════════════════════════════════════════════════
# Runtime Types
# ═══════════════════════════════════════════════════════════════════════════

abstract type JoyRuntime end
struct JoyCPU <: JoyRuntime end
struct JoyCUDA <: JoyRuntime end
struct JoyMetal <: JoyRuntime end
struct JoyAMDGPU <: JoyRuntime end
struct JoyoneAPI <: JoyRuntime end
struct JoyTPU <: JoyRuntime end

# ═══════════════════════════════════════════════════════════════════════════
# Color Space Types
# ═══════════════════════════════════════════════════════════════════════════

abstract type JoyColorSpace end
struct JoySRGB <: JoyColorSpace end
struct JoyP3 <: JoyColorSpace end
struct JoyRec2020 <: JoyColorSpace end
struct JoySpectralSpace <: JoyColorSpace end
struct JoyCustomSpace <: JoyColorSpace
    name::String
end

# ═══════════════════════════════════════════════════════════════════════════
# Evaluation Strategy Types
# ═══════════════════════════════════════════════════════════════════════════

abstract type JoyEval end
struct JoyEager <: JoyEval end
struct JoyLazy <: JoyEval end
struct JoySymbolic <: JoyEval end

# ═══════════════════════════════════════════════════════════════════════════
# Concrete Color Types
# ═══════════════════════════════════════════════════════════════════════════

struct JoyRGB{T<:Real} <: AbstractJoyColor
    r::T
    g::T
    b::T
end

JoyRGB(r, g, b) = JoyRGB{Float64}(Float64(r), Float64(g), Float64(b))

struct JoyHSV{T<:Real} <: AbstractJoyColor
    h::T
    s::T
    v::T
end

JoyHSV(h, s, v) = JoyHSV{Float64}(Float64(h), Float64(s), Float64(v))

struct JoyLab{T<:Real} <: AbstractJoyColor
    l::T
    a::T
    b::T
end

JoyLab(l, a, b) = JoyLab{Float64}(Float64(l), Float64(a), Float64(b))

struct JoyGray{T<:Real} <: AbstractJoyColor
    val::T
end

JoyGray(v) = JoyGray{Float64}(Float64(v))

struct JoyRGBA{T<:Real} <: AbstractJoyAlpha
    r::T
    g::T
    b::T
    a::T
end

JoyRGBA(r, g, b, a) = JoyRGBA{Float64}(Float64(r), Float64(g), Float64(b), Float64(a))

struct JoySpectral{N, T<:Real} <: AbstractJoySpectral
    wavelengths::NTuple{N, T}
    values::NTuple{N, T}

    function JoySpectral{N, T}(wavelengths::NTuple{N, T}, values::NTuple{N, T}) where {N, T<:Real}
        new{N, T}(wavelengths, values)
    end
end

# Outer constructor with fully bound type parameters
function JoySpectral(wavelengths::NTuple{N, T}, values::NTuple{N, T}) where {N, T<:Real}
    JoySpectral{N, T}(wavelengths, values)
end

# ═══════════════════════════════════════════════════════════════════════════
# Universal Joy Color - Polymorphic wrapper
# ═══════════════════════════════════════════════════════════════════════════

struct UniversalJoyColor{C<:AbstractJoyColorant, S<:JoyColorSpace, R<:JoyRuntime, E<:JoyEval}
    color::C
    colorspace::S
    runtime::R
    eval_strategy::E
end

function UniversalJoyColor(color::AbstractJoyColorant)
    UniversalJoyColor(color, JoySRGB(), JoyCPU(), JoyEager())
end

# ═══════════════════════════════════════════════════════════════════════════
# Constructor Functions
# ═══════════════════════════════════════════════════════════════════════════

joy_color(r, g, b) = JoyRGB(r, g, b)
joy_rgb(r, g, b) = JoyRGB(r, g, b)
joy_hsv(h, s, v) = JoyHSV(h, s, v)

function joy_hash(color::AbstractJoyColor)::UInt64
    if color isa JoyRGB
        bits_r = reinterpret(UInt64, Float64(color.r))
        bits_g = reinterpret(UInt64, Float64(color.g))
        bits_b = reinterpret(UInt64, Float64(color.b))
        return bits_r ⊻ (bits_g << 21) ⊻ (bits_b << 42)
    else
        return UInt64(0)
    end
end

function joy_fingerprint(colors::Vector{<:AbstractJoyColor})::UInt64
    fp = UInt64(0)
    for c in colors
        fp ⊻= joy_hash(c)
    end
    return fp
end

function joy_verify_spi(colors1::Vector{<:AbstractJoyColor}, colors2::Vector{<:AbstractJoyColor})::Bool
    return joy_fingerprint(colors1) == joy_fingerprint(colors2)
end

# ═══════════════════════════════════════════════════════════════════════════
# Conversion Functions
# ═══════════════════════════════════════════════════════════════════════════

to_runtime(c::UniversalJoyColor, r::JoyRuntime) = UniversalJoyColor(c.color, c.colorspace, r, c.eval_strategy)
to_colorspace(c::UniversalJoyColor, s::JoyColorSpace) = UniversalJoyColor(c.color, s, c.runtime, c.eval_strategy)
to_precision(c::UniversalJoyColor, ::Type{T}) where T = c  # Placeholder
to_eval(c::UniversalJoyColor, e::JoyEval) = UniversalJoyColor(c.color, c.colorspace, c.runtime, e)

# ═══════════════════════════════════════════════════════════════════════════
# Lazy/Eager Evaluation
# ═══════════════════════════════════════════════════════════════════════════

materialize(c::UniversalJoyColor) = c
defer(c::UniversalJoyColor) = to_eval(c, JoyLazy())
force(c::UniversalJoyColor) = to_eval(c, JoyEager())

# ═══════════════════════════════════════════════════════════════════════════
# Color Operations
# ═══════════════════════════════════════════════════════════════════════════

function joy_mix(c1::JoyRGB, c2::JoyRGB, t::Real)
    r = c1.r * (1 - t) + c2.r * t
    g = c1.g * (1 - t) + c2.g * t
    b = c1.b * (1 - t) + c2.b * t
    return JoyRGB(r, g, b)
end

function joy_complement(c::JoyRGB)
    return JoyRGB(1.0 - c.r, 1.0 - c.g, 1.0 - c.b)
end

end # module UniversalColorModule
