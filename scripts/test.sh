#!/usr/bin/env bash
# Run the unit, integration, and end-to-end suites.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

status=0

run_suite() {
  local name="$1"
  shift
  echo
  echo "Running $name tests"
  if "$@"; then
    echo "$name tests passed"
  else
    echo "$name tests failed" >&2
    status=1
  fi
}

run_suite unit bash "$ROOT/tests/unit.sh"
run_suite integration bash "$ROOT/tests/integration.sh"
run_suite e2e bash "$ROOT/tests/e2e.sh"

exit "$status"
