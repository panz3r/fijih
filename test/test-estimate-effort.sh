#!/usr/bin/env bash
set -euo pipefail

ROOT=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
SCRIPT="$ROOT/.apm/skills/fiji-orchestrate-development/scripts/estimate-effort"
TEMPORARY_ROOT=$(mktemp -d "${TMPDIR:-/tmp}/fiji-estimate-effort-test.XXXXXX")
trap 'rm -rf "$TEMPORARY_ROOT"' EXIT HUP INT TERM
ITEM="$TEMPORARY_ROOT/work-item.md"
PLAN="$TEMPORARY_ROOT/plan-result.json"

fail() {
  printf 'FAIL: %s\n' "$*" >&2
  exit 1
}

# Writes a work item: <tasks> <criteria> <ci criteria> <operational line> <testing line> <product context line>.
work_item() {
  local tasks=$1 criteria=$2 ci=$3 operational=$4 testing=$5 product=$6 i
  {
    printf -- '---\nschema: fiji/work-item/v1\nid: T-1\n---\n\n# Work Item T-1: Test\n\n'
    printf '## Product Context\n\n%s\n\n## Acceptance Criteria\n\n' "$product"
    i=1
    while [ "$i" -le "$criteria" ]; do
      if [ "$i" -le "$ci" ]; then
        printf '%s. (verify: ci) Behaviour %s.\n' "$i" "$i"
      else
        printf '%s. Behaviour %s.\n' "$i" "$i"
      fi
      i=$((i + 1))
    done
    printf '\n## Tasks and Subtasks\n\n'
    i=1
    while [ "$i" -le "$tasks" ]; do
      printf -- '- [ ] Task %s (AC: 1)\n  - [ ] Subtask that is not counted\n' "$i"
      i=$((i + 1))
    done
    printf '\n## Testing Strategy\n\n%s\n\n## Operational Requirements\n\n%s\n\n## Change Log\n' "$testing" "$operational"
  } > "$ITEM"
}

# Runs the script and checks one jq expression against the expected value.
expect() {
  local label=$1 filter=$2 want=$3 got
  shift 3
  got=$("$SCRIPT" --work-item "$ITEM" "$@" | jq -r "$filter")
  [ "$got" = "$want" ] || fail "$label: expected $filter = $want, got $got"
}

NONE='None — delivery depends only on in-repository configuration.'
UNIT='Unit tests for the store.'

# Baseline: one task, one criterion, nothing else.
work_item 1 1 0 "$NONE" "$UNIT" 'Bookmarks page.'
expect 'baseline score' .score 0
expect 'baseline class' .class light
expect 'baseline source' .source rubric
expect 'subtasks are not counted' .signals.tasks 1
expect 'no plan estimate' .signals.plan_estimate null

# Tasks: 3 -> 0, 4 -> +1, 8 -> +1, 9 -> +2.
work_item 3 1 0 "$NONE" "$UNIT" ''; expect 'tasks 3' .score 0
work_item 4 1 0 "$NONE" "$UNIT" ''; expect 'tasks 4' .score 1
work_item 8 1 0 "$NONE" "$UNIT" ''; expect 'tasks 8' .score 1
work_item 9 1 0 "$NONE" "$UNIT" ''; expect 'tasks 9' .score 2

# Criteria: 2 -> 0, 3 -> +1, 5 -> +1, 6 -> +2.
work_item 1 2 0 "$NONE" "$UNIT" ''; expect 'criteria 2' .score 0
work_item 1 3 0 "$NONE" "$UNIT" ''; expect 'criteria 3' .score 1
work_item 1 5 0 "$NONE" "$UNIT" ''; expect 'criteria 5' .score 1
work_item 1 6 0 "$NONE" "$UNIT" ''; expect 'criteria 6' .score 2

# A (verify: ci) criterion: +1 however many.
work_item 1 2 2 "$NONE" "$UNIT" ''; expect 'ci criteria' .score 1
expect 'ci criteria counted' .signals.ci_criteria 2

# Operational Requirements other than None: +1.
work_item 1 1 0 'Set the STRIPE_KEY secret in production.' "$UNIT" ''; expect 'operational' .score 1
work_item 1 1 0 '- None.' "$UNIT" ''; expect 'operational none bullet' .score 0
work_item 1 1 0 'Nonessential config only.' "$UNIT" ''; expect 'operational word starting with none' .score 1

# Testing Strategy naming migration, integration, end-to-end, or design work: +1.
for word in 'a migration test' 'Integration tests against the API' 'an end-to-end check' 'design review'; do
  work_item 1 1 0 "$NONE" "$word" ''; expect "testing: $word" .score 1
done

for word in 'No migration needed.' 'Design: n/a' 'A redesigned designer view' 'Unit tests only.'; do
  work_item 1 1 0 "$NONE" "$word" ''; expect "testing not scored: $word" .score 0
done
work_item 1 1 0 "$NONE" 'Playwright e2e for the page' ''; expect 'testing: e2e' .score 1
work_item 1 1 0 "$NONE" 'Integration tests cover the no-results state' ''; expect 'testing: no- inside a line' .score 1

# A Figma URL in Product Context: +1.
work_item 1 1 0 "$NONE" "$UNIT" 'Design: https://www.figma.com/file/abc'; expect 'figma' .score 1

# Plan result risks and estimate.
work_item 1 1 0 "$NONE" "$UNIT" ''
printf '{"risks":["Unclear owner."],"evidence":{}}' > "$PLAN"
expect 'plan risks' .score 1 --plan-result "$PLAN"
printf '{"risks":["Question: Include archived items? (default: no)","permission: toggle the flag in staging"],"evidence":{}}' > "$PLAN"
expect 'questions and permissions are not open risks' .signals.open_risks 0 --plan-result "$PLAN"
expect 'questions and permissions score nothing' .score 0 --plan-result "$PLAN"
printf '{"risks":["Question: Include archived items? (default: no)","Unverified: Figma frame unread."],"evidence":{}}' > "$PLAN"
expect 'unverified reads are open risks' .signals.open_risks 1 --plan-result "$PLAN"
printf '{"risks":[{"note":"x"},null,"  Question: indented (default: no)"],"evidence":{}}' > "$PLAN"
expect 'non-string risks count, indented questions do not' .signals.open_risks 2 --plan-result "$PLAN"
printf '{"risks":"not a list","evidence":{}}' > "$PLAN"
if "$SCRIPT" --work-item "$ITEM" --plan-result "$PLAN" 2>/dev/null; then fail 'non-array risks accepted'; fi
printf '{"risks":[],"evidence":{"effort_estimate":{"class":"standard","rationale":"Two packages."}}}' > "$PLAN"
expect 'plan estimate standard score' .score 1 --plan-result "$PLAN"
expect 'plan estimate raises class' .class standard --plan-result "$PLAN"
expect 'plan estimate source' .source plan --plan-result "$PLAN"
printf '{"risks":[],"evidence":{"effort_estimate":"deep"}}' > "$PLAN"
expect 'plan estimate deep score' .score 2 --plan-result "$PLAN"
expect 'plan estimate deep class' .class deep --plan-result "$PLAN"

# The Plan estimate never lowers the rubric class.
work_item 9 6 1 'Rotate the key.' "$UNIT" ''
printf '{"risks":[],"evidence":{"effort_estimate":"light"}}' > "$PLAN"
expect 'light estimate does not lower' .class deep --plan-result "$PLAN"
expect 'light estimate source' .source rubric --plan-result "$PLAN"

# Class boundaries: 1 -> light, 2 -> standard, 4 -> standard, 5 -> deep.
work_item 4 1 0 "$NONE" "$UNIT" ''; expect 'score 1' .class light
work_item 9 1 0 "$NONE" "$UNIT" ''; expect 'score 2' .class standard
work_item 9 6 0 "$NONE" "$UNIT" ''; expect 'score 4' .class standard
work_item 9 6 1 "$NONE" "$UNIT" ''; expect 'score 5' .class deep

# Fenced code and the frontmatter are not counted.
work_item 1 1 0 "$NONE" "$UNIT" ''
# shellcheck disable=SC2016 # literal backticks are part of the written text
printf '\n## Tasks and Subtasks\n\n```\n- [ ] not a task\n```\n' >> "$ITEM"
expect 'fenced task ignored' .signals.tasks 1

# A recorded routing block is a floor, kept with its source.
work_item 1 1 0 "$NONE" "$UNIT" ''
{ printf -- '---\nschema: fiji/work-item/v1\nrouting:\n  class: deep\n  source: "user"\n  implementation_tier: "deep"\nquality:\n  gate: pending\n'; tail -n +4 "$ITEM"; } > "$ITEM.new"
mv "$ITEM.new" "$ITEM"
expect 'floor raises class' .class deep
expect 'floor keeps source' .source user
expect 'floor signal' .signals.recorded_floor deep
expect 'floor keeps score' .score 0
work_item 9 6 1 "$NONE" "$UNIT" ''
{ printf -- '---\nschema: fiji/work-item/v1\nrouting:\n  class: light\n  source: rubric\n  implementation_tier: light\n'; tail -n +4 "$ITEM"; } > "$ITEM.new"
mv "$ITEM.new" "$ITEM"
expect 'floor below the class' .class deep
expect 'floor below keeps rubric source' .source rubric

# CRLF line endings, a heading with a trailing space, and an indented fence.
work_item 4 3 0 "$NONE" "$UNIT" ''
CR=$(printf '\r')
while IFS= read -r l; do printf '%s%s\n' "$l" "$CR"; done < "$ITEM" > "$ITEM.new"
mv "$ITEM.new" "$ITEM"
expect 'crlf tasks' .signals.tasks 4
expect 'crlf criteria' .signals.criteria 3
work_item 1 1 0 "$NONE" "$UNIT" ''
printf '\n## Tasks and Subtasks \n\n- [ ] Extra task\n' >> "$ITEM"
expect 'heading with trailing space' .signals.tasks 2
# shellcheck disable=SC2016 # literal backticks are part of the written text
printf '  ```\n- [ ] fenced task\n  ```\n' >> "$ITEM"
expect 'indented fence ignored' .signals.tasks 2

# The shipped template parses as written.
cp "$ROOT/.apm/skills/fiji-orchestrate-development/assets/templates/work-item.md" "$ITEM"
expect 'template tasks' .signals.tasks 1
expect 'template criteria' .signals.criteria 2
expect 'template ci criteria' .signals.ci_criteria 1
expect 'template operational' .signals.operational_requirements false
expect 'template score' .score 1
expect 'template class' .class light

# Errors.
if "$SCRIPT" --work-item "$TEMPORARY_ROOT/missing.md" 2>/dev/null; then fail 'missing work item accepted'; fi
printf '{"evidence":{"effort_estimate":"huge"}}' > "$PLAN"
if "$SCRIPT" --work-item "$ITEM" --plan-result "$PLAN" 2>/dev/null; then fail 'bad estimate accepted'; fi
printf -- '---\nrouting:\n  implementation_tier: huge\n---\n' > "$ITEM"
if "$SCRIPT" --work-item "$ITEM" 2>/dev/null; then fail 'bad recorded tier accepted'; fi
printf '# no frontmatter\n' > "$ITEM"
if "$SCRIPT" --work-item "$ITEM" 2>/dev/null; then fail 'work item without frontmatter accepted'; fi

printf 'estimate-effort tests passed\n'
