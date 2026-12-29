#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="${DOTFILES_DIR:-$(cd "$SCRIPT_DIR/.." && pwd)}"
BREWFILE="$DOTFILES_DIR/brewfile/.config/brewfile/Brewfile"

if ! command -v brew >/dev/null 2>&1; then
  echo "Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

if [ -x /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [ -x /usr/local/bin/brew ]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi

if ! command -v brew >/dev/null 2>&1; then
  echo "Homebrew is not available after install." >&2
  exit 1
fi

brew update

# Homebrew now refuses third-party formulae until they are trusted.
brew trust --formula asmvik/formulae/skhd asmvik/formulae/yabai

brew bundle install --file="$BREWFILE"
brew upgrade
brew upgrade --cask || true
