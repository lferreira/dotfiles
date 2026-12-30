#!/usr/bin/env bash
# Shared helpers for the dotfiles test suites.

failures=0

fail() {
  echo "FAIL: $*" >&2
  failures=$((failures + 1))
}

pass() {
  echo "PASS: $*"
}

assert_eq() {
  local actual="$1"
  local expected="$2"
  local message="$3"
  if [ "$actual" = "$expected" ]; then
    pass "$message"
  else
    fail "$message (expected '$expected', got '$actual')"
  fi
}

assert_contains() {
  local haystack="$1"
  local needle="$2"
  local message="$3"
  if printf '%s' "$haystack" | grep -Fq -- "$needle"; then
    pass "$message"
  else
    fail "$message (missing '$needle')"
  fi
}

assert_file() {
  local path="$1"
  if [ -f "$path" ]; then
    pass "file exists: $path"
  else
    fail "missing file: $path"
  fi
}

assert_executable() {
  local path="$1"
  if [ -x "$path" ]; then
    pass "executable: $path"
  else
    fail "not executable: $path"
  fi
}

finish() {
  if [ "$failures" -ne 0 ]; then
    echo "$failures test(s) failed" >&2
    exit 1
  fi
}
