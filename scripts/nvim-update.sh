#!/usr/bin/env bash
set -euo pipefail

if ! command -v nvim >/dev/null 2>&1; then
  echo "Neovim is not installed."
  exit 0
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Updating Neovim plugins ..."
nvim --headless -c 'autocmd User PackerComplete quitall' -c 'PackerSync'

echo "Downloading Avante native libraries ..."
nvim --headless -c "luafile ${SCRIPT_DIR}/nvim-avante-build.lua"

echo "Updating Treesitter parsers ..."
nvim --headless -c "luafile ${SCRIPT_DIR}/nvim-treesitter-update.lua"

echo "Updating Mason packages ..."
# gopls 0.24+ needs Go 1.27. Use Homebrew Go so Mason can build the current release.
if [ -x /opt/homebrew/bin/go ]; then
  export PATH="/opt/homebrew/bin:$PATH"
  unset GOROOT
fi
nvim --headless -c "luafile ${SCRIPT_DIR}/nvim-mason-update.lua" -c 'qa'
