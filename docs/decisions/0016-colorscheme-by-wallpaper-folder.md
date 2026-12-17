# 0016. The wallpaper's folder picks the colorscheme for everything

- **Status:** accepted; greeter part superseded by [0018](0018-passwordless-greeter-sync.md)
- **Date:** 2026-12-17

## Context
`wallpapers/` has one folder per colorscheme (`mocha/`, `gruvbox/`). The
owner wanted picking a wallpaper from a folder to switch the *whole system*
to that scheme. 0014 only covered kitty and niri; starship and Neovim were
hard-coded to Catppuccin. Noctalia's per-wallpaper `[[wallpaper.favorite]]`
palettes work per file, not per folder, so every new wallpaper would need its
own entry.

## Decision
Noctalia's palette is the single source of truth, and the folder name selects it.

- **Registry:** `wallpapers/<scheme>/scheme.conf` (`NOCTALIA_PALETTE`,
  `THEME_MODE`, `NVIM_COLORSCHEME`). The folder name is the scheme name.
  Noctalia ignores the file in its picker (verified).
- **Trigger:** `noctalia/.config/noctalia/hooks.toml`.
  `wallpaper_changed` → `theme hook-wallpaper`: if the wallpaper's folder has a
  `scheme.conf`, it runs `noctalia msg color-scheme-set builtin <palette>`
  (persisted by Noctalia). `colors_changed` → `theme hook-colors`: writes
  `~/.local/state/dotfiles/theme.env`. Both run backgrounded (`&`), because
  they call back into Noctalia over IPC.
- **The `theme` command** (`bin/.local/bin/theme`, new stow package `bin`):
  `theme list | current | set <scheme> [file] | sync`, plus the two hook
  entry points. It logs to `~/.local/state/dotfiles/theme.log`.
- **How each tool follows:**
  - kitty, niri, btop, GTK3/4: Noctalia's built-in templates (`theme.toml`).
  - starship, fzf (`--color=16`), lazygit, zsh plugins: the terminal's 16
    ANSI colors, which follow kitty. No hex colors in their configs.
  - Neovim: `lua/rabii/config/theme.lua` watches `theme.env` and switches live
    to `NVIM_COLORSCHEME` (native plugins: catppuccin, gruvbox). A palette
    with no scheme folder (wallpaper-generated, Nord, ...) gets base16 colors
    that Noctalia renders from `templates/nvim-base16.lua` (`templates.toml`)
    via mini.base16. No state file (WSL) means catppuccin-mocha.

## Consequences
- **A new scheme** is a new `wallpapers/<name>/` with images and a
  `scheme.conf`. `NOCTALIA_PALETTE` must be one of Noctalia's builtin names
  (Ayu, Catppuccin, Dracula, Eldritch, Gruvbox, Kanagawa, Noctalia, Nord,
  Rosé Pine, Tokyo-Night). For a native Neovim theme, add its plugin
  (`lazy = true`) to `plugins/colorscheme.lua`. Otherwise leave
  `NVIM_COLORSCHEME` empty for the base16 fallback.
- A wallpaper outside a scheme folder (or a solid color) leaves the palette alone.
- Changing the palette in Noctalia's Settings also propagates everywhere
  (via `colors_changed`), just without a matching wallpaper.
- Gotchas found while building it: Noctalia expands `~` but **not `$HOME`** in
  template `output_path` (it made a literal `$HOME` dir). Hook commands do run
  in a shell. A running Noctalia only sees a *new* file in `~/.config/noctalia`
  after `noctalia msg config-reload` (or a restart).
- Not covered: the login greeter (`noctalia msg greeter-sync` needs a polkit
  password, so it isn't run from a hook). Run it by hand after switching if you
  want the greeter to match.
- Verified live 2026-12-17: mocha → gruvbox → Nord (base16 fallback) → mocha,
  with a running Neovim switching each time.
