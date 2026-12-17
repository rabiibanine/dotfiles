# dotfiles

My Arch Linux setup: zsh + starship, Neovim, kitty, the niri compositor with
the Noctalia shell, and a few local databases in Docker. Catppuccin Mocha
everywhere.

One repo covers three kinds of machines:

| Machine | What it gets |
|---|---|
| **WSL** (Arch distro) | shell + dev tooling only |
| **VM** (VMware) | everything, plus VMware guest tools and a software-rendering greeter |
| **Laptop** | everything, plus brightness control and keyd remaps for broken keys |

## Install

Fresh Arch install (archinstall "Minimal" profile) or a fresh Arch WSL distro.
The scripts are safe to re-run.

```bash
# 1. Every machine: shell, Neovim, mise toolchains. Clones this repo to
#    ~/projects/dotfiles if it isn't there yet (needs a GitHub SSH key).
#    On a brand-new machine, get just this one file onto it first.
bash install-base.sh            # or scripts/install-base.sh once cloned

# 2. VM / laptop only: niri, Noctalia, greetd login screen, kitty, fonts, audio
scripts/install-gui.sh

# 3. Exactly one of these, matching the machine
scripts/install-vm-extras.sh
scripts/install-laptop-extras.sh

# Optional, any machine: Docker (needed for databases/)
scripts/install-docker.sh
```

Reboot after the GUI layer. Every script prints what's left to do at the end.

## Layout

```
<app>/              GNU Stow packages -- mirror of $HOME, symlinked into place
  zsh/ nvim/ kitty/ niri/ noctalia/ starship/ mise/ uv/
                    (zsh: .zshrc just loads .config/zsh/NN-*.zsh in order)
system/etc/         files for /etc -- COPIED by the install scripts, never stowed
scripts/            install-*.sh layers + check.sh (validation)
databases/          docker compose for Postgres / Oracle XE (driven by `db`)
wallpapers/         used by Noctalia
docs/               usage tips, decision records, shared agent notes
AGENTS.md           rules for AI agents working on this repo (CLAUDE.md points here)
```

## Stow in 30 seconds

Each top-level app folder is a stow *package* whose contents mirror `$HOME`.
`stow nvim` creates `~/.config/nvim -> ~/projects/dotfiles/nvim/.config/nvim`.

```bash
cd ~/projects/dotfiles
stow -t ~ nvim          # link a package
stow -t ~ -R nvim       # re-link (after adding/removing files in it)
stow -t ~ -D nvim       # unlink
stow -t ~ -n -v nvim    # dry run: show what would happen
```

Because whole directories are linked, **anything an app writes into its
`~/.config/<app>` lands in this repo** (Noctalia's GUI settings, Neovim's
`lazy-lock.json`). Check `git status` after changing settings in a GUI.

## Keeping things up to date

| What | How |
|---|---|
| System packages | `sudo pacman -Syu` (AUR: `yay`) |
| Language toolchains | edit `mise/.config/mise/config.toml`, then `mise install` |
| Neovim plugins | `:Lazy update`, then commit `lazy-lock.json` |
| LSP servers / formatters | `:Mason` (`U` updates all) |
| Treesitter parsers | `:TSUpdate` |

## Checking a change

```bash
scripts/check.sh
```

Validates the zsh and install scripts, niri/keyd/kitty configs, every TOML file,
the compose file and a headless Neovim startup. Missing tools are skipped.

## More

- [docs/usage.md](docs/usage.md): keybindings and day-to-day tips
- [docs/decisions/](docs/decisions/): why things are set up the way they are
- [docs/agent-notes.md](docs/agent-notes.md): open TODOs and gotchas
