# Resume Protocol

1. Search `_plans/fiji-work-items/` for the explicit path, source key, or work-item ID.
2. When exactly one active item matches, read it completely.
3. When multiple items match or no identifier was supplied, ask the user to select one. Several items matching one source key is expected when a Jira issue has sibling work items (`<KEY>` and `<KEY>-<suffix>`, same `source.key`).
4. When the item is absent, first test for verified cleanup evidence: a cleanup commit that deletes the exact work-item path, final context-handoff evidence when applicable, and a branch tip containing that cleanup commit. If verified, do not restore the item; route to post-cleanup reverification.
5. Only when verified cleanup evidence is absent is the work item unexpectedly missing. Restore the latest committed copy from branch history through the owning mutation agent. If no committed copy exists, reconstruct conservatively from Jira, git, GitHub, and the project's `AGENTS.md`/instructions, mark unknowns, and require confirmation before mutation.
6. Validate schema version, workflow version, status, phase, checkpoint, transition, attempt count (per [lifecycle.md](lifecycle.md)'s Attempt Counter), source revision, branch, base branch, pull request, and Jira context handoff comment ID. Read a missing `artifacts.base_branch` as `null`. When `lifecycle.transition` is missing (a work item created before the field existed), infer it for routing from fields those items already have: C `plan-approval` → `plan-complete`; C `implementation-approval` → `implementation-complete`; C `local-qa-review` → `qa-reviewed`; C `ready-for-review` → `ready-for-review`; C `jira-handoff` → `handoff-drafted`; phase `qa-review` with C `null` and `quality.gate` other than `pending` → `quality-gate-recorded`; phase `remote-review` with C `null` → `handoff-recorded` when `artifacts.jira_context_comment_id` is set or the Change Log records a no-handoff-needed decision, otherwise `review-requested`; anything else → `null`. The orchestrator stays read-only: the next phase's result commit writes the real value. When the inferred value contradicts other durable state, route as contradictory state.
7. Verify the latest phase evidence against durable state.

Expected absence after verified cleanup always takes precedence over restoration or reconstruction.

## Checkpoint Approval

A checkpoint is pending while `lifecycle.checkpoint` names it. It is approved only when the user approves it in the current session; phase completion, commits, Jira status, and pull-request state are evidence of work, never of approval, so a pending checkpoint without that approval is presented again. An approval given before a later commit changed the work item's acceptance criteria or tasks no longer counts; present the checkpoint again. A decision (approval or request for more work) answers one presentation: it is consumed when the invocation it was passed to returns. A checkpoint that result, or any later commit, leaves pending is a new presentation that needs a new decision. A decision that routing does not pass to an invocation (row 7 finding human review no longer clear, or any earlier row acting first) is discarded once that other action runs. Pass an approval to the next invocation as the checkpoint name and the user's decision verbatim (Every Phase Invocation in [phase-contract.md](phase-contract.md)). The phase that acts on it writes the Change Log entry `Approved: <checkpoint> — <decision>` as the audit record, in its single result commit where Result Transitions in [phase-contract.md](phase-contract.md) lists one. Resume Routing never reads `Approved:` entries.

## Resume Routing

Evaluate the rows top to bottom; the first row whose observed state matches decides the action. C is `lifecycle.checkpoint`, T is `lifecycle.transition`, and "phase" is `lifecycle.phase`.

| # | Observed state | Action |
|---|---|---|
| 1 | Work item absent, cleanup commit verified, and post-cleanup reverification clean in this session | Complete |
| 2 | Work item absent and cleanup commit verified | When the pull request head lacks the cleanup commit, Cleanup (push only); otherwise Post-cleanup reverification (automatic) |
| 3 | No work item, no verified cleanup commit, and source ID supplied | Preflight, then Plan |
| 4 | Source drift (Transition Rules in [lifecycle.md](lifecycle.md)) during Plan or Implementation (phase `plan` or `implementation`) and C is not `source-reconciliation` | Source reconciliation interrupt |
| 5 | `artifacts.base_branch` names a sibling branch whose pull request has merged | Run `fiji-deliver-change`'s Stacked Pull Requests step (it runs the containment check first and, when that fails, changes nothing and returns blocked), then continue with the rows below |
| 6 | C `source-reconciliation` with no Source reconciliation result in this session | Re-invoke `fiji-reconcile-source` to regenerate its pending differences, then present the checkpoint |
| 7 | C set and the user approved it in this session | The action after C: `plan-approval` → Implementation; `implementation-approval` → Local QA review (`fiji-quality-review`); `local-qa-review` → Delivery; `ready-for-review` → Ready-for-review; `jira-handoff` → Jira handoff Record while human review is still clear; otherwise discard the approval and route by row 9; `source-reconciliation` → `fiji-reconcile-source` with the approval; `review-remediation` → `fiji-address-pr-review` with the approval |
| 8 | C set and the user asked for more work in this session | At `local-qa-review`, `ready-for-review`, or `jira-handoff`: Re-enter Implementation with reason `user-request` (User-requested rework in [lifecycle.md](lifecycle.md)). At `plan-approval` or `implementation-approval`: targeted repair by `fiji-draft-work-item` or `fiji-implement-work-item`, passing the checkpoint and the request verbatim |
| 9 | Phase `remote-review`, C `jira-handoff`, and human review not clear (Transition Rules in [lifecycle.md](lifecycle.md)) | With pending human-reviewer findings, Review remediation interrupt (it marks the handoff draft stale and clears the checkpoint); otherwise report the missing approvals, pending reviewers, and unanswered questions and stop until the user resumes, as row 20 does |
| 10 | C set | Present C, verifying first per the Verify Rule in [lifecycle.md](lifecycle.md) |
| 11 | Phase `plan`, C `null` | Present `plan-approval`, verifying first |
| 12 | Phase `implementation`, C `null` | Resume Implementation from the first incomplete task |
| 13 | Phase `qa-review`, T `quality-gate-recorded`, `quality.gate: fail` | Re-enter Implementation with reason `quality-fail` (Attempt Counter in [lifecycle.md](lifecycle.md); blocks when the budget is spent) |
| 14 | Phase `qa-review`, T `quality-gate-recorded`, `quality.gate` `pass` or `concerns` | Run `fiji-finalize-work-item`, then present `local-qa-review` |
| 15 | Phase `automated-review`, T `ci-unmet` | Re-enter Implementation with reason `ci-fail` (CI-Verified Acceptance Criteria in [lifecycle.md](lifecycle.md); blocks when the budget is spent) |
| 16 | Phase `automated-review`, T `delivery-complete` | `fiji-address-pr-review` Copilot pass (it runs even when Copilot raised no findings) |
| 17 | Phase `automated-review`, any other T | Re-run Delivery (it reuses the existing change intent and pull request) |
| 18 | Phase `remote-review`, T `handoff-recorded` | Cleanup (idempotent: it skips the status commit when `status` is already `complete`) |
| 19 | Phase `remote-review`, T `review-requested`, `review-remediated`, or `handoff-drafted`, and pending human-reviewer findings (Transition Rules in [lifecycle.md](lifecycle.md)) | Review remediation interrupt (it marks any handoff draft stale); submitted findings do not wait for the remaining reviewers |
| 20 | Phase `remote-review`, T `review-requested`, `review-remediated`, or `handoff-drafted`, and either the project's approval rule not yet met (without one, a requested human reviewer has not submitted a review since their latest review request) or a human-reviewer finding awaiting the reviewer (Transition Rules in [lifecycle.md](lifecycle.md)) | Report the missing approvals, pending reviewers, and unanswered questions and stop until the user resumes |
| 21 | Phase `remote-review`, T `review-requested`, `review-remediated`, or `handoff-drafted`, and human review clear (Transition Rules in [lifecycle.md](lifecycle.md)) | Jira handoff Draft: write or rewrite the draft from current evidence, then present `jira-handoff` |
| 22 | Anything else, or contradictory or unverifiable state | Block and present evidence |
