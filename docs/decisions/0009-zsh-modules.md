# 0009. zsh config split into numbered modules

- **Status:** accepted
- **Date:** 2026-12-17

## Context
`.zshrc` had grown to exports, history, completion, tool hooks, the `db`
helper and plugins in one file, where ordering mattered but wasn't visible
(PATH before mise, compinit before fzf, syntax highlighting last).

## Decision
`zsh/.zshrc` is only a loader. It sources `zsh/.config/zsh/*.zsh` in filename
order: `10-env`, `20-history`, `30-options`, `40-completion`, `50-tools`,
`60-db`, `90-plugins`. The number encodes load order. The folder is found via
`.zshrc`'s own resolved symlink, so it works without `~/.config/zsh` being
stowed. `*.local.zsh` files are gitignored, for machine-only settings.

## Consequences
- A new topic is a new file. Pick a number by when it must load. Anything that
  defines widgets or keybindings must come before `90-plugins.zsh`.
- Rejected: a plugin manager (oh-my-zsh, zinit). The two plugins come from
  pacman and don't need one.
