#!/usr/bin/env bash
# choose-tree must hide popup sessions, and a switch from a popup must move the parent client.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONF="$ROOT/.config/tmux/tmux.conf"
SWITCH="$ROOT/.config/tmux/scripts/session-switch"
SOCKET="session-switch-$$"
TMUX_BIN="/opt/homebrew/bin/tmux"

cleanup() {
  "$TMUX_BIN" -L "$SOCKET" kill-server >/dev/null 2>&1 || true
}
trap cleanup EXIT

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

"$TMUX_BIN" -L "$SOCKET" -f "$CONF" new-session -d -s alpha
"$TMUX_BIN" -L "$SOCKET" new-session -d -s beta
"$TMUX_BIN" -L "$SOCKET" new-session -d -s alpha-popup

visible="$("$TMUX_BIN" -L "$SOCKET" list-sessions -f '#{!:#{m/r:-popup$,#{session_name}}}' -F '#{session_name}')"
echo "$visible" | grep -qx alpha || fail "alpha missing from filtered session list"
echo "$visible" | grep -qx beta || fail "beta missing from filtered session list"
if echo "$visible" | grep -qx alpha-popup; then
  fail "popup session is still listed"
fi

choose_tree="$("$TMUX_BIN" -L "$SOCKET" list-keys -T prefix w)"
echo "$choose_tree" | grep -q -- '-popup' || fail "choose-tree does not hide popup sessions: $choose_tree"
echo "$choose_tree" | grep -q 'session-switch' || fail "choose-tree does not use session-switch: $choose_tree"

python3 - "$SOCKET" "$TMUX_BIN" "$SWITCH" <<'PY'
import os, pty, sys, time, subprocess

socket, tmux_bin, switch = sys.argv[1], sys.argv[2], sys.argv[3]
pid, fd = pty.fork()
if pid == 0:
    os.environ["TERM"] = "xterm-256color"
    os.execv(tmux_bin, [tmux_bin, "-L", socket, "attach-session", "-t", "alpha"])

time.sleep(0.7)
os.write(fd, b"\x02p")
time.sleep(1.0)

clients = subprocess.check_output(
    [tmux_bin, "-L", socket, "list-clients", "-F", "#{client_name} #{client_session}"],
    text=True,
)
popup_client = None
parent_client = None
for line in clients.splitlines():
    name, session = line.split()
    if session == "alpha-popup":
        popup_client = name
    elif session == "alpha":
        parent_client = name

if not popup_client or not parent_client:
    raise SystemExit(f"FAIL: expected parent and popup clients, got:\n{clients}")

env = os.environ.copy()
env["TMUX"] = subprocess.check_output(
    [tmux_bin, "-L", socket, "display-message", "-p", "-c", popup_client, "#{socket_path},#{pid},#{session_id}"],
    text=True,
).strip()
# session-switch uses the default tmux socket unless TMUX_BIN/SOCKET is honored.
# Drive it through the test server explicitly.
subprocess.check_call(
    [tmux_bin, "-L", socket, "run-shell", "-t", "alpha-popup", f"{switch} beta"]
)
time.sleep(0.5)

clients_after = subprocess.check_output(
    [tmux_bin, "-L", socket, "list-clients", "-F", "#{client_name} #{client_session}"],
    text=True,
)
parent_session = None
popup_still_attached = False
for line in clients_after.splitlines():
    name, session = line.split()
    if name == parent_client:
        parent_session = session
    if name == popup_client and session == "beta":
        popup_still_attached = True

if parent_session != "beta":
    raise SystemExit(
        f"FAIL: parent client stayed on {parent_session!r}, expected beta\n{clients_after}"
    )
if popup_still_attached:
    raise SystemExit(
        f"FAIL: popup client opened beta inside the popup\n{clients_after}"
    )

os.kill(pid, 15)
PY

echo "session-switch checks passed"
