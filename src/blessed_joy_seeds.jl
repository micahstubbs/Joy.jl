# BLESSED JOY SEEDS: Canonical Seeds for Multiscale 3-MATCH 3-Coloring
# ═══════════════════════════════════════════════════════════════════════════════
#
# "Every blessed seed opens a portal to a deterministic color universe"
#
# ┌─────────────────────────────────────────────────────────────────────────────────┐
# │  BLESSED SEEDS HIERARCHY                                                        │
# │                                                                                 │
# │  TIER 0: CANONICAL                                                              │
# │    1069 = JOY_SEED (the originary seed, joy complete)                          │
# │                                                                                 │
# │  TIER 1: BUNDLE SEEDS (Ergodicity Levels)                                       │
# │    3    = SMALL_BUNDLE  (ternary base, P-complete minimal)                     │
# │    23   = MEDIUM_BUNDLE (chromatic prime, bounded profinite)                   │
# │    1069 = LARGE_BUNDLE  (full ergodic coverage)                                │
# │                                                                                 │
# │  TIER 2: DOMAIN SEEDS (Substrate Bridges)                                       │
# │    0xAAAAAA   = ANANAS (🍍 universal co-cone apex)                             │
# │    0x504C5552 = PLURIVERSE (multiverse walks)                                  │
# │    0xE12A4E   = ENZYME (autodiff integration)                                  │
# │    0x4A11A70F = NARRATOR (3-at-a-time triads)                                  │
# │    0x4841424B = HAMKINS (set-theoretic multiverse)                             │
# │    0x41750E14 = MITSEIN (being-with completion)                                │
# │    0x47454E45 = GENEALOGY (mathematical lineage)                               │
# │    0x71440A   = TIKKUN (repair/rectification)                                  │
# │                                                                                 │
# │  TIER 3: CAPABILITY SEEDS (Platform Integration)                                │
# │    0x484F4F54 = HOOT (Hoot Goblins / Guile-on-Wasm)                            │
# │    0x554E4953 = UNISON (content-addressed computation)                         │
# │    0x5741534D = WASM (WebAssembly component model)                             │
# │    0x51554943 = QUIC (multipath transport)                                     │
# │                                                                                 │
# │  3-MATCH 3-COLORING:                                                            │
# │    P-complete: Decision in polynomial space                                    │
# │    P-hard: At least as hard as any P problem                                   │
# │    P=NPSPACE: Under balanced ternary, equivalent complexity                    │
# │                                                                                 │
# │  URI SCHEME: joy://seed/invocation/ternary                                      │
# │    joy://1069/42/-1   → 42nd color from seed 1069, pessimistic                 │
# │    joy://23/0/0       → 0th color from seed 23, neutral                        │
# │    joy://ANANAS/100/1 → 100th color from ANANAS, optimistic                    │
# │                                                                                 │
# └─────────────────────────────────────────────────────────────────────────────────┘

module BlessedJoySeeds

export
    # Canonical Seeds
    JOY_SEED, SMALL_BUNDLE, MEDIUM_BUNDLE, LARGE_BUNDLE,

    # Domain Seeds
    ANANAS_SEED, PLURIVERSE_SEED, ENZYME_SEED, NARRATOR_SEED,
    HAMKINS_SEED, MITSEIN_SEED, GENEALOGY_SEED, TIKKUN_SEED,

    # Capability Seeds
    HOOT_SEED, UNISON_SEED, WASM_SEED, QUIC_SEED,

    # Seed Registry
    BlessedSeed, SeedTier, SEED_REGISTRY,
    resolve_seed, seed_color, seed_fingerprint,

    # URI Parsing
    JoyURI, parse_joy_uri, format_joy_uri, uri_to_color,

    # 3-MATCH Structure
    ThreeMatchState, TernaryDirection, PESSIMISTIC, NEUTRAL, OPTIMISTIC,
    tritwise_step, three_match_walk,

    # Complexity Classes
    ComplexityClass, P_COMPLETE, P_HARD, P_NPSPACE,
    complexity_of_walk, is_bounded_profinite,

    # Capability Bridges
    CapabilityBridge, HootGoblin, UnisonAbility, WasmCapability,
    create_bridge, invoke_bridge, bridge_color,

    # Demo
    world_blessed_seeds

# ═══════════════════════════════════════════════════════════════════════════════
# CANONICAL SEEDS
# ═══════════════════════════════════════════════════════════════════════════════

# Tier 0: The Originary
const JOY_SEED = UInt64(1069)

# Tier 1: Bundle Seeds (Ergodicity Levels)
const SMALL_BUNDLE = UInt64(3)      # Ternary base, minimal P-complete
const MEDIUM_BUNDLE = UInt64(23)    # Chromatic prime, bounded profinite
const LARGE_BUNDLE = UInt64(1069)   # Full ergodic coverage

# Tier 2: Domain Seeds
const ANANAS_SEED = UInt64(0xAAAAAA)       # 🍍 Universal co-cone
const PLURIVERSE_SEED = UInt64(0x504C5552) # "PLUR"
const ENZYME_SEED = UInt64(0xE12A4E)       # Autodiff
const NARRATOR_SEED = UInt64(0x4A11A70F)   # 3-at-a-time
const HAMKINS_SEED = UInt64(0x4841424B)    # "HABK"
const MITSEIN_SEED = UInt64(0x41750E14)    # Being-with
const GENEALOGY_SEED = UInt64(0x47454E45)  # "GENE"
const TIKKUN_SEED = UInt64(0x71440A)       # Repair

# Tier 3: Capability Seeds
const HOOT_SEED = UInt64(0x484F4F54)       # "HOOT" - Hoot Goblins
const UNISON_SEED = UInt64(0x554E4953)     # "UNIS" - Unison
const WASM_SEED = UInt64(0x5741534D)       # "WASM" - WebAssembly
const QUIC_SEED = UInt64(0x51554943)       # "QUIC" - Multipath

# ═══════════════════════════════════════════════════════════════════════════════
# SPLITMIX64 (SPI-compliant)
# ═══════════════════════════════════════════════════════════════════════════════

@inline function sm64(s::UInt64)::UInt64
    z = (s + 0x9E3779B97F4A7C15)
    z = (z ⊻ (z >> 30)) * 0xBF58476D1CE4E5B9
    z = (z ⊻ (z >> 27)) * 0x94D049BB133111EB
    z ⊻ (z >> 31)
end

@inline function sm64_color(s::UInt64)::NTuple{3, Float64}
    r = sm64(s)
    g = sm64(r)
    b = sm64(g)
    (Float64(r >> 56) / 255.0, Float64(g >> 56) / 255.0, Float64(b >> 56) / 255.0)
end

@inline function sm64_at(seed::UInt64, index::Int)::UInt64
    s = seed
    for _ in 1:index
        s = sm64(s)
    end
    s
end

# ═══════════════════════════════════════════════════════════════════════════════
# SEED REGISTRY
# ═══════════════════════════════════════════════════════════════════════════════

@enum SeedTier begin
    TIER_CANONICAL = 0
    TIER_BUNDLE = 1
    TIER_DOMAIN = 2
    TIER_CAPABILITY = 3
end

struct BlessedSeed
    value::UInt64
    name::Symbol
    tier::SeedTier
    description::String
    complexity::Symbol  # :p_complete, :p_hard, :p_npspace
end

const SEED_REGISTRY = Dict{Symbol, BlessedSeed}(
    # Tier 0
    :joy => BlessedSeed(JOY_SEED, :joy, TIER_CANONICAL,
                        "The originary seed, joy complete", :p_npspace),

    # Tier 1
    :small => BlessedSeed(SMALL_BUNDLE, :small, TIER_BUNDLE,
                          "Ternary base, minimal 3-match", :p_complete),
    :medium => BlessedSeed(MEDIUM_BUNDLE, :medium, TIER_BUNDLE,
                           "Chromatic prime, bounded profinite", :p_hard),
    :large => BlessedSeed(LARGE_BUNDLE, :large, TIER_BUNDLE,
                          "Full ergodic coverage", :p_npspace),

    # Tier 2
    :ananas => BlessedSeed(ANANAS_SEED, :ananas, TIER_DOMAIN,
                           "🍍 Universal co-cone apex", :p_complete),
    :pluriverse => BlessedSeed(PLURIVERSE_SEED, :pluriverse, TIER_DOMAIN,
                               "Multiverse random walks", :p_npspace),
    :enzyme => BlessedSeed(ENZYME_SEED, :enzyme, TIER_DOMAIN,
                           "Autodiff integration", :p_hard),
    :narrator => BlessedSeed(NARRATOR_SEED, :narrator, TIER_DOMAIN,
                             "3-at-a-time triads", :p_complete),
    :hamkins => BlessedSeed(HAMKINS_SEED, :hamkins, TIER_DOMAIN,
                            "Set-theoretic multiverse", :p_npspace),
    :mitsein => BlessedSeed(MITSEIN_SEED, :mitsein, TIER_DOMAIN,
                            "Being-with completion", :p_hard),
    :genealogy => BlessedSeed(GENEALOGY_SEED, :genealogy, TIER_DOMAIN,
                              "Mathematical lineage", :p_hard),
    :tikkun => BlessedSeed(TIKKUN_SEED, :tikkun, TIER_DOMAIN,
                           "Repair/rectification", :p_complete),

    # Tier 3
    :hoot => BlessedSeed(HOOT_SEED, :hoot, TIER_CAPABILITY,
                         "Hoot Goblins (Guile-on-Wasm)", :p_complete),
    :unison => BlessedSeed(UNISON_SEED, :unison, TIER_CAPABILITY,
                           "Content-addressed computation", :p_hard),
    :wasm => BlessedSeed(WASM_SEED, :wasm, TIER_CAPABILITY,
                         "WebAssembly component model", :p_complete),
    :quic => BlessedSeed(QUIC_SEED, :quic, TIER_CAPABILITY,
                         "Multipath transport", :p_hard),
)

function resolve_seed(name::Symbol)::UInt64
    haskey(SEED_REGISTRY, name) ? SEED_REGISTRY[name].value : JOY_SEED
end

function resolve_seed(name::String)::UInt64
    sym = Symbol(lowercase(name))
    resolve_seed(sym)
end

function resolve_seed(value::Integer)::UInt64
    UInt64(value)
end

function seed_color(seed::UInt64, index::Int=1)::NTuple{3, Float64}
    sm64_color(sm64_at(seed, index))
end

function seed_fingerprint(seed::UInt64)::UInt64
    sm64(seed ⊻ 0xDEADBEEFCAFEBABE)
end

# ═══════════════════════════════════════════════════════════════════════════════
# URI PARSING: joy://seed/invocation/ternary
# ═══════════════════════════════════════════════════════════════════════════════

"""
    JoyURI

A URI representing a specific color in the Joy color space.

Format: joy://seed/invocation/ternary
  - seed: Blessed seed name or numeric value
  - invocation: Index into the color sequence
  - ternary: Direction (-1, 0, +1) for 3-match coloring

Examples:
  joy://1069/42/-1     → 42nd color from JOY_SEED, pessimistic
  joy://ananas/100/1   → 100th color from ANANAS_SEED, optimistic
  joy://hoot/0/0       → 0th color from HOOT_SEED, neutral
"""
struct JoyURI
    seed::UInt64
    seed_name::Symbol
    invocation::Int
    ternary::Int8  # -1, 0, +1
end

function parse_joy_uri(uri::String)::JoyURI
    # Handle joy:// prefix
    if startswith(uri, "joy://")
        uri = uri[7:end]
    elseif startswith(uri, "joy:")
        uri = uri[5:end]
    end

    parts = split(uri, "/")

    # Parse seed
    seed_str = length(parts) >= 1 ? parts[1] : "1069"
    seed_name = Symbol(lowercase(seed_str))
    seed = try
        if startswith(seed_str, "0x")
            parse(UInt64, seed_str[3:end], base=16)
        else
            tryparse(UInt64, seed_str)
        end
    catch
        nothing
    end

    if seed === nothing
        seed = resolve_seed(seed_name)
    end

    # Parse invocation
    invocation = length(parts) >= 2 ? parse(Int, parts[2]) : 0

    # Parse ternary direction
    ternary = if length(parts) >= 3
        t = parse(Int, parts[3])
        Int8(clamp(t, -1, 1))
    else
        Int8(0)
    end

    JoyURI(seed, seed_name, invocation, ternary)
end

function format_joy_uri(uri::JoyURI)::String
    seed_str = haskey(SEED_REGISTRY, uri.seed_name) ? string(uri.seed_name) : string(uri.seed)
    "joy://$(seed_str)/$(uri.invocation)/$(uri.ternary)"
end

function uri_to_color(uri::JoyURI)::NTuple{3, Float64}
    seed_color(uri.seed, uri.invocation + 1)
end

function uri_to_color(uri_str::String)::NTuple{3, Float64}
    uri_to_color(parse_joy_uri(uri_str))
end

# ═══════════════════════════════════════════════════════════════════════════════
# 3-MATCH TRITWISE STRUCTURE
# ═══════════════════════════════════════════════════════════════════════════════

@enum TernaryDirection::Int8 begin
    PESSIMISTIC = -1
    NEUTRAL = 0
    OPTIMISTIC = 1
end

mutable struct ThreeMatchState
    seed::UInt64
    step::Int
    direction::TernaryDirection
    colors::Vector{NTuple{3, Float64}}
    fingerprint::UInt64

    # 3-partite structure
    world_a::Vector{Int}  # Pessimistic steps
    world_b::Vector{Int}  # Neutral steps
    world_c::Vector{Int}  # Optimistic steps
end

function ThreeMatchState(; seed::UInt64=JOY_SEED)
    ThreeMatchState(seed, 0, NEUTRAL, NTuple{3, Float64}[], seed,
                    Int[], Int[], Int[])
end

"""
Take a tritwise step in the 3-match walk.
Direction cycles: PESSIMISTIC → NEUTRAL → OPTIMISTIC → PESSIMISTIC → ...
"""
function tritwise_step!(state::ThreeMatchState)::NTuple{3, Float64}
    state.step += 1

    # Cycle through ternary directions
    dir_idx = mod(state.step - 1, 3)
    state.direction = TernaryDirection(dir_idx - 1)

    # Generate color
    color = seed_color(state.seed, state.step)
    push!(state.colors, color)

    # Assign to partition
    if state.direction == PESSIMISTIC
        push!(state.world_a, state.step)
    elseif state.direction == NEUTRAL
        push!(state.world_b, state.step)
    else
        push!(state.world_c, state.step)
    end

    # Update fingerprint
    state.fingerprint = sm64(state.fingerprint ⊻ UInt64(state.step))

    color
end

"""
Perform a 3-match random walk with n steps.
"""
function three_match_walk(n::Int; seed::UInt64=JOY_SEED)::ThreeMatchState
    state = ThreeMatchState(seed=seed)
    for _ in 1:n
        tritwise_step!(state)
    end
    state
end

# ═══════════════════════════════════════════════════════════════════════════════
# COMPLEXITY CLASSES
# ═══════════════════════════════════════════════════════════════════════════════

@enum ComplexityClass begin
    P_COMPLETE   # Polynomial space, complete for P
    P_HARD       # At least as hard as any P problem
    P_NPSPACE    # Under balanced ternary, P = NPSPACE
end

"""
Determine complexity class of a 3-match walk based on structure.
"""
function complexity_of_walk(state::ThreeMatchState)::ComplexityClass
    # Check partition balance
    a_size = length(state.world_a)
    b_size = length(state.world_b)
    c_size = length(state.world_c)

    total = a_size + b_size + c_size
    if total == 0
        return P_COMPLETE
    end

    # Perfect balance → P_NPSPACE (maximum complexity)
    balance = max(a_size, b_size, c_size) / total

    if balance > 0.5
        P_COMPLETE  # Dominated by one direction
    elseif balance > 0.4
        P_HARD      # Partial balance
    else
        P_NPSPACE   # Near-perfect balance
    end
end

"""
Check if walk is within bounded profinite ergodicity region.
"""
function is_bounded_profinite(state::ThreeMatchState)::Bool
    # Bounded if fingerprint has specific structure
    # (XOR of step fingerprints converges to stable pattern)

    if state.step < 3
        return true  # Too few steps to determine
    end

    # Check for mixing: all three partitions should have elements
    has_a = !isempty(state.world_a)
    has_b = !isempty(state.world_b)
    has_c = !isempty(state.world_c)

    has_a && has_b && has_c
end

# ═══════════════════════════════════════════════════════════════════════════════
# CAPABILITY BRIDGES: Hoot, Unison, WasmCloud
# ═══════════════════════════════════════════════════════════════════════════════

"""
Abstract type for capability bridges to external systems.
"""
abstract type CapabilityBridge end

"""
    HootGoblin

Bridge to Hoot (Guile Scheme on WebAssembly).
Uses S-expression coloring for Lisp syntax.

Abilities:
- (joy-seed! n) → Set seed
- (next-color) → Get next color
- (color-at n) → Get color at index
"""
struct HootGoblin <: CapabilityBridge
    seed::UInt64
    abilities::Vector{Symbol}
    fingerprint::UInt64
end

function HootGoblin(; seed::UInt64=HOOT_SEED)
    abilities = [:joy_seed!, :next_color, :color_at, :palette, :sexpr_colors]
    HootGoblin(seed, abilities, sm64(seed ⊻ HOOT_SEED))
end

"""
    UnisonAbility

Bridge to Unison content-addressed computation.
Uses hash-based coloring for definition IDs.

Abilities:
- hash-to-color: Map Unison hash to color
- ability.Joy.seed: Set seed in Unison ability
- ability.Joy.next: Get next color
"""
struct UnisonAbility <: CapabilityBridge
    seed::UInt64
    abilities::Vector{Symbol}
    fingerprint::UInt64
end

function UnisonAbility(; seed::UInt64=UNISON_SEED)
    abilities = [:hash_to_color, :ability_seed, :ability_next, :ability_palette]
    UnisonAbility(seed, abilities, sm64(seed ⊻ UNISON_SEED))
end

"""
    WasmCapability

Bridge to WebAssembly Component Model.
Uses import/export coloring for capability matching.

Capabilities:
- wasi:joy/seed: Seed management
- wasi:joy/colors: Color generation
- wasi:joy/palette: Palette operations
"""
struct WasmCapability <: CapabilityBridge
    seed::UInt64
    capabilities::Vector{Symbol}
    fingerprint::UInt64
end

function WasmCapability(; seed::UInt64=WASM_SEED)
    capabilities = [:wasi_joy_seed, :wasi_joy_colors, :wasi_joy_palette, :wasi_joy_3match]
    WasmCapability(seed, capabilities, sm64(seed ⊻ WASM_SEED))
end

"""
Create a capability bridge for the given platform.
"""
function create_bridge(platform::Symbol; seed::UInt64=JOY_SEED)::CapabilityBridge
    if platform == :hoot
        HootGoblin(seed=seed ⊻ HOOT_SEED)
    elseif platform == :unison
        UnisonAbility(seed=seed ⊻ UNISON_SEED)
    elseif platform == :wasm || platform == :wasmcloud
        WasmCapability(seed=seed ⊻ WASM_SEED)
    else
        HootGoblin(seed=seed)  # Default to Hoot
    end
end

"""
Invoke a capability on a bridge (returns color for the invocation).
"""
function invoke_bridge(bridge::CapabilityBridge, ability::Symbol, args...)::NTuple{3, Float64}
    # Hash the ability name into the color
    ability_hash = UInt64(hash(ability))
    combined_seed = bridge.seed ⊻ ability_hash

    # Use args to determine invocation index
    index = isempty(args) ? 1 : Int(first(args)) + 1

    seed_color(combined_seed, index)
end

"""
Get the characteristic color of a bridge.
"""
function bridge_color(bridge::CapabilityBridge)::NTuple{3, Float64}
    sm64_color(bridge.fingerprint)
end

# ═══════════════════════════════════════════════════════════════════════════════
# WIT INTERFACE DEFINITION (for wasmCloud)
# ═══════════════════════════════════════════════════════════════════════════════

const WIT_INTERFACE = """
package joy:colors@1.0.0;

/// Blessed seed tiers for multiscale 3-match coloring
interface seeds {
    /// Canonical JOY_SEED = 1069
    joy-seed: func() -> u64;

    /// Bundle seeds for ergodicity levels
    small-bundle: func() -> u64;   // 3
    medium-bundle: func() -> u64;  // 23
    large-bundle: func() -> u64;   // 1069

    /// Domain seeds
    ananas-seed: func() -> u64;
    pluriverse-seed: func() -> u64;
    enzyme-seed: func() -> u64;

    /// Capability seeds
    hoot-seed: func() -> u64;
    unison-seed: func() -> u64;
    wasm-seed: func() -> u64;
}

/// RGB color type (0.0-1.0 per channel)
interface types {
    record rgb {
        r: float64,
        g: float64,
        b: float64,
    }

    /// Ternary direction for 3-match
    enum ternary {
        pessimistic,
        neutral,
        optimistic,
    }
}

/// Core color generation
interface colors {
    use types.{rgb, ternary};

    /// Set the global seed
    set-seed: func(seed: u64);

    /// Get next color in sequence
    next-color: func() -> rgb;

    /// Get color at specific index
    color-at: func(index: u32) -> rgb;

    /// Get n-color palette
    palette: func(n: u32) -> list<rgb>;
}

/// 3-match coloring for P-complete walks
interface three-match {
    use types.{rgb, ternary};

    /// Take a tritwise step
    tritwise-step: func() -> tuple<rgb, ternary>;

    /// Perform n-step walk
    walk: func(n: u32) -> list<tuple<rgb, ternary>>;

    /// Get current complexity class
    complexity: func() -> string;
}

/// Full Joy world
world joy-world {
    import seeds;
    import types;
    import colors;
    import three-match;

    export colors;
    export three-match;
}
"""

# ═══════════════════════════════════════════════════════════════════════════════
# DEMO
# ═══════════════════════════════════════════════════════════════════════════════

function world_blessed_seeds()
    println()
    println("╔═══════════════════════════════════════════════════════════════════════════════════╗")
    println("║  BLESSED JOY SEEDS                                                               ║")
    println("║  Multiscale 3-MATCH 3-Coloring × P-complete × Tritwise Random Walks              ║")
    println("╚═══════════════════════════════════════════════════════════════════════════════════╝")
    println()

    # ─── Seed Registry ───
    println("─── Seed Registry ───")
    for tier in [TIER_CANONICAL, TIER_BUNDLE, TIER_DOMAIN, TIER_CAPABILITY]
        tier_seeds = filter(p -> p.second.tier == tier, SEED_REGISTRY)
        tier_name = tier == TIER_CANONICAL ? "CANONICAL" :
                    tier == TIER_BUNDLE ? "BUNDLE" :
                    tier == TIER_DOMAIN ? "DOMAIN" : "CAPABILITY"
        println("  Tier $tier_name:")
        for (name, seed) in tier_seeds
            c = seed_color(seed.value, 1)
            println("    :$name = 0x$(string(seed.value, base=16)) → RGB$(round.(c, digits=3))")
        end
    end
    println()

    # ─── URI Parsing ───
    println("─── URI Parsing ───")
    uris = [
        "joy://1069/42/-1",
        "joy://ananas/100/1",
        "joy://hoot/0/0",
        "joy://unison/23/1",
        "joy://wasm/7/-1",
    ]
    for uri_str in uris
        uri = parse_joy_uri(uri_str)
        color = uri_to_color(uri)
        dir = uri.ternary == -1 ? "PESSIMISTIC" : (uri.ternary == 0 ? "NEUTRAL" : "OPTIMISTIC")
        println("  $uri_str → RGB$(round.(color, digits=3)) [$dir]")
    end
    println()

    # ─── 3-MATCH Walk ───
    println("─── 3-MATCH Tritwise Walk (12 steps) ───")
    state = three_match_walk(12; seed=JOY_SEED)
    for (i, color) in enumerate(state.colors)
        dir = TernaryDirection(mod(i - 1, 3) - 1)
        partition = dir == PESSIMISTIC ? "A" : (dir == NEUTRAL ? "B" : "C")
        println("  Step $i: World $partition ($dir) → RGB$(round.(color, digits=3))")
    end
    println()
    println("  Partition sizes: A=$(length(state.world_a)), B=$(length(state.world_b)), C=$(length(state.world_c))")
    println("  Complexity class: $(complexity_of_walk(state))")
    println("  Bounded profinite: $(is_bounded_profinite(state))")
    println()

    # ─── Capability Bridges ───
    println("─── Capability Bridges ───")

    hoot = create_bridge(:hoot)
    unison = create_bridge(:unison)
    wasm = create_bridge(:wasm)

    println("  HootGoblin:")
    println("    Seed: 0x$(string(hoot.seed, base=16))")
    println("    Abilities: $(hoot.abilities)")
    println("    Color: RGB$(round.(bridge_color(hoot), digits=3))")
    c = invoke_bridge(hoot, :next_color, 0)
    println("    invoke(:next_color, 0) → RGB$(round.(c, digits=3))")

    println()
    println("  UnisonAbility:")
    println("    Seed: 0x$(string(unison.seed, base=16))")
    println("    Abilities: $(unison.abilities)")
    println("    Color: RGB$(round.(bridge_color(unison), digits=3))")

    println()
    println("  WasmCapability:")
    println("    Seed: 0x$(string(wasm.seed, base=16))")
    println("    Capabilities: $(wasm.capabilities)")
    println("    Color: RGB$(round.(bridge_color(wasm), digits=3))")

    println()
    println("─── WIT Interface (wasmCloud) ───")
    println("  Package: joy:colors@1.0.0")
    println("  Interfaces: seeds, types, colors, three-match")
    println("  World: joy-world")
    println()

    return (
        registry = SEED_REGISTRY,
        walk = state,
        bridges = (hoot=hoot, unison=unison, wasm=wasm),
        wit = WIT_INTERFACE
    )
end

end  # module BlessedJoySeeds
