# Re-apply shared env after macOS path_helper in login shells.
[ -f "$HOME/.zshenv" ] && source "$HOME/.zshenv"

# Oh My Zsh
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="robbyrussell"
plugins=(git kubectl kube-ps1)

source "$ZSH/oh-my-zsh.sh"

PROMPT='$(kube_ps1)'$PROMPT

if [ -x /opt/homebrew/bin/mise ]; then
  eval "$(/opt/homebrew/bin/mise activate zsh)"
elif command -v mise >/dev/null 2>&1; then
  eval "$(mise activate zsh)"
fi

[ -f "$HOME/.alias" ] && source "$HOME/.alias"

# Daily update check for Homebrew and Neovim plugins
if [[ -o interactive && -x "$HOME/.dotfiles/scripts/update-check.sh" ]]; then
  "$HOME/.dotfiles/scripts/update-check.sh" --notify
fi
