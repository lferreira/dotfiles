#!/usr/bin/env bash
# End-to-end checks for the live shell, tmux popup, Neovim, and MCPHub.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=tests/helpers.sh
. "$ROOT/tests/helpers.sh"

echo "== e2e =="

login_path="$(zsh -lic 'print -r -- $PATH')"
assert_contains "$login_path" "/opt/homebrew/bin" "login zsh has Homebrew on PATH"
if zsh -lic 'command -v tmux >/dev/null && command -v nvim >/dev/null && command -v brew >/dev/null'; then
  pass "login zsh can find tmux, nvim, and brew"
else
  fail "login zsh cannot find tmux, nvim, or brew"
fi

bash "$ROOT/tmux/tests/popup_toggle_e2e.sh"
bash "$ROOT/nvim/.config/nvim/tests/run_mcphub_servers_e2e.sh"

if nvim --headless -u "$ROOT/nvim/.config/nvim/init.lua" \
  -c 'lua assert(vim.fn.maparg("<leader>ac", "n") ~= "")' \
  -c 'lua assert(vim.fn.maparg("<leader>mh", "n") ~= "")' \
  -c 'lua assert(require("luiz.mcphub.servers").default_paths().cursor_config ~= "")' \
  -c qa; then
  pass "Neovim exposes Avante, MCPHub, and merged MCP config paths"
else
  fail "Neovim is missing Avante, MCPHub, or MCP config wiring"
fi

finish
