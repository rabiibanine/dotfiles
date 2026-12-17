# Agent notes

Shared scratchpad for whoever works on this repo next, human or agent. Read
it before starting; update it before finishing (see AGENTS.md). Delete items
once they're resolved: git history keeps the record.

## Open TODOs

- [ ] **Laptop not yet converted to `--no-folding`** (decision 0010): run
      `stow -t ~ -R zsh nvim starship mise uv kitty niri noctalia` from the
      repo (dry-run with `-n -v` was clean on 2026-12-17), then
      `ln -sfn "$DOTFILES/niri/.config/niri/machines/laptop.kdl" ~/.config/niri/machine.kdl`
      (or just re-run `scripts/install-gui.sh`). Until then generated files
      land in the repo, gitignored.
- [ ] Shellcheck now only runs in CI. If it flags something, fix it there
      (it's not installed on the machines).

## Known issues / gotchas

- Noctalia's GUI settings live in `~/.local/state/noctalia/settings.toml`
  (not the repo) and layer on top of the repo's `noctalia/*.toml`. If a
  repo setting seems ignored, check that file.
- `lazy-lock.json` is written through its symlink, so `:Lazy update`
  changes the repo. That's intended; commit it deliberately.
- `noctalia/.config/noctalia/wallpaper.toml` uses absolute `/home/pizzakat/...`
  paths (it's unclear whether Noctalia expands `~`). They break under a different username.
- This laptop reports **no battery** (only AC), so `is_laptop` in `lib.sh`
  uses `hostnamectl chassis`. Don't "simplify" it to a battery check.
- mise versions are pinned exactly. `mise install` fails on a typo'd or
  unreleased version, so check with `mise ls-remote <tool>`.
- `scripts/check.sh` checks `.env.example`, not the real `.env`.
- `.zshrc` finds its modules through its own symlink, so it works whether
  or not `~/.config/zsh` is linked yet.

## Session log

Newest first. One or two lines each: date, what changed, anything left half-done.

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
