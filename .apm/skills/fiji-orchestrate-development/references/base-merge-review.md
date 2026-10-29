# Base Merge Review

Read this when a blocked Post-cleanup reverification asks to merge the moved base (`evidence.base_moved`) and reports that the merge will conflict, or when Resume Routing row 2 in [resume.md](resume.md) finds an unpushed merge on top of the cleanup commit.

## Approval to Resolve

Pass Base Sync the user's approval to resolve conflicts only when the user's answer asks for the conflicts to be resolved, in the user's words. An approval to merge that does not mention them lets Base Sync abort on the conflict, as its reference says. Never have conflicts resolved any other way, such as by a subagent outside Base Sync. Base Sync's resolve run binds its model with `--subphase base-sync-resolve` ([model-routing.md](model-routing.md)).

## Resolved or Clean

Take every commit the pull request head lacks (`git rev-list <head>..<tip>`). The branch holds an unpushed resolved merge when any of them is a merge for which `git show --remerge-diff --format= <merge>` prints anything or exits non-zero: that output is every change the merge makes beyond Git's own merge, conflict resolutions and other changes alike, and the command writes nothing; Git before 2.36 has no `--remerge-diff`, so a merge it cannot read counts as resolved. When every one is the cleanup commit, a work-item-only commit before it, or a clean merge, Cleanup (push only) pushes them; any other commit goes to Post-cleanup reverification, which reports it. A resolved merge is pushed only with the user's approval at `base-merge-review`, given in this session after it was presented.

## Checkpoint `base-merge-review`

The work item is deleted, so this checkpoint is recorded nowhere: the unpushed resolved merge is its state, and a run in another session presents it again. Verify it per Checkpoint Verification in [phase-contract.md](phase-contract.md), then present:

- the merge commit and its remerge diff per file, with each `resolved_conflicts` and `other_changes` entry a Base Sync result from this session reports for this merge commit;
- each validation that result reports and its outcome, decided by its last `(run <n>)` entry, so one that passed only on a re-run counts as passed for Checkpoint Verification and is presented with every failed run and its errors as a possible flaky test; when one failed (a blocked Resolve Conflicts result), present the failure and the command that drops the merge, and take no approval to push; when the merge came from another session or was amended since that result, say that its validations are unknown and that CI after the push is the only check;
- the approvals the pull request shows: they predate the merge, and the push may dismiss them under branch protection;
- when a Jira handoff comment was posted, each name, path, or behaviour it states that the merge changed, with a short correction comment drafted for the Jira issue, or that it states none.

The user's approval applies to the merge commit presented: pass Base Sync (Push a Reviewed Merge) that approval with that commit. When a correction comment was drafted, pass it, with any edits the user gives, only when the approval says to post it; an approval silent on it pushes without posting. Then run `fiji-deliver-change` Description refresh, then Post-cleanup reverification. An answer that asks for a different resolution leaves the merge local: present the two ways on, either the user amends the merge themselves and the amended merge is presented here again, or the user drops it (`git reset --hard <first parent>`, the user's to run) and answers the base-sync question again with how to resolve.
