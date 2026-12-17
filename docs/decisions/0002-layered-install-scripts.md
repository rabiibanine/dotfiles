# 0002. Layered install scripts: base → gui → machine extras

- **Status:** accepted; "no single entry point" superseded by [0013](0013-install-entry-point.md)
- **Date:** 2026-12-16 (recorded)

## Context
WSL, a VMware VM and a laptop share most of the setup, but WSL has no display
and the VM and laptop each need different hardware quirks.

## Decision
- `install-base.sh`: every machine. Shell, editor, mise, stows base packages,
  clones the repo if missing.
- `install-gui.sh`: VM and laptop. niri, Noctalia, greetd, kitty, fonts, audio,
  yay. Refuses to run on WSL.
- `install-vm-extras.sh` / `install-laptop-extras.sh`: only what that machine needs.
- `install-docker.sh`: optional on any machine.

Every script is idempotent, and re-running one must not undo another (that's
why greetd's VM variant is chosen inside `install-gui.sh`, see 0004).

## Consequences
New packages need a deliberate home. If WSL wouldn't want it, it doesn't go in
base. There's no single "install everything" entry point on purpose.
