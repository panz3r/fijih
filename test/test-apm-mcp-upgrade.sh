#!/usr/bin/env bash
set -euo pipefail

ROOT=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
TEMPORARY_ROOT=$(mktemp -d "${TMPDIR:-/tmp}/fiji-apm-upgrade.XXXXXX")
PACKAGE="$TEMPORARY_ROOT/package"
CONSUMER="$TEMPORARY_ROOT/consumer"
trap 'rm -rf "$TEMPORARY_ROOT"' EXIT HUP INT TERM

fail() {
  printf 'FAIL: %s\n' "$*" >&2
  exit 1
}

# Closed stdin keeps the real install code path but makes any unexpected apm
# prompt abort immediately instead of hanging the test on a TTY read.
apm_ci() {
  apm "$@" < /dev/null
}

copilot_checksum() {
  if [ -f "$HOME/.copilot/mcp-config.json" ]; then
    cksum "$HOME/.copilot/mcp-config.json"
  else
    printf 'missing\n'
  fi
}

mkdir -p "$PACKAGE" "$CONSUMER"
cp -R "$ROOT/.apm" "$PACKAGE/.apm"
cp "$ROOT/test/fixtures/apm-upgrade/v1.apm.yml" "$PACKAGE/apm.yml"
git -C "$CONSUMER" init -q
before_copilot=$(copilot_checksum)

(cd "$CONSUMER" && apm_ci install "$PACKAGE" --target vscode)
grep -F '"io.github.github/github-mcp-server"' "$CONSUMER/.vscode/mcp.json" >/dev/null || \
  fail "v1 install lacks GitHub MCP"
if grep -E 'com\.atlassian|com\.figma' "$CONSUMER/.vscode/mcp.json" >/dev/null; then
  fail "v1 install unexpectedly contains v2 MCPs"
fi

cp "$ROOT/test/fixtures/apm-upgrade/v2.apm.yml" "$PACKAGE/apm.yml"
(cd "$CONSUMER" && apm_ci install "$PACKAGE" --target vscode)

for server in \
  io.github.github/github-mcp-server \
  com.atlassian/atlassian-mcp-server \
  com.figma.mcp/mcp
do
  grep -F "\"$server\"" "$CONSUMER/.vscode/mcp.json" >/dev/null || fail "upgraded config lacks MCP: $server"
  grep -F "$server" "$CONSUMER/apm.lock.yaml" >/dev/null || fail "upgraded lockfile lacks MCP: $server"
done

cp "$ROOT/test/fixtures/apm-upgrade/v3.apm.yml" "$PACKAGE/apm.yml"
(cd "$CONSUMER" && apm_ci install "$PACKAGE" --target vscode)
grep -F '"figma"' "$CONSUMER/.vscode/mcp.json" >/dev/null || fail "renamed config lacks the figma MCP"
if grep -F 'com.figma.mcp/mcp' "$CONSUMER/.vscode/mcp.json" >/dev/null; then
  fail "renamed config kept the registry-named Figma MCP"
fi

(cd "$CONSUMER" && apm_ci uninstall "$PACKAGE")
after_copilot=$(copilot_checksum)
[ "$before_copilot" = "$after_copilot" ] || fail "MCP upgrade changed user-level Copilot configuration"

printf 'PASS: FIJIₕ APM MCP upgrade convergence\n'
