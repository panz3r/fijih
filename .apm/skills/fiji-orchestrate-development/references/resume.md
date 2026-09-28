# Resume Protocol

1. Search `_plans/fiji-work-items/` for the explicit path, source key, or work-item ID.
2. When exactly one active item matches, read it completely.
3. When multiple items match or no identifier was supplied, ask the user to select one. Several items matching one source key is expected when a Jira issue has sibling work items (`<KEY>` and `<KEY>-<suffix>`, same `source.key`).
4. When the item is absent, first test for verified cleanup evidence: a cleanup commit that deletes the exact work-item path, final context-handoff evidence when applicable, and a branch tip containing that cleanup commit. If verified, do not restore the item; route to post-cleanup reverification.
5. Only when verified cleanup evidence is absent is the work item unexpectedly missing. Restore the latest committed copy from branch history through the owning mutation agent. If no committed copy exists, reconstruct conservatively from Jira, git, GitHub, and the project's `AGENTS.md`/instructions, mark unknowns, and require confirmation before mutation.
6. Validate schema version, workflow version, status, phase, checkpoint, attempt count (per [lifecycle.md](lifecycle.md)'s Attempt Counter), source revision, branch, base branch (read a missing `artifacts.base_branch` as `null`: work items created before the field existed lack it), pull request, and Jira context handoff comment ID.
7. Verify the latest phase evidence against durable state.

Expected absence after verified cleanup always takes precedence over restoration or reconstruction.

## Checkpoint Approval

A checkpoint is pending while `lifecycle.checkpoint` names it. It is approved only when the user approves it in the current session; phase completion, commits, Jira status, and pull-request state are evidence of work, never of approval, so a pending checkpoint without that approval is presented again. Pass an approval to the next invocation as the checkpoint name and the user's decision verbatim (Every Phase Invocation in [phase-contract.md](phase-contract.md)). The approval becomes durable when that phase's first work-item commit, while `lifecycle.checkpoint` still names the checkpoint, adds `Approved: <checkpoint> — <decision>` and sets `lifecycle.checkpoint: null`. In Resume Routing, "`<checkpoint>` approved" means an in-session approval of the pending checkpoint, or `lifecycle.checkpoint: null` with `Approved: <checkpoint>` as the latest `Approved:` entry, `lifecycle.phase` still the phase that entry's commit set, and that phase's work not yet complete. A later backward re-entry (which sets `phase: implementation`) supersedes it.

## Resume Routing

Evaluate the rows top to bottom; the first row whose observed state matches decides the action.

| Observed state | Action |
|---|---|
| No work item and source ID supplied | Preflight, then Plan |
| Work item absent and cleanup commit verified | Post-cleanup reverification (automatic) |
| Post-cleanup reverification clean | Complete |
| Source revision drifted during Plan or Implementation | Source reconciliation interrupt |
| `artifacts.base_branch` names a sibling branch whose pull request has merged | Run `fiji-deliver-change`'s Stacked Pull Requests step (retarget or block), then resume the current stage |
| `lifecycle.checkpoint: source-reconciliation` with no Source reconciliation result in this session | Re-invoke `fiji-reconcile-source` to regenerate its pending differences, then present the checkpoint |
| GitHub ready pull request with pending human-reviewer findings, and `lifecycle.checkpoint` `null` or `jira-handoff` | Review remediation interrupt (it marks any handoff draft stale) |
| Local QA review, Ready-for-review, or Jira handoff checkpoint answered with a request for more work | Re-enter Implementation with reason `user-request` (User-requested rework in [lifecycle.md](lifecycle.md)) |
| `lifecycle.checkpoint` set and not approved | Present that checkpoint, verifying first per the Verify Rule in [lifecycle.md](lifecycle.md) |
| `phase: plan` after Source reconciliation resolved during Plan, with `checkpoint: null` and no in-session approval | Present the Plan checkpoint (`plan-approval`), verifying first |
| `source-reconciliation` or `review-remediation` approved | Resume the interrupt's owning skill with the approval, then the suspended stage |
| `plan-approval` approved | Implementation |
| `phase: implementation` with `checkpoint: null` | Resume Implementation from first incomplete task |
| `phase: qa-review` with `quality.gate: fail` | Re-enter Implementation with reason `quality-fail` (Attempt Counter in [lifecycle.md](lifecycle.md)) |
| `phase: qa-review`, `quality.gate` `pass` or `concerns`, `checkpoint: null` (finalize not yet run) | Run `fiji-finalize-work-item`, then present the Local QA review checkpoint |
| `implementation-approval` approved | Local QA review: `fiji-quality-review` |
| `(verify: ci)` criterion `ci-unmet` | Re-enter Implementation with reason `ci-fail` (CI-Verified Acceptance Criteria in [lifecycle.md](lifecycle.md)) |
| `local-qa-review` approved in this session (`lifecycle.checkpoint` still `local-qa-review`) | Delivery: `fiji-deliver-change` creates the draft pull request, or updates the existing one after a `ci-fail`/`user-request` re-entry or an interrupted Delivery (User-requested rework in [lifecycle.md](lifecycle.md)) |
| `(verify: ci)` criterion still `pending-ci`, or measured on a head that no longer counts for the tip | Continue Automated review: measure on the current head |
| `phase: automated-review`, `checkpoint: null`, Copilot review requested on the pull request, and no `(verify: ci)` criterion `pending-ci` or `ci-unmet` | Continue Automated review: `fiji-address-pr-review` Copilot pass (it runs even when Copilot raised no findings) |
| `ready-for-review` approved with PR still draft | Remote reviews and handoff stage: mark PR ready, request human reviewers |
| `ready-for-review` approved with PR already ready after `user-request` rework | Continue Remote reviews and handoff per User-requested rework in [lifecycle.md](lifecycle.md) |
| Ready pull request with requested human reviews not yet submitted | Report the pending reviewers and stop until the user resumes |
| Human review clear (Transition Rules in [lifecycle.md](lifecycle.md)) with no handoff draft, or a draft marked stale | Continue Remote reviews and handoff: write the Jira context handoff draft from current evidence, then present the Jira handoff checkpoint |
| `jira-handoff` approved | Continue Remote reviews and handoff: post or record the approved handoff decision |
| Jira handoff decision recorded (verified comment or no-handoff-needed rationale) | Continue Remote reviews and handoff: cleanup |
| Contradictory or unverifiable state | Block and present evidence |
