# 0011. niri: per-machine settings via an include

- **Status:** accepted
- **Date:** 2026-12-17

## Context
`config.kdl` hard-coded the VM's `output "Virtual-1"` block. The laptop
(`eDP-1`, scale 1.25) couldn't get its own display settings without editing
the shared file.

## Decision
`config.kdl` ends with `include optional=true "machine.kdl"`. The repo holds
`niri/.config/niri/machines/{vm,laptop,desktop}.kdl`. `install-gui.sh` links
`~/.config/niri/machine.kdl` to the file for `machine_kind` (from `lib.sh`).
`optional=true` means a missing link is just a warning, never a broken config.
`scripts/check.sh` validates `config.kdl` with each machine file.

## Consequences
- Display or other per-machine niri settings go in `machines/<kind>.kdl`, never
  in `config.kdl`.
- The include comes last, so a machine file can override anything above it.
- `config.kdl` was also cut down to its real settings (343 → ~200 lines).
  The full option reference is the niri wiki.
