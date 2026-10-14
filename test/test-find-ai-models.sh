#!/usr/bin/env bash
set -euo pipefail

ROOT=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
SCRIPT="$ROOT/.apm/skills/fiji-orchestrate-development/scripts/find-ai-models"
TEMPORARY_ROOT=$(mktemp -d "${TMPDIR:-/tmp}/fiji-ai-models-test.XXXXXX")
trap 'rm -rf "$TEMPORARY_ROOT"' EXIT HUP INT TERM
# git reports worktree paths physically resolved (e.g. /private/var on macOS).
TEMPORARY_ROOT=$(CDPATH='' cd -P -- "$TEMPORARY_ROOT" && pwd)
REPO="$TEMPORARY_ROOT/repo"
LINKED_WORKTREE="$TEMPORARY_ROOT/linked"
PLAIN_DIRECTORY="$TEMPORARY_ROOT/plain"

fail() {
  printf 'FAIL: %s\n' "$*" >&2
  exit 1
}

expect_output() {
  local actual
  actual=$("$SCRIPT" --target "$1")
  [ "$actual" = "$2" ] || fail "$3: expected '$2', got '$actual'"
}

git init -q "$REPO"
git -C "$REPO" symbolic-ref HEAD refs/heads/main
git -C "$REPO" config user.name 'FIJI Test'
git -C "$REPO" config user.email 'fiji-test@example.invalid'
git -C "$REPO" config commit.gpgsign false
printf 'base\n' > "$REPO/README.md"
git -C "$REPO" add README.md
git -C "$REPO" commit -q -m 'chore: base'
git -C "$REPO" worktree add -q -b linked "$LINKED_WORKTREE"
mkdir "$PLAIN_DIRECTORY"

expect_output "$REPO" 'none' "main worktree without AI-MODELS.md"
expect_output "$LINKED_WORKTREE" 'none' "linked worktree without AI-MODELS.md anywhere"
expect_output "$PLAIN_DIRECTORY" 'none' "directory outside git"

printf '# AI models\n' > "$REPO/AI-MODELS.md"
printf 'AI-MODELS.md\n' >> "$REPO/.git/info/exclude"
expect_output "$REPO" "$REPO/AI-MODELS.md" "untracked file in the main worktree"
expect_output "$LINKED_WORKTREE" "$REPO/AI-MODELS.md" "linked worktree falls back to the main worktree"

printf '# AI models\n' > "$LINKED_WORKTREE/AI-MODELS.md"
expect_output "$LINKED_WORKTREE" "$LINKED_WORKTREE/AI-MODELS.md" "linked worktree prefers its own file"

printf '# AI models\n' > "$PLAIN_DIRECTORY/AI-MODELS.md"
expect_output "$PLAIN_DIRECTORY" "$PLAIN_DIRECTORY/AI-MODELS.md" "directory outside git reads its own file"

set +e
"$SCRIPT" --target "$TEMPORARY_ROOT/missing" >/dev/null 2>&1
EXIT_CODE=$?
set -e
[ "$EXIT_CODE" -eq 1 ] || fail "missing target: expected exit 1, got $EXIT_CODE"

printf 'find-ai-models tests passed\n'
