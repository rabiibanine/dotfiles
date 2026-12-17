# 0003. keyd Left-Alt layer for the laptop's broken keys

- **Status:** accepted
- **Date:** 2026-12-16 (recorded)

## Context
These laptop keys are physically broken (confirmed by the owner 2026-12-17):
Backspace, Enter, the arrow keys, `'`, `\` and `;`. New keycaps or a
keyboard aren't an option for now.

## Decision
keyd (`system/etc/keyd/default.conf`, copied to `/etc/keyd/`) adds mappings to
its predefined `[alt]` layer: Alt+m → Backspace, Alt+, → Enter,
Alt+. → `;`, Alt+/ → `\`. keyd works below the compositor, so the mappings work
everywhere, including the greeter and TTYs. Other modifiers still apply, so
Shift+Alt+, is Shift+Enter, Shift+Alt+. is `:`, and Shift+Alt+/ is `|`. The
owner reports this works well.

Added 2026-12-17: Alt+h/j/k/l → Left/Down/Up/Right (vim-style). With Shift
held they select text, and with Ctrl they jump by word. `'` has no stand-in on
purpose; the owner doesn't need one.

## Consequences
- Alt combos that aren't remapped still pass through (`Alt+Tab` → Noctalia's
  window switcher). Adding a mapping *takes over* that Alt combo in every app.
- Laptop only, installed by `install-laptop-extras.sh` (which also runs `keyd reload`).
- Alt+h/j/k/l are no longer free for apps. Nothing in this repo used them;
  zsh loses its built-in Alt+h (run-help) and Alt+l (lowercase word).
- Alternative: xkb options in niri. Rejected because they only apply inside niri.
