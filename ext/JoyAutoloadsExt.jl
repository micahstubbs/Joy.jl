# BasicAutoloads + Chairmarks extension for Joy.jl
# Enables "type this, run that" REPL convenience

module JoyAutoloadsExt

using Joy
using BasicAutoloads: register_autoloads
using Chairmarks

function __init__()
    register_autoloads([
        # Chairmarks.jl for fast benchmarking (100x faster than BenchmarkTools)
        "@b" => :(using Chairmarks),
        "@be" => :(using Chairmarks),
        "@btime" => :(using Chairmarks),

        # Joy.jl color generation - auto-import when typed
        "joy_next" => :(using Joy: joy_next, joy_at, joy_palette, joy_seed!, JOY_SEED),
        "joy_at" => :(using Joy: joy_next, joy_at, joy_palette, joy_seed!),
        "joy_palette" => :(using Joy: joy_next, joy_at, joy_palette, next_palette),

        # O(1) hash color generation
        "hash_color" => :(using Joy: hash_color, splitmix64, xor_fingerprint, JOY_SEED),
        "splitmix64" => :(using Joy: hash_color, splitmix64),

        # KernelAbstractions GPU/parallel
        "ka_colors!" => :(using Joy: ka_colors!, ka_color_sums, ka_parallel_hash, set_backend!, get_backend),
        "ka_color_sums" => :(using Joy: ka_colors!, ka_color_sums, ka_parallel_hash),

        # Pride flags and display
        "pride_flag" => :(using Joy: pride_flag, rainbow, show_colors, show_palette),
        "rainbow" => :(using Joy: rainbow, pride_flag, show_colors),
        "show_colors" => :(using Joy: show_colors, show_palette),

        # Energy measurement
        "measure_energy" => :(using Joy: measure_energy, EnergyMeasurement, with_energy_measurement),
        "EnergyMeasurement" => :(using Joy: EnergyMeasurement, measure_energy),

        # Mortal/Immortal lifetimes
        "MortalComputation" => :(using Joy: MortalComputation, ImmortalComputation, mortal_step!, immortal_epoch!, harvest, ascend),
        "ImmortalComputation" => :(using Joy: MortalComputation, ImmortalComputation, mortal_step!, immortal_epoch!),

        # Interleaved streams for checkerboard/XOR decomposition
        "JoyInterleaver" => :(using Joy: JoyInterleaver, joy_interleave, joy_sublattice, joy_xor_color),
        "joy_interleave" => :(using Joy: JoyInterleaver, joy_interleave, joy_sublattice),

        # S-expression coloring
        "JoySexpr" => :(using Joy: JoySexpr, joy_magnetized_sexpr, joy_render_sexpr, joy_sexpr_colors),
        "joy_sexpr_colors" => :(using Joy: joy_sexpr_colors, joy_magnetized_sexpr, joy_render_sexpr),

        # Color spaces
        "SRGB" => :(using Joy: SRGB, DisplayP3, Rec2020, ColorSpace),
        "DisplayP3" => :(using Joy: SRGB, DisplayP3, Rec2020),
        "Rec2020" => :(using Joy: SRGB, DisplayP3, Rec2020),

        # LispSyntax for S-expressions
        "lisp" => :(using LispSyntax),
        "@lisp_str" => :(using LispSyntax),

        # Enzyme autodiff (if integrated)
        "joy_autodiff" => :(using Joy: joy_autodiff, joy_gradient_color, EnzymeBinding),
    ])

    @info "Joy.jl autoloads active! Type any Joy.jl function to auto-import."
    @info "  Examples: hash_color, @b, joy_next, ka_colors!, measure_energy"
end

end # module
