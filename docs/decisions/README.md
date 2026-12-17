# Decision records

Short notes on *why* things are the way they are, so any agent or person can
pick up the reasoning without the original conversation. Records 0001–0008
were written down on 2026-12-16 from decisions already in the repo.

**Adding one:** copy [TEMPLATE.md](TEMPLATE.md) to the next number, fill it
in, and add a line below. **Reversing one:** write a new record and mark the
old one `superseded by NNNN`. Don't rewrite history.

| # | Decision | Status |
|---|---|---|
| [0001](0001-stow-packages.md) | GNU Stow packages for `$HOME`; `/etc` files are copied | partly superseded (0010) |
| [0002](0002-layered-install-scripts.md) | Layered install scripts: base → gui → machine extras | partly superseded (0013) |
| [0003](0003-keyd-alt-layer.md) | keyd Left-Alt layer for the laptop's broken keys | accepted |
| [0004](0004-greetd-vm-software-rendering.md) | Software rendering for the greeter, in VMs only | partly superseded (0012) |
| [0005](0005-mise-toolchains.md) | mise manages language toolchains; uv uses that Python | accepted |
| [0006](0006-neovim-lsp.md) | Neovim: native `vim.lsp.config` + mason, snacks for navigation | accepted |
| [0007](0007-oracle-xe.md) | Oracle XE 21 image instead of Oracle Free | accepted |
| [0008](0008-local-databases.md) | Local databases: one compose file, profiles, localhost-only | accepted |
| [0009](0009-zsh-modules.md) | zsh config split into numbered modules | accepted |
| [0010](0010-stow-no-folding.md) | Stow with `--no-folding` | accepted |
| [0011](0011-niri-machine-includes.md) | niri per-machine settings via `machine.kdl` include | accepted |
| [0012](0012-apply-system-and-script-lib.md) | `apply-system.sh` for /etc; shared `scripts/lib.sh` | accepted |
| [0013](0013-install-entry-point.md) | `scripts/install.sh` detects the machine and runs the layers | accepted |
| [0014](0014-theme-from-noctalia.md) | Desktop colors come from Noctalia's palette | partly superseded (0016) |
| [0015](0015-ci-checks.md) | CI runs `scripts/check.sh` on every push | accepted |
| [0016](0016-colorscheme-by-wallpaper-folder.md) | The wallpaper's folder picks the colorscheme for everything | accepted (greeter part: 0018) |
| [0017](0017-update-script.md) | `scripts/update.sh` updates everything, then checks | accepted |
| [0018](0018-passwordless-greeter-sync.md) | The greeter follows theme switches without a password (polkit rule) | accepted |
