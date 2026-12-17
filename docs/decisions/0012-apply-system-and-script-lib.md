# 0012. One script applies /etc files; scripts share lib.sh

- **Status:** accepted
- **Date:** 2026-12-17

## Context
Applying an edited `system/etc` file meant re-running a whole install
script or a manual `sudo install … && keyd reload`. The install scripts each
repeated the repo path (`~/projects/dotfiles`, hard-coded in 6 places), the
WSL check and the logging.

## Decision
- `scripts/apply-system.sh [greetd|keyd] [--dry-run]` is the only thing that
  copies `system/etc/**` into `/etc`. It shows a diff, installs only when
  changed, and reloads keyd. It never restarts greetd, because that would kill
  the session. The VM greeter choice (0004) now lives here.
  `install-gui.sh` / `install-laptop-extras.sh` call it.
- `scripts/lib.sh` (sourced) provides `DOTFILES` (derived from its own
  location), `log`/`warn`/`die`, `is_wsl`/`is_vm`/`is_laptop`/`machine_kind`
  and `stow_packages`. Laptop detection uses `hostnamectl chassis` because
  this laptop reports no battery. The battery check is only a fallback.
- `install-base.sh` stays runnable standalone (bootstrap before the clone) and
  sources `lib.sh` only after the repo exists.
- zsh exports `DOTFILES` too (`10-env.zsh`), and the `db` helper uses it.

## Consequences
After editing `system/etc/...`, run `scripts/apply-system.sh`. New detection
or path logic belongs in `lib.sh`, not copied into each script.
