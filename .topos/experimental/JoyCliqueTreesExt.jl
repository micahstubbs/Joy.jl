module JoyCliqueTreesExt

using Joy
using CliqueTrees

function __init__()
    # Register CliqueTrees backend with the parallel color scheduler
    Joy._register_cliquetrees_backend!(
        tree_decomposition,
        treewidth
    )
end

end # module
