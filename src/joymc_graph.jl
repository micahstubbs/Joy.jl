# JoyMC Graph Algorithms — chromatic graph algorithms with SPI
#
# Every algorithm returns a result carrying a `fingerprint::UInt64` that is a
# pure function of (seed, graph structure). Fingerprints are combined with XOR
# over per-vertex/per-edge contributions, so they are independent of traversal
# or execution order — the strong parallelism invariance (SPI) guarantee that
# the JoyMC CI verifies across parallel universes.

# splitmix64 — deterministic per-element hashing (no RNG state involved)
function _jmg_splitmix64(x::UInt64)
    x += 0x9e3779b97f4a7c15
    x = (x ⊻ (x >> 30)) * 0xbf58476d1ce4e5b9
    x = (x ⊻ (x >> 27)) * 0x94d049bb133111eb
    return x ⊻ (x >> 31)
end

_jmg_mix(a::UInt64, b::UInt64) = _jmg_splitmix64(a ⊻ _jmg_splitmix64(b))

"""
    ChromaticGraph

Directed graph with seed-derived chromatic identity. `vertex_colors[v]` and
`edge_colors[(u, v)]` are splitmix64 hashes of the seed and the incident
vertices, so two graphs built from the same seed and edge list are
chromatically identical.
"""
struct ChromaticGraph
    adj::Vector{Vector{Int}}
    seed::UInt64
    vertex_colors::Vector{UInt64}
    edge_colors::Dict{Tuple{Int,Int},UInt64}
    rng::SplittableRandom
end

"""
    joy_graph(edges; seed=JOY_SEED) -> ChromaticGraph

Build a [`ChromaticGraph`](@ref) from a list of `(u, v)` edge tuples.
Vertices are `1:n` where `n` is the largest endpoint mentioned.
"""
function joy_graph(edges::Vector{Tuple{Int,Int}}; seed::Integer=JOY_SEED)
    s = UInt64(seed)
    n = isempty(edges) ? 0 : maximum(max(u, v) for (u, v) in edges)
    adj = [Int[] for _ in 1:n]
    edge_colors = Dict{Tuple{Int,Int},UInt64}()
    for (u, v) in edges
        push!(adj[u], v)
        edge_colors[(u, v)] = _jmg_mix(_jmg_mix(s, UInt64(u)), UInt64(v))
    end
    foreach(sort!, adj)
    vertex_colors = [_jmg_mix(s, UInt64(v)) for v in 1:n]
    return ChromaticGraph(adj, s, vertex_colors, edge_colors, SplittableRandom(s))
end

"""
    vertex_color(G, v) -> UInt64

Chromatic identity of vertex `v`.
"""
vertex_color(G::ChromaticGraph, v::Integer) = G.vertex_colors[v]

"""
    edge_color(G, u, v) -> UInt64

Chromatic identity of edge `(u, v)`; derived from the seed if the edge was not
present at construction.
"""
edge_color(G::ChromaticGraph, u::Integer, v::Integer) =
    get(G.edge_colors, (Int(u), Int(v))) do
        _jmg_mix(_jmg_mix(G.seed, UInt64(u)), UInt64(v))
    end

# Deterministic edge weight in [1, 2), derived from the edge color.
_jmg_weight(G::ChromaticGraph, u::Int, v::Int) =
    1.0 + (edge_color(G, u, v) >> 11) * 2.0^-53

# Undirected neighbor lists (u—v whenever u→v or v→u exists).
function _jmg_undirected(G::ChromaticGraph)
    n = length(G.adj)
    nbrs = [Int[] for _ in 1:n]
    for u in 1:n, v in G.adj[u]
        push!(nbrs[u], v)
        push!(nbrs[v], u)
    end
    foreach(ns -> unique!(sort!(ns)), nbrs)
    return nbrs
end

"""
    joy_bfs!(G, src) -> (dist, order, fingerprint)

Breadth-first search from `src`. `dist[v]` is the hop count (-1 if
unreachable). The fingerprint XOR-combines each reachable vertex's color with
its distance, so it is independent of visit order.
"""
function joy_bfs!(G::ChromaticGraph, src::Integer)
    n = length(G.adj)
    dist = fill(-1, n)
    dist[src] = 0
    order = [Int(src)]
    queue = [Int(src)]
    while !isempty(queue)
        u = popfirst!(queue)
        for v in G.adj[u]
            if dist[v] == -1
                dist[v] = dist[u] + 1
                push!(order, v)
                push!(queue, v)
            end
        end
    end
    fp = UInt64(0)
    for v in 1:n
        dist[v] >= 0 && (fp ⊻= _jmg_mix(G.vertex_colors[v], UInt64(dist[v] + 1)))
    end
    return (dist = dist, order = order, fingerprint = fp)
end

"""
    joy_dfs!(G, src) -> (parent, order, fingerprint)

Depth-first search from `src`. The fingerprint XOR-combines each reached
vertex's color with its DFS-tree parent's color.
"""
function joy_dfs!(G::ChromaticGraph, src::Integer)
    n = length(G.adj)
    parent = zeros(Int, n)
    parent[src] = Int(src)
    order = Int[]
    stack = [Int(src)]
    while !isempty(stack)
        u = pop!(stack)
        push!(order, u)
        for v in Iterators.reverse(G.adj[u])
            if parent[v] == 0 && v != src
                parent[v] = u
                push!(stack, v)
            end
        end
    end
    fp = UInt64(0)
    for v in 1:n
        parent[v] != 0 && (fp ⊻= _jmg_mix(G.vertex_colors[v], G.vertex_colors[parent[v]]))
    end
    return (parent = parent, order = order, fingerprint = fp)
end

"""
    joy_dijkstra!(G, src) -> (dist, fingerprint)

Shortest paths from `src` with chromatic edge weights in [1, 2). The
fingerprint XOR-combines each reachable vertex's color with the bit pattern of
its distance.
"""
function joy_dijkstra!(G::ChromaticGraph, src::Integer)
    n = length(G.adj)
    dist = fill(Inf, n)
    dist[src] = 0.0
    done = falses(n)
    for _ in 1:n
        u, best = 0, Inf
        for v in 1:n
            !done[v] && dist[v] < best && ((u, best) = (v, dist[v]))
        end
        u == 0 && break
        done[u] = true
        for v in G.adj[u]
            d = dist[u] + _jmg_weight(G, u, v)
            d < dist[v] && (dist[v] = d)
        end
    end
    fp = UInt64(0)
    for v in 1:n
        isfinite(dist[v]) && (fp ⊻= _jmg_mix(G.vertex_colors[v], reinterpret(UInt64, dist[v])))
    end
    return (dist = dist, fingerprint = fp)
end

"""
    joy_scc!(G) -> (components, assignment, fingerprint)

Strongly connected components (Kosaraju). The fingerprint XOR-combines each
vertex's color with the color of its component's minimum vertex, so it is
independent of component discovery order.
"""
function joy_scc!(G::ChromaticGraph)
    n = length(G.adj)
    radj = [Int[] for _ in 1:n]
    for u in 1:n, v in G.adj[u]
        push!(radj[v], u)
    end
    finish = Int[]
    seen = falses(n)
    for s in 1:n
        seen[s] && continue
        stack = [(s, 1)]
        seen[s] = true
        while !isempty(stack)
            u, i = stack[end]
            if i <= length(G.adj[u])
                stack[end] = (u, i + 1)
                v = G.adj[u][i]
                if !seen[v]
                    seen[v] = true
                    push!(stack, (v, 1))
                end
            else
                pop!(stack)
                push!(finish, u)
            end
        end
    end
    assignment = zeros(Int, n)
    components = Vector{Int}[]
    for s in Iterators.reverse(finish)
        assignment[s] != 0 && continue
        comp = Int[]
        push!(components, comp)
        cid = length(components)
        stack = [s]
        assignment[s] = cid
        while !isempty(stack)
            u = pop!(stack)
            push!(comp, u)
            for v in radj[u]
                if assignment[v] == 0
                    assignment[v] = cid
                    push!(stack, v)
                end
            end
        end
        sort!(comp)
    end
    fp = UInt64(0)
    for comp in components, v in comp
        fp ⊻= _jmg_mix(G.vertex_colors[v], G.vertex_colors[comp[1]])
    end
    return (components = components, assignment = assignment, fingerprint = fp)
end

"""
    joy_mst_prim!(G) -> (edges, weight, fingerprint)

Minimum spanning forest (Prim, undirected view, chromatic weights). The
fingerprint XOR-combines the colors of the chosen edges' endpoints with the
edge color, symmetrized so edge direction does not matter.
"""
function joy_mst_prim!(G::ChromaticGraph)
    n = length(G.adj)
    nbrs = _jmg_undirected(G)
    uweight(u, v) = min(_jmg_weight(G, u, v), _jmg_weight(G, v, u))
    intree = falses(n)
    best = fill(Inf, n)
    bestedge = zeros(Int, n)
    edges = Tuple{Int,Int}[]
    total = 0.0
    for root in 1:n
        intree[root] && continue
        best[root] = 0.0
        while true
            u, bw = 0, Inf
            for v in 1:n
                !intree[v] && best[v] < bw && ((u, bw) = (v, best[v]))
            end
            u == 0 && break
            intree[u] = true
            if bestedge[u] != 0
                push!(edges, (min(bestedge[u], u), max(bestedge[u], u)))
                total += bw
            end
            for v in nbrs[u]
                if !intree[v]
                    w = uweight(u, v)
                    w < best[v] && (best[v] = w; bestedge[v] = u)
                end
            end
        end
    end
    sort!(edges)
    fp = UInt64(0)
    for (u, v) in edges
        ec = edge_color(G, u, v) ⊻ edge_color(G, v, u)
        fp ⊻= _jmg_mix(_jmg_mix(G.vertex_colors[u], G.vertex_colors[v]), ec)
    end
    return (edges = edges, weight = total, fingerprint = fp)
end

"""
    joy_corenums!(G) -> (corenums, fingerprint)

k-core numbers on the undirected view (peeling order). The fingerprint
XOR-combines each vertex's color with its core number.
"""
function joy_corenums!(G::ChromaticGraph)
    n = length(G.adj)
    nbrs = _jmg_undirected(G)
    deg = [length(nbrs[v]) for v in 1:n]
    core = zeros(Int, n)
    removed = falses(n)
    kmax = 0
    for _ in 1:n
        u, dmin = 0, typemax(Int)
        for v in 1:n
            !removed[v] && deg[v] < dmin && ((u, dmin) = (v, deg[v]))
        end
        u == 0 && break
        removed[u] = true
        kmax = max(kmax, dmin)
        core[u] = kmax
        for v in nbrs[u]
            removed[v] || (deg[v] -= 1)
        end
    end
    fp = UInt64(0)
    for v in 1:n
        fp ⊻= _jmg_mix(G.vertex_colors[v], UInt64(core[v] + 1))
    end
    return (corenums = core, fingerprint = fp)
end

"""
    verify_spi(G, algorithm) -> Bool

Run `algorithm(G)` twice and check the fingerprints agree — the basic SPI
(strong parallelism invariance) determinism check.
"""
verify_spi(G::ChromaticGraph, algorithm) =
    algorithm(G).fingerprint == algorithm(G).fingerprint

"""
    world_joymc_graph(; seed=JOY_SEED) -> NamedTuple

Demo world: build the canonical CI graph and report every algorithm's
fingerprint.
"""
function world_joymc_graph(; seed::Integer=JOY_SEED)
    G = joy_graph([
        (1, 2), (2, 3), (3, 4), (4, 1), (1, 3),
        (4, 5), (5, 6), (6, 4), (2, 5),
    ]; seed = seed)
    return (
        bfs = joy_bfs!(G, 1).fingerprint,
        dfs = joy_dfs!(G, 1).fingerprint,
        scc = joy_scc!(G).fingerprint,
        dijkstra = joy_dijkstra!(G, 1).fingerprint,
        mst = joy_mst_prim!(G).fingerprint,
        core = joy_corenums!(G).fingerprint,
    )
end
