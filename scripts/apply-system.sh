#!/usr/bin/env bash
# Install the repo's /etc files (system/etc/**) onto this machine.
# The ONE place that copies them -- the install-*.sh scripts call this too.
#
#   scripts/apply-system.sh                 every target whose package is installed
#   scripts/apply-system.sh keyd            just keyd (or: greetd, polkit)
#   scripts/apply-system.sh --dry-run       show the diffs, change nothing
#
# For each file it prints a diff against what's installed, copies it if it
# differs, and reloads the service when that's safe. Safe to re-run.
set -euo pipefail
# shellcheck source=lib.sh
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

DRY_RUN=false
TARGETS=()
for arg in "$@"; do
  case "$arg" in
    -n|--dry-run) DRY_RUN=true ;;
    -h|--help) sed -n '2,10p' "$0"; exit 0 ;;
    greetd|keyd|polkit) TARGETS+=("$arg") ;;
    *) die "unknown argument: $arg (expected greetd, keyd, polkit or --dry-run)" ;;
  esac
done

# install_file <repo file> <destination> <mode>
# Returns 0 if the destination changed (or would change), 1 if already identical.
install_file() {
  local src="$1" dest="$2" mode="$3"
  if sudo test -f "$dest" && sudo cmp -s "$src" "$dest"; then
    log "$dest is up to date."
    return 1
  fi
  if sudo test -f "$dest"; then
    log "$dest differs from ${src#"$DOTFILES"/}:"
    sudo diff -u "$dest" "$src" || true
  else
    log "$dest is missing -- will install ${src#"$DOTFILES"/}."
  fi
  if [ "$DRY_RUN" = true ]; then
    log "(dry run -- not installing)"
  else
    sudo install -Dm"$mode" "$src" "$dest"
    log "Installed $dest."
  fi
  return 0
}

apply_greetd() {
  # VMs get the software-rendering greeter (docs/decisions/0004).
  local src="$DOTFILES/system/etc/greetd/config.toml"
  if is_vm; then
    log "Virtual machine detected -- using the software-rendering greeter config."
    src="$DOTFILES/system/etc/greetd/config.vm.toml"
  fi
  # No restart on purpose: restarting greetd would kill the running session.
  # The new config applies at the next boot / login screen.
  install_file "$src" /etc/greetd/config.toml 644 || true
}

apply_keyd() {
  if install_file "$DOTFILES/system/etc/keyd/default.conf" /etc/keyd/default.conf 600 \
     && [ "$DRY_RUN" = false ] && systemctl is-active --quiet keyd; then
    sudo keyd reload
    log "keyd reloaded."
  fi
}

apply_polkit() {
  # Passwordless greeter sync on theme switches (docs/decisions/0018).
  # polkitd watches rules.d and picks the rule up by itself -- no reload.
  install_file "$DOTFILES/system/etc/polkit-1/rules.d/50-noctalia-greeter-sync.rules" \
    /etc/polkit-1/rules.d/50-noctalia-greeter-sync.rules 644 || true
}

# No explicit targets: everything whose software is installed here.
if [ "${#TARGETS[@]}" -eq 0 ]; then
  have greetd && TARGETS+=(greetd)
  have keyd && TARGETS+=(keyd)
  # Only where Noctalia's greeter helper (and so its polkit action) exists.
  have noctalia-greeter-apply-appearance && TARGETS+=(polkit)
  [ "${#TARGETS[@]}" -gt 0 ] || { log "None of greetd, keyd or the Noctalia greeter is installed -- nothing to apply."; exit 0; }
fi

for target in "${TARGETS[@]}"; do
  "apply_$target"
done
