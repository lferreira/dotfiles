# Shared environment for zsh and the bash fallback.

export SHELL="/bin/zsh"
export EDITOR="nvim"
export PATH_TO_PROJECTS="$HOME/workspace"

export NODE_REPL_HISTORY="$HOME/.node_history"
export NODE_REPL_HISTORY_SIZE="32768"
export NODE_REPL_MODE="sloppy"
export PYTHONIOENCODING="UTF-8"

export HISTSIZE="32768"
export HISTFILESIZE="$HISTSIZE"
export HISTCONTROL="ignoreboth"

export LANG="en_US.UTF-8"
export LC_ALL="en_US.UTF-8"
export MANPAGER="less -X"

if [ -t 0 ]; then
  export GPG_TTY
  GPG_TTY="$(tty)"
fi

export VOLTA_HOME="$HOME/.volta"
export GOPATH="$HOME/go/work"
export COCKPIT_BIN="$HOME/.local/bin/cockpit-local"

prepend_path() {
  [ -n "${1:-}" ] || return 0
  PATH=":$PATH:"
  PATH="${PATH//:$1:/:}"
  PATH="${PATH#:}"
  PATH="${PATH%:}"
  PATH="$1${PATH:+:$PATH}"
}

if command -v brew >/dev/null 2>&1; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

prepend_path "/opt/homebrew/sbin"
prepend_path "/opt/homebrew/bin"
prepend_path "$HOME/.local/bin"
prepend_path "$HOME/.bin"
prepend_path "$HOME/bin"
prepend_path "$VOLTA_HOME/bin"
prepend_path "$GOPATH/bin"
prepend_path "/Applications/Docker.app/Contents/Resources/bin"
prepend_path "/opt/homebrew/opt/libpq/bin"

[ -s "$HOME/.gvm/scripts/gvm" ] && . "$HOME/.gvm/scripts/gvm"

unset -f prepend_path 2>/dev/null || unfunction prepend_path 2>/dev/null || true

[ -f "$HOME/.exports.local" ] && . "$HOME/.exports.local"
