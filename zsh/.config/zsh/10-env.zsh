# Environment variables and PATH.
# Loaded first, so everything after (mise, starship, fzf) sees ~/.local/bin.

# The dotfiles repo, derived from this file's real location
# (<repo>/zsh/.config/zsh/10-env.zsh) -- used by `db` and handy as `cd $DOTFILES`.
export DOTFILES="${${(%):-%x}:A:h:h:h:h}"

# General
export PATH="$HOME/.local/bin:$PATH"
export EDITOR="nvim"
export VISUAL="nvim"

# WildFly
export WILDFLY_HOME=/opt/wildfly
export JBOSS_HOME=$WILDFLY_HOME
export PATH="$WILDFLY_HOME/bin:$PATH"
