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
# Brand-new machine: copy just scripts/install-base.sh onto it and run it.
# It clones this repo to ~/projects/dotfiles (needs a GitHub SSH key).
bash install-base.sh

# Then, from the clone: detects WSL / VM / laptop / desktop, shows the
# layers it will run, asks, runs them.
scripts/install.sh              # add --docker for Docker, or force a kind: install.sh vm
```

`install.sh` only sequences the layers. Each one still works on its own:

| Layer | Runs on | What |
|---|---|---|
| `install-base.sh` | every machine | zsh, Neovim, CLI tools, mise toolchains |
| `install-gui.sh` | VM / laptop / desktop | niri, Noctalia, greetd, kitty, fonts, audio |
| `install-vm-extras.sh` | VM | VMware guest tools |
| `install-laptop-extras.sh` | laptop | brightnessctl, keyd broken-key layer |
| `install-docker.sh` | optional | Docker, for `databases/` |

Reboot after the GUI layer. Every script prints what's left to do at the end.

**Changed a file in `system/etc/`?** Run `scripts/apply-system.sh`. It shows
the diff, installs what changed, and reloads keyd. Add `--dry-run` to only
look.

## Layout

```
<app>/              GNU Stow packages -- mirror of $HOME, symlinked into place
  zsh/ nvim/ kitty/ niri/ noctalia/ starship/ mise/ uv/
                    (zsh: .zshrc just loads .config/zsh/NN-*.zsh in order)
system/etc/         files for /etc -- copied by scripts/apply-system.sh, never stowed
scripts/            install.sh (entry point), install-*.sh layers, apply-system.sh,
                    update.sh, check.sh (validation), lib.sh (shared helpers)
bin/                stow package for ~/.local/bin commands (`theme`)
wallpapers/<scheme>/  one folder per colorscheme, with a scheme.conf
niri/.config/niri/machines/   per-machine niri settings (displays), see below
databases/          docker compose for Postgres / Oracle XE (driven by `db`)
docs/               usage tips, decision records, shared agent notes
AGENTS.md           rules for AI agents working on this repo (CLAUDE.md points here)
```

## Stow in 30 seconds

Each top-level app folder is a stow *package* whose contents mirror `$HOME`.
`.stowrc` sets `--no-folding`, so `stow nvim` creates a real `~/.config/nvim`
folder with **one symlink per file** pointing into the repo.

```bash
cd ~/projects/dotfiles
stow -t ~ nvim          # link a package
stow -t ~ -R nvim       # re-link (after adding/removing files in it)
stow -t ~ -D nvim       # unlink
stow -t ~ -n -v nvim    # dry run: show what would happen
```

- **Added a new file to a package?** Run `stow -t ~ -R <pkg>` (or re-run an
  install script) to link it. Editing existing files needs nothing.
- Files apps generate in `~/.config` (Noctalia's theme files, niri's
  `machine.kdl`) stay out of the repo. Files written *through* a link
  (`lazy-lock.json` after `:Lazy update`) do update the repo. Commit those
  deliberately.

## Per-machine settings and colors

- **niri displays:** `niri/.config/niri/machines/<kind>.kdl`.
  `install-gui.sh` links the right one as `~/.config/niri/machine.kdl`,
  and `config.kdl` includes it last.
- **Colorschemes:** each folder in `wallpapers/` is a scheme. **Pick a
  wallpaper from a folder and the whole system switches to that scheme**:
  Noctalia, niri, kitty, btop, GTK, starship, fzf and every open Neovim. From
  a terminal: `theme list`, `theme set gruvbox`. Details:
  [docs/usage.md](docs/usage.md#colorschemes).

CI runs `scripts/check.sh` on every push (`.github/workflows/check.yml`).

## Keeping things up to date

```bash
scripts/update.sh --dry-run     # what's outdated
scripts/update.sh               # pacman + yay, mise, Neovim plugins/parsers/Mason, then check.sh
scripts/update.sh --bump-mise   # also move the toolchain pins to the latest releases
```

It ends by listing the changed lockfiles (`lazy-lock.json`, mise config) to review and commit.
`--no-system` skips the sudo part.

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
