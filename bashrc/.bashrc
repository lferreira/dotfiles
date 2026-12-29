# Bash fallback: reuse the shared zsh environment and aliases.
[ -f "$HOME/.zshenv" ] && . "$HOME/.zshenv"
[ -f "$HOME/.alias" ] && . "$HOME/.alias"
