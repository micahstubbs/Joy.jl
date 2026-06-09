# joymc Roadmap

> gaimc → joymc: Chromatic graph algorithms with SPI

## Phase 1: Core Algorithms (v0.1.0)

Port all gaimc algorithms with chromatic identity:

| gaimc | joymc | Chromatic Extension | Status |
|-------|-------|---------------------|--------|
| `bfs.m` | `joy_bfs!` | Color per level | ✅ |
| `dfs.m` | `joy_dfs!` | Color per discovery time | ✅ |
| `dijkstra.m` | `joy_dijkstra!` | Color per distance class | ✅ |
| `mst_prim.m` | `joy_mst_prim!` | Color per tree edge | ✅ |
| `scomponents.m` | `joy_scomponents!` | Color per SCC | ✅ |
| `bipartite_matching.m` | `joy_bipartite_matching!` | Color per match pair | 🔲 |
| `corenums.m` | `joy_corenums!` | Color per k-core | ✅ |

**Deliverable**: All algorithms return `(result, fingerprint::UInt64)`

## Phase 2: Fork Specialization (v0.2.0)

### 🔋 Plurigrid
- `joy_power_flow!` - DC power flow with iteration colors ✅
- `joy_grid_partition!` - Parallel decomposition ✅
- `joy_optimal_power_flow!` - OPF with chromatic constraints
- `joy_contingency_analysis!` - N-1 security with colored scenarios

### 🔬 TeglonLabs
- `joy_cech_cohomology!` - H⁰, H¹ with colored classes ✅
- `joy_local_to_global!` - Gluing certification ✅
- `joy_sheaf_decidability!` - Linear-time decision via bounded width
- `joy_grothendieck_topology!` - Adhesive category covers

### ⏱️ Tritwies
- `joy_narrative_bfs!` - Spatiotemporal BFS ✅
- `joy_interval_sheaf!` - Sheaf on time intervals ✅
- `joy_snapshot_compose!` - Narrative composition ✅
- `joy_persistence!` - Persistent homology with chromatic barcodes

### 🌲 bmorphism
- `joy_tree_width!` - Width via minimum-degree ✅
- `joy_triangulate!` - Chordal completion ✅
- `joy_spined_functor!` - Triangulation functor
- `joy_structured_decomposition!` - Abstract decomposition

## Phase 3: Unification (v0.3.0)

Cross-fork composition:

```
Energy Grid (Plurigrid)
    │
    ├─── Temporal Evolution (Tritwies)
    │         │
    │         └─── Sheaf Certification (TeglonLabs)
    │                   │
    └───────────────────┴─── Categorical Structure (bmorphism)
```

- `JoyComposedAlgorithm` - Pipeline multiple fork algorithms
- `verify_composed_spi` - End-to-end fingerprint verification
- Full Bumpus paper implementations

## Dependencies

```toml
[deps]
Joy = {url = "https://github.com/bmorphism/Joy.jl"}
Graphs = "86223c79-..."
KernelAbstractions = "63c18a36-..."
```

## Bumpus Papers Implemented

| Paper | Fork | Status |
|-------|------|--------|
| Spined categories (EJC 2023) | bmorphism | 🔲 |
| Compositional Algorithms (2023) | TeglonLabs | 🔲 |
| Time-varying Data (2024) | Tritwies | 🔲 |
| Open Petri Nets (2024) | Plurigrid | 🔲 |

## GitHub Tracking

```bash
# Setup
./scripts/setup_github.sh bmorphism/joymc

# View progress
gh issue list --repo bmorphism/joymc --milestone v0.1.0-core
gh project view 1 --owner bmorphism
```
