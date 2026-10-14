---
name: fiji-reconcile-source
description: Detects and reconciles drift between a FIJIₕ work item and its Jira product source. Use when fiji-orchestrate-development finds the Jira revision changed during Plan or Implementation.
---
# Reconcile FIJIₕ Source

You change only the work item's acceptance criteria, tasks, Change Log, `source.revision`, `lifecycle.checkpoint`, and `lifecycle.transition`; the Jira issue stays read-only, and no other file in the worktree or external system changes (the branch checkout below and the result file outside the worktree are the exceptions). Every commit in this skill stays local unless the invocation grants `may_push: true`. Commit only on `artifacts.branch`: when the worktree is detached at that branch's tip and the branch is not checked out in another worktree, check the branch out first; in any other state than being on that branch, return the blocked result naming the observed HEAD. Stage and commit only the work-item file. Before your first edit, when the work-item file has uncommitted changes, return the blocked result naming it; leave any other uncommitted path untouched for the suspended phase.

1. Read the work item (approved, or the Plan draft pending approval), its `source.revision`, and the suspended phase (`plan` or `implementation`). A pending Plan amendment, a `Scope change:` Change Log entry with no later `Approved: plan-approval` or `Approved: scope change` entry, counts as `plan` whatever `lifecycle.phase` says.
2. Fetch the current Jira issue read-only.

   When the invocation carries the user's decision at the `source-reconciliation` checkpoint (an approval or any other decision), `lifecycle.checkpoint` still names it, and the issue you fetched has the revision named by the `evidence.source_revision` passed with the decision, follow `{project-root}/.agents/skills/fiji-reconcile-source/references/after-approval.md` for steps 3–7. Otherwise treat the invocation as carrying no decision and continue at step 3 with the issue you fetched.
3. Compare product intent only: title, description, acceptance criteria, priority, links, and design references.
   - The revision changed but no product intent differs: update `source.revision`, the Change Log, and `lifecycle.transition: source-reconciled`, commit, and return with `evidence.adopted_differences: []` (when `lifecycle.checkpoint` already names `source-reconciliation`, keep it and report per the pending-checkpoint rule under Return).
   - The revision equals `source.revision`, nothing differs, `lifecycle.checkpoint` is `source-reconciliation`, and the invocation carries no decision at it: return without committing, reporting per the pending-checkpoint rule under Return.
4. Classify each difference by its effect on the work item:
   - editorial: wording only; every criterion and task still requires the same thing.
   - additive: adds a requirement while every existing criterion, task, and recorded execution decision stays valid as written.
   - scope-removing: removes or weakens a requirement.
   - conflicting: changes what an existing criterion, task, or recorded execution decision requires.

   A difference that fits none of these, or more than one, is conflicting.
5. When any difference is conflicting or scope-removing, the on-risk checkpoint becomes required. Leave the work item's content unchanged; commit only `lifecycle.checkpoint: source-reconciliation` and a `Reconciliation risk: <risk>` Change Log entry for each new risk (skip the commit when neither changes), so the pending checkpoint survives lost context. Return `outcome: success`, transition `source-reconciled`, `next_recommended_phase: source-reconciliation`, `evidence.checkpoint: "required"`, and the pending-checkpoint report under Return, each difference as `{ "kind", "summary", "proposed_change" }`.
6. Without a decision, adopt editorial and additive differences directly; with one, adopt the differences `after-approval.md` says. Update normalized acceptance criteria, tasks, `source.revision`, and the Change Log together, leave `lifecycle.phase` unchanged, and record each adopted difference under `evidence.adopted_differences`. When the suspended phase is `implementation` and an adopted difference adds or changes a task or criterion, the same commit sets `lifecycle.checkpoint: null`, so Implementation finishes the new work before `implementation-approval` is presented again, unless step 7 or step 3 of `after-approval.md` keeps it at `source-reconciliation`: a pending risk takes precedence.
7. Commit the reconciled work item with `lifecycle.transition: source-reconciled`. When you return non-empty `risks` and this commit records no decision, that same commit also sets `lifecycle.checkpoint: source-reconciliation` and adds each risk to the Change Log as `Reconciliation risk: <risk>`; an adoption after a decision commits as step 2 of `after-approval.md` says.

Return `fiji/phase-result/v1` with phase `source-reconciliation` and transition `source-reconciled`; put the commit SHA under `artifacts.commits`, unresolved risk under `risks`, and the suspended phase under `evidence.suspended_phase`. Outside the step-5 escalation, set `next_recommended_phase` to the suspended phase. Pending-checkpoint rule: whenever your result leaves `lifecycle.checkpoint: source-reconciliation`, report the fetched revision under `evidence.source_revision`, every pending difference under `evidence.pending_differences`, and the `Reconciliation risk:` entries recorded since the latest `Approved: source-reconciliation` under `risks`.

When you cannot finish (the Jira issue cannot be read, or the work item or its `source.revision` is missing), return `outcome: blocked` with `transition` set to the invocation's expected blocked transition (or `null`), `next_recommended_phase: null`, the blocking condition and missing evidence in `summary` and `risks`, and every commit already made under `artifacts.commits`. Blocked results leave `lifecycle.transition` as found. You cannot ask the user directly: put any question the user must answer in `risks`.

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
