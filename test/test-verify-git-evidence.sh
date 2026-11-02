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

# --work-item reads the work item committed at the branch tip and reports frontmatter keys repeated under one parent.
mkdir -p "$REPO/items"
cat > "$REPO/items/unique.md" <<'EOF'
---
schema: fiji/work-item/v1
lifecycle:
  status: active
  checkpoint: null
notes: |
  checkpoint: block scalar text, not a key
items:
  - name: a
    status: x
  - name: b
    status: y
quality:
  gate: pass
---
checkpoint: body text
checkpoint: body text
EOF
sed 's/^  checkpoint: null$/&\
  checkpoint: local-qa-review/' "$REPO/items/unique.md" > "$REPO/items/repeated.md"
printf 'no frontmatter\n' > "$REPO/items/plain.md"
printf -- '---\nschema: fiji/work-item/v1\n' > "$REPO/items/unclosed.md"
printf -- '---\nitems:\n  - name: a\n    status: x\n    name: b\n---\n' > "$REPO/items/in-item.md"
printf -- '---\nlifecycle:\n  status: active\nlifecycle:\n  phase: plan\n---\n' > "$REPO/items/block.md"
printf -- '---\r\nschema: fiji/work-item/v1\r\nlifecycle:\r\n  status: active\r\n---\r\n' > "$REPO/items/crlf.md"
git -C "$REPO" add items
git -C "$REPO" commit -q -m items
printf 'uncommitted\n' > "$REPO/items/uncommitted.md"
run_verify --target "$REPO" --work-item items/unique.md
expect_exit 0 "unique work-item keys"
expect_field work_item_keys unique "unique work-item keys"
run_verify --target "$REPO" --work-item items/repeated.md
expect_exit 2 "repeated work-item key"
expect_field work_item_keys repeated "repeated work-item key"
expect_field repeated_key "lifecycle.checkpoint	5	6" "repeated work-item key"
run_verify --target "$REPO" --branch scratch --work-item items/unique.md
expect_exit 1 "work item absent from the named branch tip"
run_verify --target "$REPO" --work-item items/uncommitted.md
expect_exit 1 "uncommitted work item"
run_verify --target "$REPO" --work-item items/plain.md
expect_exit 1 "work item without frontmatter"
expect_field work_item_keys unavailable "work item without frontmatter"
run_verify --target "$REPO" --work-item items/unclosed.md
expect_exit 1 "unclosed frontmatter"
run_verify --target "$REPO" --work-item items/in-item.md
expect_exit 2 "repeat inside one sequence item"
expect_field repeated_key "items[1].name	3	5" "repeat inside one sequence item"
run_verify --target "$REPO" --work-item items/block.md
expect_exit 2 "repeated top-level block"
expect_field repeated_key "lifecycle	2	4" "repeated top-level block"
run_verify --target "$REPO" --work-item items/crlf.md
expect_exit 0 "CRLF work item"
expect_field work_item_keys unique "CRLF work item"
run_verify --target "$REPO" --work-item "$REPO/items/repeated.md"
expect_exit 2 "absolute work-item path"
ln -s "$REPO" "$TEMPORARY_ROOT/linked"
run_verify --target "$REPO" --work-item "$TEMPORARY_ROOT/linked/items/../items/repeated.md"
expect_exit 2 "absolute work-item path through a symlink"
# A false expectation still wins over a work item that cannot be read.
run_verify --target "$REPO" --expect-head "$BASE" --work-item items/missing.md
expect_exit 2 "head mismatch with an unreadable work item"
expect_field work_item_keys unavailable "head mismatch with an unreadable work item"
rm "$REPO/items/uncommitted.md"

# A worktree status that cannot be read is an error, never a clean worktree; the real index stays unchanged.
printf 'not an index\n' > "$TEMPORARY_ROOT/bad-index"
index_before=$(cksum < "$REPO/.git/index")
for args in "--target $REPO" "--target $REPO --branch main" "--target $REPO --branch stacked"; do
  # shellcheck disable=SC2086 # the arguments are split on purpose
  OUTPUT=$(GIT_INDEX_FILE="$TEMPORARY_ROOT/bad-index" "$SCRIPT" $args --expect-head HEAD 2>&1) && EXIT_CODE=0 || EXIT_CODE=$?
  expect_exit 1 "unreadable worktree status ($args)"
  expect_field worktree_clean ABSENT "unreadable worktree status ($args)"
  expect_field expect_head ABSENT "unreadable worktree status ($args)"
done
[ "$(cksum < "$REPO/.git/index")" = "$index_before" ] || fail "unreadable worktree status: the real index changed"

# Stacked retargeting (fiji-deliver-change references/stacked-pull-requests.md, step 1): only a child that
# contains the parent's landing commit counts as already rebased, never a merge base the branches share.
STACK="$TEMPORARY_ROOT/stack"
git init -q "$STACK"
git -C "$STACK" symbolic-ref HEAD refs/heads/main
git -C "$STACK" config user.name 'FIJI Test'
git -C "$STACK" config user.email 'fiji-test@example.invalid'
git -C "$STACK" config commit.gpgsign false
commit_file() { printf '%s\n' "$2" > "$STACK/$2"; git -C "$STACK" add "$2"; git -C "$STACK" commit -q -m "$2"; }
commit_file main a
git -C "$STACK" checkout -q -b parent; commit_file parent p
git -C "$STACK" checkout -q -b child; commit_file child c
git -C "$STACK" checkout -q main; commit_file main b
NEW_BASE_BEFORE=$(git -C "$STACK" rev-parse HEAD)
# The parent is rebased onto the new base, then squash-merged; the child is not rebased.
git -C "$STACK" checkout -q -b parent-new main
git -C "$STACK" cherry-pick parent >/dev/null
PARENT_NEW=$(git -C "$STACK" rev-parse HEAD)
git -C "$STACK" checkout -q main
git -C "$STACK" merge -q --squash parent-new >/dev/null
git -C "$STACK" commit -q -m 'squash parent'
LANDING=$(git -C "$STACK" rev-parse HEAD)
run_verify --target "$STACK" --branch main --expect-base "$PARENT_NEW"
expect_exit 2 "stale child: the new base lacks the squashed parent's head"
run_verify --target "$STACK" --branch main --expect-base "$(git -C "$STACK" merge-base child "$PARENT_NEW")"
expect_exit 0 "stale child: the shared merge base is contained, which is not evidence"
run_verify --target "$STACK" --branch child --expect-base "$LANDING"
expect_exit 2 "stale child: the child lacks the landing commit"
run_verify --target "$STACK" --branch child --expect-base "$PARENT_NEW"
expect_exit 2 "stale child: the child lacks the rewritten parent's tip, so the rewrite names the old parent commit"
# The repair's newest parent commit comes from the local parent branch, which may hold commits never pushed.
git -C "$STACK" checkout -q parent; commit_file parent unpushed; git -C "$STACK" checkout -q child
git -C "$STACK" reset -q --hard parent; commit_file child c
[ "$(git -C "$STACK" merge-base child parent)" = "$(git -C "$STACK" rev-parse parent)" ] || \
  fail "stale child: the merge base with the local parent branch should be the newest parent commit"
[ "$(git -C "$STACK" cherry "$PARENT_NEW" child | head -2 | cut -c1)" = "$(printf -- '-\n+')" ] || \
  fail "stale child: git cherry should mark the pushed parent commit - and the unpushed one +"
# A parent branch rebased in place gives a merge base the new base already has, so the repair falls back to the list.
git -C "$STACK" merge-base --is-ancestor "$(git -C "$STACK" merge-base child parent-new)" main || \
  fail "stale child: the merge base with a rebased parent branch should be in the new base"
# Control: the child rebased onto the new base contains the landing commit.
git -C "$STACK" checkout -q -b child-rebased child
git -C "$STACK" rebase -q --onto main parent child-rebased
run_verify --target "$STACK" --branch child-rebased --expect-base "$LANDING"
expect_exit 0 "rebased child contains the landing commit"
# Control: a merge commit puts the parent's head in the new base.
git -C "$STACK" checkout -q -b base-merged "$NEW_BASE_BEFORE"
git -C "$STACK" merge -q --no-ff -m 'merge parent' parent-new
run_verify --target "$STACK" --branch base-merged --expect-base "$PARENT_NEW"
expect_exit 0 "merge commit: the new base contains the parent's head"
# ...but the parent was rewritten after the child was cut, so the child's fork point predates the merge.
git -C "$STACK" merge-base --is-ancestor "$(git -C "$STACK" merge-base child "$PARENT_NEW")" base-merged^1 || \
  fail "merge commit of a rewritten parent: the child's fork point should be in the base before the merge"
# Control: a merge commit of the parent the child was cut from; the fork point arrived with the merge.
git -C "$STACK" checkout -q -b base-merged-original "$NEW_BASE_BEFORE"
git -C "$STACK" merge -q --no-ff -m 'merge original parent' parent
if git -C "$STACK" merge-base --is-ancestor "$(git -C "$STACK" merge-base child parent)" base-merged-original^1; then
  fail "merge commit of the original parent: the child's fork point should arrive with the merge"
fi

printf 'PASS: verify-git-evidence default mode, named branches, expectations, work-item keys, unreadable status, and stacked retarget evidence\n'
