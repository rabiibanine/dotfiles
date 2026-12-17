#!/usr/bin/env bash
# Graphical layer -- niri + Noctalia (Catppuccin Mocha) + greetd login screen.
# Run AFTER install-base.sh, on machines with a real display (VM, laptop).
# Never on WSL.
# Follow with install-vm-extras.sh or install-laptop-extras.sh
# (scripts/install.sh runs the right ones for you).
# Safe to re-run -- most steps are no-ops if already done.
set -euo pipefail
# shellcheck source=lib.sh
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

require_not_wsl
have stow || die "Run install-base.sh first (needs stow)."

# --- 1. Graphical packages -------------------------------------------------
# niri + noctalia: compositor + shell (bar/launcher/notifications/
#   wallpaper/lock all in one).
# xwayland-satellite: lets X11-only apps run under niri.
# xdg-desktop-portal-gnome/-gtk: screen sharing + file pickers -- niri
#   specifically documents pairing with the GNOME portal.
# polkit: base mechanism for privilege prompts (Noctalia has its own
#   agent, toggled in Settings, so no separate *-polkit package needed).
# greetd + noctalia-greeter: login manager and its Noctalia-styled greeter
#   (noctalia-greeter is in [extra] now -- no AUR needed).
# pipewire/wireplumber/pipewire-pulse: audio -- niri's volume keys call
#   wpctl, which ships with wireplumber.
# kitty: terminal.
# fonts: JetBrains Mono Nerd Font for icons, Noto for script/emoji fallback
#   so nothing renders as empty boxes.
# wl-clipboard: Wayland clipboard (Neovim, scripts).
GUI_PACKAGES=(
  niri noctalia xwayland-satellite xdg-desktop-portal-gnome xdg-desktop-portal-gtk polkit
  greetd noctalia-greeter
  pipewire wireplumber pipewire-pulse
  kitty
  ttf-jetbrains-mono-nerd noto-fonts noto-fonts-emoji
  wl-clipboard
)
sudo pacman -S --needed --noconfirm "${GUI_PACKAGES[@]}"

# --- 2. Install yay (AUR helper) ---------------------------------------------
# yay is itself AUR-only, so it needs a raw git clone + makepkg bootstrap --
# but only once, for yay itself. Everything after this uses yay instead.
if ! command -v yay &>/dev/null; then
  BUILD_DIR="$(mktemp -d)"
  trap 'rm -rf "$BUILD_DIR"' EXIT   # clean up even if the build fails
  git clone https://aur.archlinux.org/yay.git "$BUILD_DIR"
  (cd "$BUILD_DIR" && makepkg -si --noconfirm)
  rm -rf "$BUILD_DIR"
fi

# --- 3. AUR packages -----------------------------------------------------------
yay -S --noconfirm --needed zen-browser-bin

# --- 4. greetd config ----------------------------------------------------------
# apply-system.sh copies system/etc/greetd/ into /etc and picks the VM
# variant itself (docs/decisions/0004), so re-running this never undoes it.
"$DOTFILES/scripts/apply-system.sh" greetd
sudo systemctl enable greetd

# --- 5. Graphical dotfiles ------------------------------------------------------
stow_packages kitty niri noctalia

# --- 6. Per-machine niri settings -------------------------------------------------
# config.kdl does `include optional=true "machine.kdl"`; point that at this
# machine's file (displays, scaling). Not stowed -- each machine links its own
# (docs/decisions/0011).
KIND="$(machine_kind)"
MACHINE_KDL="$DOTFILES/niri/.config/niri/machines/$KIND.kdl"
if [ -f "$MACHINE_KDL" ]; then
  ln -sfn "$MACHINE_KDL" "$HOME/.config/niri/machine.kdl"
  log "niri: using machines/$KIND.kdl"
else
  warn "No niri/.config/niri/machines/$KIND.kdl -- niri runs with its defaults for displays."
fi

log "GUI setup done."
echo "    Now run the matching install-*-extras.sh (VM or laptop), then reboot."
