# 0014. Desktop colors come from Noctalia's palette

- **Status:** accepted; starship/Neovim part superseded by [0016](0016-colorscheme-by-wallpaper-folder.md)
- **Date:** 2026-12-17

## Context
Catppuccin colors were copied by hand into starship, kitty and niri. niri's
focus ring was even off-palette (`#AFAFEF`). Two options: (A) let Noctalia's
built-in templates generate kitty/niri colors from its palette, or (B) keep
a repo palette file and generate configs from it ourselves.

## Decision
A. `noctalia/.config/noctalia/theme.toml` pins the palette (builtin
`Catppuccin`, dark = Mocha) and enables the `kitty` and `niri` templates.
They write `~/.config/kitty/themes/noctalia.conf` and
`~/.config/niri/noctalia.kdl`. Both configs include those files themselves
(kitty after `mocha.conf`, niri with `include optional=true` at the end), so
the templates never need to edit our files. The template scripts only append
the include when it's missing and write through symlinks.

Starship (`palettes.catppuccin_mocha`) and Neovim (`catppuccin`, mocha) keep
their own Catppuccin. It's the same palette, and Noctalia has no templates for them.

## Consequences
- Changing the desktop scheme is one command
  (`noctalia msg color-scheme-set builtin <Name>`). Starship and Neovim then
  need a manual change to match.
- Machines without Noctalia (WSL) still get Mocha via kitty's `mocha.conf`
  and niri's fallback colors.
- Verified 2026-12-17: the generated colors equal Catppuccin Mocha exactly
  (focus ring = mauve `#cba6f7`).
- Rejected B: more code to maintain, and it duplicates what Noctalia already does.
