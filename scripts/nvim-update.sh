#!/usr/bin/env bash
set -euo pipefail

if ! command -v nvim >/dev/null 2>&1; then
  echo "Neovim is not installed."
  exit 0
fi

echo "Updating Neovim plugins ..."
nvim --headless -c 'autocmd User PackerComplete quitall' -c 'PackerSync'

echo "Updating Treesitter parsers ..."
nvim --headless -c 'TSUpdateSync' -c 'qa'

echo "Updating Mason packages ..."
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# gopls 0.24+ needs Go 1.27. Use Homebrew Go so Mason can build the current release.
if [ -x /opt/homebrew/bin/go ]; then
  export PATH="/opt/homebrew/bin:$PATH"
  unset GOROOT
fi
nvim --headless -c "luafile ${SCRIPT_DIR}/nvim-mason-update.lua" -c 'qa'
