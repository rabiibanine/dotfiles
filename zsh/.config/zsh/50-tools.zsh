# Prompt, toolchain manager and fuzzy finder hooks.
eval "$(starship init zsh)"
eval "$(mise activate zsh)"

# fzf: Ctrl-R history search, Ctrl-T file picker, Alt-C cd into a directory
source <(fzf --zsh)
