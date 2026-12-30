#!/usr/bin/env bash
# GitHub macOS runners already have real home files. CI setup must still Stow.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=tests/helpers.sh
. "$ROOT/tests/helpers.sh"

fake_home="$(mktemp -d)"
cleanup() {
  rm -rf "$fake_home"
}
trap cleanup EXIT

printf 'runner bashrc\n' > "$fake_home/.bashrc"
printf 'runner gitconfig\n' > "$fake_home/.gitconfig"
printf 'runner zshrc\n' > "$fake_home/.zshrc"
mkdir -p "$fake_home/.config"

if HOME="$fake_home" bash "$ROOT/scripts/ci-prepare-home.sh"; then
  pass "CI home preparation accepts a runner-like HOME"
else
  fail "CI home preparation failed on a runner-like HOME"
fi

if HOME="$fake_home" bash "$ROOT/scripts/stow.sh"; then
  pass "Stow succeeds on a runner-like HOME"
else
  fail "Stow failed on a runner-like HOME"
fi

assert_symlink_to() {
  local path="$1"
  local expected="$2"
  local message="$3"
  if [ -L "$path" ] && [ "$(realpath "$path")" = "$(realpath "$expected")" ]; then
    pass "$message"
  else
    fail "$message"
  fi
}

assert_symlink_to "$fake_home/.bashrc" "$ROOT/bashrc/.bashrc" "runner .bashrc is linked to the repo"
assert_symlink_to "$fake_home/.gitconfig" "$ROOT/gitconfig/.gitconfig" "runner .gitconfig is linked to the repo"
assert_symlink_to "$fake_home/.zshrc" "$ROOT/zshrc/.zshrc" "runner .zshrc is linked to the repo"

if [ -f "$fake_home/.bashrc.before-dotfiles" ] && grep -Fq 'runner bashrc' "$fake_home/.bashrc.before-dotfiles"; then
  pass "original runner .bashrc is kept aside"
else
  fail "original runner .bashrc was not kept aside"
fi

finish
