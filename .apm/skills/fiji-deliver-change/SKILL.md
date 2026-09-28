---
name: fiji-deliver-change
description: Deliver a finalized FIJIₕ change through change intent, push, draft pull request, automated Copilot review, ready-for-review, human review, Jira context handoff, and cleanup.
---
# Deliver FIJIₕ Change

Follow the project's `AGENTS.md` and applicable `.github/instructions/*.instructions.md` (or equivalent) for branch, change-intent, and reviewer conventions. Own these ordered subphases, spanning the Automated review and Remote reviews and handoff stages:

1. **Delivery** (Automated review stage; phase `automated-review`): create required change intent, commit it, push, then create or update the **draft** GitHub pull request and request a GitHub Copilot automated review. Record durable IDs and URLs. Always assign the pull request to the authenticated GitHub user and apply the `AI` label (every FIJIₕ-authored change contains AI-generated code); also apply exactly one of `bug` (source Jira issue type is Bug/Defect) or `enhancement` (every other issue type). Do not request human reviewers and do not mark the PR ready in this subphase — `fiji-address-pr-review` triages and fixes Copilot's findings next, and only an approved Ready-for-review checkpoint unlocks the next subphase. Then measure every `(verify: ci)` criterion on the pushed head: watch its workflow or job and record `AC-<n>: ci-met — <value> (run <run_id> on <head_sha>)` or `ci-unmet` in Validation Evidence. Commit that record but do not push it while watching CI; it goes out with the next push. If any criterion is `ci-unmet`, return transition `ci-unmet` with those criteria under `evidence.ci_unmet_criteria` and `next_recommended_phase: implementation`, so the orchestrator re-enters Implementation with reason `ci-fail`. After a `user-request` rework the pull request already exists and may already be ready: push, update it in place without converting it back to draft, and re-request Copilot review on the new head.
2. **Ready-for-review** (Remote reviews and handoff stage; phase `remote-review`; runs only once the Ready-for-review checkpoint is approved): mark the GitHub pull request ready (out of draft) and request human review from the owning team per `AGENTS.md`/`TEAMS.md`, always including that team's QA Engineer. When it is already ready after a `user-request` rework, skip marking it ready and re-request review only from the human reviewers whose reviews predate the rework commits.
3. **Jira context handoff** (phase `remote-review`; reachable only once the on-risk Review remediation interrupt has no unresolved human-reviewer findings, in addition to Copilot's earlier pass already being clean): decide whether there is significant deferred work or notable implementation rationale to hand off (see Jira Context Handoff Comment). Draft the comment, or the no-handoff-needed rationale, from final evidence and present it at the Jira handoff checkpoint for approval — this decision is never automatic. A draft marked stale is never presented: rewrite it from current evidence first. Only after approval: search the original Jira issue for `FIJI-CONTEXT:<work-item-id>:<workflow-version>`, create/update/supersede idempotently, and verify by reading the durable comment; or record the approved no-handoff-needed decision in the Change Log.
4. **Cleanup** (phase `remote-review`): record the handoff decision (verified comment ID, or the no-handoff-needed rationale), mark complete, delete only the exact work item, commit, and push.
5. **Post-cleanup reverification** (phase `remote-review`): reverify post-cleanup evidence — checks, review state, branch state. Do not transition the Jira issue: project automation owns every status change after `work-started`. Read the issue's current status once and report it under `evidence` as informational only; a status that has not caught up yet never blocks. Any discrepancy from the expected post-cleanup state is `blocked`, escalating per the workflow's risk-escalation rules rather than silently completing.

## Push Rights and CI Evidence

Every subphase that pushes (Delivery, Cleanup) pushes only when the invocation grants `may_push: true`. Under `hold`, commit locally and list the unpushed commits under `evidence.held_commits`; batch work-item-only commits the same way while a CI run on the branch is being watched. Report every CI run you rely on under `evidence.ci_runs` with its `run_id`, `head_sha`, and `conclusion`. Only a run on the current branch tip is evidence for it, and a run cancelled by a newer push is `inconclusive`, never a pass or a fail.

## GitHub Pull Request Metadata

Every pull request FIJIₕ creates or updates carries:

- Assignee: the authenticated GitHub user.
- Labels: `AI` always, plus exactly one of `bug` or `enhancement` derived from the source Jira issue's type.

## Review Requests

FIJIₕ requests GitHub review twice, never both at once: a Copilot automated review immediately when the draft PR opens (subphase 1), and human reviewers only after Copilot's findings are addressed and the Ready-for-review checkpoint is approved (subphase 2). A `user-request` rework repeats both, in the same order, as re-requests on the existing pull request. `fiji-address-pr-review` owns triage and remediation for both passes but never marks the PR ready itself in either pass — that stays owned by this skill's Ready-for-review subphase, gated by its checkpoint.

## Jira Mutation Allowlist

| FIJIₕ operation | Allowed mutation |
|---|---|
| Assign work item (Draft) | Assignee only |
| Transition work started (Implementation) | One status transition, matched dynamically |
| Hand off context (here) | At most one marked comment on the original issue, only when there is significant deferred work or notable implementation rationale to hand off |

No other Jira field may be written by any phase. `work-started` is the only status FIJIₕ ever writes; every later status change belongs to project automation and is read-only to FIJIₕ.

## Jira Context Handoff Comment

The local work item is deleted a few steps later in Cleanup; this comment is the only durable place its context survives. Post it when there is a genuinely significant follow-up, deferred scope, known limitation, residual risk, required operational/documentation action, **or** a non-obvious implementation decision, trade-off, or discovered constraint that explains why the change was built the way it was — anything a future reader of the Jira card would need once the local work item is gone. Skip the comment entirely, and record that decision (with a one-line rationale) in the work item's Change Log instead, only when genuinely nothing in either category exists.

When posted, marker: `FIJI-CONTEXT:<work-item-id>:<workflow-version>`. The comment includes implementation outcome, validation, durable links, notable implementation decisions/trade-offs/discovered constraints and why they were resolved that way (sourced from the work item's Engineering Context and Implementation Record sections), follow-ups, leftovers, residual risks, and remaining operational or documentation work; only categories with genuine content are included.

Describe what structurally happened, not a simplified narrative: use "created"/"deleted" rather than a continuity-implying verb like "moved", "migrated", or "renamed" unless the underlying object (same file, same resource ID, same record) genuinely stayed the same one — check identity before choosing the verb, since a future reader of the Jira card cannot see the local work item's history to catch the imprecision.

Any failed or ambiguous Jira or GitHub mutation is `blocked`. Never duplicate the handoff comment, delete before the handoff decision (posted-and-verified comment, or recorded no-handoff-needed rationale) is recorded, implement product changes, decide the quality gate, mark the PR ready before Copilot's findings are resolved and the Ready-for-review checkpoint is approved, or silently accept post-cleanup evidence that contradicts pre-cleanup state.

Return `fiji/phase-result/v1` for the completed subphase; phase `automated-review` for subphase 1, `remote-review` for subphases 2 through 5. Use transition `delivery-complete`, `review-requested`, `handoff-drafted` (before the Jira handoff checkpoint) or `handoff-recorded` (after it), `cleanup-complete`, or `ready`, matching the subphase. Put Jira comment and PR IDs and URLs under `evidence`, commits under `artifacts.commits`, the next lifecycle phase (or `null` once post-cleanup reverification is clean) in `next_recommended_phase`, and the next subphase name, if any, under `evidence.next_subphase` — never in `next_recommended_phase`.

Before returning, run `{project-root}/.agents/skills/fiji-orchestrate-development/scripts/validate-phase-result` on the final result and include it as the passing `phase-result-schema` validation. Example:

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
    "next_subphase": "copilot-findings"
  },
  "next_recommended_phase": "automated-review"
}
```
