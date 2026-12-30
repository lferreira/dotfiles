#!/usr/bin/env bash
# Checks that load real configs without changing the machine.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=tests/helpers.sh
. "$ROOT/tests/helpers.sh"

echo "== integration =="

path="$(zsh -c "source '$ROOT/zshenv/.zshenv'; print -r -- \$PATH")"
assert_contains "$path" "/opt/homebrew/bin" "zshenv puts Homebrew on PATH"
case "$path" in
  /opt/homebrew/bin:*) pass "zshenv puts Homebrew first on PATH" ;;
  *) fail "zshenv PATH does not start with Homebrew: $path" ;;
esac

TMUX_BIN="/opt/homebrew/bin/tmux"
if PATH="/usr/bin:/bin:/usr/sbin:/sbin" "$TMUX_BIN" -f "$ROOT/tmux/.config/tmux/tmux.conf" -L "dotfiles-unit-$$" start-server \; show-environment -g PATH | grep -q '/opt/homebrew/bin'; then
  pass "tmux.conf applies Homebrew PATH on a GUI-style server"
else
  fail "tmux.conf did not apply Homebrew PATH"
fi
"$TMUX_BIN" -L "dotfiles-unit-$$" kill-server >/dev/null 2>&1 || true

bash "$ROOT/tmux/tests/popup_toggle_path_test.sh"
bash "$ROOT/tests/ci_stow_test.sh"

nvim --headless -u NONE -l "$ROOT/nvim/.config/nvim/tests/mcphub_servers_integration.lua"

if nvim --headless -u "$ROOT/nvim/.config/nvim/init.lua" -c 'lua assert(vim.g.mapleader == " ")' -c qa; then
  pass "Neovim starts with the repo config"
else
  fail "Neovim failed to start with the repo config"
fi

finish
