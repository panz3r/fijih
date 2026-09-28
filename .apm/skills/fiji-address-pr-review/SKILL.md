---
name: fiji-address-pr-review
description: Triage and remediate findings on an active FIJIₕ pull request through fixes, validation, replies, thread resolution, and re-review.
---
# Address FIJIₕ Pull Request Review

This skill runs in two distinct contexts, told by the orchestrator's invocation: the Automated review stage's Copilot-findings pass (PR still draft, no human reviewers requested yet) and the Remote reviews and handoff stage's on-risk Review remediation interrupt (human-reviewer findings, after the PR has been marked ready). The procedure is identical in both; only the source of findings and the reported phase differ.

1. Read the active pull request, checks, reviews, comments, threads, work item, and branch diff. Report every CI run you rely on under `evidence.ci_runs` with its `run_id`, `head_sha`, and `conclusion`; a run cancelled by a newer push is `inconclusive`, never a pass or a fail.
2. Classify every active finding as valid, already addressed, not applicable, or clarification required.
3. For each valid finding, make the smallest in-scope fix, add focused verification, and commit coherent remediation with work-item evidence.
4. Reply with concrete evidence; resolve only after GitHub confirms the reply and fix are durable.
5. Run affected project validation, push, and request re-review when required. Push only when the invocation grants `may_push: true`; under `hold`, commit locally and list the unpushed commits under `evidence.held_commits`. In the Copilot pass, if you pushed anything beyond the work-item file, re-measure every `(verify: ci)` criterion on your final head and record `ci-met` or `ci-unmet` with its run ID and head SHA; any `ci-unmet` returns transition `ci-unmet` with those criteria under `evidence.ci_unmet_criteria` and `next_recommended_phase: implementation`. Before returning from the Copilot pass, push any unpushed work-item-only commits so the branch tip equals the pull request head (that push needs no re-measurement), but only when the invocation grants `may_push: true`; under `hold`, list them under `evidence.held_commits` instead.
6. Repeat within workflow retry limits until no blocking finding remains.

Do not dismiss valid findings without evidence, expand product scope, alter acceptance criteria, hand off Jira context, or mark the PR ready — marking ready stays owned by `fiji-deliver-change`'s Ready-for-review subphase, gated by its own checkpoint, in both contexts.

Return `fiji/phase-result/v1` with phase `automated-review` and transition `ready-for-review` when remediating Copilot's findings, or phase `review-remediation` and transition `review-remediated` when remediating human-reviewer findings; put finding dispositions under `evidence`, changed files and commits under `artifacts`, and unresolved risk under `risks`. Transition `ready-for-review` only means Copilot's findings are clear: the orchestrator still presents the Ready-for-review checkpoint, and Remote reviews and handoff starts only once it is approved.

Before returning, run `{project-root}/.agents/skills/fiji-orchestrate-development/scripts/validate-phase-result` on the final result and include it as the passing `phase-result-schema` validation. Example:

```json
{
  "schema": "fiji/phase-result/v1",
  "phase": "automated-review",
  "outcome": "success",
  "transition": "ready-for-review",
  "summary": "Resolved 2 of 3 Copilot findings with fixes; 1 not applicable, replied with evidence.",
  "artifacts": {
    "changed_files": ["src/export/csv.ts", "src/export/csv.test.ts"],
    "commits": ["b83d15c"]
  },
  "validations": [
    { "name": "unit", "outcome": "passed" },
    { "name": "phase-result-schema", "outcome": "passed" }
  ],
  "risks": [],
  "evidence": {
    "pull_request": 42,
    "ci_runs": [{ "run_id": 9120331, "head_sha": "b83d15c", "conclusion": "success" }],
    "dispositions": [
      { "thread": "PRRT_kwDOA1", "disposition": "valid", "fix_commit": "b83d15c", "resolved": true },
      { "thread": "PRRT_kwDOA2", "disposition": "valid", "fix_commit": "b83d15c", "resolved": true },
      { "thread": "PRRT_kwDOA3", "disposition": "not-applicable", "resolved": true }
    ]
  },
  "next_recommended_phase": "remote-review"
}
```
