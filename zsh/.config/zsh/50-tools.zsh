# Prompt, toolchain manager and fuzzy finder hooks.
eval "$(starship init zsh)"
eval "$(mise activate zsh)"

# fzf: Ctrl-R history search, Ctrl-T file picker, Alt-C cd into a directory.
# --color=16: use the terminal's ANSI colors, so fzf follows the desktop
# colorscheme with kitty (docs/decisions/0016) instead of fixed 256-colors.
export FZF_DEFAULT_OPTS="--color=16"
source <(fzf --zsh)
