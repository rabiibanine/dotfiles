# 0003. keyd Left-Alt layer for the laptop's broken keys

- **Status:** accepted
- **Date:** 2026-12-16 (recorded)

## Context
Some of the laptop's keys are physically broken (the ones that type Backspace,
Enter, `;` and `\`, inferred from the mapping; owner: confirm). New keycaps or a
keyboard aren't an option for now.

## Decision
keyd (`system/etc/keyd/default.conf`, copied to `/etc/keyd/`) adds mappings to
its predefined `[alt]` layer: Alt+m → Backspace, Alt+, → Enter,
Alt+. → `;`, Alt+/ → `\`. keyd works below the compositor, so the mappings work
everywhere, including the greeter and TTYs.

## Consequences
- Alt combos that aren't remapped still pass through (`Alt+Tab` → Noctalia's
  window switcher). Adding a mapping *takes over* that Alt combo in every app.
- Laptop only, installed by `install-laptop-extras.sh` (which also runs `keyd reload`).
- Alternative: xkb options in niri. Rejected because they only apply inside niri.
