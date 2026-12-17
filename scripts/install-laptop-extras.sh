#!/usr/bin/env bash
# Laptop-only extras -- run after install-base.sh and install-gui.sh.
# brightnessctl (backlight keys) + keyd (broken keys). Add more sections here
# if the laptop ever needs something else the VM/other machines don't.
# Safe to re-run.
set -euo pipefail

DOTFILES="$HOME/projects/dotfiles"
if [ ! -d "$DOTFILES" ]; then
  echo "!! $DOTFILES not found -- run install-base.sh first."
  exit 1
fi

# --- 0. Backlight control ----------------------------------------------------
# niri binds the brightness keys to brightnessctl.
sudo pacman -S --needed --noconfirm brightnessctl

# --- 1. keyd -- stand-ins for the laptop's broken keys -------------------------
# Backspace, Enter, the arrows, ', \ and ; are physically broken; instead of
# replacing keycaps, a Left Alt layer turns working keys into stand-ins
# (Shift still works on top, e.g. Shift+Alt+, = Shift+Enter):
#   Alt+m -> Backspace   Alt+, -> Enter   Alt+. -> ;   Alt+/ -> \
#   Alt+h/j/k/l -> Left/Down/Up/Right
# Left Alt is already keyd's predefined modifier
# layer (leftalt = layer(alt)), so anything NOT remapped in it -- Alt+Tab
# included, which niri's config binds to Noctalia's window switcher -- keeps
# passing the Alt modifier through untouched. No separate passthrough rule
# needed for that or any other Alt combo you add later.
#
# keyd's config lives under /etc, outside $HOME, so unlike the rest of the
# dotfiles this isn't a stow package -- it's copied into place instead.
sudo pacman -S --needed --noconfirm keyd
sudo install -Dm600 "$DOTFILES/system/etc/keyd/default.conf" /etc/keyd/default.conf
sudo systemctl enable --now keyd
# On a re-run keyd is already running with the OLD config -- reload it.
sudo keyd reload
# Lets `keyd reload` / `keyd monitor` run without sudo.
sudo usermod -aG keyd "$USER"

echo "==> Laptop extras done. Reboot (needed for the keyd group membership"
echo "    to take effect) and test the broken-key remaps."
