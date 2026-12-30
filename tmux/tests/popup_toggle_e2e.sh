#!/usr/bin/env bash
# Ctrl-b p must open the companion popup when tmux starts with a GUI PATH.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONF="$ROOT/.config/tmux/tmux.conf"
SOCKET="popup-e2e-$$"
SESSION="toggle-e2e"
GUI_PATH="/usr/bin:/bin:/usr/sbin:/sbin"
TMUX_BIN="/opt/homebrew/bin/tmux"

cleanup() {
  "$TMUX_BIN" -L "$SOCKET" kill-server >/dev/null 2>&1 || true
}
trap cleanup EXIT

PATH="$GUI_PATH" "$TMUX_BIN" -L "$SOCKET" -f "$CONF" new-session -d -s "$SESSION"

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

if ! PATH="$GUI_PATH" "$TMUX_BIN" -L "$SOCKET" has-session -t "${SESSION}-popup"; then
  echo "FAIL: Ctrl-b p did not create the popup session" >&2
  PATH="$GUI_PATH" "$TMUX_BIN" -L "$SOCKET" show-messages | tail -n 20 >&2
  exit 1
fi

echo "popup-toggle e2e check passed"
