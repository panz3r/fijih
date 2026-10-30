#!/usr/bin/env bash
set -euo pipefail

ROOT=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
SCRIPT="$ROOT/.apm/skills/fiji-orchestrate-development/scripts/verify-git-evidence"
TEMPORARY_ROOT=$(mktemp -d "${TMPDIR:-/tmp}/fiji-verify-test.XXXXXX")
trap 'rm -rf "$TEMPORARY_ROOT"' EXIT HUP INT TERM
# git reports worktree paths physically resolved (e.g. /private/var on macOS).
TEMPORARY_ROOT=$(CDPATH='' cd -P -- "$TEMPORARY_ROOT" && pwd)
REPO="$TEMPORARY_ROOT/repo"
STACKED_WORKTREE="$TEMPORARY_ROOT/stacked"

fail() {
  printf 'FAIL: %s\n' "$*" >&2
  exit 1
}

run_verify() {
  set +e
  OUTPUT=$("$SCRIPT" "$@" 2>&1)
  EXIT_CODE=$?
  set -e
}

field() {
  local key value
  while IFS=$'\t' read -r key value; do
    if [ "$key" = "$1" ]; then
      printf '%s' "$value"
      return 0
    fi
  done <<< "$OUTPUT"
  printf 'ABSENT'
}

expect_exit() {
  [ "$EXIT_CODE" -eq "$1" ] || fail "$2: expected exit $1, got $EXIT_CODE: $OUTPUT"
}

expect_field() {
  local actual
  actual=$(field "$1")
  [ "$actual" = "$2" ] || fail "$3: expected $1=$2, got $actual"
}

git init -q "$REPO"
git -C "$REPO" symbolic-ref HEAD refs/heads/main
git -C "$REPO" config user.name 'FIJI Test'
git -C "$REPO" config user.email 'fiji-test@example.invalid'
git -C "$REPO" config commit.gpgsign false
git -C "$REPO" commit -q --allow-empty -m base
BASE=$(git -C "$REPO" rev-parse HEAD)
git -C "$REPO" branch scratch
git -C "$REPO" worktree add -q "$STACKED_WORKTREE" -b stacked
git -C "$STACKED_WORKTREE" commit -q --allow-empty -m stacked
STACKED=$(git -C "$STACKED_WORKTREE" rev-parse HEAD)
git -C "$REPO" commit -q --allow-empty -m main
MAIN=$(git -C "$REPO" rev-parse HEAD)

run_verify --target "$REPO"
expect_exit 0 "default mode"
expect_field branch main "default mode"
expect_field head "$MAIN" "default mode"
expect_field worktree_clean true "default mode"
expect_field upstream NONE "default mode"
expect_field checked_out_in "$REPO" "default mode"
expect_field upstream_ahead n/a "default mode"
expect_field expect_head ABSENT "default mode"

run_verify --target "$REPO" --branch stacked
expect_exit 0 "branch in another worktree"
expect_field branch stacked "branch in another worktree"
expect_field head "$STACKED" "branch in another worktree"
expect_field checked_out_in "$STACKED_WORKTREE" "branch in another worktree"
expect_field worktree_clean true "branch in another worktree"

printf 'dirty\n' > "$STACKED_WORKTREE/untracked.txt"
run_verify --target "$REPO" --branch stacked
expect_field worktree_clean false "dirty branch worktree"
rm "$STACKED_WORKTREE/untracked.txt"

git -C "$REPO" branch -q --set-upstream-to=main scratch
run_verify --target "$REPO" --branch scratch
expect_exit 0 "branch not checked out"
expect_field head "$BASE" "branch not checked out"
expect_field checked_out_in NONE "branch not checked out"
expect_field worktree_clean n/a "branch not checked out"
expect_field upstream main "branch not checked out"
expect_field upstream_ahead 0 "branch not checked out"
expect_field upstream_behind 1 "branch not checked out"

run_verify --target "$REPO" --branch stacked --expect-head "$STACKED" --expect-base "$BASE"
expect_exit 0 "expectations met"
expect_field expect_head match "expectations met"
expect_field expect_base contained "expectations met"

run_verify --target "$REPO" --branch stacked --expect-head "$MAIN"
expect_exit 2 "head mismatch"
expect_field expect_head mismatch "head mismatch"
expect_field head "$STACKED" "head mismatch still reports evidence"

run_verify --target "$REPO" --branch scratch --expect-base "$STACKED"
expect_exit 2 "base missing"
expect_field expect_base missing "base missing"

run_verify --target "$REPO" --expect-head 0000000000000000000000000000000000000000
expect_exit 2 "unknown expected head"

# A base that is not a local commit (a remote tip never fetched) is unavailable evidence, not false evidence.
run_verify --target "$REPO" --branch stacked --expect-base 0000000000000000000000000000000000000000
expect_exit 1 "unknown base"
expect_field expect_base unknown "unknown base"
expect_field head "$STACKED" "unknown base still reports evidence"

run_verify --target "$REPO" --branch stacked --expect-head "$MAIN" --expect-base 0000000000000000000000000000000000000000
expect_exit 2 "unknown base with a head mismatch"
expect_field expect_base unknown "unknown base with a head mismatch"

# A base branch fetched but never checked out resolves to its remote-tracking branch.
git -C "$REPO" remote add origin "$TEMPORARY_ROOT/origin.git"
git -C "$REPO" update-ref refs/remotes/origin/feat "$BASE"
run_verify --target "$REPO" --branch stacked --expect-base feat
expect_exit 0 "remote-tracking base"
expect_field expect_base contained "remote-tracking base"
git -C "$REPO" update-ref refs/remotes/origin/feat "$STACKED"
run_verify --target "$REPO" --branch scratch --expect-base feat
expect_exit 2 "remote-tracking base missing"
expect_field expect_base missing "remote-tracking base missing"
# Remotes that disagree on the branch leave the base unknown rather than picking one.
git -C "$REPO" remote add upstream "$TEMPORARY_ROOT/upstream.git"
git -C "$REPO" update-ref refs/remotes/upstream/feat "$BASE"
run_verify --target "$REPO" --branch stacked --expect-base feat
expect_exit 1 "remote-tracking base ambiguous"
expect_field expect_base unknown "remote-tracking base ambiguous"
git -C "$REPO" update-ref refs/remotes/upstream/feat "$STACKED"
run_verify --target "$REPO" --branch stacked --expect-base feat
expect_exit 0 "remote-tracking base agreed"
expect_field expect_base contained "remote-tracking base agreed"
# A local branch wins over a remote-tracking branch that disagrees.
git -C "$REPO" branch feat "$BASE"
git -C "$REPO" update-ref refs/remotes/origin/feat "$MAIN"
git -C "$REPO" update-ref refs/remotes/upstream/feat "$MAIN"
run_verify --target "$REPO" --branch stacked --expect-base feat
expect_exit 0 "local base wins"
expect_field expect_base contained "local base wins"
git -C "$REPO" branch -q -D feat
# A commit that is not local stays unknown with remotes configured (fix-commit checks).
run_verify --target "$REPO" --branch stacked --expect-base 0000000000000000000000000000000000000000
expect_exit 1 "unknown base with remotes"
expect_field expect_base unknown "unknown base with remotes"

run_verify --target "$REPO" --branch missing-branch
expect_exit 1 "unknown branch"
run_verify --target "$REPO" --branch
expect_exit 1 "branch without value"
run_verify --target "$REPO" --expect-base
expect_exit 1 "expect-base without value"
run_verify --target "$REPO" --bogus
expect_exit 1 "unknown argument"

# A tracked file with stale stat data makes a plain `git status` rewrite the index; the check must not.
printf 'tracked\n' > "$REPO/tracked.txt"
git -C "$REPO" add tracked.txt
git -C "$REPO" commit -q -m tracked
touch -t 202001010000 "$REPO/tracked.txt"
INDEX_BEFORE=$(cksum < "$REPO/.git/index")
run_verify --target "$REPO"
expect_field worktree_clean true "stale stat data"
[ "$(cksum < "$REPO/.git/index")" = "$INDEX_BEFORE" ] || fail "stale stat data: the clean check rewrote the index"

printf 'PASS: verify-git-evidence default mode, named branches, and expectations\n'
