#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="${DOTFILES_DIR:-$(cd "$SCRIPT_DIR/.." && pwd)}"
cd "$DOTFILES_DIR"

# Home directory packages
home_packages=(
  alias
  bashrc
  gitconfig
  gitconfig_personal
  gitconfig_work
  gitignore_global
  hushlogin
  inputrc
  zshenv
  zshrc
)

# Packages that land under $HOME, including ~/.config, Cursor, and Claude paths
home_target_packages=(
  alacritty
  brewfile
  claude
  cursor
  karabiner
  launchagents
  mise
  nvim
  skhd
  tmux
  yabai
)

skipped=0

package_conflicts() {
  local package="$1"
  local target="$2"
  local output

  if output="$(stow --simulate --restow --target="$target" "$package" 2>&1)"; then
    return 1
  fi

  if printf '%s\n' "$output" | grep -q "would cause conflicts"; then
    printf '%s\n' "$output" | sed "s/^/[$package] /"
    return 0
  fi

  printf '%s\n' "$output" >&2
  return 0
}

stow_package() {
  local package="$1"
  local target="$2"

  if package_conflicts "$package" "$target"; then
    echo "Skipped $package because the target already has real files."
    skipped=1
    return 0
  fi

  stow --restow --target="$target" "$package"
}

ensure_local_gitconfig() {
  local package="$1"
  local filename="$2"
  local live="$DOTFILES_DIR/$package/$filename"
  local example="$live.example"

  if [ ! -f "$live" ] && [ -f "$example" ]; then
    cp "$example" "$live"
    echo "Created local $package/$filename from the example file."
  fi
}

ensure_local_gitconfig gitconfig .gitconfig
ensure_local_gitconfig gitconfig_personal .gitconfig_personal
ensure_local_gitconfig gitconfig_work .gitconfig_work

mkdir -p "$HOME/.claude" "$HOME/.cursor/rules" "$HOME/.cursor/skills"

for package in "${home_packages[@]}"; do
  stow_package "$package" "$HOME"
done

for package in "${home_target_packages[@]}"; do
  stow_package "$package" "$HOME"
done

if [ "$skipped" -ne 0 ]; then
  echo "Stow finished with skipped packages. Move the conflicting files aside, then rerun: mise run install"
  exit 1
fi

echo "Stow complete."
