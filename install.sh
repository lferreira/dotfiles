#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$DOTFILES_DIR"

. "$DOTFILES_DIR/utils.exclude.sh"

echo_with_prompt "Installing Luiz's dotfiles from $DOTFILES_DIR"

if ! xcode-select -p >/dev/null 2>&1; then
  echo_with_prompt "Installing Xcode Command Line Tools"
  xcode-select --install || true
fi

"$DOTFILES_DIR/scripts/brew-install.sh"

if ! command -v stow >/dev/null 2>&1; then
  echo_with_prompt "GNU Stow is required. Install it with: brew install stow"
  exit 1
fi

"$DOTFILES_DIR/scripts/stow.sh"

if [ ! -d "$HOME/.oh-my-zsh" ]; then
  echo_with_prompt "Installing Oh My Zsh"
  sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi

if command -v nvim >/dev/null 2>&1; then
  echo_with_prompt "Installing Neovim plugins"
  "$DOTFILES_DIR/scripts/nvim-update.sh" || true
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
