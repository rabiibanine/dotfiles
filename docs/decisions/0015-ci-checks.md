# 0015. CI runs scripts/check.sh on every push

- **Status:** accepted
- **Date:** 2026-12-17

## Context
`scripts/check.sh` only ran when someone remembered to, and skipped
shellcheck because no machine has it installed.

## Decision
`.github/workflows/check.yml` runs `check.sh` in an `archlinux:latest`
container on every push and PR, with every tool installed (shellcheck,
niri, keyd, kitty, docker CLI, Neovim). It installs Neovim plugins at the
`lazy-lock.json` versions first. `check.sh` points Neovim at the repo's config
(`XDG_CONFIG_HOME=$DOTFILES/nvim/.config`), so it tests the repo, not `~`.

## Consequences
- A red CI run means a check failed that might be skipped locally. Read the log.
- CI tracks Arch's latest packages, so it can break on upstream changes
  (e.g. a new niri rejecting an option) before the machines update.
