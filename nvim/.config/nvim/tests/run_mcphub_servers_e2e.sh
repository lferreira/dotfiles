#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"
PROJECT="$TMP/project"
SERVER="$ROOT/tests/mcp_fixture_server.py"

cleanup() {
  lsof -tiTCP:37375 -sTCP:LISTEN | xargs kill >/dev/null 2>&1 || true
  rm -rf "$TMP"
}
trap cleanup EXIT
lsof -tiTCP:37375 -sTCP:LISTEN | xargs kill >/dev/null 2>&1 || true

mkdir -p "$PROJECT"

cat >"$TMP/cursor-mcp.json" <<EOF
{"mcpServers":{"cursor_e2e":{"command":"python3","args":["$SERVER"]}}}
EOF

cat >"$TMP/claude.json" <<EOF
{"mcpServers":{"claude_user_e2e":{"command":"python3","args":["$SERVER"]}},"projects":{"$PROJECT":{"mcpServers":{"claude_local_e2e":{"command":"python3","args":["$SERVER"]}}}}}
EOF

cat >"$PROJECT/.mcp.json" <<EOF
{"mcpServers":{"claude_project_e2e":{"command":"python3","args":["$SERVER"]}}}
EOF

export MCPHUB_CURSOR_CONFIG="$TMP/cursor-mcp.json"
export MCPHUB_CLAUDE_JSON="$TMP/claude.json"
export MCPHUB_CLAUDE_DESKTOP="$TMP/missing-desktop.json"
export MCPHUB_SERVERS_OUTPUT="$TMP/servers.json"
export MCPHUB_PORT="37375"

cd "$PROJECT"
nvim --headless -u "$ROOT/init.lua" -c "luafile $ROOT/tests/mcphub_servers_e2e.lua"
