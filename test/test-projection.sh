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

assert_file "$CONSUMER/_fiji/VERSION"
assert_file "$CONSUMER/_fiji/LICENSE"
assert_file "$CONSUMER/_fiji/LICENSES/BMAD-METHOD-MIT.txt"
assert_file "$CONSUMER/.github/agents/fiji-diagnostic.agent.md"
assert_file "$CONSUMER/.agents/skills/fiji-diagnostic/SKILL.md"
assert_file "$CONSUMER/.github/prompts/fiji-diagnostic.prompt.md"
assert_file "$CONSUMER/docs/fiji/project-policy.md"

grep -F '# FIJI-GENERATED source=' "$CONSUMER/.github/agents/fiji-diagnostic.agent.md" >/dev/null || \
  fail "generated marker is missing"

assert_ignored '_fiji/VERSION'
assert_ignored '.github/agents/fiji-diagnostic.agent.md'
assert_ignored '.agents/skills/fiji-diagnostic/SKILL.md'
assert_ignored '.github/prompts/fiji-diagnostic.prompt.md'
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
