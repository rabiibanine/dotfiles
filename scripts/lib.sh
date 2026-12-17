# shellcheck shell=bash
# Shared helpers for scripts/*.sh -- sourced, never run:
#   . "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
#
# Everything here is read-only (detection, logging, path resolution); the
# scripts that source it decide what to change.

# The repo root, derived from this file's location -- no hard-coded
# ~/projects/dotfiles, so a clone anywhere works.
DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export DOTFILES

log()  { printf '==> %s\n' "$*"; }
warn() { printf '!! %s\n' "$*" >&2; }
die()  { warn "$@"; exit 1; }

have() { command -v "$1" &>/dev/null; }

# --- Machine detection --------------------------------------------------------
# WSL first: systemd-detect-virt reports WSL as a VM too.
is_wsl() { grep -qi microsoft /proc/version 2>/dev/null; }

is_vm() {
  is_wsl && return 1
  local virt
  virt="$(systemd-detect-virt --vm 2>/dev/null)" || true   # exits 1 on bare metal
  [ -n "$virt" ] && [ "$virt" != "none" ]
}

# The firmware's chassis type, not a battery: this repo's laptop reports no
# battery at all (only AC). Battery is the fallback if the chassis is unknown.
is_laptop() {
  is_vm && return 1
  case "$(hostnamectl chassis 2>/dev/null)" in
    laptop|convertible|tablet) return 0 ;;
  esac
  compgen -G '/sys/class/power_supply/BAT*' >/dev/null
}

# One word for the current machine: wsl | vm | laptop | desktop
machine_kind() {
  if is_wsl; then echo wsl
  elif is_vm; then echo vm
  elif is_laptop; then echo laptop
  else echo desktop
  fi
}

require_not_wsl() {
  is_wsl && die "This is WSL -- it has no display server of its own. Nothing to do here."
  return 0
}

# --- Stow -----------------------------------------------------------------------
# Restow (-R) so re-runs also pick up files added to a package since last time.
# Runs from $DOTFILES so the repo's .stowrc (--no-folding, ignores) applies.
stow_packages() {
  have stow || die "stow is missing -- run install-base.sh first."
  (cd "$DOTFILES" && stow -R -t "$HOME" "$@")
}
