#!/usr/bin/env bash
# Fast checks that do not start editors, tmux clients, or package managers.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=tests/helpers.sh
. "$ROOT/tests/helpers.sh"

echo "== unit =="

while IFS= read -r script; do
  if bash -n "$script"; then
    pass "bash syntax: ${script#$ROOT/}"
  else
    fail "bash syntax: ${script#$ROOT/}"
  fi
done < <(find "$ROOT/scripts" "$ROOT/tmux" "$ROOT/tests" -type f \( -name '*.sh' -o -perm -111 \) | sort)

for file in "$ROOT/zshenv/.zshenv" "$ROOT/zshrc/.zshrc" "$ROOT/bashrc/.bashrc"; do
  if zsh -n "$file"; then
    pass "zsh syntax: ${file#$ROOT/}"
  else
    fail "zsh syntax: ${file#$ROOT/}"
  fi
done

while IFS= read -r lua; do
  if nvim --headless -u NONE -c "lua assert(loadfile('$lua'))" -c qa >/dev/null 2>&1; then
    pass "lua parse: ${lua#$ROOT/}"
  else
    fail "lua parse: ${lua#$ROOT/}"
  fi
done < <(find "$ROOT/nvim/.config/nvim" -name '*.lua' ! -path '*/plugin/packer_compiled.lua' | sort)

assert_file "$ROOT/mise.toml"
assert_file "$ROOT/.github/workflows/test.yml"
assert_file "$ROOT/.github/workflows/lint.yml"
assert_file "$ROOT/.github/workflows/gitleaks.yml"
assert_contains "$(cat "$ROOT/.github/workflows/test.yml")" "./scripts/test.sh" "pipeline runs the test suite"
assert_contains "$(cat "$ROOT/scripts/ci-setup.sh")" "ci-github-https.sh" "CI setup keeps GitHub clones on HTTPS"
assert_contains "$(cat "$ROOT/scripts/ci-setup.sh")" "libfzf.so" "CI setup builds telescope-fzf-native"
assert_contains "$(cat "$ROOT/scripts/ci-setup.sh")" "tree-sitter-cli" "CI setup installs the tree-sitter CLI"
assert_contains "$(cat "$ROOT/.github/workflows/lint.yml")" "JohnnyMorganz/stylua-action@v5" "lint uses the Node 24 StyLua action"
assert_contains "$(cat "$ROOT/.github/workflows/gitleaks.yml")" "gitleaks/gitleaks-action@v3" "gitleaks uses the Node 24 action"
assert_contains "$(cat "$ROOT/mise.toml")" '[tasks.test]' "mise.toml defines the test task"
assert_contains "$(cat "$ROOT/mise.toml")" '[tasks.install]' "mise.toml defines the install task"
assert_contains "$(cat "$ROOT/mise.toml")" '[tasks.update]' "mise.toml defines the update task"

brewfile="$(cat "$ROOT/brewfile/.config/brewfile/Brewfile")"
for package in tmux pass fzf fd neovim tree-sitter-cli pwgen; do
  assert_contains "$brewfile" "brew \"$package\"" "Brewfile includes $package"
done

tmux_conf="$(cat "$ROOT/tmux/.config/tmux/tmux.conf")"
assert_contains "$tmux_conf" 'set-environment -g PATH "/opt/homebrew/bin:' "tmux.conf sets a Homebrew PATH"
assert_contains "$tmux_conf" "bind-key p" "tmux.conf binds popup toggle"
assert_contains "$tmux_conf" "bind-key P" "tmux.conf binds password popup"
assert_contains "$tmux_conf" "popup-toggle" "tmux.conf points p at popup-toggle"
assert_contains "$tmux_conf" "-popup$" "tmux.conf hides popup sessions from choose-tree"
assert_contains "$tmux_conf" "session-switch" "tmux.conf switches sessions through session-switch"

alacritty="$(cat "$ROOT/alacritty/.config/alacritty/alacritty.toml")"
assert_contains "$alacritty" 'program = "/opt/homebrew/bin/tmux"' "Alacritty starts tmux"

assert_contains "$(cat "$ROOT/nvim/.config/nvim/lua/luiz/core/keymaps.lua")" 'vim.g.mapleader = " "' "leader is Space"
assert_contains "$(cat "$ROOT/nvim/.config/nvim/lua/luiz/plugins/avante.lua")" 'provider = "cursor"' "Avante uses the Cursor provider"
assert_contains "$(cat "$ROOT/nvim/.config/nvim/lua/luiz/plugins/mcphub.lua")" 'luiz.mcphub.servers' "MCPHub loads the Cursor and Claude merge"
assert_contains "$(cat "$ROOT/nvim/.config/nvim/lua/luiz/plugins-setup.lua")" 'tag = "v0.2.2"' "Telescope is pinned to the Treesitter-compatible release"

for script in popup-toggle passelector passgenerator anmerkungen project-selection session-switch; do
  assert_executable "$ROOT/tmux/.config/tmux/scripts/$script"
done

for package in alias bashrc gitconfig gitconfig_personal gitconfig_work gitignore_global hushlogin inputrc zshenv zshrc alacritty brewfile claude cursor karabiner launchagents mise nvim skhd tmux yabai; do
  if [ -d "$ROOT/$package" ]; then
    pass "stow package exists: $package"
  else
    fail "missing stow package: $package"
  fi
done

assert_file "$ROOT/gitconfig/.gitconfig.example"
assert_file "$ROOT/gitconfig_personal/.gitconfig_personal.example"
assert_file "$ROOT/gitconfig_work/.gitconfig_work.example"

nvim --headless -u NONE -l "$ROOT/nvim/.config/nvim/tests/mcphub_servers_spec.lua"

finish
