# Shell behaviour and line editing.
setopt AUTO_CD                # type a directory name to cd into it
setopt INTERACTIVE_COMMENTS   # allow `# comments` on the command line

# Emacs-style line editing. Must be explicit: with EDITOR=nvim (10-env.zsh),
# zsh would otherwise pick vi mode.
bindkey -e
