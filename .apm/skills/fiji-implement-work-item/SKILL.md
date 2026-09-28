---
name: fiji-implement-work-item
description: Implement or remediate an approved FIJIₕ work item with focused tests, immediate validation, logical commits, and complete evidence.
---
# Implement FIJIₕ Work Item

## Entry Gate

Require an approved work item and a clean or understood worktree. Read the project's `AGENTS.md` and applicable `.github/instructions/*.instructions.md` (or equivalent) for lint, type-check, and test commands per affected package. Set lifecycle phase to `implementation`, then, only while the Jira issue's status category is still "To Do" (a re-entry must never move it backwards), transition it to whichever available status best matches active work starting (discover via `getTransitionsForJiraIssue`, matching on status name; ask once if ambiguous and reuse that choice for later phases). `lifecycle.attempt` counts backward re-entries for the whole work item, not entries into this phase. When the invocation names a re-entry reason, this is a backward re-entry into this same phase (not a distinct remediation phase): unless the Change Log already has a `Re-entry` entry for the same trigger, increment `lifecycle.attempt` and add `Re-entry <attempt>: <reason> — <reference>` to the Change Log in your first commit, where `<reference>` identifies the trigger (for `quality-fail`, the commit that recorded the `FAIL` gate). Prioritize by the latest entry's reason, never by `attempt > 1` alone: for `quality-fail`, read the work item's Quality Gate section first and treat its findings as the priority tasks for this pass, ahead of any other outstanding task in Tasks and Subtasks; for `user-request`, append the user's requested changes as new tasks that reference that `Re-entry` entry and work only those, and if the work item holds a Jira handoff draft, mark it `Stale — superseded by re-entry <attempt>` in the same commit.

## Procedure

For each task in order:

1. Read the nearest controlling code, tests, and project instructions.
2. State one falsifiable implementation hypothesis and its cheapest check.
3. Add or adjust the focused test when practical.
4. Make the smallest task-scoped edit.
5. Run focused validation immediately; repair the same slice before expanding.
6. Check the task off in the work item's Tasks and Subtasks list immediately, before starting the next task. Track progress this way as each task completes, not as one edit deferred to the end of the phase.
7. Run broader required validation when the task is complete.
8. Update File List, Implementation Record, Validation Evidence, and Change Log.
9. Commit the logical code/test unit with its work-item evidence.

Stop as `blocked` when requirements conflict, a required dependency needs approval, validation cannot run, or repeated local repair does not converge. Do not mark incomplete or unverified work complete, approve your own quality gate, create or ready the pull request, push unless the invocation grants `may_push: true`, resolve unrelated review findings, or broaden scope without an explicit work-item decision.

Return `fiji/phase-result/v1` with phase `implementation`, transition `implementation-complete`, changed files, all commit SHAs, validation outcomes, residual risks, and next recommended phase `qa-review` only when every task and criterion is satisfied.

Before returning, run `{project-root}/.agents/skills/fiji-orchestrate-development/scripts/validate-phase-result` on the final result and include it as the passing `phase-result-schema` validation. Example:

```json
{
  "schema": "fiji/phase-result/v1",
  "phase": "implementation",
  "outcome": "success",
  "transition": "implementation-complete",
  "summary": "Implemented CSV export with focused tests; all tasks checked off.",
  "artifacts": {
    "changed_files": ["src/export/csv.ts", "src/export/csv.test.ts", "_plans/fiji-work-items/PROJ-123.md"],
    "commits": ["c7e19a4", "d2f0b63"]
  },
  "validations": [
    { "name": "unit", "outcome": "passed", "details": "src/export: 14 tests passed." },
    { "name": "type-check", "outcome": "passed" },
    { "name": "phase-result-schema", "outcome": "passed" }
  ],
  "risks": [],
  "evidence": {
    "acceptance_criteria_verified": ["AC-1", "AC-2", "AC-3"]
  },
  "next_recommended_phase": "qa-review"
}
```
