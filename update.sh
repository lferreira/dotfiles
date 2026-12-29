#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/.dotfiles}"
original_dir="$(pwd)"

cd "$DOTFILES_DIR"
git pull --rebase
"$DOTFILES_DIR/scripts/stow.sh" || true
"$DOTFILES_DIR/scripts/brew-install.sh"
"$DOTFILES_DIR/scripts/nvim-update.sh"
"$DOTFILES_DIR/scripts/update-check.sh" >/dev/null || true

cd "$original_dir"
echo "Dotfiles update complete."
