#!/usr/bin/env bash
# Prepare a fresh macOS runner so the test suite can load the real configs.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [ "$(uname -s)" != "Darwin" ]; then
  echo "CI setup currently expects macOS." >&2
  exit 1
fi

if ! command -v brew >/dev/null 2>&1; then
  echo "Homebrew is required for CI setup." >&2
  exit 1
fi

brew install neovim tmux stow zsh fzf fd tree-sitter-cli

if [ ! -e "$HOME/.dotfiles" ]; then
  ln -s "$ROOT" "$HOME/.dotfiles"
fi

"$ROOT/scripts/ci-prepare-home.sh"
"$ROOT/scripts/stow.sh"

# shellcheck source=scripts/ci-github-https.sh
. "$ROOT/scripts/ci-github-https.sh"

if [ ! -d "$HOME/.oh-my-zsh" ]; then
  sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended --keep-zshrc
fi

echo "Installing Neovim plugins ..."
nvim --headless -c 'autocmd User PackerComplete quitall' -c 'PackerSync'

packer_start="$HOME/.local/share/nvim/site/pack/packer/start"
fzf_native="$packer_start/telescope-fzf-native.nvim"
mcphub="$packer_start/mcphub.nvim"

echo "Building telescope-fzf-native ..."
make -C "$fzf_native"
if [ ! -f "$fzf_native/build/libfzf.so" ]; then
  echo "telescope-fzf-native did not build libfzf.so" >&2
  exit 1
fi

echo "Building MCPHub bundled binary ..."
nvim --headless -u NONE -l "$mcphub/bundled_build.lua"

echo "Updating Treesitter parsers ..."
nvim --headless -c "luafile $ROOT/scripts/nvim-treesitter-update.lua"
