# API Reference

## Color Generation

### Deterministic (Splittable RNG)

```@docs
next_color
next_colors
next_palette
color_at
colors_at
palette_at
```

### RNG Control

```@docs
joy_seed!
joy_rng
joy_split
JoyRNG
```

### Non-Deterministic (Legacy)

```@docs
random_color
random_colors
random_palette
```

## Color Spaces

### Built-in Spaces

```@docs
SRGB
DisplayP3
Rec2020
CustomColorSpace
```

### Space Management

```@docs
current_colorspace
joy_space
```

## Pride Flags

```@docs
rainbow
transgender
bisexual
nonbinary
pansexual
asexual
pride_flag
```

## Comrade Sky Models

### Primitives

```@docs
comrade_ring
comrade_mring
comrade_gaussian
comrade_disk
comrade_crescent
```

### Composition

```@docs
sky_add
sky_stretch
sky_rotate
sky_shift
```

### Display

```@docs
sky_show
sky_render
comrade_show
comrade_model
```

## Display Utilities

```@docs
show_colors
show_palette
```

## Lisp Interface

These functions are available in the Joy REPL (Lisp syntax):

| Lisp Form | Julia Function | Description |
|-----------|----------------|-------------|
| `(joy-next)` | `joy_next()` | Next deterministic color |
| `(joy-next n)` | `joy_next(n)` | Next n colors |
| `(joy-at i)` | `joy_at(i)` | Color at index i |
| `(joy-palette n)` | `joy_palette(n)` | n-color palette |
| `(joy-seed n)` | `joy_seed(n)` | Set RNG seed |
| `(joy-space :p3)` | `joy_space(:p3)` | Set color space |
| `(pride :rainbow)` | `joy_pride(:rainbow)` | Pride flag colors |

## Types

### Color Spaces

```julia
abstract type ColorSpace end

struct SRGB <: ColorSpace end
struct DisplayP3 <: ColorSpace end
struct Rec2020 <: ColorSpace end
struct CustomColorSpace <: ColorSpace
    primaries::Vector{Tuple{Float64, Float64}}
    name::String
end
```

### RNG

```julia
mutable struct JoyRNG
    root::SplittableRandom
    current::SplittableRandom
    invocation::UInt64
    seed::UInt64
end
```

### Sky Models

```julia
abstract type SkyPrimitive end

struct Ring <: SkyPrimitive
    radius::Float64
    width::Float64
    color::RGB
end

struct Gaussian <: SkyPrimitive
    σx::Float64
    σy::Float64
    color::RGB
end

struct SkyModel
    components::Vector{Tuple{SkyPrimitive, NamedTuple}}
    total_flux::Float64
end
```

## Derangeable Permutations

Derangements are permutations with no fixed points (σ(i) ≠ i for all i).

### Core Types

```@docs
Derangeable
JoyDerangementStream
```

### Generation

```@docs
derange
derange_at
derange_indices
derange_colors
next_derangement
nth_derangement
```

### Analysis

```@docs
derange_cycle
cycle_colors
derangement_sign
joy_parity_derangement
```

## Abductive Inference

Abduction: reasoning from effect to cause. Given a color, find what seed/index produced it.

### Core Types

```@docs
JoyAbducer
Abducible
```

### JoyAbducer Workflow

```@docs
register_observation!
infer_seed
infer_structure
```

### Direct Abduction

```@docs
abduce
abduce_index
abduce_seed
```

### Inverse Operations

```@docs
abduce_inverse
abduce_derangement
abduce_cycle
abduce_parity
```

### Color Utilities

```@docs
color_distance
color_fingerprint
find_nearest_color
```

## Binary Analysis

Enhanced binary analysis with tree-sitter AST parsing and diaphora-style hashing.

### Core Types

```@docs
JoyBinary
FunctionSignature
ASTHash
```

### AST Parsing & Hashing

```@docs
parse_pseudocode
hash_ast_primes
fnv1a_hash
```

### Function Matching

```@docs
function_signature
abduce_function_match
abduce_binary_seed
```

### Visualization

```@docs
render_call_graph
render_cfg_graph
```

## Constants

```julia
JOY_SEED::UInt64  # Default seed (0x6761795f636f6c6f)
```
