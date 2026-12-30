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

brew install neovim tmux stow zsh fzf fd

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
