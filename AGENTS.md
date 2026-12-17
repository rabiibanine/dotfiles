# AGENTS.md

Instructions for any AI coding agent working in this repo (Claude Code reads
this through `CLAUDE.md`). Humans: see [README.md](README.md).

## What this repo is

Personal Arch Linux dotfiles, managed with GNU Stow, for three machine types
(WSL, a VMware VM, and a laptop). The repo lives at `~/projects/dotfiles` and
**is live**: `~/.config/nvim`, `~/.config/niri` etc. are symlinks into it, so
editing a file here changes the running system right away.

## Map

| Path | What | Applied how |
|---|---|---|
| `zsh/ nvim/ kitty/ niri/ noctalia/ starship/ mise/ uv/` | stow packages that mirror `$HOME` | `stow -t ~ <pkg>` (symlinks) |
| `system/etc/**` | files for `/etc` (greetd, keyd, polkit rule) | **copied** by `scripts/apply-system.sh` (the only thing that does) |
| `scripts/install.sh` | entry point: detects machine kind, runs the layers | run by hand |
| `scripts/install-*.sh` | layered setup: base → gui → vm/laptop extras; docker optional | run by `install.sh` or alone |
| `scripts/lib.sh` | shared helpers: `DOTFILES`, `log/warn/die`, `machine_kind`, `stow_packages` | sourced |
| `scripts/check.sh` | validates everything without changing anything (CI runs it too) | run after every change |
| `niri/.config/niri/machines/*.kdl` | per-machine niri settings, linked as `machine.kdl` | `install-gui.sh` |
| `wallpapers/<scheme>/scheme.conf` | colorscheme registry: folder = scheme (Noctalia palette, Neovim colorscheme) | read by `theme` |
| `bin/.local/bin/theme` | switches schemes; Noctalia's hooks (`hooks.toml`) call it | stow package `bin` |
| `noctalia/.config/noctalia/{theme,hooks,templates}.toml` | palette default, wallpaper/colors hooks, our templates (Neovim base16) | Noctalia |
| `scripts/update.sh` | updates packages, toolchains, Neovim; then checks | run by hand |
| `zsh/.config/zsh/NN-*.zsh` | the zsh config, one topic per file; `.zshrc` only sources them in order | stowed with `zsh` |
| `databases/` | docker compose (Postgres, Oracle XE) with profiles | `db` function in `zsh/.config/zsh/60-db.zsh` |
| `nvim/.config/nvim/lua/rabii/` | `config/` = core options/keymaps, `plugins/` = one lazy.nvim spec per file | lazy.nvim imports `rabii.plugins` |
| `docs/` | usage tips, decision records, shared agent notes | — |

## Rules

1. **Run `scripts/check.sh` after every change** and before saying you're done.
   If a check is skipped because a tool is missing, say so.
2. **Never stow `system/`, `scripts/`, `databases/`, `docs/` or `wallpapers/`.**
   Those aren't stow packages.
3. **Never commit secrets.** `databases/.env` is gitignored; only
   `.env.example` (placeholders) is tracked.
4. **Install scripts must stay idempotent** (`--needed`, existence checks,
   `install` instead of appending). Re-running one must never undo another
   layer's work.
5. **Put packages in the right layer.** A package goes in `install-base.sh`
   only if *every* machine, including WSL, needs it. Graphical →
   `install-gui.sh`. Machine-specific → that machine's `*-extras.sh`.
6. **A file in `system/etc` is the single source of truth.** Only
   `scripts/apply-system.sh` copies it to `/etc`. Never write a heredoc copy.
   Shared shell logic (paths, machine detection) goes in `scripts/lib.sh`.
   Never hard-code `~/projects/dotfiles` in scripts; use `$DOTFILES`.
7. **Stow uses `--no-folding`.** A file *added* to a package needs
   `stow -R -t ~ <pkg>` to be linked. Per-machine/generated files
   (`machine.kdl`, `noctalia.kdl`, kitty `themes/`) are stow-ignored and
   gitignored. Keep them that way. Machine-specific niri settings go in
   `machines/<kind>.kdl`, never in `config.kdl`.
   **After adding a file to a package, restow it** (`stow -t ~ -R <pkg>`).
   `check.sh` fails until you do, and a new nvim Lua file breaks Neovim's
   startup until then.
8. **Colors follow the active scheme** (decision 0016). Never hard-code hex
   colors in tool configs: use ANSI color names (they follow kitty), a
   Noctalia template, or the Neovim theme registry. Noctalia template paths
   need `~`, not `$HOME`. After adding a file under `~/.config/noctalia`, run
   `noctalia msg config-reload`.
9. **Neovim:** one plugin per file in `lua/rabii/plugins/`. LSP servers are
   configured with `vim.lsp.config()` and enabled by mason-lspconfig; jdtls is
   the exception (`config/jdtls.lua` + `ftplugin/java.lua`). Navigation keys
   (`gd`, `gr`, ...) belong to snacks pickers: don't add buffer-local
   duplicates in `LspAttach`. Before adding a keymap, check it isn't already
   bound (`grep -rn '"<leader>xx"' nvim/`).
10. **Don't touch `lazy-lock.json`** unless asked to update plugins. Lazy
   rewrites it itself.
11. **Ask before** running install scripts, `sudo`, `stow`, `docker`, or anything
   else that changes the live system outside the repo. Editing repo files is fine.
12. Keep the comment style: the scripts and configs explain *why* inline. Do
    the same for anything you add.
13. **Commit messages:** short, lower-case, imperative, like the existing
    history (`fix noctalia greeter sync issue`, `add git pruning to lazy plugin repos`).
    Commit only when the user asks.

## Shared memory: read before starting, update before finishing

This repo is worked on by several different agents. Nothing you learn carries
over unless you write it down here:

- **[docs/decisions/](docs/decisions/)**: one short record per *decision*
  (why X over Y). Read the index before proposing to change how something
  works. If you make or reverse a decision, add a record (copy
  `docs/decisions/TEMPLATE.md`, next number) and update the index. Never
  rewrite an old record: mark it superseded instead.
- **[docs/agent-notes.md](docs/agent-notes.md)**: open TODOs, known issues,
  gotchas, and a short session log. Add what the next agent should know. Remove
  items you resolve. Keep it brief: it's a notebook, not a changelog (git is
  the changelog).

## Useful commands

```bash
scripts/check.sh                                   # validate everything
scripts/apply-system.sh --dry-run                  # diff repo /etc files vs installed (sudo)
scripts/update.sh --dry-run --no-system            # what's outdated (no changes, no sudo)
theme list; theme current                          # colorschemes; tail ~/.local/state/dotfiles/theme.log
bash -c '. scripts/lib.sh; machine_kind'           # what install.sh would detect
niri validate -c niri/.config/niri/config.kdl      # niri only
keyd check system/etc/keyd/default.conf            # keyd only
nvim --headless "+Lazy! sync" +qa                  # install/update plugins headless
docker compose -f databases/compose.yaml --env-file databases/.env.example config
stow -t ~ -n -v <pkg>                              # dry-run a stow
pacman -Si <pkg>                                   # is it in the official repos? (else AUR via yay)
```
