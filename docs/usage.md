# Usage tips

A quick reference for day-to-day use. `Mod` = Super/Windows key; `<leader>` =
Space in Neovim.

## Shell (zsh)

| Keys / command | Does |
|---|---|
| `Ctrl-R` | fuzzy search history (fzf) |
| `Ctrl-T` | fuzzy-pick a file and paste its path |
| `Alt-C` | fuzzy-pick a directory and cd into it |
| `→` / `End` | accept the grey autosuggestion |
| `Tab` | completion menu (arrow keys to move; matching ignores case) |
| `some-dir` | typing a directory name alone cds into it |
| ` command` | a leading space keeps the command out of history |

History is shared live between open terminals (`~/.zsh_history`, 50k lines).

The config is split by topic in `zsh/.config/zsh/` (`10-env.zsh`,
`20-history.zsh`, ... `90-plugins.zsh`), loaded in number order. For settings
that should only exist on one machine (work paths, tokens), create
`zsh/.config/zsh/<NN>-<name>.local.zsh`. It's gitignored but still loaded.

## Databases: the `db` helper

Works from any directory. It prints every real command before running it,
so you can learn or copy the underlying docker command.

```bash
cp ~/projects/dotfiles/databases/.env.example ~/projects/dotfiles/databases/.env  # once; set passwords
db up postgres        # start (oracle: first start takes a few minutes)
db status             # what's running + health
db psql [dbname]      # psql shell inside the container
db sql [user]         # sqlplus to Oracle XEPDB1 (user defaults to system)
db logs oracle        # follow logs
db down postgres      # stop; data stays in the docker volume
db help
```

Both databases only listen on `127.0.0.1` (Postgres on 5432, Oracle on 1521).
`*.sql` / `*.sh` files in `databases/init/<engine>/` run once, on the first
start with an empty volume. To start over, wipe the volume:
`db down postgres && docker volume rm databases_pgdata`.

## Neovim

Press `<leader>` and wait: which-key shows every group. `<leader>sk` searches
all keymaps, and `<leader>?` shows the ones for the current buffer.

**Files & search**

| Keys | Does |
|---|---|
| `<leader><space>` | smart file finder |
| `<leader>ff` / `fg` / `fr` | files / git files / recent |
| `<leader>fp` | projects in `~/projects` (switches cwd) |
| `<leader>fc` | Neovim config files |
| `<leader>/` or `<leader>sg` | live grep |
| `<leader>sw` | grep word under cursor / selection |
| `<leader>,` | buffers |
| `<leader>e` / `<leader>o` | toggle / focus file tree |
| `<leader>sR` | resume last picker |
| `<leader>su` | undo history |

**Code (LSP)**

| Keys | Does |
|---|---|
| `gd` / `gD` / `gr` / `gI` / `gy` | definition / declaration / references / implementation / type (pickers) |
| `K` | hover docs |
| `<leader>rn` | rename symbol |
| `<leader>ca` | code action |
| `[d` / `]d` | previous / next diagnostic (with popup) |
| `<leader>sd` / `sD` | all diagnostics / this buffer |
| `<leader>ss` / `sS` | document / workspace symbols |
| `<leader>lf` | format (also runs automatically on save) |
| `]]` / `[[` | next / previous reference of the word under cursor |

**Git**

| Keys | Does |
|---|---|
| `<leader>gg` | lazygit (floating, one per repo, `Ctrl-\` hides it) |
| `<leader>gs` / `gl` / `gf` | status / log / log of this file |
| `<leader>gd` | diff hunks |
| `<leader>gB` | open the line in the browser |
| `<leader>gi` / `gp` | GitHub issues / PRs (needs `gh`) |

**Editing & windows**

| Keys | Does |
|---|---|
| `jk` / `kj` | leave insert mode (also in terminals) |
| `Ctrl-h/j/k/l` | move between windows (also from terminals) |
| `Shift-h` / `Shift-l` | previous / next buffer |
| `<leader>bd` | close buffer, keep the window layout |
| `J` / `K` (visual) | move selected lines down / up |
| `sa` / `sd` / `sr` | surround: add / delete / replace (`saiw"` quotes a word) |
| `af` / `if`, `ac` / `ic` | function / class text objects (`vaf`, `dic`, ...) |
| `<leader>w` / `<leader>q` | save / quit |
| `<leader>z` / `<leader>Z` | zen mode / zoom window |
| `<leader>.` | scratch buffer |

**Terminal**: `Ctrl-\` toggles a floating terminal. `<leader>th` / `tv` open
horizontal / vertical ones, and `<leader>ts` picks between open terminals.

**Toggles** (`<leader>u…`): `s` spelling, `w` wrap, `d` diagnostics, `h` inlay
hints, `l` / `L` line numbers / relative numbers, `C` colorscheme picker.

TODO / FIXME / HACK / NOTE and `#rrggbb` colors are highlighted automatically.

## niri (desktop)

| Keys | Does |
|---|---|
| `Mod+T` / `Mod+Z` | kitty / Zen browser |
| `Mod+A` | app launcher |
| `Mod+X` / `Mod+S` | control center / Noctalia settings |
| `Mod+W` | wallpaper picker |
| `Alt+Tab` | window switcher |
| `Mod+Q` | close window |
| `Mod+O` | overview |
| `Mod+H/L` or arrows | focus column left / right |
| `Mod+J/K` | focus window down / up (continues to next workspace) |
| `Mod+Ctrl+<dir>` | move column / window |
| `Mod+1..9` / `Mod+Ctrl+1..9` | go to / move column to workspace |
| `Mod+R` | cycle column width (⅓, ½, ⅔) |
| `Mod+F` / `Mod+Shift+F` | maximize column / fullscreen |
| `Mod+V` | toggle floating |
| `Mod+Space` | switch keyboard layout (us ↔ ca) |
| `Print` / `Ctrl+Print` / `Alt+Print` | screenshot region / screen / window |
| `Mod+Shift+/` | show all keybindings |
| `Mod+Shift+E` | quit niri |

niri reloads its config live when you save it. Check it with
`niri validate` (or `scripts/check.sh`). Display settings for one machine
go in `niri/.config/niri/machines/<kind>.kdl`, not `config.kdl`.

See [Colorschemes](#colorschemes) for how colors are switched.

## Colorschemes

Each folder in `wallpapers/` is a colorscheme. **Pick any wallpaper from a
folder** (`Mod+W`) and everything switches to that scheme within a second or
two: Noctalia, niri borders, kitty, btop, GTK apps, the starship prompt, fzf,
lazygit and every open Neovim.

```bash
theme                 # list schemes (* = active)
theme set gruvbox     # switch: random wallpaper from wallpapers/gruvbox/
theme set mocha wall1.png
theme current         # what's active
```

Ready-made schemes: mocha, gruvbox, tokyonight, kanagawa, rosepine, nord,
dracula, ayu and eldritch, each with its own Neovim theme. **To use one, just
drop wallpapers into its folder.** Until a folder has wallpapers, `theme set
<name>` switches the colors and keeps your current wallpaper.

**Add a scheme:**

1. Create `wallpapers/<name>/` and put wallpapers in it.
2. Copy a `scheme.conf` from another folder and set `NOCTALIA_PALETTE` to one
   of Noctalia's builtin palettes: Ayu, Catppuccin, Dracula, Eldritch,
   Gruvbox, Kanagawa, Noctalia, Nord, Rosé Pine, Tokyo-Night.
3. Set `NVIM_COLORSCHEME`. If it needs a plugin, add the plugin (`lazy = true`)
   to `nvim/.config/nvim/lua/rabii/plugins/colorscheme.lua`. Leave it empty
   to get a theme generated from the palette.

Changing the palette in Noctalia's Settings also propagates everywhere. Neovim
then uses the generated theme if no folder matches.

**If something didn't follow:** `theme sync` rewrites the state Neovim
watches, `noctalia msg templates-apply` re-renders kitty/niri/btop/GTK, and
`~/.local/state/dotfiles/theme.log` shows what the hooks did. The login screen
follows too, without a password, once `scripts/apply-system.sh` has installed
the polkit rule (decision 0018). If it asks again, run that script.

Neovim switches live through a file watcher, and also re-checks when it
regains focus. A Neovim started before its config was restowed won't follow:
restart it once.

## Laptop: keyd broken-key layer

Hold **Left Alt**:

| Alt + | Types |
|---|---|
| `m` | Backspace |
| `,` | Enter |
| `.` | `;` |
| `/` | `\` |
| `h` `j` `k` `l` | ← ↓ ↑ → |

Add Shift as usual for the shifted versions: Shift+Alt+, is Shift+Enter,
Shift+Alt+. is `:`, Shift+Alt+/ is `|`. The arrows work the same way:
Shift+Alt+h/l selects text, Ctrl+Alt+h/l jumps by word. Any other Alt
combination works as usual. (`'` is broken too but deliberately has no stand-in.) To change the layer, edit
`system/etc/keyd/default.conf` and run `scripts/apply-system.sh keyd`.
`keyd monitor` shows what each key sends.

## Troubleshooting

| Symptom | Try |
|---|---|
| Login screen never appears in the VM | `/etc/greetd/config.toml` must be the software-rendering version: `scripts/apply-system.sh greetd` |
| A new file in the repo doesn't show up in `~/.config` | `stow -t ~ -R <pkg>` from the repo (stow links file by file) |
| Not sure what the install scripts think this machine is | `bash -c '. scripts/lib.sh; machine_kind'` |
| Picked a wallpaper but colors didn't change | Is its folder in `wallpapers/` with a `scheme.conf`? Check `~/.local/state/dotfiles/theme.log` |
| Neovim fails to start after pulling | a new file isn't linked yet: `stow -t ~ -R nvim` (`scripts/check.sh` flags this) |
| Login screen has the wrong wallpaper or colors | Noctalia Settings → Shell → Security → Noctalia Greeter → Sync Now |
| An LSP server or formatter is missing | `:Mason`, or `:checkhealth vim.lsp` / `:ConformInfo` |
| Java LSP is acting up | delete `~/.cache/nvim/jdtls/<project>-*` and reopen |
| `docker: permission denied` | log out and back in after `install-docker.sh` (docker group) |
| Oracle won't start after changing its image | `db down oracle && docker volume rm databases_oradata` |
| A command isn't found after `mise install` | open a new shell, or `mise doctor` |
