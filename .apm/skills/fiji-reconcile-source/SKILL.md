---
name: fiji-reconcile-source
description: Detects and reconciles drift between a FIJIₕ work item and its Jira product source. Use when fiji-orchestrate-development finds the Jira revision changed during Plan or Implementation.
---
# Reconcile FIJIₕ Source

Every commit in this skill stays local unless the invocation grants `may_push: true`. Commit only on `artifacts.branch`: when the worktree is detached at that branch's tip and the branch is not checked out in another worktree, check the branch out first; in any other state than being on that branch, return the blocked result naming the observed HEAD.

1. Read from the invocation's lifecycle state the work item (approved, or the Plan draft pending approval), its `source.revision`, and the suspended phase (`plan` or `implementation`). A pending Plan amendment, a `Scope change:` Change Log entry with no later `Approved: plan-approval` entry, counts as `plan` whatever `lifecycle.phase` says.
2. Fetch the current Jira issue read-only.
3. Compare product intent only: title, description, acceptance criteria, priority, links, and design references. When only the revision changed, update `source.revision`, the Change Log, and `lifecycle.transition: source-reconciled`, commit, and return with `evidence.adopted_differences: []` (when `lifecycle.checkpoint` already names `source-reconciliation`, keep it and apply the pending-checkpoint reporting rule under Return). When nothing differs, `lifecycle.checkpoint` is `source-reconciliation`, and the invocation carries no approval of it, return the `Reconciliation risk:` entries recorded since the latest `Approved: source-reconciliation` under `risks` and the fetched revision under `evidence.source_revision`, without committing.
4. Classify each difference as editorial, additive, conflicting, or scope-removing; treat a difference that fits none of these as conflicting.
5. Without an approval for these differences, when any difference is conflicting or scope-removing, the on-risk checkpoint becomes required. Leave the work item's content unchanged; commit only `lifecycle.checkpoint: source-reconciliation` (skip the commit when it already names it), so the pending checkpoint survives lost context. Return `outcome: success`, transition `source-reconciled`, `next_recommended_phase: source-reconciliation`, `evidence.checkpoint: "required"`, the fetched revision under `evidence.source_revision`, and every difference under `evidence.pending_differences` as `{ "kind", "summary", "proposed_change" }`.

   When the invocation follows the approved `source-reconciliation` checkpoint and `lifecycle.checkpoint` still names it, re-fetch the Jira issue. When its revision equals the one that escalation reported under `evidence.source_revision` (passed with the approval), continue at step 6 adopting only the differences the user approved and set `source.revision` to that revision; step 7's single commit also adds the Change Log entry `Approved: source-reconciliation — <decision>` with the user's decision verbatim and sets `lifecycle.checkpoint: null` (`plan-approval` instead when the suspended phase is `plan`, since the Plan draft still awaits approval). Otherwise re-run from step 3 against the current issue and escalate again with the new differences. An approval with no pending differences (a risks-only escalation) adopts nothing and makes step 7's single approval commit.
6. Adopt editorial and additive differences directly, and approved differences after step 5. Update normalized acceptance criteria, tasks, `source.revision`, and the Change Log together, leave `lifecycle.phase` unchanged, and record each adopted difference under `evidence.adopted_differences`. When the suspended phase is `implementation` and an adopted difference adds or changes a task or criterion, the same commit sets `lifecycle.checkpoint: null`, so Implementation finishes the new work before `implementation-approval` is presented again.
7. Commit the reconciled work item with `lifecycle.transition: source-reconciled`. When you return non-empty `risks` and this commit records no approval, that same commit also sets `lifecycle.checkpoint: source-reconciliation` and adds each risk to the Change Log as `Reconciliation risk: <risk>`; an approved adoption keeps the checkpoint step 5 names, records its residual risks in the Change Log and under `evidence.accepted_risks`, and returns `risks: []` so it does not escalate again.

Change execution decisions recorded in the work item only through the step-5 checkpoint; keep implementation-only details in the work item; the Jira issue stays read-only.

Return `fiji/phase-result/v1` with phase `source-reconciliation` and transition `source-reconciled`; put the commit SHA under `artifacts.commits`, unresolved risk under `risks`, and the suspended phase under `evidence.suspended_phase`. Outside the step-5 escalation, set `next_recommended_phase` to the suspended phase: drift found during Plan resumes `plan`, since Plan approval has not happened yet. Whenever your result leaves `lifecycle.checkpoint: source-reconciliation`, report the fetched revision under `evidence.source_revision`, every pending difference under `evidence.pending_differences`, and the `Reconciliation risk:` entries recorded since the latest `Approved: source-reconciliation` under `risks`.

When you cannot finish (the Jira issue cannot be read, or the work item or its `source.revision` is missing), return `outcome: blocked` with `transition` set to the invocation's expected blocked transition (or `null`), `next_recommended_phase: null`, the blocking condition and the missing evidence it names in `summary` and `risks`, and every commit already made under `artifacts.commits`. Blocked results never write `lifecycle.transition`. You cannot ask the user directly: put any question the user must answer in `risks`.

Before returning, write the final result to a new file outside the project worktree (so the worktree stays clean), such as one under the system temporary directory, run `{project-root}/.agents/skills/fiji-orchestrate-development/scripts/validate-phase-result --file <path>` on it, and include that run as the passing `phase-result-schema` validation. Validate the exact JSON you return, as your last step: add every field the invocation asks for first, and make no edits after the validation passes. End your reply with that JSON, then the line `Result file: <path>`. Example:

```json
{
  "schema": "fiji/phase-result/v1",
  "phase": "source-reconciliation",
  "outcome": "success",
  "transition": "source-reconciled",
  "summary": "Adopted one additive acceptance criterion from the updated Jira issue; resuming the suspended Implementation.",
  "artifacts": {
    "changed_files": ["_plans/fiji-work-items/PROJ-123.md"],
    "commits": ["8b41d0e"]
  },
  "validations": [
    { "name": "phase-result-schema", "outcome": "passed" }
  ],
  "risks": [],
  "evidence": {
    "source_revision": "2026-09-22T08:30:00.000+0000",
    "suspended_phase": "implementation",
    "adopted_differences": [{ "kind": "additive", "summary": "New AC 4: export includes a header row." }]
  },
  "next_recommended_phase": "implementation"
}
```
