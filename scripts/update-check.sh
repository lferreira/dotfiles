#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/.dotfiles}"
STAMP_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/dotfiles"
STAMP_FILE="$STAMP_DIR/update-check"
NOTIFY=0
MAX_AGE_SECONDS=$((24 * 60 * 60))

for arg in "$@"; do
  case "$arg" in
    --notify) NOTIFY=1 ;;
  esac
done

mkdir -p "$STAMP_DIR"

if [ "$NOTIFY" -eq 1 ] && [ -f "$STAMP_FILE" ]; then
  now="$(date +%s)"
  last="$(cat "$STAMP_FILE" 2>/dev/null || echo 0)"
  if [ $((now - last)) -lt "$MAX_AGE_SECONDS" ]; then
    exit 0
  fi
fi

brew_outdated=0
cask_outdated=0
nvim_status="unknown"

if command -v brew >/dev/null 2>&1; then
  brew_outdated="$(HOMEBREW_NO_AUTO_UPDATE=1 brew outdated --formula --quiet | wc -l | tr -d ' ')"
  cask_outdated="$(HOMEBREW_NO_AUTO_UPDATE=1 brew outdated --cask --quiet | wc -l | tr -d ' ')"
fi

if command -v nvim >/dev/null 2>&1; then
  nvim_status="check with make update"
fi

date +%s > "$STAMP_FILE"

message="Updates: brew formulae ${brew_outdated}, casks ${cask_outdated}, nvim plugins ${nvim_status}. Run: make -C ~/.dotfiles update"

if [ "$NOTIFY" -eq 1 ]; then
  if [ "$brew_outdated" != "0" ] || [ "$cask_outdated" != "0" ]; then
    echo "$message"
    if command -v osascript >/dev/null 2>&1; then
      osascript -e "display notification \"$message\" with title \"Dotfiles update check\"" >/dev/null 2>&1 || true
    fi
  fi
else
  echo "$message"
fi
