#!/usr/bin/env bash
# GitHub macOS runners already have real home files. Stow will not overwrite
# those, so move them aside before linking this repo.
set -euo pipefail

move_aside() {
  local path="$1"

  if [ -e "$path" ] && [ ! -L "$path" ] && [ ! -d "$path" ]; then
    mv "$path" "${path}.before-dotfiles"
    echo "Moved $path aside so Stow can link the repo config."
  fi
}

for name in \
  .alias \
  .bashrc \
  .gitconfig \
  .gitconfig.example \
  .gitconfig_personal \
  .gitconfig_personal.example \
  .gitconfig_work \
  .gitconfig_work.example \
  .gitignore_global \
  .hushlogin \
  .inputrc \
  .zshenv \
  .zshrc \
  CURSOR.mdc
do
  move_aside "$HOME/$name"
done
