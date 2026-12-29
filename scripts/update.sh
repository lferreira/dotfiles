#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
export DOTFILES_DIR
original_dir="$(pwd)"

cd "$DOTFILES_DIR"
git pull --rebase
"$SCRIPT_DIR/stow.sh"
"$SCRIPT_DIR/brew-install.sh"
"$SCRIPT_DIR/nvim-update.sh"
"$SCRIPT_DIR/update-check.sh" >/dev/null || true

cd "$original_dir"
echo "Dotfiles update complete."
