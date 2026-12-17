# Environment variables and PATH.
# Loaded first, so everything after (mise, starship, fzf) sees ~/.local/bin.

# General
export PATH="$HOME/.local/bin:$PATH"
export EDITOR="nvim"
export VISUAL="nvim"

# WildFly
export WILDFLY_HOME=/opt/wildfly
export JBOSS_HOME=$WILDFLY_HOME
export PATH="$WILDFLY_HOME/bin:$PATH"
