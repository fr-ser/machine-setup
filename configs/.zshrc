# Path to your oh-my-zsh installation.
export ZSH="${HOME}/.oh-my-zsh"

# Set name of the theme to load
# See https://github.com/robbyrussell/oh-my-zsh/wiki/Themes
ZSH_THEME="robbyrussell"

# Uncomment the following line to display red dots whilst waiting for completion.
COMPLETION_WAITING_DOTS="true"

ZSH_TMUX_AUTOSTART=false
# start tmux if a session is unattached and connect to the first unattached session
if [ -z "$TMUX" ] && [ "$TERM_PROGRAM" != "vscode" ]; then
    attach_session=$(tmux 2> /dev/null ls -F \
        '#{session_attached} #{?#{==:#{session_last_attached},},1,#{session_last_attached}} #{session_id}' |
        awk '/^0/ { if ($2 > t) { t = $2; s = $3 } }; END { if (s) printf "%s", s }')

    if [ -n "$attach_session" ]; then
        tmux attach -t "$attach_session"
    else
        tmux
    fi
fi

DISABLE_UPDATE_PROMPT=true
DISABLE_AUTO_UPDATE=true

# Standard plugins can be found in ~/.oh-my-zsh/plugins/*
# Custom plugins may be added to ~/.oh-my-zsh/custom/plugins/
# Must be set before oh-my-zsh is sourced; entries are space separated.
plugins=(
  git bundler postgres python node tmux
)

# added for autocompletion for docker (must be on fpath before oh-my-zsh runs compinit)
fpath=(~/.zsh/completion $fpath)

# oh-my-zsh runs compinit itself, so no separate compinit call is needed here
source $ZSH/oh-my-zsh.sh

# disable sharing of history between (tmux) terminals / panes
setopt nosharehistory

# added aliases (same as in bash)
if [ -f ~/.bash_aliases ]; then
    . ~/.bash_aliases
fi

# path for golang installs
export PATH=$PATH:/usr/local/go/bin:~/go/bin

# path for global yarn/npm packages
export PATH="$HOME/.yarn/bin:$HOME/.config/yarn/global/node_modules/.bin:$PATH"

# fix for Apple Silicon librdkafka dependency (Homebrew "opt" paths stay valid across versions)
if [[ "$OSTYPE" == darwin* ]]; then
  export LDFLAGS="-L/opt/homebrew/opt/openssl@3/lib"
  export CPPFLAGS="-I/opt/homebrew/opt/openssl@3/include"
  export C_INCLUDE_PATH=/opt/homebrew/opt/librdkafka/include
  export LIBRARY_PATH=/opt/homebrew/opt/librdkafka/lib
fi

# add direnv hook
if command -v direnv > /dev/null; then
  eval "$(direnv hook zsh)"
fi

export PATH="$HOME/.local/bin:$PATH"

# asdf version manager (v0.16+ is a single binary; only its shims need to be on the PATH)
export PATH="${ASDF_DATA_DIR:-$HOME/.asdf}/shims:$PATH"

# set node path correctly - relevant for different nodejs versions with asdf
# (only when npm is installed; `npm root -g` costs some startup time)
if command -v npm > /dev/null && npm_root=$(npm root -g 2> /dev/null); then
  export NODE_PATH=$NODE_PATH:$npm_root
fi
unset npm_root
