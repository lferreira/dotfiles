#!/usr/bin/env bash
# popup-toggle must work when tmux starts with a GUI PATH that has no Homebrew.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONF="$ROOT/.config/tmux/tmux.conf"
SOCKET="popup-path-$$"
SESSION="toggle-path"
GUI_PATH="/usr/bin:/bin:/usr/sbin:/sbin"
TMUX_BIN="/opt/homebrew/bin/tmux"

cleanup() {
  "$TMUX_BIN" -L "$SOCKET" kill-server >/dev/null 2>&1 || true
}
trap cleanup EXIT

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

PATH="$GUI_PATH" "$TMUX_BIN" -L "$SOCKET" -f "$CONF" new-session -d -s "$SESSION"

server_path="$(PATH="$GUI_PATH" "$TMUX_BIN" -L "$SOCKET" show-environment -g PATH | sed 's/^PATH=//')"
echo "$server_path" | grep -q '/opt/homebrew/bin' || fail "tmux PATH is missing Homebrew: $server_path"

PATH="$GUI_PATH" "$TMUX_BIN" -L "$SOCKET" run-shell -t "$SESSION" 'command -v tmux >/dev/null' || fail "run-shell cannot find tmux"

python3 - "$SOCKET" "$SESSION" "$TMUX_BIN" <<'PY'
import os, pty, sys, time

socket, session, tmux_bin = sys.argv[1], sys.argv[2], sys.argv[3]
pid, fd = pty.fork()
if pid == 0:
    os.environ["TERM"] = "xterm-256color"
    os.environ["PATH"] = "/usr/bin:/bin:/usr/sbin:/sbin"
    os.execv(tmux_bin, [tmux_bin, "-L", socket, "attach-session", "-t", session])

time.sleep(0.8)
os.write(fd, b"\x02p")
time.sleep(1.0)
os.kill(pid, 15)
PY

PATH="$GUI_PATH" "$TMUX_BIN" -L "$SOCKET" has-session -t "${SESSION}-popup" || fail "popup session was not created"

echo "popup-toggle path unit/integration checks passed"
