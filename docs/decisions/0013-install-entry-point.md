# 0013. One install entry point on top of the layers

- **Status:** accepted
- **Date:** 2026-12-17

## Context
0002 left choosing and ordering the layers to the person running them. The
machine kind is detectable, so that step was manual for no reason.

## Decision
`scripts/install.sh [wsl|vm|laptop|desktop] [--docker] [--yes]` detects the
kind (`machine_kind`), prints the layers it will run, asks, then runs them in
order. A kind given as an argument overrides detection. The layer scripts
are unchanged and still runnable alone. `install.sh` only sequences them.

## Consequences
A fresh machine is: run `install-base.sh` standalone (clones the repo), then
`scripts/install.sh`. New machine kinds need a case in `install.sh`, a
`machines/<kind>.kdl` for niri, and maybe an extras script.
