#!/usr/bin/env bash
set -euo pipefail

ROOT=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
SCRIPT="$ROOT/.apm/skills/fiji-orchestrate-development/scripts/model-binding"
TEMPORARY_ROOT=$(mktemp -d "${TMPDIR:-/tmp}/fiji-model-binding-test.XXXXXX")
trap 'rm -rf "$TEMPORARY_ROOT"' EXIT HUP INT TERM
TEMPORARY_ROOT=$(CDPATH='' cd -P -- "$TEMPORARY_ROOT" && pwd)
PROJECT="$TEMPORARY_ROOT/project"
mkdir "$PROJECT"

fail() {
  printf 'FAIL: %s\n' "$*" >&2
  exit 1
}

# Runs the script and checks the tier, binding, and mode it prints.
expect() {
  local label=$1 tier=$2 binding=$3 mode=$4 output
  shift 4
  output=$("$SCRIPT" --target "$PROJECT" "$@")
  printf '%s\n' "$output" | grep -qx "tier	$tier" || fail "$label: expected tier $tier, got: $output"
  printf '%s\n' "$output" | grep -qx "binding	$binding" || fail "$label: expected binding $binding, got: $output"
  printf '%s\n' "$output" | grep -qx "mode	$mode" || fail "$label: expected mode $mode, got: $output"
}

# Runs the script and checks the model and effort it splits out of the binding.
expect_split() {
  local label=$1 model=$2 effort=$3 output
  shift 3
  output=$("$SCRIPT" --target "$PROJECT" "$@")
  printf '%s\n' "$output" | grep -qx "model	$model" || fail "$label: expected model $model, got: $output"
  printf '%s\n' "$output" | grep -qx "effort	$effort" || fail "$label: expected effort $effort, got: $output"
}

expect "no AI-MODELS.md" none inherit off --runtime claude --skill fiji-draft-work-item

cat > "$PROJECT/AI-MODELS.md" <<'EOF'
# AI models

## Tiers

| Tier | claude | copilot | default |
|---|---|---|---|
| light | haiku/low | - | small-model |
| standard | sonnet/medium | | mid-model |
| deep | opus/high | - | - |

## Skills

FIJIₕ routing: shadow

| Skill | Tier |
|---|---|
| `fiji-implement-work-item` | standard |
| fiji-finalize-work-item | light |
| fiji-reconcile-source | light |

## Other tool

| Tier | Something |
|---|---|
| light | ignored |
EOF

expect "plan is deep" deep opus/high shadow --runtime claude --skill fiji-draft-work-item
expect "a plan repair is standard" standard sonnet/medium shadow --runtime claude --skill fiji-draft-work-item --subphase targeted-repair
expect "reconcile stays standard when a row is lower" standard sonnet/medium shadow --runtime claude --skill fiji-reconcile-source
expect "a Skills row raises a skill with no fixed tier" standard sonnet/medium shadow --runtime claude --skill fiji-implement-work-item
expect "finalize is light" light haiku/low shadow --runtime claude --skill fiji-finalize-work-item
expect "procedural delivery is light" light haiku/low shadow --runtime claude --skill fiji-deliver-change
expect "delivery measuring CI criteria is standard" standard sonnet/medium shadow --runtime claude --skill fiji-deliver-change --subphase delivery-ci
expect "handoff draft is standard" standard sonnet/medium shadow --runtime claude --skill fiji-deliver-change --subphase handoff-draft
expect "reverification is standard" standard sonnet/medium shadow --runtime claude --skill fiji-deliver-change --subphase post-cleanup-reverification
expect "base sync resolving conflicts is standard" standard sonnet/medium shadow --runtime claude --skill fiji-deliver-change --subphase base-sync-resolve
expect "a skill without a tier inherits" none inherit shadow --runtime claude --skill fiji-help
expect "quality review without a critic row inherits" none inherit shadow --runtime claude --skill fiji-quality-review
expect "a scoped re-review is standard" standard sonnet/medium shadow --runtime claude --skill fiji-quality-review --subphase scoped-review
expect "a retry runs one tier higher" deep opus/high shadow --runtime claude --skill fiji-implement-work-item --retry
expect "a deep retry stays deep" deep opus/high shadow --runtime claude --skill fiji-draft-work-item --retry
expect "an inherit retry stays inherit" none inherit shadow --runtime claude --skill fiji-help --retry
expect "a dash cell falls back to default" light small-model shadow --runtime copilot --skill fiji-finalize-work-item
expect "an empty cell falls back to default" standard mid-model shadow --runtime copilot --skill fiji-reconcile-source
expect "a missing runtime column falls back to default" light small-model shadow --runtime codex --skill fiji-finalize-work-item
expect "no model in either column inherits" deep inherit shadow --runtime copilot --skill fiji-draft-work-item
expect_split "model and effort are split out" sonnet medium --runtime claude --skill fiji-implement-work-item
expect_split "a cell without an effort has none" small-model - --runtime copilot --skill fiji-finalize-work-item
expect_split "inherit has no effort" inherit - --runtime claude --skill fiji-help

cat > "$PROJECT/AI-MODELS.md" <<'EOF'
# AI models

## Tiers

| Tier | claude |
|---|---|
| light | haiku/low |
| critic | opus/max |

## Skills

FIJIₕ routing: active

| Skill | Tier |
|---|---|
| fiji-quality-review | standard |
EOF

expect "a critic row picks the quality review model" critic opus/max active --runtime claude --skill fiji-quality-review
expect "a scoped re-review ignores the critic row" standard inherit active --runtime claude --skill fiji-quality-review --subphase scoped-review
expect "a tier with no row inherits" deep inherit active --runtime claude --skill fiji-draft-work-item

# Runs the script and checks the model, effort, and source column it reports.
expect_source() {
  local label=$1 model=$2 effort=$3 source=$4 output
  shift 4
  output=$("$SCRIPT" --target "$PROJECT" "$@")
  printf '%s\n' "$output" | grep -qx "model	$model" || fail "$label: expected model $model, got: $output"
  printf '%s\n' "$output" | grep -qx "effort	$effort" || fail "$label: expected effort $effort, got: $output"
  printf '%s\n' "$output" | grep -qx "source	$source" || fail "$label: expected source $source, got: $output"
}

# Empty cells keep their column: leading, middle, consecutive, and trailing.
cat > "$PROJECT/AI-MODELS.md" <<'EOF'
# AI models

## Tiers

| Tier | claude | copilot | codex | default |
|---|---|---|---|---|
| light | | model-A/low | | model-B/high |
| standard | std-claude/medium | | | std-default |
| deep | deep-claude/high | deep-copilot | deep-codex/max | |
EOF

expect_source "a leading empty cell keeps the next column" model-A low "copilot column" --runtime copilot --skill fiji-finalize-work-item
expect_source "a leading empty cell falls back to default" model-B high "default column" --runtime claude --skill fiji-finalize-work-item
expect_source "a middle empty cell falls back to default" model-B high "default column" --runtime codex --skill fiji-finalize-work-item
expect_source "consecutive empty cells fall back to default" std-default - "default column" --runtime copilot --skill fiji-reconcile-source
expect_source "a cell before a trailing empty cell is read" deep-codex max "codex column" --runtime codex --skill fiji-draft-work-item
expect_source "a missing runtime column uses default" model-B high "default column" --runtime other --skill fiji-finalize-work-item
expect_source "a trailing empty default inherits" inherit - "no model for deep in the other or default column" --runtime other --skill fiji-draft-work-item

printf 'model-binding tests passed\n'
