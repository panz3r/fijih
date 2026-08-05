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

mkdir -p "$CONSUMER/_fiji"
printf 'legacy\n' > "$CONSUMER/_fiji/VERSION"
if /bin/bash "$ROOT/scripts/fiji-install" --target "$CONSUMER" --skip-audit >/dev/null 2>&1; then
  fail "APM wrapper accepted a legacy fallback snapshot"
fi
rm -rf "$CONSUMER/_fiji"

/bin/bash "$ROOT/scripts/fiji-install" --target "$CONSUMER" --skip-audit

assert_file "$CONSUMER/apm.yml"
assert_file "$CONSUMER/apm.lock.yaml"
assert_file "$CONSUMER/.vscode/mcp.json"
assert_file "$CONSUMER/.github/agents/fiji-orchestrator.agent.md"
assert_file "$CONSUMER/.github/prompts/fiji-full-story-development.prompt.md"
assert_file "$CONSUMER/.agents/skills/fiji-full-story-development/SKILL.md"
assert_file "$CONSUMER/.agents/skills/fiji-full-story-development/references/providers/jira.md"
assert_file "$CONSUMER/.agents/skills/fiji-full-story-development/assets/licenses/BMAD-METHOD-MIT.txt"
assert_file "$CONSUMER/.agents/skills/fiji-full-story-development/scripts/fiji-uninstall"
assert_file "$CONSUMER/docs/fiji/project-policy.md"
grep -F 'apm_modules/' "$CONSUMER/.gitignore" >/dev/null || fail "APM cache ignore is missing"

for server in \
  io.github.github/github-mcp-server \
  com.atlassian/atlassian-mcp-server \
  com.figma.mcp/mcp
do
  grep -F "\"$server\"" "$CONSUMER/.vscode/mcp.json" >/dev/null || fail "missing MCP server: $server"
done

printf '\nScratch consumer customization: preserve this line.\n' >> "$CONSUMER/docs/fiji/project-policy.md"
/bin/bash "$ROOT/scripts/fiji-install" --target "$CONSUMER" --frozen --skip-audit
grep -F 'Scratch consumer customization: preserve this line.' "$CONSUMER/docs/fiji/project-policy.md" >/dev/null || \
  fail "frozen replay overwrote project policy"

printf '\nTAMPERED FOR FIJI APM TEST\n' >> "$CONSUMER/.github/agents/fiji-orchestrator.agent.md"
if (cd "$CONSUMER" && apm audit --ci -f json -o "$AUDIT_REPORT") >/dev/null 2>&1; then
  fail "APM audit accepted a tampered FIJI agent"
fi
/bin/bash "$ROOT/scripts/fiji-install" --target "$CONSUMER" --frozen --skip-audit
grep -F 'TAMPERED FOR FIJI APM TEST' "$CONSUMER/.github/agents/fiji-orchestrator.agent.md" >/dev/null 2>&1 && \
  fail "frozen replay did not repair the tampered agent"
(cd "$CONSUMER" && apm audit --ci -f json -o "$AUDIT_REPORT") >/dev/null

/bin/bash "$ROOT/scripts/fiji-uninstall" --target "$CONSUMER" >/dev/null
[ ! -e "$CONSUMER/.github/agents/fiji-orchestrator.agent.md" ] || fail "uninstall kept FIJI agent"
[ ! -e "$CONSUMER/.agents/skills/fiji-full-story-development/SKILL.md" ] || fail "uninstall kept FIJI skill"
grep -F 'Scratch consumer customization: preserve this line.' "$CONSUMER/docs/fiji/project-policy.md" >/dev/null || \
  fail "uninstall removed project policy"
for ignore_file in \
  "$CONSUMER/_plans/fiji-work-items/.gitignore" \
  "$CONSUMER/.agents/skills/.gitignore" \
  "$CONSUMER/.github/agents/.gitignore" \
  "$CONSUMER/.github/prompts/.gitignore"
do
  [ ! -e "$ignore_file" ] || fail "uninstall kept FIJI-managed ignore file: $ignore_file"
done
grep -F 'apm_modules/' "$CONSUMER/.gitignore" >/dev/null || fail "uninstall removed APM-owned cache ignore"

after_copilot=$(copilot_checksum)
[ "$before_copilot" = "$after_copilot" ] || fail "FIJI changed user-level Copilot MCP configuration"

printf 'PASS: FIJI APM install, replay, repair, audit, and uninstall\n'
