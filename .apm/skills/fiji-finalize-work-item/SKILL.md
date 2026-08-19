---
name: fiji-finalize-work-item
description: Reconcile a FIJI work item's tasks, files, implementation evidence, validation, quality gate, and change history before delivery.
---
# Finalize FIJI Work Item

1. Require a quality gate of `PASS`, or `CONCERNS` that the quality checkpoint already accepted. A `FAIL` or undecided gate blocks.
2. Verify every task and acceptance criterion against committed evidence. Implementation tracks tasks as it completes them, so this is a verification pass: correct only genuine bookkeeping slips, and report any discrepancy between a checked task and its evidence under `evidence` rather than silently rewriting it. A criterion with no evidence blocks.
3. Correct stale File List, Implementation Record, Validation Evidence, and Change Log entries. Do not touch the Review Record: pull-request review has not happened yet at this phase.
4. Record the currently known residual risks, follow-ups, leftovers, deferred scope, and operational or documentation actions. Treat this as a first pass — `fiji-deliver-change` re-derives the final list from post-review evidence when it makes the Jira archival decision.
5. Set lifecycle phase to `finalization`; do not set terminal completion yet.
6. Commit the reconciled work item.

Do not change product source, erase unresolved findings, or delete the work item.

Return `fiji/phase-result/v1` with phase `finalization`; put the work-item commit under `artifacts.commits`, the follow-up summary and any task/evidence discrepancies under `evidence`, residual risk under `risks`, and `delivery` in `next_recommended_phase`.
