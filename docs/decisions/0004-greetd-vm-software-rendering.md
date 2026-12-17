# 0004. Software rendering for the greeter, in VMs only

- **Status:** accepted; where the VM choice is made superseded by [0012](0012-apply-system-and-script-lib.md)
- **Date:** 2026-12-16 (recorded; workaround found earlier, moved into install-gui.sh today)

## Context
In the VMware VM, noctalia-greeter's bundled compositor can't get a working GPU
path and dies silently on boot, leaving no login screen.

## Decision
Two greetd configs in the repo:
- `system/etc/greetd/config.toml`: real hardware, plain `noctalia-greeter-session`.
- `system/etc/greetd/config.vm.toml`: `env LIBGL_ALWAYS_SOFTWARE=1 noctalia-greeter-session`.

`install-gui.sh` runs `systemd-detect-virt` and installs the right one. The
variable only applies to the greeter process; the niri session still uses the GPU.

## Consequences
- Previously `install-vm-extras.sh` overwrote the file afterwards, so
  re-running `install-gui.sh` on the VM broke login. Choosing in one place fixes that.
- If the laptop's greeter ever fails the same way, the VM file is the fix to try.
