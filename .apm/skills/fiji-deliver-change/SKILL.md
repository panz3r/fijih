---
name: fiji-deliver-change
description: Delivers a finalized FIJIₕ change through change intent, push, draft pull request, Copilot review, ready-for-review, human review requests, Jira context handoff, and cleanup. Use when fiji-orchestrate-development dispatches Delivery or the Remote reviews and handoff subphases.
---
# Deliver FIJIₕ Change

Follow the project's `AGENTS.md` and applicable `.github/instructions/*.instructions.md` (or equivalent) for branch, change-intent, and reviewer conventions. Own these ordered subphases, spanning the Automated review and Remote reviews and handoff stages. When the invocation follows the approved `<checkpoint>` checkpoint and `lifecycle.checkpoint` still names it, the work-item commit that subphase names below adds the Change Log entry `Approved: <checkpoint> — <decision>` with the user's decision verbatim and sets `lifecycle.checkpoint: null`. Write `lifecycle.transition` only in the commits the subphases below name; Cleanup, Stacked Pull Requests, and Post-cleanup reverification leave it unchanged.

1. **Delivery** (Automated review stage; phase `automated-review`):
   - Create the change intent `AGENTS.md` requires (the project's release-note or changeset entry, summarised with the pull request title's key and text per GitHub Pull Request Metadata below) unless the branch already holds one for this work item (a re-run or re-entry updates that one in place), commit it, push, then create or update the **draft** pull request with the GitHub Pull Request Metadata below and request a Copilot automated review. Confirm the request from the pull request timeline (a `review_requested` event for Copilot) or from Copilot's review arriving: Copilot is a bot and never appears in the requested-reviewers list. Record durable IDs and URLs.
   - Then commit the work item: `Approved: local-qa-review — <decision>` when following that approval, `lifecycle.phase: automated-review`, `lifecycle.checkpoint: null`, `artifacts.pull_request: <PR URL>`.
   - Take any operational or merge instructions in the pull request body only from the work item's Operational Requirements, keeping their `unverified` markers. Say a test passes in CI only when the job that runs it ran on the current head; when that job is skipped on pull requests or needs a manual trigger, say so and name the workflow.
   - Leave the pull request in draft with Copilot as its only requested reviewer: `fiji-address-pr-review` handles Copilot's findings next, and subphase 2 readies it.
   - Measure every `(verify: ci)` criterion on the pushed head: watch its workflow or job, record `AC-<n>: ci-met — <value> (run <run_id> on <head_sha>)` or `ci-unmet` in Validation Evidence (one line per criterion; a new measurement replaces the previous line), and commit that record as the Delivery's final commit with `lifecycle.transition: delivery-complete`, or `ci-unmet` when any criterion is `ci-unmet` (Push Rights and CI Evidence covers holding it). With no `(verify: ci)` criterion, the work-item commit above writes `lifecycle.transition: delivery-complete` instead. Write that final commit once every `(verify: ci)` criterion is `ci-met` or `ci-unmet`, or as soon as any is `ci-unmet` (the others stay `pending-ci`); it writes `lifecycle.transition: ci-unmet` when any criterion is `ci-unmet`, otherwise `delivery-complete`. Otherwise, when a criterion's measuring job is skipped or not triggered for the pushed head and no run of it on a head that differs from the pushed head only in the work-item file measured it, keep the criterion `pending-ci`, write no `lifecycle.transition`, list unpushed commits under `evidence.held_commits`, and return `blocked` naming the workflow and the trigger it needs; the orchestrator re-runs Delivery once the user has triggered it. If any criterion is `ci-unmet`, return `outcome: success`, transition `ci-unmet`, those criteria under `evidence.ci_unmet_criteria`, and `next_recommended_phase: implementation`.
   - After a `user-request` rework the pull request already exists and may already be ready: push, update it in place keeping its current draft or ready state, and re-request Copilot review on the new head.
2. **Ready-for-review** (Remote reviews and handoff stage; phase `remote-review`): runs once Copilot's findings are resolved **and** the invocation states the `ready-for-review` checkpoint was approved; until both hold, the pull request stays in draft. Resolve the owning team and its QA Engineer from `AGENTS.md`/`TEAMS.md`; when either cannot be resolved, keep the pull request in draft, request no reviewers, and return `blocked` naming the missing mapping. Once both resolve, mark the pull request ready (out of draft) and request review from every member of the owning team except the pull request author, always including its QA Engineer (the project's `AGENTS.md` may narrow this); skip whichever of these is already done, so a re-run after an interrupted attempt is idempotent. Then make ONE work-item commit: `Approved: ready-for-review — <decision>`, `lifecycle.phase: remote-review`, `lifecycle.checkpoint: null`, `lifecycle.transition: review-requested`. `fiji-address-pr-review` remediates human-reviewer findings, as it does Copilot's; this skill only requests reviews. When the PR is already ready after a `user-request` rework, skip marking it ready and re-request review only from the human reviewers whose reviews predate the rework commits.
3. **Jira context handoff** (phase `remote-review`; reachable only once no human-reviewer finding is unresolved, the project's approval rule from `AGENTS.md`/instructions is met by approvals the pull request still shows (without such a rule, every requested human reviewer has submitted a review since their latest review request), and Copilot's earlier pass is clean. The orchestrator invokes it only once Resume Routing finds human review clear). The handoff decision is always the user's, taken at the `jira-handoff` checkpoint:
   - **Draft** (no `jira-handoff` approval in the invocation): decide whether there is significant deferred work or notable implementation rationale to hand off (see Jira Context Handoff Comment). Write the comment, or the no-handoff-needed rationale, from final evidence into the Review Record under a `Jira handoff draft` entry, set `lifecycle.checkpoint: jira-handoff` and `lifecycle.transition: handoff-drafted`, commit, and return `handoff-drafted`. A `Jira handoff draft` marked stale is rewritten from current evidence and returned as `handoff-drafted` before anything is posted.
   - **Record** (the invocation states the `jira-handoff` checkpoint was approved): when the approval asks for edits, first apply them to the `Jira handoff draft` entry so it holds exactly the text you post. To post, search the original Jira issue for `FIJI-CONTEXT:<work-item-id>:<workflow-version>`, create, update, or supersede the marked comment idempotently (a re-run after an interrupted attempt finds and reuses the marked comment), and verify it by reading the durable comment back. When the approved decision is no handoff, record it with its rationale in the Change Log instead. Then make ONE work-item commit: `Approved: jira-handoff — <decision>`, `lifecycle.checkpoint: null`, `artifacts.jira_context_comment_id` when a comment was posted, `lifecycle.transition: handoff-recorded`; return `handoff-recorded`.
4. **Cleanup** (phase `remote-review`): confirm the handoff decision (a verified `artifacts.jira_context_comment_id`, or the no-handoff-needed Change Log entry) is committed; otherwise return `blocked`. Commit `lifecycle.status: complete` unless it is already `complete` (then skip that commit), then delete the exact work-item path in a separate commit, and push. A re-run with the work-item path already deleted only pushes.
5. **Post-cleanup reverification** (phase `remote-review`): confirm the expected post-cleanup state:
   - the branch tip is the pushed cleanup commit and equals the pull request head;
   - the work-item path is absent at the tip;
   - the pull request is open, not draft, and has no unresolved review threads opened before the recorded handoff (threads opened after it are reported under `evidence` as informational);
   - when a handoff comment was posted, it reads back under its marker;
   - no required check on the tip has failed. Read each check's current state once and continue: report a check still in progress under `evidence.ci_runs`; it is not a discrepancy, and while a run of a workflow that counts for the tip is still in progress, report an earlier failed run of that workflow with it instead of treating it as a discrepancy. Push Rights and CI Evidence decides which runs count as the tip's result. When the Preflight tool availability has no surface that reads check-run `isRequired`, treat every failed check on the tip as a discrepancy.

   Leave the Jira status to project automation, which owns every status change after `work-started`: read the issue's current status once and report it under `evidence` as informational only; a status that has not caught up yet never blocks. When evidence differs from the expected state, return `blocked` with each discrepancy listed under `risks`; the orchestrator escalates. When it matches, return `ready` with `next_recommended_phase: null`.

## Push Rights and CI Evidence

Keep commits local unless the invocation grants `may_push: true`. Commit only on `artifacts.branch`: when the worktree is detached at that branch's tip and the branch is not checked out in another worktree, check the branch out first; in any other state than being on that branch, return the blocked result naming the observed HEAD. Under `hold`, commit locally and list the unpushed commits under `evidence.held_commits`. While a CI run on the branch is being watched, keep work-item-only commits (such as the Validation Evidence record) local and listed the same way; they go out with the next push. Count a run for the branch tip only when its `head_sha` equals that tip, or a read-only GitHub compare of its `head_sha` to the tip shows only the work-item file changed; a run cancelled by a newer push is `inconclusive` and must be observed again. A skipped job, or one not triggered for that head, is neither a pass nor a fail and is not evidence for any criterion or claim. When more than one run of a workflow counts for the tip, the completed run created last (highest `run_number`) decides; an earlier failure it supersedes is reported but is not a risk or a discrepancy. A run in which the measuring job was skipped or not triggered supersedes no earlier run of that workflow. Report every run you rely on under `evidence.ci_runs` as `{ "run_id", "head_sha", "conclusion" }`.

## GitHub Pull Request Metadata

Every pull request FIJIₕ creates or updates carries:

- Title: the Jira key plus the release text, in the format the project's `AGENTS.md`/instructions define, otherwise `[<KEY>] <text>`. The release text follows the project's naming rule when it has one, otherwise it is the Jira issue summary unchanged. The change intent's summary uses the same key and text, so the pull request title and the release note always match.
- Assignee: the authenticated GitHub user.
- Labels: the ones the project's `AGENTS.md`/instructions require, chosen by the rule they give (for example a type label decided by whether the change fixes a defect); none when the project names none.
- Base: `artifacts.base_branch`, or the default branch when it is `null`.

## Jira Mutation Allowlist

| FIJIₕ operation | Allowed mutation |
|---|---|
| Assign work item (Draft) | Assignee only, and only when the issue is not already assigned to the current user |
| Transition work started (Implementation) | One status transition to the status the project's `AGENTS.md` names for work starting, or else matched dynamically, only while the issue's status category is still "To Do" |
| Hand off context (here) | At most one marked comment per work item on the original issue, only when there is significant deferred work or notable implementation rationale to hand off |

No other Jira field may be written by any phase. `work-started` is the only status FIJIₕ ever writes; every later status change belongs to project automation and is read-only to FIJIₕ.

## Jira Context Handoff Comment

The local work item is deleted a few steps later in Cleanup; this comment is the only durable place its context survives. Propose it when there is a genuinely significant follow-up, deferred scope, known limitation, residual risk, required operational/documentation action, **or** a non-obvious implementation decision, trade-off, or discovered constraint that explains why the change was built the way it was — anything a future reader of the Jira card would need once the local work item is gone. Draft a one-line no-handoff-needed rationale instead only when genuinely nothing in either category exists.

When posted, marker: `FIJI-CONTEXT:<work-item-id>:<workflow-version>`, where `<workflow-version>` is the work item's `workflow` frontmatter value (for example `fiji/orchestrate-development/v1`). The comment includes implementation outcome, validation, durable links, notable implementation decisions/trade-offs/discovered constraints and why they were resolved that way (sourced from the work item's Engineering Context and Implementation Record sections), follow-ups, leftovers, residual risks, and remaining operational or documentation work (operational steps copied from the work item's Operational Requirements, keeping their `unverified` markers); only categories with genuine content are included.

When several work items share the Jira issue, each posts under its own marker, since the marker uses the work-item id rather than the Jira key. A later item's comment links to the earlier item's comment, found by that item's marker, instead of repeating its content.

Describe what structurally happened, not a simplified narrative: use "created"/"deleted" rather than a continuity-implying verb like "moved", "migrated", or "renamed" unless the underlying object (same file, same resource ID, same record) genuinely stayed the same one — check identity before choosing the verb, since a future reader of the Jira card cannot see the local work item's history to catch the imprecision.

## Stacked Pull Requests

When `artifacts.base_branch` names a sibling work item's branch and that sibling's pull request has merged:

1. Take the merged pull request's own base as the new base and its head SHA as the old base tip. Fetch and fast-forward the local new-base branch (`git fetch origin <new-base>:<new-base>`, or `git merge --ff-only` in the worktree that has it checked out), then check containment with `{project-root}/.agents/skills/fiji-orchestrate-development/scripts/verify-git-evidence --target {project-root}`. Continue to step 2 when the new base contains the old base tip (`--branch <new-base> --expect-base <old-base-tip>` exits `0`, a merge commit), or when the merge base of this branch and the old base tip is contained in the new base (compute it with `git merge-base <artifacts.branch> <old-base-tip>`, then `--branch <new-base> --expect-base <that merge base>` exits `0`, already rebased). Otherwise the base was squash- or rebase-merged and this branch still carries its old commits: that needs a history rewrite, so change nothing (no retarget, no `artifacts.base_branch` write) and return `blocked` with the `git rebase --onto <new-base> <old-base-tip>` command and the force-push under `risks` for the user to run; the next run passes this check once they have. Exit `1` returns `blocked` naming the error.
2. If this work item already has a pull request, read its base. GitHub normally retargets it when the merged base branch is deleted; if it did not, change the pull request's base to the new base. Changing the base is allowed only here.
3. In one work-item commit, set `artifacts.base_branch` to that new base (`null` for the default branch) and record the retarget in the Change Log; report it under `artifacts.commits`.

This step can run during any stage. Report it under the work item's current `lifecycle.phase` with transition `base-retargeted`; it pushes nothing and lists its commit under `evidence.held_commits`.

## Phase Result

This skill delivers the change, requests reviews, hands off context, and cleans up. Product changes belong to `fiji-implement-work-item` and the quality gate to `fiji-quality-review`.

Return `fiji/phase-result/v1` for the completed subphase; phase `automated-review` for subphase 1, `remote-review` for subphases 2 through 5. Use transition `delivery-complete` (or `ci-unmet`), `review-requested`, `handoff-drafted` or `handoff-recorded`, `cleanup-complete`, or `ready`, matching the subphase. Put Jira comment and PR IDs and URLs under `evidence`, commits under `artifacts.commits`, the next lifecycle phase (or `null` once post-cleanup reverification is clean) in `next_recommended_phase`, and the next subphase under `evidence.next_subphase` — never in `next_recommended_phase`: `copilot-pass` after `delivery-complete`, `jira-context-handoff` after `review-requested` or `handoff-drafted`, `cleanup` after `handoff-recorded`, `post-cleanup-reverification` after `cleanup-complete`; omit it after `ready`, `ci-unmet`, and `base-retargeted`.

Return `blocked` when a Jira or GitHub mutation fails or is ambiguous, a required approval or reviewer mapping is missing, or post-cleanup evidence contradicts the expected state. When you cannot finish, return `outcome: blocked` with `transition` set to the invocation's expected blocked transition (or `null`), `next_recommended_phase: null`, the blocking condition in `summary` and `risks`, and every commit already made under `artifacts.commits`. Blocked results never write `lifecycle.transition`. You cannot ask the user directly: put any question the user must answer in `risks`.

Before returning, write the final result to a new file outside the project worktree (so the worktree stays clean), such as one under the system temporary directory, run `{project-root}/.agents/skills/fiji-orchestrate-development/scripts/validate-phase-result --file <path>` on it, and include that run as the passing `phase-result-schema` validation. Validate the exact JSON you return, as your last step: add every field the invocation asks for first, and make no edits after the validation passes. End your reply with that JSON, then the line `Result file: <path>`. Example (Delivery):

```json
{
  "schema": "fiji/phase-result/v1",
  "phase": "automated-review",
  "outcome": "success",
  "transition": "delivery-complete",
  "summary": "Pushed branch, opened draft PR #42, and requested a Copilot review.",
  "artifacts": {
    "changed_files": [".changeset/proj-123-export-csv.md"],
    "commits": ["0a6e4f9"]
  },
  "validations": [
    { "name": "phase-result-schema", "outcome": "passed" }
  ],
  "risks": [],
  "evidence": {
    "pull_request": { "number": 42, "url": "https://github.com/acme/app/pull/42", "draft": true },
    "labels": ["AI", "enhancement"],
    "copilot_review_requested": true,
    "next_subphase": "copilot-pass"
  },
  "next_recommended_phase": "automated-review"
}
```
