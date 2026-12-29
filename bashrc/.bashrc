# Bash fallback: reuse the shared zsh environment and aliases.
[ -f "$HOME/.zshenv" ] && . "$HOME/.zshenv"

if [ -x /opt/homebrew/bin/mise ]; then
  eval "$(/opt/homebrew/bin/mise activate bash)"
elif command -v mise >/dev/null 2>&1; then
  eval "$(mise activate bash)"
fi

[ -f "$HOME/.alias" ] && . "$HOME/.alias"
