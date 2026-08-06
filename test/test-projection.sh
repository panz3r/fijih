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
assert_file "$CONSUMER/.agents/skills/fiji-diagnostic/SKILL.md"
assert_file "$CONSUMER/.agents/skills/fiji-draft-work-item/SKILL.md"
assert_file "$CONSUMER/.agents/skills/fiji-deliver-change/SKILL.md"
assert_file "$CONSUMER/.agents/skills/fiji-full-story-development/SKILL.md"
assert_file "$CONSUMER/.agents/skills/fiji-verify-evidence/SKILL.md"
assert_file "$CONSUMER/.github/prompts/fiji-diagnostic.prompt.md"
assert_file "$CONSUMER/.github/prompts/fiji-full-story-development.prompt.md"
assert_file "$CONSUMER/_fiji/core/workflows/full-story-development/references/lifecycle.md"
assert_file "$CONSUMER/_fiji/core/workflows/full-story-development/references/resume.md"
assert_file "$CONSUMER/_fiji/core/workflows/full-story-development/references/phase-contract.md"

grep -F '# FIJI-GENERATED source=' "$CONSUMER/.agents/skills/fiji-diagnostic/SKILL.md" >/dev/null || \
  fail "generated marker is missing"
grep -F 'agent: agent' "$CONSUMER/.github/prompts/fiji-full-story-development.prompt.md" >/dev/null || \
  fail "orchestrator prompt no longer runs in the generic built-in agent mode"
grep -F 'Do not edit files, execute any command except the installed read-only git verifier, call mutating Jira or GitHub operations' \
  "$CONSUMER/.agents/skills/fiji-verify-evidence/SKILL.md" >/dev/null || \
  fail "verify-evidence skill lacks its no-mutation boundary"
grep -F $'worktree_clean\tfalse' "$TEMPORARY_ROOT/git-evidence.tsv" >/dev/null || \
  fail "read-only git verifier did not report the uncommitted installation state"
grep -F 'fiji/phase-result/v1' "$CONSUMER/.agents/skills/fiji-deliver-change/SKILL.md" >/dev/null || \
  fail "phase result contract is missing"
grep -F '_fiji/core/workflows/full-story-development/references/lifecycle.md' \
  "$CONSUMER/.agents/skills/fiji-full-story-development/SKILL.md" >/dev/null || \
  fail "full-story skill does not reference installed lifecycle guidance"
grep -F 'evidence.tool_availability' \
  "$CONSUMER/_fiji/core/workflows/full-story-development/references/lifecycle.md" >/dev/null || \
  fail "installed lifecycle lacks capability preflight"
grep -F 'Expected absence after verified cleanup always takes precedence' \
  "$CONSUMER/_fiji/core/workflows/full-story-development/references/resume.md" >/dev/null || \
  fail "installed resume protocol lacks cleanup precedence"

assert_ignored '_fiji/VERSION'
assert_ignored '.agents/skills/fiji-diagnostic/SKILL.md'
assert_ignored '.agents/skills/fiji-draft-work-item/SKILL.md'
assert_ignored '.agents/skills/fiji-full-story-development/SKILL.md'
assert_ignored '.github/prompts/fiji-diagnostic.prompt.md'
assert_ignored '.github/prompts/fiji-full-story-development.prompt.md'

printf '# Active work item\n' > "$CONSUMER/_plans/fiji-work-items/FIJI-TEST-1.md"
printf 'scratch\n' > "$CONSUMER/_plans/fiji-work-items/example.tmp"
assert_trackable '_plans/fiji-work-items/FIJI-TEST-1.md'
assert_ignored '_plans/fiji-work-items/example.tmp'

/bin/bash "$CONSUMER/_fiji/tools/project" --target "$CONSUMER"

[ "$(grep -c '^# BEGIN FIJI MANAGED$' "$CONSUMER/.agents/skills/.gitignore")" -eq 1 ] || \
  fail "managed ignore block is not idempotent"

/bin/bash "$CONSUMER/_fiji/tools/verify-projections" --target "$CONSUMER"
printf '\nTampered\n' >> "$CONSUMER/.agents/skills/fiji-diagnostic/SKILL.md"
if /bin/bash "$CONSUMER/_fiji/tools/verify-projections" --target "$CONSUMER" >/dev/null 2>&1; then
  fail "tampered projection passed verification"
fi
/bin/bash "$CONSUMER/_fiji/tools/project" --target "$CONSUMER"
/bin/bash "$CONSUMER/_fiji/tools/validate" --target "$CONSUMER"

printf 'PASS: FIJI projection foundation\n'
