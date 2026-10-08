# Resume Protocol

1. Search `_plans/fiji-work-items/` for the explicit path, source key, or work-item ID.
2. When exactly one active item matches, read it completely.
3. When multiple items match or no identifier was supplied, ask the user to select one. Several items matching one source key is expected when a Jira issue has sibling work items (`<KEY>` and `<KEY>-<suffix>`, same `source.key`).
4. When the item is absent, first test for verified cleanup evidence: a cleanup commit that deletes the exact work-item path, final context-handoff evidence when applicable, and a branch tip containing that cleanup commit. If verified, route to post-cleanup reverification and leave the work item deleted.
5. Without verified cleanup evidence, the work item is unexpectedly missing when branch history shows it existed (a commit touching its path, `git log --all -- <path>`): block (row 22), naming the commit that holds its latest copy and the restore the user runs (`git checkout <commit> -- <path>`, then commit it on the work-item branch), and resume after it. When no commit touched the path but a branch or pull request for the source key exists, block (row 22) with that branch or pull request and what Jira, git, and GitHub show, so the user decides how to continue. Otherwise the work item is new: route by Resume Routing row 3.
6. Validate `schema` (must be `fiji/work-item/v1`) and `workflow` (must equal the `workflow` value in [work-item.md](../assets/templates/work-item.md)); any other value is contradictory state (row 22), reported with the found and installed values. Then validate status, phase, checkpoint, transition, attempt count (per [lifecycle.md](lifecycle.md)'s Attempt Counter), source revision, branch, base branch, pull request, and Jira context handoff comment ID. Read a missing `artifacts.base_branch` as `null`. When `lifecycle.transition` is missing, infer it per [legacy-work-items.md](legacy-work-items.md). A pending `plan-approval` with a later `lifecycle.phase` is a Plan amendment, not contradictory state; so is a pending `source-reconciliation` while the Change Log's latest `Scope change:` entry has no later `Approved: plan-approval` entry.
7. Verify the latest phase evidence against durable state; without a phase result from this session, verify the work item's recorded state per Checkpoint Verification in [phase-contract.md](phase-contract.md).

Expected absence after verified cleanup always takes precedence over the step 5 blocks.

## Checkpoint Approval

A checkpoint is pending while `lifecycle.checkpoint` names it.

- It is approved only when the user approves it in the current session. Phase completion, commits, Jira status, and pull-request state are evidence of work, never of approval, so a pending checkpoint without that approval is presented again, as is one whose approval predates a later commit that changed the acceptance criteria or tasks.
- A decision (approval or request for more work) answers one presentation and is consumed when the invocation it was passed to returns. A checkpoint that result, or any later commit, leaves pending needs a new decision. A decision that routing does not pass to an invocation (row 7 finding human review no longer clear, or any earlier row acting first) is discarded once that other action runs.
- A decision that approves and also asks for changes, such as answers that change tasks, is a request for more work (row 8) at `plan-approval`, `implementation-approval`, `local-qa-review`, `ready-for-review`, or `jira-handoff`: the owning phase applies the changes, and the checkpoint is presented again. At `review-remediation`, a decision that asks for work beyond fixing the open findings is also one. A decision that changes an acceptance criterion, even one that approves, is a scope change and goes to row 8, except at `plan-approval`, where row 8's targeted repair applies it, and `source-reconciliation`. At `source-reconciliation` or `review-remediation`, row 7 passes any other decision to the owning phase.
- The phase that acts on an approval (passed per Every Phase Invocation in [phase-contract.md](phase-contract.md)) writes the Change Log entry `Approved: <checkpoint> — <decision>` as the audit record, in its single result commit where Result Transitions in [phase-contract.md](phase-contract.md) lists one. Only step 6's Plan amendment test reads `Approved:` entries; Resume Routing never does.

## Resume Routing

Evaluate the rows top to bottom; the first row whose observed state matches decides the action. C is `lifecycle.checkpoint`, T is `lifecycle.transition`, and "phase" is `lifecycle.phase`. A review T is `review-requested`, `review-remediated`, or `handoff-drafted`. Source drift, human review being clear, and pending or awaiting human-reviewer findings are defined in [Definitions in lifecycle.md](lifecycle.md#definitions).

| # | Observed state | Action |
|---|---|---|
| 1 | Work item absent, cleanup commit verified, and post-cleanup reverification clean in this session | Complete |
| 2 | Work item absent and cleanup commit verified | When the pull request head lacks the branch tip (an unpushed cleanup commit or Base Sync merge), Cleanup (push only); when the user approved in this session the merge a blocked Post-cleanup reverification asked about (its `evidence.base_moved`), `fiji-deliver-change` Base Sync with that answer and that `evidence.base_moved`, then Post-cleanup reverification; otherwise Post-cleanup reverification (automatic) |
| 3 | No work item, no verified cleanup commit, step 5 found it new, and source ID supplied | Preflight, then Plan |
| 4 | Source drift during Plan, Implementation, or a pending Plan amendment (phase `plan` or `implementation`, or C `plan-approval` with a later phase) and C is not `source-reconciliation` | Source reconciliation interrupt |
| 5 | `artifacts.base_branch` names a sibling branch whose pull request has merged | Run `fiji-deliver-change`'s Stacked Pull Requests step (it runs the containment check first and, when that fails, changes nothing and returns blocked), then continue with the rows below |
| 6 | C `source-reconciliation` with no Source reconciliation result in this session | Re-invoke `fiji-reconcile-source` to regenerate its pending differences, then present the checkpoint |
| 7 | C set and the user approved it in this session, or C `source-reconciliation` or `review-remediation` with any other decision from the user in this session that row 8 does not take | The action after C: `plan-approval` → Implementation (with reason `user-request` after a Plan amendment); `implementation-approval` → Local QA review (`fiji-quality-review`); `local-qa-review` → Delivery; `ready-for-review` → Ready-for-review; `jira-handoff` → Jira handoff Record while human review is still clear; otherwise discard the approval and route by row 9; `source-reconciliation` → `fiji-reconcile-source` with the decision; `review-remediation` → `fiji-address-pr-review` with the decision |
| 8 | C set and the user asked for more work in this session | A scope change, except where Checkpoint Approval above sends it elsewhere: Plan amendment ([scope-change.md](scope-change.md)). Otherwise at `local-qa-review`, `ready-for-review`, `jira-handoff`, or `review-remediation`: Re-enter Implementation with reason `user-request`. At `plan-approval` or `implementation-approval`: targeted repair by `fiji-draft-work-item` or `fiji-implement-work-item`, passing the checkpoint and the request verbatim |
| 9 | Phase `remote-review`, C `jira-handoff`, and human review not clear | With pending human-reviewer findings, Review remediation interrupt (it marks the handoff draft stale and clears the checkpoint); otherwise report the missing approvals, pending reviewers, and unanswered questions and stop until the user resumes, as row 20 does |
| 10 | C set | Present C, verifying first per the Verify Rule |
| 11 | Phase `plan`, C `null` | Present `plan-approval`, verifying first |
| 12 | Phase `implementation`, C `null` | Resume Implementation from the first incomplete task |
| 13 | Phase `qa-review`, T `quality-gate-recorded`, `quality.gate: fail` | Re-enter Implementation with reason `quality-fail` (blocks when the Attempt Counter budget is spent) |
| 14 | Phase `qa-review`, T `quality-gate-recorded`, `quality.gate` `pass` or `concerns` | Run `fiji-finalize-work-item`, then present `local-qa-review` |
| 15 | Phase `automated-review`, T `ci-unmet` | Re-enter Implementation with reason `ci-fail` ([ci-evidence.md](ci-evidence.md); blocks when the budget is spent) |
| 16 | Phase `automated-review`, T `delivery-complete` | `fiji-address-pr-review` Copilot pass (it runs even when Copilot raised no findings) |
| 17 | Phase `automated-review`, any other T | Re-run Delivery (it reuses the existing change intent and pull request) |
| 18 | Phase `remote-review`, T `handoff-recorded` | Cleanup (idempotent: it skips the status commit when `status` is already `complete`) |
| 19 | Phase `remote-review`, a review T, and pending human-reviewer findings | Review remediation interrupt (it marks any handoff draft stale); submitted findings do not wait for the remaining reviewers |
| 20 | Phase `remote-review`, a review T, and either the approval rule ([Definitions in lifecycle.md](lifecycle.md#definitions)) not yet met or a human-reviewer finding awaiting the reviewer | Report the missing approvals, pending reviewers, and unanswered questions and stop until the user resumes |
| 21 | Phase `remote-review`, a review T, and human review clear | Jira handoff Draft: write or rewrite the draft from current evidence, then present `jira-handoff` |
| 22 | Anything else, or contradictory or unverifiable state | Block and present evidence |
