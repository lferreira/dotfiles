#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
export DOTFILES_DIR
original_dir="$(pwd)"

cd "$DOTFILES_DIR"
git pull --rebase
if [ -x /opt/homebrew/bin/mise ]; then
  /opt/homebrew/bin/mise trust "$DOTFILES_DIR/mise.toml" >/dev/null
fi
"$SCRIPT_DIR/stow.sh"
"$SCRIPT_DIR/brew-install.sh"
"$SCRIPT_DIR/mise-install.sh"
"$SCRIPT_DIR/nvim-update.sh"
"$SCRIPT_DIR/update-check.sh" >/dev/null || true

cd "$original_dir"
echo "Dotfiles update complete."
