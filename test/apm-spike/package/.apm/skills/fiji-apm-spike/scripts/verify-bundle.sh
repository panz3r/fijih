#!/usr/bin/env bash
set -euo pipefail

SKILL_ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)

for relative_path in SKILL.md references/lifecycle.md references/provider-contract.md assets/phase-result.schema.json; do
  [ -s "$SKILL_ROOT/$relative_path" ] || {
    printf 'missing skill resource: %s\n' "$relative_path" >&2
    exit 1
  }
done

printf 'FIJI APM skill bundle is complete\n'
