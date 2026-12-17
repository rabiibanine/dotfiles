# Agent notes

Shared scratchpad for whoever works on this repo next, human or agent. Read
it before starting; update it before finishing (see AGENTS.md). Delete items
once they're resolved: git history keeps the record.

## Open TODOs

- [ ] Consider adding `shellcheck` to `install-base.sh` so `scripts/check.sh`
      can lint the scripts (it's skipped right now).

## Known issues / gotchas

- Stow links whole directories, so app-written files land in the repo
  (`noctalia/.config/noctalia/*.toml` when changing settings in Noctalia's GUI,
  `nvim/.config/nvim/lazy-lock.json` after `:Lazy update`). Check `git diff`
  before committing.
- `noctalia/.config/noctalia/wallpaper.toml` uses absolute `/home/pizzakat/...`
  paths (it's unclear whether Noctalia expands `~`). They break under a different username.
- `niri/.config/niri/config.kdl` has an `output "Virtual-1"` block for the VM.
  It's ignored on the laptop (different output name). Add an `eDP-1` block if the
  laptop needs scaling.
- mise versions are pinned exactly. `mise install` fails on a typo'd or
  unreleased version, so check with `mise ls-remote <tool>`.
- `scripts/check.sh` checks `.env.example`, not the real `.env`.
- `~/.config/zsh` is NOT stowed yet on machines set up before 2026-12-17.
  That's fine because `.zshrc` finds its modules through its own symlink, but
  `stow -t ~ -R zsh` will link it.

## Session log

Newest first. One or two lines each: date, what changed, anything left half-done.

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
