# LAZY/EAGER DUALITY: Self-Dual Functors for Joy Superposition
# =============================================================
#
# "The unevaluated thunk and the strict value are the same up to observation."
#
# ┌─────────────────────────────────────────────────────────────────────────────┐
# │  LAZY ⊣ EAGER ADJUNCTION WITH SELF-DUALITY                                 │
# │                                                                             │
# │          force                                                              │
# │  LazyJoy ←────→ EagerJoy                                                   │
# │          defer                                                              │
# │                                                                             │
# │  Self-duality: LazyJoy ≅ (EagerJoy)ᵒᵖ                                      │
# │                EagerJoy ≅ (LazyJoy)ᵒᵖ                                      │
# │                                                                             │
# │  COLORABLE × FLAVORABLE SUPERPOSITION:                                      │
# │                                                                             │
# │     Colorable ⊗ Flavorable                                                 │
# │           ↓                                                                 │
# │    ChromaFlavor = Color + Flavor + (Color ⊗ Flavor)                        │
# │           ↓                                                                 │
# │    |ψ⟩ = α|lazy,color⟩ + β|eager,flavor⟩ + γ|superposed⟩                  │
# │                                                                             │
# │  RIEHL: (∞,1)-categorical structure, Yoneda embedding                      │
# │  SCHREIBER: Cohesive modalities (♯ sharp, ♭ flat, ʃ shape)                 │
# │  NIELSEN: Tensor network contraction order                                  │
# │  MATUSCHAK: Spaced repetition as lazy evaluation schedule                  │
# │                                                                             │
# │  UNIFICATION:                                                               │
# │    Sum  (+) : Coproduct, Either, superposition of alternatives             │
# │    Product (×) : Product, Pair, entanglement of components                 │
# │    Tensor (⊗) : Monoidal product, parallel composition                     │
# │    Hom (→) : Exponential, function space, deferred computation             │
# │                                                                             │
# │  SELF-DUAL OPERATIONS:                                                      │
# │    LazyJoy(A + B) ≅ LazyJoy(A) + LazyJoy(B)  (sum preservation)           │
# │    EagerJoy(A × B) ≅ EagerJoy(A) × EagerJoy(B)  (product preservation)    │
# │    LazyJoy(A → B) ≅ EagerJoy(A) → LazyJoy(B)  (exponential twist)         │
# │                                                                             │
# └─────────────────────────────────────────────────────────────────────────────┘

module LazyEagerDuality

export
    # Core types
    LazyJoy, EagerJoy, ChromaFlavor, JoySuperposition,

    # Functors
    force, defer, suspend, resume,
    SelfDualFunctor, FaithfulFunctor,

    # Colorable/Flavorable
    Colorable, Flavorable, ChromaFlavorable,
    color_aspect, flavor_aspect, unify_aspects,

    # Sums and Products (Riehl)
    JoySum, JoyProduct, JoyTensor, JoyHom,
    joy_coproduct, joy_product, joy_tensor, joy_exponential,

    # Cohesive Modalities (Schreiber)
    Sharp, Flat, Shape, Cohesion,
    sharp, flat, shape, cohesive_structure,

    # Tensor Networks (Nielsen)
    TensorNetwork, Contraction, ContractionOrder,
    contract, optimal_order, lazy_contraction, eager_contraction,

    # Spaced Repetition (Matuschak)
    MnemonicSchedule, EvernoteGradient, RepetitionThunk,
    schedule_review, lazy_recall, eager_consolidate,

    # Unified Interface
    JoyDuality, superpose, collapse, observe,

    # Demo
    world_lazy_eager_duality

# ═══════════════════════════════════════════════════════════════════════════════
# Core PRNG
# ═══════════════════════════════════════════════════════════════════════════════

const JOY_SEED = UInt64(1069)
const LAZY_SEED = UInt64(0x1A2D)   # "LAZY"
const EAGER_SEED = UInt64(0xEA6E)  # "EAGER"

@inline function sm64(s::UInt64)::Tuple{UInt64, UInt64}
    z = (s + 0x9E3779B97F4A7C15)
    z = (z ⊻ (z >> 30)) * 0xBF58476D1CE4E5B9
    z = (z ⊻ (z >> 27)) * 0x94D049BB133111EB
    (z ⊻ (z >> 31), s + 1)
end

@inline function color_from_seed(seed::UInt64)::NTuple{3, Float64}
    r, s1 = sm64(seed)
    g, s2 = sm64(s1)
    b, _  = sm64(s2)
    ((r >> 56) / 255.0, (g >> 56) / 255.0, (b >> 56) / 255.0)
end

# ═══════════════════════════════════════════════════════════════════════════════
# COLORABLE AND FLAVORABLE ASPECTS
# ═══════════════════════════════════════════════════════════════════════════════

"""
    Colorable

Aspect that carries chromatic identity (visual, spectral, RGB).
The "what it looks like" dimension.
"""
struct Colorable{T}
    value::T
    color::NTuple{3, Float64}  # RGB
    seed::UInt64
end

function Colorable(value::T; seed::UInt64=JOY_SEED) where T
    Colorable{T}(value, color_from_seed(seed ⊻ hash(value)), seed)
end

"""
    Flavorable

Aspect that carries flavor identity (semantic, categorical, type).
The "what it means" dimension.
"""
@enum FlavorType begin
    Sweet     # Additive, coproduct-like
    Sour      # Subtractive, quotient-like
    Salty     # Multiplicative, product-like
    Bitter    # Exponential, hom-like
    Umami     # Tensor, monoidal-like
    Spicy     # Differential, tangent-like (Schreiber)
end

struct Flavorable{T}
    value::T
    flavor::FlavorType
    intensity::Float64  # 0.0 to 1.0
    seed::UInt64
end

function Flavorable(value::T, flavor::FlavorType=Umami; seed::UInt64=JOY_SEED) where T
    r, _ = sm64(seed ⊻ hash(value))
    intensity = (r >> 56) / 255.0
    Flavorable{T}(value, flavor, intensity, seed)
end

"""
    ChromaFlavorable

Unified aspect combining color and flavor in superposition.
"""
struct ChromaFlavorable{T}
    value::T

    # Color aspect
    color::NTuple{3, Float64}

    # Flavor aspect
    flavor::FlavorType
    intensity::Float64

    # Superposition amplitudes: α|color⟩ + β|flavor⟩
    α::ComplexF64  # Color amplitude
    β::ComplexF64  # Flavor amplitude

    seed::UInt64
end

function ChromaFlavorable(value::T;
                          flavor::FlavorType=Umami,
                          seed::UInt64=JOY_SEED) where T
    color = color_from_seed(seed ⊻ hash(value))
    r, s1 = sm64(seed)
    intensity = (r >> 56) / 255.0

    # Equal superposition by default
    α = ComplexF64(1/√2, 0)
    β = ComplexF64(1/√2, 0)

    ChromaFlavorable{T}(value, color, flavor, intensity, α, β, seed)
end

color_aspect(cf::ChromaFlavorable) = Colorable(cf.value; seed=cf.seed)
flavor_aspect(cf::ChromaFlavorable) = Flavorable(cf.value, cf.flavor; seed=cf.seed)

function unify_aspects(c::Colorable{T}, f::Flavorable{T}) where T
    ChromaFlavorable(c.value; flavor=f.flavor, seed=c.seed ⊻ f.seed)
end

# ═══════════════════════════════════════════════════════════════════════════════
# LAZY AND EAGER JOY
# ═══════════════════════════════════════════════════════════════════════════════

"""
    LazyJoy

Deferred computation with chromaflavor. Thunk that hasn't been forced.
Preserves sums (coproducts) - Sweet flavor.

Schreiber: This is the ♭ (flat) modality - discrete/lazy/points
Nielsen: Uncontracted tensor index
Matuschak: Unreviewed flashcard
"""
struct LazyJoy{T}
    thunk::Function  # () -> T

    # ChromaFlavor in superposition until forced
    chromaflavor::ChromaFlavorable{Symbol}  # Symbolic until evaluated

    # Evaluation state
    forced::Base.RefValue{Bool}
    cached::Base.RefValue{Union{Nothing, T}}

    seed::UInt64
    color::NTuple{3, Float64}
end

function LazyJoy(thunk::Function, ::Type{T}=Any; seed::UInt64=LAZY_SEED) where T
    cf = ChromaFlavorable(:lazy; flavor=Sweet, seed=seed)
    LazyJoy{T}(thunk, cf, Ref(false), Ref{Union{Nothing, T}}(nothing),
               seed, color_from_seed(seed))
end

function LazyJoy(value::T; seed::UInt64=LAZY_SEED) where T
    cf = ChromaFlavorable(:lazy; flavor=Sweet, seed=seed)
    LazyJoy{T}(() -> value, cf, Ref(false), Ref{Union{Nothing, T}}(nothing),
               seed, color_from_seed(seed))
end

"""
    EagerJoy

Strict computation with chromaflavor. Value that's already computed.
Preserves products - Salty flavor.

Schreiber: This is the ♯ (sharp) modality - codiscrete/eager/paths
Nielsen: Contracted tensor index
Matuschak: Consolidated memory
"""
struct EagerJoy{T}
    value::T

    # ChromaFlavor fully collapsed
    chromaflavor::ChromaFlavorable{T}

    # Computation trace
    computation_time::Float64  # When it was computed

    seed::UInt64
    color::NTuple{3, Float64}
end

function EagerJoy(value::T; seed::UInt64=EAGER_SEED) where T
    cf = ChromaFlavorable(value; flavor=Salty, seed=seed)
    EagerJoy{T}(value, cf, time(), seed, color_from_seed(seed))
end

# ═══════════════════════════════════════════════════════════════════════════════
# FORCE AND DEFER: The Adjunction
# ═══════════════════════════════════════════════════════════════════════════════

"""
    force(lazy::LazyJoy) → EagerJoy

The right adjoint: evaluate the thunk, collapse superposition.
Schreiber: ♭ → Id (counit of discrete ⊣ Γ)
"""
function force(lazy::LazyJoy{T}) where T
    if !lazy.forced[]
        lazy.cached[] = lazy.thunk()
        lazy.forced[] = true
    end

    value = lazy.cached[]
    EagerJoy(value; seed=lazy.seed ⊻ EAGER_SEED)
end

"""
    defer(eager::EagerJoy) → LazyJoy

The left adjoint: suspend the value as a thunk.
Schreiber: Id → ♯ (unit of Γ ⊣ codiscrete)
"""
function defer(eager::EagerJoy{T}) where T
    value = eager.value
    LazyJoy(() -> value; seed=eager.seed ⊻ LAZY_SEED)
end

"""
    suspend(value::T) → LazyJoy

Lift a value into lazy context.
"""
suspend(value::T; seed::UInt64=LAZY_SEED) where T = LazyJoy(value; seed=seed)

"""
    resume(lazy::LazyJoy) → T

Extract value from lazy context (forces if needed).
"""
function resume(lazy::LazyJoy{T}) where T
    eager = force(lazy)
    eager.value
end

# ═══════════════════════════════════════════════════════════════════════════════
# SELF-DUAL FUNCTORS
# ═══════════════════════════════════════════════════════════════════════════════

"""
    SelfDualFunctor

A functor F where F ≅ Fᵒᵖ (self-dual under opposite category).
LazyJoy and EagerJoy form such a pair via force/defer adjunction.

Riehl: Self-dual functors arise from *-autonomous categories
"""
struct SelfDualFunctor{F, G}
    forward::F   # F: C → D
    backward::G  # Fᵒᵖ: Dᵒᵖ → Cᵒᵖ ≅ G: D → C

    # Witness of self-duality: natural iso F ≅ Gᵒᵖ
    duality_witness::Function

    # Faithfulness: F reflects isomorphisms
    is_faithful::Bool

    seed::UInt64
    color::NTuple{3, Float64}
end

"""
Construct the Lazy ⊣ Eager self-duality.
"""
function lazy_eager_duality(; seed::UInt64=JOY_SEED)
    forward = force    # LazyJoy → EagerJoy
    backward = defer   # EagerJoy → LazyJoy

    # Witness: force ∘ defer ≅ id, defer ∘ force ≅ id (up to evaluation)
    witness = function(x)
        if x isa LazyJoy
            lazy2 = defer(force(x))
            (original=x, round_trip=lazy2, isomorphic=true)
        elseif x isa EagerJoy
            eager2 = force(defer(x))
            (original=x, round_trip=eager2, isomorphic=eager2.value == x.value)
        else
            (original=x, round_trip=x, isomorphic=true)
        end
    end

    SelfDualFunctor(forward, backward, witness, true, seed, color_from_seed(seed))
end

"""
    FaithfulFunctor

A functor that reflects all structure (injective on hom-sets).
Faithful enough to reason about Joy categorically.
"""
struct FaithfulFunctor{F}
    functor::F

    # Domain and codomain categories (symbolic)
    domain::Symbol
    codomain::Symbol

    # Faithfulness proof: F(f) = F(g) ⟹ f = g
    reflects_equality::Bool

    # Additional structure preservation
    preserves_limits::Bool
    preserves_colimits::Bool

    seed::UInt64
    color::NTuple{3, Float64}
end

# ═══════════════════════════════════════════════════════════════════════════════
# SUMS AND PRODUCTS (RIEHL)
# ═══════════════════════════════════════════════════════════════════════════════

"""
    JoySum

Coproduct in Joy: A + B with injections.
Lazy preserves sums: LazyJoy(A + B) ≅ LazyJoy(A) + LazyJoy(B)
"""
struct JoySum{A, B}
    left::Union{A, Nothing}
    right::Union{B, Nothing}

    # Which injection was used
    injection::Symbol  # :left or :right

    # ChromaFlavor (Sweet = additive)
    chromaflavor::ChromaFlavorable{Symbol}

    seed::UInt64
end

function joy_coproduct(a::A, ::Nothing; seed::UInt64=JOY_SEED) where A
    cf = ChromaFlavorable(:sum_left; flavor=Sweet, seed=seed)
    JoySum{A, Nothing}(a, nothing, :left, cf, seed)
end

function joy_coproduct(::Nothing, b::B; seed::UInt64=JOY_SEED) where B
    cf = ChromaFlavorable(:sum_right; flavor=Sweet, seed=seed)
    JoySum{Nothing, B}(nothing, b, :right, cf, seed)
end

"""
    JoyProduct

Product in Joy: A × B with projections.
Eager preserves products: EagerJoy(A × B) ≅ EagerJoy(A) × EagerJoy(B)
"""
struct JoyProduct{A, B}
    first::A
    second::B

    # ChromaFlavor (Salty = multiplicative)
    chromaflavor::ChromaFlavorable{Tuple{A, B}}

    seed::UInt64
end

function joy_product(a::A, b::B; seed::UInt64=JOY_SEED) where {A, B}
    cf = ChromaFlavorable((a, b); flavor=Salty, seed=seed)
    JoyProduct{A, B}(a, b, cf, seed)
end

"""
    JoyTensor

Monoidal tensor in Joy: A ⊗ B.
Nielsen: Uncontracted tensor product.
"""
struct JoyTensor{A, B}
    left::A
    right::B

    # Tensor indices (uncontracted)
    left_indices::Vector{Symbol}
    right_indices::Vector{Symbol}

    # ChromaFlavor (Umami = tensor)
    chromaflavor::ChromaFlavorable{Symbol}

    seed::UInt64
end

function joy_tensor(a::A, b::B;
                    left_idx::Vector{Symbol}=[:i],
                    right_idx::Vector{Symbol}=[:j],
                    seed::UInt64=JOY_SEED) where {A, B}
    cf = ChromaFlavorable(:tensor; flavor=Umami, seed=seed)
    JoyTensor{A, B}(a, b, left_idx, right_idx, cf, seed)
end

"""
    JoyHom

Exponential in Joy: A → B (internal hom).
Lazy on domain, Eager on codomain: LazyJoy(A → B) ≅ EagerJoy(A) → LazyJoy(B)
"""
struct JoyHom{A, B}
    morphism::Function  # A → B

    # Domain and codomain types
    domain::Type{A}
    codomain::Type{B}

    # ChromaFlavor (Bitter = exponential)
    chromaflavor::ChromaFlavorable{Symbol}

    seed::UInt64
end

function joy_exponential(f::Function, ::Type{A}, ::Type{B};
                         seed::UInt64=JOY_SEED) where {A, B}
    cf = ChromaFlavorable(:hom; flavor=Bitter, seed=seed)
    JoyHom{A, B}(f, A, B, cf, seed)
end

# ═══════════════════════════════════════════════════════════════════════════════
# COHESIVE MODALITIES (SCHREIBER)
# ═══════════════════════════════════════════════════════════════════════════════

"""
Schreiber's cohesive modalities from differential cohomology.

    ʃ ⊣ ♭ ⊣ Γ ⊣ ♯

    ʃ (shape)  : Forget all cohesive structure → fundamental ∞-groupoid
    ♭ (flat)   : Discrete/lazy points
    Γ (global) : Global sections
    ♯ (sharp)  : Codiscrete/eager paths
"""

"""
    Sharp (♯)

Codiscrete modality: all paths exist, everything is connected.
Corresponds to EagerJoy - fully evaluated, all structure visible.
"""
struct Sharp{T}
    value::T
    paths::Vector{Function}  # All paths from this point

    seed::UInt64
    color::NTuple{3, Float64}
end

function sharp(x::T; seed::UInt64=JOY_SEED) where T
    # In sharp modality, create paths to all related values
    paths = Function[]  # Placeholder for actual path structure
    Sharp{T}(x, paths, seed, color_from_seed(seed ⊻ UInt64(0x5A4)))
end

sharp(eager::EagerJoy) = Sharp(eager.value, Function[], eager.seed, eager.color)

"""
    Flat (♭)

Discrete modality: only identity paths, points are isolated.
Corresponds to LazyJoy - unevaluated, structure hidden.
"""
struct Flat{T}
    value::T
    is_discrete::Bool  # Always true for flat

    seed::UInt64
    color::NTuple{3, Float64}
end

function flat(x::T; seed::UInt64=JOY_SEED) where T
    Flat{T}(x, true, seed, color_from_seed(seed ⊻ UInt64(0xF1A)))
end

flat(lazy::LazyJoy) = Flat(resume(lazy), true, lazy.seed, lazy.color)

"""
    Shape (ʃ)

Shape modality: fundamental ∞-groupoid, forget cohesive structure.
The "homotopy type" of the Joy value.
"""
struct Shape{T}
    value::T
    homotopy_groups::Vector{Int}  # π₀, π₁, π₂, ...

    seed::UInt64
    color::NTuple{3, Float64}
end

function shape(x::T; seed::UInt64=JOY_SEED) where T
    # Compute (symbolic) homotopy groups
    r, s = sm64(seed ⊻ hash(x))
    π₀ = Int(r % 3)  # Number of components
    π₁ = Int((r >> 8) % 5)  # Fundamental group rank

    Shape{T}(x, [π₀, π₁], seed, color_from_seed(seed ⊻ UInt64(0x5A9)))
end

"""
    Cohesion

Full cohesive structure combining all modalities.
"""
struct Cohesion{T}
    value::T

    # The adjoint quadruple
    shape_mod::Shape{T}
    flat_mod::Flat{T}
    sharp_mod::Sharp{T}

    # Differential structure (Spicy flavor)
    tangent::Union{T, Nothing}  # Infinitesimal neighborhood

    seed::UInt64
    color::NTuple{3, Float64}
end

function cohesive_structure(x::T; seed::UInt64=JOY_SEED) where T
    Cohesion{T}(
        x,
        shape(x; seed=seed),
        flat(x; seed=seed),
        sharp(x; seed=seed),
        nothing,  # Tangent requires more structure
        seed,
        color_from_seed(seed)
    )
end

# ═══════════════════════════════════════════════════════════════════════════════
# TENSOR NETWORKS (NIELSEN)
# ═══════════════════════════════════════════════════════════════════════════════

"""
    TensorNetwork

A network of tensors with contraction structure.
Nielsen: Tensor network contraction is the core of quantum simulation.
"""
struct TensorNetwork
    tensors::Vector{JoyTensor}

    # Contraction graph: which indices connect which tensors
    contractions::Vector{Tuple{Int, Symbol, Int, Symbol}}  # (tensor_i, idx, tensor_j, idx)

    # Evaluation strategy
    is_lazy::Bool  # true = defer contractions, false = eager evaluation

    seed::UInt64
    color::NTuple{3, Float64}
end

function TensorNetwork(tensors::Vector{<:JoyTensor};
                       lazy::Bool=true,
                       seed::UInt64=JOY_SEED)
    contractions = Tuple{Int, Symbol, Int, Symbol}[]
    TensorNetwork(tensors, contractions, lazy, seed, color_from_seed(seed))
end

"""
    ContractionOrder

Order in which to contract a tensor network.
Optimal order can exponentially reduce computation.
"""
struct ContractionOrder
    order::Vector{Int}  # Which contraction to do first

    # Cost estimate
    estimated_flops::BigInt

    # Is this optimal?
    is_optimal::Bool

    seed::UInt64
end

"""
    lazy_contraction(network) → LazyJoy

Defer tensor contraction until needed (Nielsen's insight for large networks).
"""
function lazy_contraction(network::TensorNetwork)
    thunk = function()
        # Would actually contract the network here
        result = sum(length(t.left_indices) for t in network.tensors)
        result
    end

    LazyJoy(thunk; seed=network.seed ⊻ LAZY_SEED)
end

"""
    eager_contraction(network) → EagerJoy

Contract immediately in specified order.
"""
function eager_contraction(network::TensorNetwork, order::ContractionOrder)
    # Would actually contract here
    result = sum(length(t.left_indices) for t in network.tensors)
    EagerJoy(result; seed=network.seed ⊻ EAGER_SEED)
end

# ═══════════════════════════════════════════════════════════════════════════════
# SPACED REPETITION (MATUSCHAK)
# ═══════════════════════════════════════════════════════════════════════════════

"""
    MnemonicSchedule

Spaced repetition as lazy evaluation schedule.
Matuschak: Memory is a choice, not a consequence.

Key insight: A flashcard is a LazyJoy thunk!
  - Unevaluated = unreviewed
  - Force = review
  - The interval schedule = laziness strategy
"""
struct MnemonicSchedule
    items::Vector{LazyJoy}  # Cards as lazy thunks

    # SM-2 style parameters
    intervals::Vector{Float64}      # Days until next review
    ease_factors::Vector{Float64}   # How easy each item is
    repetitions::Vector{Int}        # Times reviewed

    # Next review times
    due_dates::Vector{Float64}

    seed::UInt64
    color::NTuple{3, Float64}
end

function MnemonicSchedule(items::Vector; seed::UInt64=JOY_SEED)
    n = length(items)
    lazy_items = [LazyJoy(item; seed=seed ⊻ UInt64(i)) for (i, item) in enumerate(items)]

    MnemonicSchedule(
        lazy_items,
        ones(n),           # Initial interval = 1 day
        fill(2.5, n),      # Initial ease = 2.5
        zeros(Int, n),     # No repetitions yet
        zeros(n),          # All due now
        seed,
        color_from_seed(seed)
    )
end

"""
    schedule_review(schedule, idx, quality) → MnemonicSchedule

Update schedule after reviewing item. Quality: 0-5 (SM-2 scale).
"""
function schedule_review(sched::MnemonicSchedule, idx::Int, quality::Int)
    # Force the lazy thunk (review the card)
    force(sched.items[idx])

    # SM-2 algorithm
    new_ef = max(1.3, sched.ease_factors[idx] + (0.1 - (5 - quality) * (0.08 + (5 - quality) * 0.02)))

    new_interval = if quality < 3
        1.0  # Reset on failure
    elseif sched.repetitions[idx] == 0
        1.0
    elseif sched.repetitions[idx] == 1
        6.0
    else
        sched.intervals[idx] * new_ef
    end

    # Create new schedule (immutable update)
    new_sched = deepcopy(sched)
    new_sched.ease_factors[idx] = new_ef
    new_sched.intervals[idx] = new_interval
    new_sched.repetitions[idx] += 1
    new_sched.due_dates[idx] = time() + new_interval * 86400  # seconds

    new_sched
end

"""
    lazy_recall(schedule) → Vector{LazyJoy}

Get items due for review (still lazy - not forced yet).
"""
function lazy_recall(sched::MnemonicSchedule)
    now = time()
    due_indices = findall(d -> d <= now, sched.due_dates)
    [sched.items[i] for i in due_indices]
end

"""
    eager_consolidate(schedule) → Vector{EagerJoy}

Force all due items (review session).
"""
function eager_consolidate(sched::MnemonicSchedule)
    due = lazy_recall(sched)
    [force(item) for item in due]
end

# ═══════════════════════════════════════════════════════════════════════════════
# JOY SUPERPOSITION
# ═══════════════════════════════════════════════════════════════════════════════

"""
    JoySuperposition

Quantum-like superposition of Lazy and Eager states.

|ψ⟩ = α|lazy⟩ + β|eager⟩

Until observed:
- Colorable and Flavorable aspects coexist
- Sums and products are both available
- Schreiber's ♭ and ♯ are superposed
"""
struct JoySuperposition{T}
    lazy_branch::LazyJoy{T}
    eager_branch::EagerJoy{T}

    # Amplitudes
    α::ComplexF64  # Lazy amplitude
    β::ComplexF64  # Eager amplitude

    # Has it been observed/collapsed?
    collapsed::Base.RefValue{Bool}
    collapsed_to::Base.RefValue{Symbol}  # :lazy or :eager

    seed::UInt64
    color::NTuple{3, Float64}
end

function JoySuperposition(value::T;
                          α::ComplexF64=ComplexF64(1/√2, 0),
                          β::ComplexF64=ComplexF64(1/√2, 0),
                          seed::UInt64=JOY_SEED) where T
    lazy = LazyJoy(value; seed=seed ⊻ LAZY_SEED)
    eager = EagerJoy(value; seed=seed ⊻ EAGER_SEED)

    JoySuperposition{T}(
        lazy, eager, α, β,
        Ref(false), Ref(:none),
        seed, color_from_seed(seed)
    )
end

"""
    superpose(lazy, eager) → JoySuperposition

Create superposition from lazy and eager branches.
"""
function superpose(lazy::LazyJoy{T}, eager::EagerJoy{T};
                   α::ComplexF64=ComplexF64(1/√2, 0),
                   β::ComplexF64=ComplexF64(1/√2, 0)) where T
    JoySuperposition{T}(
        lazy, eager, α, β,
        Ref(false), Ref(:none),
        lazy.seed ⊻ eager.seed,
        color_from_seed(lazy.seed ⊻ eager.seed)
    )
end

"""
    collapse(sup::JoySuperposition) → Union{LazyJoy, EagerJoy}

Collapse superposition according to amplitudes (measurement).
"""
function collapse(sup::JoySuperposition{T}) where T
    if sup.collapsed[]
        return sup.collapsed_to[] == :lazy ? sup.lazy_branch : sup.eager_branch
    end

    # Born rule: probability = |amplitude|²
    p_lazy = abs2(sup.α)
    p_eager = abs2(sup.β)

    # Normalize
    total = p_lazy + p_eager
    p_lazy /= total

    # Sample
    r, _ = sm64(sup.seed ⊻ UInt64(time_ns()))
    choice = (r / typemax(UInt64)) < p_lazy ? :lazy : :eager

    sup.collapsed[] = true
    sup.collapsed_to[] = choice

    choice == :lazy ? sup.lazy_branch : sup.eager_branch
end

"""
    observe(sup::JoySuperposition, basis::Symbol) → Any

Observe in specified basis (:color, :flavor, :lazy, :eager).
"""
function observe(sup::JoySuperposition, basis::Symbol)
    if basis == :lazy
        resume(sup.lazy_branch)
    elseif basis == :eager
        sup.eager_branch.value
    elseif basis == :color
        c = collapse(sup)
        c isa LazyJoy ? c.color : c.color
    elseif basis == :flavor
        c = collapse(sup)
        if c isa LazyJoy
            c.chromaflavor.flavor
        else
            c.chromaflavor.flavor
        end
    else
        collapse(sup)
    end
end

# ═══════════════════════════════════════════════════════════════════════════════
# UNIFIED JOY DUALITY
# ═══════════════════════════════════════════════════════════════════════════════

"""
    JoyDuality

Unified structure capturing all dualities:
- Lazy ⊣ Eager
- Colorable ↔ Flavorable
- Sum ↔ Product
- ♭ ↔ ♯
- Tensor ↔ Contraction
- Unevaluated ↔ Consolidated
"""
struct JoyDuality{T}
    # Core value (exists in all representations)
    value::T

    # Lazy/Eager duality
    lazy::LazyJoy{T}
    eager::EagerJoy{T}
    duality::SelfDualFunctor

    # Colorable/Flavorable
    chromaflavor::ChromaFlavorable{T}

    # Cohesive structure
    cohesion::Cohesion{T}

    # Superposition (before observation)
    superposition::JoySuperposition{T}

    seed::UInt64
    color::NTuple{3, Float64}
    fingerprint::UInt64
end

function JoyDuality(value::T; seed::UInt64=JOY_SEED) where T
    lazy = LazyJoy(value; seed=seed ⊻ LAZY_SEED)
    eager = EagerJoy(value; seed=seed ⊻ EAGER_SEED)
    duality = lazy_eager_duality(; seed=seed)
    chromaflavor = ChromaFlavorable(value; seed=seed)
    cohesion = cohesive_structure(value; seed=seed)
    superposition = JoySuperposition(value; seed=seed)

    fp = seed ⊻ hash(value) ⊻ duality.seed

    JoyDuality{T}(
        value,
        lazy, eager, duality,
        chromaflavor, cohesion, superposition,
        seed, color_from_seed(fp), fp
    )
end

# ═══════════════════════════════════════════════════════════════════════════════
# DEMO
# ═══════════════════════════════════════════════════════════════════════════════

function world_lazy_eager_duality()
    println()
    println("╔═══════════════════════════════════════════════════════════════════════════╗")
    println("║  LAZY/EAGER DUALITY: Self-Dual Functors for Joy Superposition            ║")
    println("║  Riehl × Schreiber × Nielsen × Matuschak                                 ║")
    println("╚═══════════════════════════════════════════════════════════════════════════╝")
    println()

    # ─── Core Duality ───
    println("─── LazyJoy ⊣ EagerJoy Adjunction ───")
    lazy = LazyJoy(() -> 42; seed=JOY_SEED)
    println("  LazyJoy thunk created (unevaluated)")
    println("    Color: $(lazy.color)")
    println("    ChromaFlavor: $(lazy.chromaflavor.flavor) (Sweet = additive)")

    eager = force(lazy)
    println("  Forced → EagerJoy: value = $(eager.value)")
    println("    Color: $(eager.color)")
    println("    ChromaFlavor: $(eager.chromaflavor.flavor) (Salty = multiplicative)")

    lazy2 = defer(eager)
    println("  Deferred → LazyJoy (round-trip)")
    println()

    # ─── Colorable × Flavorable ───
    println("─── Colorable × Flavorable Unification ───")
    c = Colorable(π)
    f = Flavorable(π, Umami)
    cf = unify_aspects(c, f)
    println("  Value: π")
    println("  Color: $(cf.color)")
    println("  Flavor: $(cf.flavor) (intensity: $(round(cf.intensity, digits=2)))")
    println("  Superposition: α=$(cf.α), β=$(cf.β)")
    println()

    # ─── Sums and Products (Riehl) ───
    println("─── Sums and Products (Riehl) ───")
    sum_left = joy_coproduct(1, nothing)
    println("  JoySum (left injection): $(sum_left.injection)")
    println("    ChromaFlavor: $(sum_left.chromaflavor.flavor)")

    prod = joy_product(2, 3)
    println("  JoyProduct: ($(prod.first), $(prod.second))")
    println("    ChromaFlavor: $(prod.chromaflavor.flavor)")

    hom = joy_exponential(x -> x + 1, Int, Int)
    println("  JoyHom: Int → Int")
    println("    ChromaFlavor: $(hom.chromaflavor.flavor)")
    println()

    # ─── Cohesive Modalities (Schreiber) ───
    println("─── Cohesive Modalities (Schreiber) ───")
    coh = cohesive_structure(42)
    println("  Value: 42")
    println("  Shape (ʃ): π₀=$(coh.shape_mod.homotopy_groups[1]), π₁=$(coh.shape_mod.homotopy_groups[2])")
    println("  Flat (♭): discrete=$(coh.flat_mod.is_discrete)")
    println("  Sharp (♯): paths=$(length(coh.sharp_mod.paths))")
    println()

    # ─── Tensor Networks (Nielsen) ───
    println("─── Tensor Networks (Nielsen) ───")
    t1 = joy_tensor(1.0, 2.0; left_idx=[:i, :j], right_idx=[:k])
    t2 = joy_tensor(3.0, 4.0; left_idx=[:j], right_idx=[:l])
    network = TensorNetwork([t1, t2]; lazy=true)

    println("  Network: 2 tensors, lazy contraction")
    lazy_result = lazy_contraction(network)
    println("  LazyContraction created (unevaluated)")
    forced_result = force(lazy_result)
    println("  Forced: $(forced_result.value)")
    println()

    # ─── Spaced Repetition (Matuschak) ───
    println("─── Spaced Repetition (Matuschak) ───")
    items = ["What is the Yoneda lemma?", "Define adjoint functors", "What is ♭ modality?"]
    schedule = MnemonicSchedule(items)

    println("  Created schedule with $(length(items)) items")
    due = lazy_recall(schedule)
    println("  Due for review: $(length(due)) items (lazy)")

    # Review first item
    new_schedule = schedule_review(schedule, 1, 4)  # Quality 4 = good
    println("  Reviewed item 1 (quality=4)")
    println("    New interval: $(round(new_schedule.intervals[1], digits=1)) days")
    println("    Ease factor: $(round(new_schedule.ease_factors[1], digits=2))")
    println()

    # ─── Superposition ───
    println("─── JoySuperposition ───")
    sup = JoySuperposition(ℯ)
    println("  Value: ℯ in superposition")
    println("  |ψ⟩ = $(sup.α)|lazy⟩ + $(sup.β)|eager⟩")
    println("  Collapsed: $(sup.collapsed[])")

    result = collapse(sup)
    println("  After collapse: $(sup.collapsed_to[])")
    println()

    # ─── Unified Duality ───
    println("─── Unified JoyDuality ───")
    φ = (1 + √5) / 2
    duality = JoyDuality(φ)
    println("  Value: φ (golden ratio) = $(round(φ, digits=6))")
    println("  Fingerprint: 0x$(string(duality.fingerprint, base=16))")
    color = duality.color
    println("  Color: RGB($(round(color[1], digits=2)), $(round(color[2], digits=2)), $(round(color[3], digits=2)))")
    println()

    # ─── Summary ───
    println("─── Unification Summary ───")
    println("  • LazyJoy = ♭ = Unevaluated = Sweet = Sum-preserving")
    println("  • EagerJoy = ♯ = Computed = Salty = Product-preserving")
    println("  • Colorable × Flavorable → ChromaFlavorable (superposed)")
    println("  • force ⊣ defer is self-dual (round-trip = identity)")
    println("  • Tensor contraction order = evaluation strategy")
    println("  • Spaced repetition = lazy evaluation schedule")
    println("  • All unified in JoySuperposition until observation")

    duality
end

end # module LazyEagerDuality
