#!/usr/bin/env bash
# Validate the dotfiles without installing or changing anything.
# Run after every change (agents too -- see AGENTS.md):
#   scripts/check.sh
# Each check is skipped (not failed) when its tool isn't installed, e.g. on
# WSL there's no niri. Exit code is non-zero if any check that ran failed.
set -uo pipefail

# shellcheck source=lib.sh

. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
cd "$DOTFILES" || exit 1

FAILED=0
pass() { printf '  \033[32mok\033[0m    %s\n' "$1"; }
fail() { printf '  \033[31mFAIL\033[0m  %s\n' "$1"; FAILED=1; }
skip() { printf '  \033[33mskip\033[0m  %s (%s not installed)\n' "$1" "$2"; }

# run <label> <command...> -- prints output only on failure
run() {
  local label="$1"; shift
  local out
  if out="$("$@" 2>&1)"; then pass "$label"; else fail "$label"; printf '%s\n' "$out" | sed 's/^/        /'; fi
}


echo "==> Shell"
run "zsh/.zshrc parses" zsh -n zsh/.zshrc
for f in zsh/.config/zsh/*.zsh; do run "$f parses" zsh -n "$f"; done
for f in scripts/*.sh bin/.local/bin/*; do run "$f parses" bash -n "$f"; done
if have shellcheck; then
  # -x + SCRIPTDIR: follow the `. lib.sh` lines (see their source= hints)
  run "shellcheck scripts/ bin/" shellcheck -x -P SCRIPTDIR scripts/*.sh bin/.local/bin/*
else
  skip "shellcheck scripts/" shellcheck
fi

echo "==> Stow"
# With --no-folding, a file ADDED to a package isn't in ~ until the package is
# restowed -- e.g. a new nvim/lua file makes every new nvim fail to start.
# Only checks packages that are stowed on this machine (skipped in CI).
if have stow; then
  for pkg in bin zsh nvim kitty niri noctalia starship mise uv; do
    [ -d "$pkg" ] || continue
    out="$(stow -n -v -R -t "$HOME" "$pkg" 2>&1)" || { fail "stow $pkg (dry run)"; printf '%s\n' "$out" | sed 's/^/        /'; continue; }
    grep -q '^UNLINK' <<<"$out" || continue      # not stowed here
    missing="$(grep '^LINK' <<<"$out" | grep -v 'reverts previous action' || true)"
    if [ -n "$missing" ]; then
      fail "$pkg has files not linked into ~ -- run: stow -t ~ -R $pkg"
      printf '%s\n' "$missing" | sed 's/^/        /'
    else
      pass "$pkg fully stowed"
    fi
  done
else
  skip "stow links" stow
fi

echo "==> Desktop"
if have niri; then
  # Validate config.kdl once per machine file it can include, in a temp
  # copy so the repo's own (gitignored) machine.kdl link doesn't matter.
  NIRI_TMP="$(mktemp -d)"
  trap 'rm -rf "$NIRI_TMP"' EXIT
  for machine in none niri/.config/niri/machines/*.kdl; do
    rm -rf "${NIRI_TMP:?}"/* && cp -R niri/.config/niri/. "$NIRI_TMP"/
    rm -f "$NIRI_TMP/machine.kdl" "$NIRI_TMP/noctalia.kdl"
    [ "$machine" = none ] || cp "$machine" "$NIRI_TMP/machine.kdl"
    run "niri config (machine: $(basename "$machine" .kdl))" niri validate -c "$NIRI_TMP/config.kdl"
  done
else
  skip "niri config" niri
fi
if have keyd; then
  run "keyd config" keyd check system/etc/keyd/default.conf
else
  skip "keyd config" keyd
fi
# polkit silently ignores a rules file that doesn't parse, so syntax-check
# it as JavaScript (node needs a .js name for --check).
if have node; then
  for f in system/etc/polkit-1/rules.d/*.rules; do
    tmp="$(mktemp --suffix=.js)"; cp "$f" "$tmp"
    run "$f parses" node --check "$tmp"; rm -f "$tmp"
  done
else
  skip "polkit rules" node
fi
if have kitty; then
  run "kitty config" kitty +runpy "from kitty.config import load_config; load_config('kitty/.config/kitty/kitty.conf')"
else
  skip "kitty config" kitty
fi

echo "==> TOML"
if have python3; then
  for f in $(find . -name '*.toml' -not -path './.git/*' | sort); do
    run "$f" python3 -c "import sys, tomllib; tomllib.load(open(sys.argv[1], 'rb'))" "$f"
  done
else
  skip "TOML files" python3
fi

echo "==> Databases"
if have docker && docker compose version &>/dev/null; then
  # .env.example stands in for the real (gitignored) .env
  run "compose.yaml" docker compose -f databases/compose.yaml --env-file databases/.env.example config -q
else
  skip "compose.yaml" "docker compose"
fi

echo "==> Neovim"
if have nvim; then
  # Load the config headless and fail on any startup error message.
  # XDG_CONFIG_HOME points nvim at the REPO's config, not ~/.config/nvim --
  # so this also tests the right thing in CI, where nothing is stowed.
  run "nvim starts cleanly" env XDG_CONFIG_HOME="$DOTFILES/nvim/.config" nvim --headless \
    -c 'lua vim.defer_fn(function() if vim.v.errmsg ~= "" then io.stderr:write(vim.v.errmsg .. "\n"); vim.cmd("cquit 1") end; vim.cmd("qa!") end, 1500)'
else
  skip "nvim starts cleanly" nvim
fi

echo
if [ "$FAILED" -eq 0 ]; then
  echo "All checks passed."
else
  echo "Some checks FAILED (see above)."
fi
exit "$FAILED"
