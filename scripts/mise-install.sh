#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="${DOTFILES_DIR:-$(cd "$SCRIPT_DIR/.." && pwd)}"
MISE_BIN="${MISE_BIN:-/opt/homebrew/bin/mise}"
MISE_CONFIG_FILE="${MISE_CONFIG_FILE:-$DOTFILES_DIR/mise.toml}"

if [ ! -x "$MISE_BIN" ]; then
  if command -v mise >/dev/null 2>&1; then
    MISE_BIN="$(command -v mise)"
  else
    echo "mise is not installed." >&2
    exit 1
  fi
fi

export MISE_CONFIG_FILE
"$MISE_BIN" trust "$MISE_CONFIG_FILE" >/dev/null
"$MISE_BIN" install
