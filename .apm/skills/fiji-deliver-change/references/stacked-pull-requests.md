# Stacked Pull Requests

Follow this when `artifacts.base_branch` names a sibling work item's branch and that sibling's pull request has merged. It can run during any stage.

1. Check that this branch no longer carries the parent's commits. Run the checks with `{project-root}/.agents/skills/fiji-orchestrate-development/scripts/verify-git-evidence --target {project-root}`; any exit `1` from it returns `blocked` naming the error.
   - **Inputs.** Read the merged pull request with `gh pr view <number> --json baseRefName,headRefOid,mergeCommit`: `baseRefName` is the new base, `headRefOid` the old base tip, and `mergeCommit.oid` the landing commit. Fetch and fast-forward the local new-base branch (`git fetch origin <new-base>:<new-base>`, or `git merge --ff-only` in the worktree that has it checked out), and fetch the pull request's head (`git fetch origin pull/<number>/head`), which GitHub keeps after the branch is deleted, so the old base tip resolves locally.
   - **Continue to step 2** when either holds:
     - **Merge commit:** the new base contains the old base tip (`--branch <new-base> --expect-base <old-base-tip>` exits `0`), and this branch was cut from a commit that pull request merged: `git merge-base --is-ancestor "$(git merge-base <artifacts.branch> <old-base-tip>)" <landing-commit>^1` exits `1`. When it exits `0`, the parent was rewritten after this branch was cut, and this branch carries the old parent commits: block as below. Any other exit, or an inner `git merge-base` that prints nothing, returns `blocked` naming the error.
     - **Already rebased:** this branch contains the landing commit (`--branch <artifacts.branch> --expect-base <landing-commit>` exits `0`).

     A shared merge base alone is not evidence: a parent rebased before merging still shares an older commit with this branch.
   - **Otherwise block**, including when the pull request reports no landing commit: this branch may still carry the parent's commits, and removing them rewrites history. Change nothing (no retarget, no `artifacts.base_branch` write) and return `blocked` with the rewrite and the force-push under `risks` for the user to run; the next run passes this check once they have. The rewrite depends on whether this branch contains the old base tip (`--branch <artifacts.branch> --expect-base <old-base-tip>`):
     - Exits `0`: `git rebase --onto <new-base> <old-base-tip>`.
     - Exits `2`: the parent was rewritten after this branch was cut, and that command would replay the old parent commits. List `git log --oneline <new-base>..<artifacts.branch>` (newest first) and `git cherry -v <old-base-tip> <artifacts.branch>` (a `-` line has an equivalent in the merged parent) under `risks`, and name the rewrite as `git rebase --onto <new-base> <newest parent commit>`, the commit just below this branch's own commits in the `git log` list (in `git cherry`'s oldest-first output, the last `-` line), for the user to confirm.
2. If this work item already has a pull request, read its base. GitHub normally retargets it when the merged base branch is deleted; if it did not, change the pull request's base to the new base. Changing the base is allowed only here.
3. In one work-item commit, set `artifacts.base_branch` to that new base (`null` for the default branch) and record the retarget in the Change Log; report it under `artifacts.commits`.

Report the result under the work item's current `lifecycle.phase` with transition `base-retargeted`. This step pushes nothing and lists its commit under `evidence.held_commits`.
