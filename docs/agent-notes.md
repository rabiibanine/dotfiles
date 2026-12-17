# Agent notes

Shared scratchpad for whoever works on this repo next, human or agent. Read
it before starting; update it before finishing (see AGENTS.md). Delete items
once they're resolved: git history keeps the record.

## Open TODOs

- [ ] Wallpapers: mocha/ and gruvbox/ have one each, and the other 7 scheme
      folders have none yet (the owner will add them).

## Known issues / gotchas

- Noctalia's GUI settings live in `~/.local/state/noctalia/settings.toml`
  (not the repo) and layer on top of the repo's `noctalia/*.toml`. If a
  repo setting seems ignored, check that file.
- `lazy-lock.json` is written through its symlink, so `:Lazy update`
  changes the repo. That's intended; commit it deliberately.
- Noctalia expands `~` in its config and template paths, but not `$HOME`.
  Hook commands do run in a shell, so `$HOME` works there.
- A running Noctalia picks up edits to existing config files, but a NEW file
  in `~/.config/noctalia` only after `noctalia msg config-reload`.
- This laptop reports **no battery** (only AC), so `is_laptop` in `lib.sh`
  uses `hostnamectl chassis`. Don't "simplify" it to a battery check.
- mise versions are pinned exactly. `mise install` fails on a typo'd or
  unreleased version, so check with `mise ls-remote <tool>`.
- `scripts/check.sh` checks `.env.example`, not the real `.env`.
- `.zshrc` finds its modules through its own symlink, so it works whether
  or not `~/.config/zsh` is linked yet.

## Session log

Newest first. One or two lines each: date, what changed, anything left half-done.

- **2026-12-17**: 7 more schemes (tokyonight, kanagawa, rosepine, nord,
  dracula, ayu, eldritch). The greeter syncs without a password via a polkit
  rule (0018). Neovim's theme also re-checks on FocusGained/VimResume (the
  autocmd must be `nested`, or lazy can't load the colorscheme plugin).
- **2026-12-17**: Wallpaper folder → colorscheme for everything (0016):
  `theme` command, Noctalia hooks/templates, starship/fzf on ANSI colors,
  Neovim watches the state file. Tested live mocha → gruvbox → Nord → mocha.
  Also `update.sh` (0017), shellcheck in base, `~` wallpaper paths, and a
  stow-completeness check in check.sh.
- **2026-12-17**: Laptop converted to `--no-folding` (restowed all 8
  packages), `machine.kdl` -> `machines/laptop.kdl`, Noctalia templates
  regenerated into `~/.config`. Live niri/kitty/zsh/nvim verified.
- **2026-12-17**: Architecture pass (decisions 0010–0015): `--no-folding`
  stow, niri `machines/*.kdl` include, `apply-system.sh` + `lib.sh`,
  `install.sh` entry point, Noctalia templates drive kitty/niri colors, GitHub
  Actions CI. Live restow on the laptop still pending (see TODOs).
- **2026-12-17**: Fixed `<leader>e` reopening neo-tree from the 2nd toggle on
  (removed refresh-on-enter/leave handlers; see comment in neo-tree.lua).
- **2026-12-17**: Added Alt+h/j/k/l arrow stand-ins to keyd. Live only after
  `/etc/keyd/default.conf` is reinstalled and keyd reloaded.
- **2026-12-17**: Owner confirmed the broken laptop keys (Backspace, Enter,
  arrows, `'`, `\`, `;`). Recorded them in 0003, keyd.conf and usage.md.
- **2026-12-17**: Split `.zshrc` into `zsh/.config/zsh/NN-*.zsh` modules
  (decision 0009). Merged the remote `add wildfly env variables` commit
  (WildFly `bin/` on PATH). Committed the `databases/init/*/.gitkeep` files.
  Recorded why Oracle XE was chosen (0007).

- **2026-12-16**: Full review pass. Fixed: zsh history was never saved (no
  HISTFILE) and compinit was missing; snacks `<leader>uC` typo plus duplicate
  keymaps; LspAttach maps were shadowing snacks pickers; duplicate mason
  specs/setup; deprecated nvim APIs; mini.hipatterns doing nothing; treesitter
  only covering 5 languages; leftovers from the Oracle switch; `db psql` user;
  the greetd VM workaround being undone by re-runs; keyd not reloading;
  brightnessctl/pipewire missing; wallpaper default path; kitty trimmed.
  Added check.sh, README, docs/usage.md, AGENTS.md, decisions 0001–0008.
