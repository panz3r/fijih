# Late Source Drift

Read this from phase `qa-review` on, whenever one of these happens:

- a drift read finds source drift ([Definitions in lifecycle.md](lifecycle.md#definitions)) or fails;
- a decision answers the late-drift block shown at a checkpoint;
- Resume Routing row 8 in [resume.md](resume.md) finds a `Late drift decision` entry that no re-entry has followed.

Late drift never suspends the run. It is shown at the next checkpoint and settled by the user's answer there.

## Reading

Run the drift read and any late commit before the Verify Rule's verification, so that verification sees the branch tip that will be presented.

When the read fails, retry it once. If it fails again, present or report anyway and say that Jira drift could not be read. The exception is the read before passing a `jira-handoff` approval on: that one blocks (Resume Routing row 22).

## Report

When the drift read finds drift, invoke `fiji-reconcile-source` with `late: report`.

When every difference is editorial, it adopts them all, advances `source.revision`, and leaves nothing to ask. Otherwise it writes nothing. It returns the fetched revision under `evidence.source_revision` and every difference under `evidence.pending_differences`, each with its kind, field, and old and new text.

- **Before a checkpoint:** put a **Jira changed since <`source.revision`>** block under the decision card's Questions. List each pending difference with its field, its old and new text (or the new comment), and its kind. For each one that is not editorial, offer three answers:
  - **adopt now**;
  - **keep as a follow-up**, which the Jira handoff lists;
  - **leave out**, which is never mentioned again.

  Editorial differences need no answer: say that they will be adopted with the answer.
- **Before a blocked, waiting, or completion report:** list the changed fields, and say that they will be asked at the next checkpoint. Listing them adds no pause.
- **Before approving `ready-for-review` automatically:** pending differences keep it required (Automatic `ready-for-review` in [opt-in-checkpoints.md](opt-in-checkpoints.md)), so it is presented with the block.
- **After Cleanup:** the work item is deleted, so there is nothing to reconcile and no reconcile invocation. Read the drift against the `source.revision` in `git show <cleanup commit>^:<work-item path>`. Say in the completion report: "Jira changed after the handoff: <fields>; not part of this change."

## Answers

A decision at a checkpoint that answers the drift block goes first to `fiji-reconcile-source` with `late: decision`. Pass only the decision's late-drift answers, verbatim, with:

- the checkpoint name;
- the `evidence.source_revision` and `evidence.pending_differences` you showed.

Run it before acting on any other part of the decision. When the decision leaves a non-editorial difference unanswered, do not invoke it: ask only about that difference, then pass the answers together. When it returns blocked because an answer is unclear, ask its question the same way.

Route by the late decision's result:

- **`next_recommended_phase: implementation`:** an adopted difference added or reopened a task. This is a `user-request` re-entry of Implementation (the Attempt Counter in [lifecycle.md](lifecycle.md)), with the `Late drift decision` entry as its decision and the branch tip before that commit as the presented tip. Any approval in the rest of the decision is void. A request for more work or a scope change in it goes with this re-entry, as part of the `user-request` decision. At `review-remediation`, split off and keep the findings' answer as Checkpoint Approval in [resume.md](resume.md) says.
- **`next_recommended_phase: plan`:** an adopted difference left a `Plan amendment pending:` entry. Route it by Resume Routing row 6a in [resume.md](resume.md). The rest of the decision is handled as for `implementation`.
- **`null`:** route the rest of the decision by Checkpoint Approval in [resume.md](resume.md), without the late-drift answers. A keep answer given at `jira-handoff` is the exception: run `fiji-deliver-change` Draft again, so the draft lists the kept change, then present `jira-handoff` again.
- **Changed again:** when the result reports under `risks` that Jira changed again after the user saw the block, present the checkpoint again with the new block.

On resume, a `Late drift decision` entry whose commit added or reopened a task and no `Plan amendment pending:` entry, with no later `Re-entry` entry, is still a request for more work at the checkpoint it names (Resume Routing row 8). Re-enter Implementation as above.

## Approvals Given Before the Drift Was Shown

An approval of `local-qa-review`, `ready-for-review`, or `review-remediation` given at a presentation without the drift block is acted on as usual. None of their actions speaks for Jira, and the drift is shown at the next checkpoint.

Before passing a `jira-handoff` approval to the Record, run the drift read. When it finds drift, run the Report above and present `jira-handoff` again with the block instead of posting, because the drafted comment would describe the old issue.

## Kept Changes

Each `Late drift kept:` Change Log entry is a follow-up. The Jira handoff draft lists it (`{project-root}/.agents/skills/fiji-deliver-change/references/jira-handoff-comment.md`), and its Checkpoint Verification row in [phase-contract.md](phase-contract.md) checks that it does.

`Late drift kept:` and `Late drift left out:` entries settle their changes: a later reconciliation does not raise them again.
