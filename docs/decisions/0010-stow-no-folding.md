# 0010. Stow with --no-folding

- **Status:** accepted
- **Date:** 2026-12-17

## Context
Stow "folds" by default: `~/.config/niri` was one symlink to the repo
folder. Every file an app or tool wrote there (Noctalia's generated
`noctalia.kdl`, a per-machine `machine.kdl`, kitty themes) landed in the repo
and showed up in `git status`.

## Decision
`.stowrc` sets `--no-folding`: real directories in `~`, one symlink per
tracked file. `.stowrc` also ignores per-machine/generated names
(`machine.kdl`, `noctalia.kdl|conf`), so they're never linked even if they
exist in the repo. The scripts stow with `-R` (via `stow_packages` in
`lib.sh`), so re-runs pick up new files. `--dir` was dropped: stow
defaults to the current directory, and `.stowrc` is only read from the repo
or `~` anyway.

## Consequences
- **A file you add to a package needs `stow -R -t ~ <pkg>`** (or any
  install script re-run) before it shows up in `~`. Editing existing files
  works as before.
- Machines stowed before this still have folded links. Running
  `stow -R -t ~ <pkgs>` once from the repo converts them. Until then, generated
  files still land in the repo (they're gitignored).
- Files written through a symlink (Lazy's `lazy-lock.json`, Noctalia's kitty
  `apply.sh`) still update the repo, which is what we want.
