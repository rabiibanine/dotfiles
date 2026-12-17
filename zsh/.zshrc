# Entry point only -- the real config is split into ~/.config/zsh/*.zsh
# (repo: zsh/.config/zsh/), sourced in filename order:
#
#   10-env.zsh         exports, PATH, EDITOR, WildFly
#   20-history.zsh     history file + options
#   30-options.zsh     shell options, emacs keybindings
#   40-completion.zsh  compinit + completion styles
#   50-tools.zsh       starship, mise, fzf
#   60-db.zsh          `db` helper for databases/
#   90-plugins.zsh     autosuggestions + syntax highlighting (must stay last)
#
# Add a module: drop NN-name.zsh in that folder, numbered by when it must load.
# Machine-only settings: put them in *.local.zsh (e.g. 95-work.local.zsh);
# those are gitignored and loaded with everything else.

# Resolve the folder through this file's own symlink (~/.zshrc -> repo), so
# it works even before `stow -R zsh` has linked ~/.config/zsh.
ZSH_CONFIG_DIR="${${(%):-%x}:A:h}/.config/zsh"

# (N) = no error if nothing matches; globs come back sorted by name.
for _zsh_module in "$ZSH_CONFIG_DIR"/*.zsh(N); do
  source "$_zsh_module"
done
unset _zsh_module
