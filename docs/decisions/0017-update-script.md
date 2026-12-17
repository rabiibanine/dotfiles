# 0017. One update command

- **Status:** accepted
- **Date:** 2026-12-17

## Context
Updating meant pacman, yay, mise, `:Lazy update`, `:TSUpdate` and `:Mason`,
each by hand. It was easy to forget a step, or to forget to commit
`lazy-lock.json`.

## Decision
`scripts/update.sh` runs them in order: `pacman -Syu` and `yay -Sua`
(interactive on purpose), `mise upgrade`, `Lazy! sync`, treesitter and all
installed Mason packages (`scripts/update-nvim.lua`), then `check.sh`. It
lists the changed tracked files to review and commit, and never commits
itself. `--dry-run` only reports what's outdated, `--no-system` skips sudo,
and `--bump-mise` moves the exact pins in `mise/.config/mise/config.toml` to
the newest releases (`mise upgrade --bump --pin`, written straight to the
repo file).

## Consequences
mise pins stay exact unless you ask for `--bump-mise`, and that can jump
major versions (node, python). Read the diff. shellcheck is now in
`install-base.sh`, so `check.sh` lints locally too, not only in CI.
