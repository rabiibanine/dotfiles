#!/usr/bin/env bash
# VM-only extras -- run after install-base.sh and install-gui.sh, VMware VM only.
# Safe to re-run.
set -euo pipefail
# shellcheck source=lib.sh
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

is_vm || die "This doesn't look like a VM (systemd-detect-virt) -- wrong extras script?"

# --- 1. VMware guest integration ---------------------------------------------
# open-vm-tools/gtkmm3/libxtst: clipboard, drag-and-drop, resolution sync
# with the VMware host.
sudo pacman -S --needed --noconfirm open-vm-tools gtkmm3 libxtst
sudo systemctl enable --now vmtoolsd vmware-vmblock-fuse

# (The greetd software-rendering workaround lives in apply-system.sh, which
# install-gui.sh already ran -- it picks system/etc/greetd/config.vm.toml.)

log "VM extras done. Reboot, log in through the greeter, confirm niri +"
echo "    Noctalia look right."
echo "    Then: Settings -> Shell -> Security -> Noctalia Greeter -> Sync Now"
echo "    (pushes your real wallpaper/palette to the login screen -- this is a"
echo "     GUI action and a polkit-gated one-time password prompt, can't be scripted)"
