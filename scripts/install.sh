#!/usr/bin/env bash
# One entry point: detects the machine and runs the right layers in order.
#
#   scripts/install.sh                   detect the machine, show the plan, ask, run
#   scripts/install.sh laptop            force a kind: wsl | vm | laptop | desktop
#   scripts/install.sh --docker          also run install-docker.sh
#   scripts/install.sh --yes             don't ask for confirmation
#
# Layers (docs/decisions/0002, 0013):
#   every machine   install-base.sh
#   vm/laptop/desk  install-gui.sh
#   vm              install-vm-extras.sh
#   laptop          install-laptop-extras.sh
#   optional        install-docker.sh
# Each layer stays runnable on its own; this only sequences them.
# Needs the repo already cloned -- on a brand-new machine, run
# install-base.sh on its own first (it clones the repo), then this.
set -euo pipefail
# shellcheck source=lib.sh
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

KIND=""
DOCKER=false
ASSUME_YES=false
for arg in "$@"; do
  case "$arg" in
    wsl|vm|laptop|desktop) KIND="$arg" ;;
    --docker) DOCKER=true ;;
    -y|--yes) ASSUME_YES=true ;;
    -h|--help) sed -n '2,18p' "$0"; exit 0 ;;
    *) die "unknown argument: $arg (see --help)" ;;
  esac
done

DETECTED="$(machine_kind)"
KIND="${KIND:-$DETECTED}"
[ "$KIND" = "$DETECTED" ] || warn "Detected '$DETECTED' but installing as '$KIND' (as requested)."

LAYERS=(install-base.sh)
case "$KIND" in
  wsl) ;;
  vm) LAYERS+=(install-gui.sh install-vm-extras.sh) ;;
  laptop) LAYERS+=(install-gui.sh install-laptop-extras.sh) ;;
  desktop) LAYERS+=(install-gui.sh) ;;
esac
[ "$DOCKER" = true ] && LAYERS+=(install-docker.sh)

log "Machine: $KIND"
log "Will run, in order: ${LAYERS[*]}"
if [ "$ASSUME_YES" = false ]; then
  read -r -p "Continue? [y/N] " reply
  [[ "$reply" =~ ^[Yy]$ ]] || die "Aborted."
fi

for layer in "${LAYERS[@]}"; do
  log "---------- $layer ----------"
  "$DOTFILES/scripts/$layer"
done

log "All layers done for '$KIND'."
[ "$KIND" = wsl ] || echo "    Reboot to start the greeter and niri."
