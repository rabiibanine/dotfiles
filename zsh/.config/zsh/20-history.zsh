# History. zsh saves nothing unless HISTFILE/SAVEHIST are set.
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000
setopt SHARE_HISTORY          # write immediately + share between open shells
setopt EXTENDED_HISTORY       # store timestamps
setopt HIST_IGNORE_ALL_DUPS   # drop older duplicates of a command
setopt HIST_IGNORE_SPACE      # a leading space keeps a command out of history
setopt HIST_REDUCE_BLANKS
