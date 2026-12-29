#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
export DOTFILES_DIR

# shellcheck source=scripts/utils.sh
. "$SCRIPT_DIR/utils.sh"

cd "$DOTFILES_DIR"

echo_with_prompt "Installing Luiz's dotfiles from $DOTFILES_DIR"

if ! xcode-select -p >/dev/null 2>&1; then
  echo_with_prompt "Installing Xcode Command Line Tools"
  xcode-select --install || true
  echo_with_prompt "Finish the Command Line Tools install, then rerun: mise run install"
  exit 1
fi

"$SCRIPT_DIR/brew-install.sh"

if [ -x /opt/homebrew/bin/mise ]; then
  /opt/homebrew/bin/mise trust "$DOTFILES_DIR/mise.toml" >/dev/null
fi

if ! command -v stow >/dev/null 2>&1; then
  echo_with_prompt "GNU Stow is required. Install it with: brew install stow"
  exit 1
fi

"$SCRIPT_DIR/stow.sh"

echo_with_prompt "Installing mise tools"
"$SCRIPT_DIR/mise-install.sh"

if [ ! -d "$HOME/.oh-my-zsh" ]; then
  echo_with_prompt "Installing Oh My Zsh"
  sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended --keep-zshrc
fi

if command -v nvim >/dev/null 2>&1; then
  echo_with_prompt "Installing Neovim plugins"
  "$SCRIPT_DIR/nvim-update.sh" || true
fi

if [ -f "$HOME/Library/LaunchAgents/com.lferreira.dotfiles.update-check.plist" ]; then
  launchctl unload "$HOME/Library/LaunchAgents/com.lferreira.dotfiles.update-check.plist" >/dev/null 2>&1 || true
  launchctl load "$HOME/Library/LaunchAgents/com.lferreira.dotfiles.update-check.plist" >/dev/null 2>&1 || true
fi

if command -v skhd >/dev/null 2>&1; then
  skhd --start-service || true
fi

if command -v yabai >/dev/null 2>&1; then
  yabai --start-service || true
fi

echo_with_prompt "Install complete. Open a new terminal, or run: exec zsh"
