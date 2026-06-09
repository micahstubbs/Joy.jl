#!/usr/bin/env bash
set -euo pipefail

test -f Project.toml
grep -q '^name = "Joy"$' Project.toml

test -f src/Joy.jl
test ! -f src/Gay.jl
grep -q '^module Joy$' src/Joy.jl
grep -q '^using Joy$' test/runtests.jl

! rg -n '\bGay\b' Project.toml src/Joy.jl test/runtests.jl docs/make.jl README.md AGENTS.md
! rg -n '\bgay\b' Project.toml README.md AGENTS.md docs/make.jl bin
! rg -n '\bGAY\b' Project.toml README.md AGENTS.md docs/make.jl
