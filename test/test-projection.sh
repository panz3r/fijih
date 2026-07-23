#!/usr/bin/env bash
set -euo pipefail

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
TEMPORARY_ROOT=$(mktemp -d "${TMPDIR:-/tmp}/fijih-test.XXXXXX")
CONSUMER="$TEMPORARY_ROOT/consumer"
trap 'rm -rf "$TEMPORARY_ROOT"' EXIT HUP INT TERM

fail() {
  printf 'FAIL: %s\n' "$*" >&2
  exit 1
}

assert_file() {
  [ -f "$1" ] || fail "expected file: $1"
}

assert_ignored() {
  git -C "$CONSUMER" check-ignore -q "$1" || fail "expected ignored path: $1"
}

assert_trackable() {
  if git -C "$CONSUMER" check-ignore -q "$1"; then
    fail "expected trackable path: $1"
  fi
}

mkdir -p "$CONSUMER"
git -C "$CONSUMER" init -q

/bin/bash "$ROOT/tools/validate"
/bin/bash "$ROOT/tools/install" --target "$CONSUMER"
/bin/bash "$CONSUMER/_fiji/tools/verify-git-evidence" --target "$CONSUMER" > "$TEMPORARY_ROOT/git-evidence.tsv"

assert_file "$CONSUMER/_fiji/VERSION"
assert_file "$CONSUMER/_fiji/LICENSE"
assert_file "$CONSUMER/_fiji/LICENSES/BMAD-METHOD-MIT.txt"
assert_file "$CONSUMER/_fiji/providers/jira/PROVIDER.md"
assert_file "$CONSUMER/_fiji/providers/github/PROVIDER.md"
assert_file "$CONSUMER/_fiji/providers/git/PROVIDER.md"
assert_file "$CONSUMER/_fiji/providers/figma/PROVIDER.md"
assert_file "$CONSUMER/_fiji/providers/local/PROVIDER.md"
assert_file "$CONSUMER/.github/agents/fiji-diagnostic.agent.md"
assert_file "$CONSUMER/.github/agents/fiji-orchestrator.agent.md"
assert_file "$CONSUMER/.github/agents/fiji-evidence-verifier.agent.md"
assert_file "$CONSUMER/.github/agents/fiji-developer.agent.md"
assert_file "$CONSUMER/.agents/skills/fiji-diagnostic/SKILL.md"
assert_file "$CONSUMER/.agents/skills/fiji-draft-work-item/SKILL.md"
assert_file "$CONSUMER/.agents/skills/fiji-deliver-change/SKILL.md"
assert_file "$CONSUMER/.agents/skills/fiji-full-story-development/SKILL.md"
assert_file "$CONSUMER/.github/prompts/fiji-diagnostic.prompt.md"
assert_file "$CONSUMER/.github/prompts/fiji-full-story-development.prompt.md"
assert_file "$CONSUMER/_fiji/core/workflows/full-story-development/references/lifecycle.md"
assert_file "$CONSUMER/_fiji/core/workflows/full-story-development/references/resume.md"
assert_file "$CONSUMER/_fiji/core/workflows/full-story-development/references/phase-contract.md"
assert_file "$CONSUMER/docs/fiji/project-policy.md"

grep -F '# FIJI-GENERATED source=' "$CONSUMER/.github/agents/fiji-diagnostic.agent.md" >/dev/null || \
  fail "generated marker is missing"
grep -F 'tools: [read, search, agent]' "$CONSUMER/.github/agents/fiji-orchestrator.agent.md" >/dev/null || \
  fail "orchestrator tool boundary changed"
grep -F 'atlassian-mcp/getJiraIssue' "$CONSUMER/.github/agents/fiji-evidence-verifier.agent.md" >/dev/null || \
  fail "evidence verifier lacks read-only Jira access"
if grep -E 'editJiraIssue|transitionJiraIssue|create_pull_request|update_pull_request' \
  "$CONSUMER/.github/agents/fiji-evidence-verifier.agent.md" >/dev/null; then
  fail "evidence verifier declares a mutating provider tool"
fi
grep -F $'worktree_clean\tfalse' "$TEMPORARY_ROOT/git-evidence.tsv" >/dev/null || \
  fail "read-only git verifier did not report the uncommitted installation state"
grep -F 'fiji/phase-result/v1' "$CONSUMER/.agents/skills/fiji-deliver-change/SKILL.md" >/dev/null || \
  fail "phase result contract is missing"
grep -F '_fiji/core/workflows/full-story-development/references/lifecycle.md' \
  "$CONSUMER/.agents/skills/fiji-full-story-development/SKILL.md" >/dev/null || \
  fail "full-story skill does not reference installed lifecycle guidance"
grep -F 'evidence.provider_capabilities' \
  "$CONSUMER/_fiji/core/workflows/full-story-development/references/lifecycle.md" >/dev/null || \
  fail "installed lifecycle lacks provider capability preflight"
grep -F 'Expected absence after verified cleanup always takes precedence' \
  "$CONSUMER/_fiji/core/workflows/full-story-development/references/resume.md" >/dev/null || \
  fail "installed resume protocol lacks cleanup precedence"

assert_ignored '_fiji/VERSION'
assert_ignored '.github/agents/fiji-diagnostic.agent.md'
assert_ignored '.github/agents/fiji-orchestrator.agent.md'
assert_ignored '.github/agents/fiji-evidence-verifier.agent.md'
assert_ignored '.agents/skills/fiji-diagnostic/SKILL.md'
assert_ignored '.agents/skills/fiji-draft-work-item/SKILL.md'
assert_ignored '.agents/skills/fiji-full-story-development/SKILL.md'
assert_ignored '.github/prompts/fiji-diagnostic.prompt.md'
assert_ignored '.github/prompts/fiji-full-story-development.prompt.md'
assert_trackable 'docs/fiji/project-policy.md'

printf '# Active work item\n' > "$CONSUMER/_plans/fiji-work-items/FIJI-TEST-1.md"
printf 'scratch\n' > "$CONSUMER/_plans/fiji-work-items/example.tmp"
assert_trackable '_plans/fiji-work-items/FIJI-TEST-1.md'
assert_ignored '_plans/fiji-work-items/example.tmp'

printf '# Project-owned customization\n' > "$CONSUMER/docs/fiji/project-policy.md"
/bin/bash "$CONSUMER/_fiji/tools/project" --target "$CONSUMER"
grep -F '# Project-owned customization' "$CONSUMER/docs/fiji/project-policy.md" >/dev/null || \
  fail "project policy was overwritten"

[ "$(grep -c '^# BEGIN FIJI MANAGED$' "$CONSUMER/.github/agents/.gitignore")" -eq 1 ] || \
  fail "managed ignore block is not idempotent"

/bin/bash "$CONSUMER/_fiji/tools/verify-projections" --target "$CONSUMER"
printf '\nTampered\n' >> "$CONSUMER/.github/agents/fiji-diagnostic.agent.md"
if /bin/bash "$CONSUMER/_fiji/tools/verify-projections" --target "$CONSUMER" >/dev/null 2>&1; then
  fail "tampered projection passed verification"
fi
/bin/bash "$CONSUMER/_fiji/tools/project" --target "$CONSUMER"
/bin/bash "$CONSUMER/_fiji/tools/validate" --target "$CONSUMER"

printf 'PASS: FIJI projection foundation\n'
