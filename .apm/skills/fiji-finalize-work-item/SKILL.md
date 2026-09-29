---
name: fiji-finalize-work-item
description: Reconcile a FIJIₕ work item's tasks, files, implementation evidence, validation, quality gate, and change history before delivery.
---
# Finalize FIJIₕ Work Item

1. Require a quality gate of `PASS` or `CONCERNS`. This step runs automatically as part of the Local QA review stage, immediately after `fiji-quality-review` returns and before the stage's checkpoint is presented — do not wait for a prior approval, since none has happened yet. A `FAIL` or undecided gate blocks.
2. Verify every task and acceptance criterion against committed evidence. Implementation tracks tasks as it completes them, so this is a verification pass: correct only genuine bookkeeping slips, and report any discrepancy between a checked task and its evidence under `evidence` rather than silently rewriting it. A criterion with no evidence blocks. `AC-<n>: pending-ci` on a criterion tagged `(verify: ci)` is deferred evidence and does not block; on an untagged criterion it is missing evidence.
3. Correct stale File List, Implementation Record, Validation Evidence, and Change Log entries. Do not touch the Review Record: pull-request review has not happened yet at this phase.
4. Record the currently known residual risks, follow-ups, leftovers, deferred scope, and operational or documentation actions. Treat this as a first pass — `fiji-deliver-change` re-derives the final list from post-review evidence when it makes the Jira context handoff decision.
5. Keep lifecycle phase at `qa-review`; do not set terminal completion yet.
6. Commit the reconciled work item.

Do not change product source, erase unresolved findings, delete the work item, or push unless the invocation grants `may_push: true`.

Return `fiji/phase-result/v1` with phase `qa-review` and transition `qa-reviewed`; put the work-item commit under `artifacts.commits`, the follow-up summary and any task/evidence discrepancies under `evidence`, residual risk under `risks`, and `automated-review` in `next_recommended_phase`. This step runs automatically as part of the Local QA review stage, chained after `fiji-quality-review`; the orchestrator presents one combined checkpoint for the pair, without an intervening verify call.

Before returning, run `{project-root}/.agents/skills/fiji-orchestrate-development/scripts/validate-phase-result` on the final result and include it as the passing `phase-result-schema` validation. Example:

```json
{
  "schema": "fiji/phase-result/v1",
  "phase": "qa-review",
  "outcome": "success",
  "transition": "qa-reviewed",
  "summary": "Reconciled File List and Change Log; no task/evidence discrepancies.",
  "artifacts": {
    "changed_files": ["_plans/fiji-work-items/PROJ-123.md"],
    "commits": ["f19b7d2"]
  },
  "validations": [
    { "name": "phase-result-schema", "outcome": "passed" }
  ],
  "risks": ["Large exports are not streamed; memory grows with row count."],
  "evidence": {
    "follow_ups": ["Stream CSV rows for large exports."],
    "discrepancies": []
  },
  "next_recommended_phase": "automated-review"
}
```
