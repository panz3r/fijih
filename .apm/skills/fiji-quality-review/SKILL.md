---
name: fiji-quality-review
description: Independently trace FIJIₕ acceptance criteria to implementation and tests, assess risk, and issue a PASS, CONCERNS, or FAIL quality gate.
---
# FIJIₕ Quality Review

1. Read the approved work item, complete branch diff, implementation commits, validation evidence, tests, and applicable instructions. When the latest `Re-entry` in the Change Log is `user-request`, scope the review to the commits since the previous `Reviewed head` plus every criterion the new tasks touch.
2. Build an acceptance trace: each criterion maps to implementation evidence and verification evidence.
3. Review changed behavior adversarially for correctness, boundary cases, regressions, security, performance, maintainability, and test quality.
4. Report only reproducible or directly evidenced findings with severity and file references.
5. Select exactly one gate:
   - `PASS`: every criterion is evidenced and no blocking issue remains. A `(verify: ci)` criterion recorded `pending-ci` is deferred to Automated review, not missing; `pending-ci` on an untagged criterion is missing.
   - `CONCERNS`: non-blocking residual risk or minor follow-up remains.
   - `FAIL`: a criterion, required validation, or production-safety condition is unmet.
6. Update only Quality Gate and related review evidence in the work item, recording `Reviewed head: <sha>` (the branch tip you reviewed) in the Quality Gate section, then commit it.

Do not modify source code, tests, acceptance criteria, or delivery state, and do not push unless the invocation grants `may_push: true`.

Return `fiji/phase-result/v1` with phase `qa-review` and transition `quality-gate-recorded`; place the gate under `evidence.gate`, findings under `evidence.findings`, and every `pending-ci` criterion under `evidence.deferred_ci_criteria`, the work-item commit under `artifacts.commits`, and residual risk under `risks`. On `PASS` or `CONCERNS`, the orchestrator chains `fiji-finalize-work-item` automatically before presenting the single Local QA review checkpoint; do not present that checkpoint yourself.

Before returning, run `{project-root}/.agents/skills/fiji-orchestrate-development/scripts/validate-phase-result` on the final result and include it as the passing `phase-result-schema` validation. Example:

```json
{
  "schema": "fiji/phase-result/v1",
  "phase": "qa-review",
  "outcome": "success",
  "transition": "quality-gate-recorded",
  "summary": "Gate CONCERNS: all criteria evidenced, one minor follow-up.",
  "artifacts": {
    "changed_files": ["_plans/fiji-work-items/PROJ-123.md"],
    "commits": ["e5a3c28"]
  },
  "validations": [
    { "name": "phase-result-schema", "outcome": "passed" }
  ],
  "risks": ["Large exports are not streamed; memory grows with row count."],
  "evidence": {
    "gate": "concerns",
    "findings": [{ "severity": "minor", "file": "src/export/csv.ts", "summary": "Rows are buffered in memory." }]
  },
  "next_recommended_phase": "qa-review"
}
```
