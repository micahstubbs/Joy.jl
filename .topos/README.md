# joy - SPI Color Ecosystem

Splitmix64-based chromatic identity with Strong Parallelism Invariance.

## Quick Start

```bash
# Generate colors
bb joy 69 8

# Aperiodic hat tiling (Tatham)
bb joy hat 69 12
bb joy tdx 69 8      # FST transducer
bb joy wheel 69      # find cycles

# Peer discovery
bb joy drop 42       # UDP broadcast (airdrop joy.py)
bb joy ts 69         # tailscale mesh
bb joy 2tdx 69 0     # 2-transducer listener (polarity 0=MINUS)
bb joy peer 69       # MLX + exo (requires uv)
```

## Files

| File | Description |
|------|-------------|
| `joy` | Unified CLI (babashka) |
| `joy.py` | Airdrop-ready peer discovery |
| `joy_2tdx.py` | 2-transducer triadic interleave |
| `joy_ts.py` | Tailscale mesh discovery |
| `joy_exo_peer.py` | MLX + exo distributed |
| `joy_hat.bb` | Hat monotile coordinates |
| `joy_hat_tdx.bb` | Hat FST transducer |
| `joy_hat_wheel.bb` | Cycle finder |

## 2-TDX Triadic Protocol

```
Polarity  Symbol  Phases      Role
────────  ──────  ──────────  ──────────
MINUS     −       0,3,6...    Contraction
ERGODIC   _       1,4,7...    Afference
PLUS      +       2,5,8...    Expansion

Cycle: (−) → (_) → (+) → (−) → ...
```

## SPI Guarantee

Same seed → same colors, regardless of:
- Execution order
- Parallelism
- Machine

XOR fingerprint combines order-independently.

## Peers

```bash
# Machine A (listener)
python3 joy_2tdx.py 69 0

# Machine B (connect)
python3 joy_2tdx.py 42 1 <machine-a-ip>

# Machine C (connect)
python3 joy_2tdx.py 1337 2 <machine-a-ip>
```

Combined fingerprint verifies all contributions.
