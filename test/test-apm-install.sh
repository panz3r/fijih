#!/usr/bin/env bash
set -euo pipefail

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
TEMPORARY_ROOT=$(mktemp -d "${TMPDIR:-/tmp}/fiji-apm-test.XXXXXX")
CONSUMER="$TEMPORARY_ROOT/consumer"
AUDIT_REPORT="$TEMPORARY_ROOT/audit.json"
trap 'rm -rf "$TEMPORARY_ROOT"' EXIT HUP INT TERM

fail() {
  printf 'FAIL: %s\n' "$*" >&2
  exit 1
}

assert_file() {
  [ -s "$1" ] || fail "expected file: $1"
}

copilot_checksum() {
  if [ -f "$HOME/.copilot/mcp-config.json" ]; then
    cksum "$HOME/.copilot/mcp-config.json"
  else
    printf 'missing\n'
  fi
}

mkdir -p "$CONSUMER"
git -C "$CONSUMER" init -q
before_copilot=$(copilot_checksum)

(cd "$CONSUMER" && apm install "$ROOT" --target vscode)

assert_file "$CONSUMER/apm.yml"
assert_file "$CONSUMER/apm.lock.yaml"
assert_file "$CONSUMER/.vscode/mcp.json"
assert_file "$CONSUMER/.github/prompts/fiji-full-story-development.prompt.md"
assert_file "$CONSUMER/.agents/skills/fiji-full-story-development/SKILL.md"
assert_file "$CONSUMER/.agents/skills/fiji-full-story-development/references/lifecycle.md"
assert_file "$CONSUMER/.agents/skills/fiji-verify-evidence/SKILL.md"
assert_file "$CONSUMER/.agents/skills/fiji-verify-evidence/scripts/verify-git-evidence"
assert_file "$CONSUMER/.agents/skills/fiji-full-story-development/assets/licenses/FIJI-MIT.txt"
grep -F 'apm_modules/' "$CONSUMER/.gitignore" >/dev/null || fail "APM cache ignore is missing"

for server in \
  io.github.github/github-mcp-server \
  com.atlassian/atlassian-mcp-server \
  com.figma.mcp/mcp
do
  grep -F "\"$server\"" "$CONSUMER/.vscode/mcp.json" >/dev/null || fail "missing MCP server: $server"
done

printf '\nScratch consumer customization: preserve this line.\n' >> "$CONSUMER/AGENTS.md"
(cd "$CONSUMER" && apm install --frozen --target vscode)
grep -F 'Scratch consumer customization: preserve this line.' "$CONSUMER/AGENTS.md" >/dev/null || \
  fail "frozen replay overwrote project-owned AGENTS.md"

printf '\nTAMPERED FOR FIJI APM TEST\n' >> "$CONSUMER/.agents/skills/fiji-full-story-development/SKILL.md"
if (cd "$CONSUMER" && apm audit --ci -f json -o "$AUDIT_REPORT") >/dev/null 2>&1; then
  fail "APM audit accepted a tampered FIJI skill"
fi
(cd "$CONSUMER" && apm install --frozen --target vscode)
grep -F 'TAMPERED FOR FIJI APM TEST' "$CONSUMER/.agents/skills/fiji-full-story-development/SKILL.md" >/dev/null 2>&1 && \
  fail "frozen replay did not repair the tampered skill"
(cd "$CONSUMER" && apm audit --ci -f json -o "$AUDIT_REPORT") >/dev/null

(cd "$CONSUMER" && apm uninstall "$ROOT") >/dev/null
[ ! -e "$CONSUMER/.github/prompts/fiji-full-story-development.prompt.md" ] || fail "uninstall kept FIJI prompt"
[ ! -e "$CONSUMER/.agents/skills/fiji-full-story-development/SKILL.md" ] || fail "uninstall kept FIJI skill"
grep -F 'Scratch consumer customization: preserve this line.' "$CONSUMER/AGENTS.md" >/dev/null || \
  fail "uninstall removed project-owned AGENTS.md content"
grep -F 'apm_modules/' "$CONSUMER/.gitignore" >/dev/null || fail "uninstall removed APM-owned cache ignore"

after_copilot=$(copilot_checksum)
[ "$before_copilot" = "$after_copilot" ] || fail "FIJI changed user-level Copilot MCP configuration"

printf 'PASS: FIJI APM install, replay, repair, audit, and uninstall\n'
