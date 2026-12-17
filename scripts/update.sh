#!/usr/bin/env bash
# Update everything this repo manages, then validate.
#
#   scripts/update.sh               system packages, toolchains, Neovim (plugins,
#                                   parsers, Mason tools), then scripts/check.sh
#   scripts/update.sh --dry-run     only show what's outdated (still needs network)
#   scripts/update.sh --no-system   skip pacman/yay (no sudo)
#   scripts/update.sh --bump-mise   also move the exact pins in
#                                   mise/.config/mise/config.toml to the latest releases
#
# Ends by listing the tracked files that changed (lazy-lock.json, mise
# config) so you can review and commit them -- it never commits itself.
set -euo pipefail
# shellcheck source=lib.sh
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

DRY_RUN=false SYSTEM=true BUMP_MISE=false
for arg in "$@"; do
  case "$arg" in
    -n|--dry-run) DRY_RUN=true ;;
    --no-system) SYSTEM=false ;;
    --bump-mise) BUMP_MISE=true ;;
    -h|--help) sed -n '2,13p' "$0"; exit 0 ;;
    *) die "unknown argument: $arg (see --help)" ;;
  esac
done

# Write mise changes straight into the repo file (not through ~/.config).
MISE_CONFIG="$DOTFILES/mise/.config/mise/config.toml"

# --- 1. System packages ------------------------------------------------------------
if [ "$SYSTEM" = true ]; then
  log "System packages"
  if [ "$DRY_RUN" = true ]; then
    if have checkupdates; then checkupdates || true; else warn "checkupdates missing (pacman-contrib) -- skipping"; fi
    have yay && { yay -Qua || true; }
  else
    sudo pacman -Syu          # interactive on purpose: read what's changing
    have yay && yay -Sua
  fi
fi

# --- 2. Language toolchains (mise) ----------------------------------------------------
if have mise; then
  log "Toolchains (mise)"
  MISE_ARGS=()
  [ "$BUMP_MISE" = true ] && MISE_ARGS+=(--bump --pin)
  [ "$DRY_RUN" = true ] && MISE_ARGS+=(--dry-run)
  MISE_GLOBAL_CONFIG_FILE="$MISE_CONFIG" mise upgrade "${MISE_ARGS[@]}"
fi

# --- 3. Neovim ------------------------------------------------------------------------
if have nvim; then
  log "Neovim"
  if [ "$DRY_RUN" = false ]; then
    nvim --headless "+Lazy! sync" +qa       # plugins; rewrites lazy-lock.json
  else
    echo "plugins: not checked in --dry-run (run without it; lazy-lock.json's diff shows what moved)"
  fi
  DRY_RUN="$([ "$DRY_RUN" = true ] && echo 1 || echo 0)" \
    nvim --headless -c "luafile $DOTFILES/scripts/update-nvim.lua" -c qa 2>&1
fi

[ "$DRY_RUN" = true ] && exit 0

# --- 4. Validate + show what to commit ---------------------------------------------------
log "Checking"
"$DOTFILES/scripts/check.sh" || warn "check.sh failed -- see above before committing"

CHANGED="$(git -C "$DOTFILES" status --short -- nvim/.config/nvim/lazy-lock.json mise/)"
if [ -n "$CHANGED" ]; then
  log "Updated lockfiles/pins -- review and commit:"
  echo "$CHANGED"
  echo "    git -C \"$DOTFILES\" diff -- nvim/.config/nvim/lazy-lock.json mise/"
else
  log "No tracked files changed."
fi
