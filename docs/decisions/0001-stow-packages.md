# 0001. GNU Stow packages for $HOME; /etc files are copied

- **Status:** accepted; folding part superseded by [0010](0010-stow-no-folding.md)
- **Date:** 2026-12-16 (recorded; in use since the start)

## Context
Configs have to land in `$HOME` on several machines, and edits should go
straight into the repo without a "sync" step.

## Decision
Each app is a top-level folder that mirrors `$HOME` (`nvim/.config/nvim/...`)
and is linked with `stow -t ~ <pkg>`. The install scripts choose which packages
each machine gets: base gets `zsh nvim starship mise uv`, gui gets `kitty niri
noctalia`. `.stowrc` sets `--dir`/`--target` for manual `stow` runs.

Files that belong under `/etc` (`system/etc/**`) are **not** stowed: root-owned
system config shouldn't be symlinks into a user's home. The scripts copy them
with `sudo install`.

## Consequences
- Stow links whole directories (`~/.config/nvim -> repo`), so files an app
  writes there show up in `git status` (Noctalia GUI settings, `lazy-lock.json`).
  Usually that's what we want; review them before committing.
- After editing a `system/etc` file you have to re-run its install script. The
  live system doesn't change on its own.
- Alternatives: a bare git repo (no per-machine selection), chezmoi
  (templating we don't need yet).
