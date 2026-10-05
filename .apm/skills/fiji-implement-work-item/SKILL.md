---
name: fiji-implement-work-item
description: Implements or remediates an approved FIJIₕ work item with focused tests, immediate validation, logical commits, and evidence, including quality-fail, ci-fail, and user-request re-entries. Use when fiji-orchestrate-development dispatches the Implementation phase.
---
# Implement FIJIₕ Work Item

## Entry Gate

Require an approved work item and a worktree that is clean or whose uncommitted changes all belong to this work item's open tasks; commit each such change with its task. Read the project's `AGENTS.md` and applicable `.github/instructions/*.instructions.md` (or equivalent) for lint, type-check, and test commands per affected package.

Complete steps 1–3 before any code or test change: the first work-item commit is a work-item-only commit made before the Procedure starts, and the Jira transition follows it.

1. Your first work-item commit sets `lifecycle.status: active`, `lifecycle.phase: implementation`, and `lifecycle.checkpoint: null`, and leaves `lifecycle.transition` unchanged (a re-entry included). When the invocation follows the approved `plan-approval` checkpoint and `lifecycle.checkpoint` still names it, that commit also adds the Change Log entry `Approved: plan-approval — <decision>` with the user's decision verbatim. A re-entry writes no `Approved:` line; its `Re-entry` entry (step 3) is the record. The exception is the re-entry after an approved Plan amendment: its first commit writes both `Approved: plan-approval — <decision>` and the `Re-entry` entry.
2. Only while the Jira issue's status category is still "To Do", transition it to the work-started status: the one the project's `AGENTS.md`/instructions name for work starting, otherwise the available status that best matches active work starting (discover via `getTransitionsForJiraIssue`, matching on status name). When more than one transition matches, leave the status unchanged and list the candidates under `risks`. A re-entry never moves the issue backwards.
3. When the invocation names a re-entry reason, this is a backward re-entry into this same phase. `lifecycle.attempt` counts those for the whole work item, not entries into this phase. Unless the Change Log already has a `Re-entry` entry for the same trigger, increment `lifecycle.attempt` and add `Re-entry <attempt>: <reason> — <reference>` in your first commit. The reference identifies the trigger: for `quality-fail`, the commit that recorded the `fail` gate; for `ci-fail`, the CI run ID and head SHA; for `user-request`, the checkpoint, the branch tip it was presented at, and the user's decision, or, after an answer to a blocked result's question, the question, the branch tip, and the answer. A targeted repair (the invocation carries an `implementation-approval` request for changes, a checkpoint-verification repair, or the user's answer to this phase's own blocked question that changes tasks, and no re-entry reason) is not a re-entry: leave `lifecycle.attempt` unchanged, add a Change Log entry quoting the request (for an answer, the question, the branch tip, and the answer) and append the requested changes as new tasks referencing it (an answer may instead rewrite or remove the tasks it affects), both in your first commit, and work only those.
4. Unless the invocation is a targeted repair (step 3), prioritize by the latest `Re-entry` reason, never by `attempt > 1` alone:
   - `quality-fail`: the Quality Gate findings come first, ahead of any other outstanding task.
   - `user-request`: append the requested changes as new tasks referencing that entry in your first commit, and work only those. When the entry's reference is an answer to a blocked result's question, apply the answer to the tasks it affects instead: append, rewrite, or remove each one, referencing that entry, then work the new and rewritten tasks. When the invocation follows the approved `plan-approval` checkpoint with reason `user-request` (an approved Plan amendment), or a resumed run finds that the latest `Re-entry` is a `user-request` whose reference names `plan-approval`, the amendment already appended the tasks: work its unchecked tasks, re-measure every criterion it added or changed, and drop the Validation Evidence line of each criterion it removed. If the work item holds a Jira handoff draft, mark it `Stale — superseded by re-entry <attempt>` in the same commit.
   - `ci-fail`: the `ci-unmet` criteria come first. A `ci-fail` re-entry invocation grants `may_push: true` so you can push to the existing pull request branch and measure on CI; record each measurement as `ci-met` or `ci-unmet` with its run ID and head SHA. Count a run for the branch tip only when its `head_sha` equals that tip, or a read-only GitHub compare of its `head_sha` to the tip shows only the work-item file changed; a run cancelled by a newer push is `inconclusive` and must be observed again. A skipped job, or one not triggered for that head, is neither a pass nor a fail and is not evidence for any criterion or claim. When more than one run of a workflow counts for the tip, the completed run created last (highest `run_number`) decides; an earlier failure it supersedes is reported but is not a risk or a discrepancy. A run in which the measuring job was skipped or not triggered supersedes no earlier run of that workflow. Report every run you rely on under `evidence.ci_runs` as `{ "run_id", "head_sha", "conclusion" }`. Your remote work is limited to pushing the branch: leave the pull request's draft or ready state and its reviewers as they are; creating it, marking it ready, and requesting review belong to `fiji-deliver-change`.

## Procedure

For each task in order:

1. Read the nearest controlling code, tests, and project instructions.
2. State one falsifiable implementation hypothesis and its cheapest check.
3. Add or adjust the focused test when practical.
4. Make the smallest task-scoped edit.
5. Run focused validation immediately; repair the same slice before expanding.
6. Run broader required validation for the task.
7. Once both pass, check the task off in the work item's Tasks and Subtasks list before starting the next task.
8. Update File List, Implementation Record, Validation Evidence, and Change Log.
9. Commit the logical code/test unit with its work-item evidence.

Validation Evidence holds one line per acceptance criterion; a new measurement replaces the previous line. A criterion tagged `(verify: ci)` that you cannot measure locally is recorded in Validation Evidence as `AC-<n>: pending-ci — <what will be measured> (<workflow/job>)`. That is deferred evidence and does not block completion; the same wording on an untagged criterion is missing evidence.

This phase changes only code, tests, the work item for its tasks, and the Jira status per Entry Gate step 2. Keep commits local unless the invocation grants `may_push: true`. Commit only on `artifacts.branch`: when the worktree is detached at that branch's tip and the branch is not checked out in another worktree, check the branch out first; in any other state than being on that branch, return the blocked result naming the observed HEAD. The quality gate belongs to `fiji-quality-review`, and pull-request review findings belong to `fiji-address-pr-review`.

Stop as `blocked` when requirements conflict, a required dependency needs approval, validation cannot run (a planned manual, live-app, or end-to-end check task that cannot run keeps its task unchecked while you complete every other task you can; then block, naming why it cannot run and the result that would unblock it; never drop it. When the invocation passes the user's reported result for that check as prior evidence, quote it verbatim, attributed to the user, in the task's Implementation Record entry and in the Validation Evidence line of each criterion the task maps to, ; check the task off only when that result reports the check passed, and otherwise treat it as that task's failed validation), the worktree holds uncommitted changes outside this work item's open tasks (list the unexpected paths), a needed change falls outside the work item's tasks, including tasks appended per Entry Gate step 3 or 4 (name the scope decision required), local repair of the same failure exceeds the invocation's retry budget, or a criterion is still `ci-unmet` when that budget is spent. When you cannot finish, return `outcome: blocked` with `transition` set to the invocation's expected blocked transition (or `null`), `next_recommended_phase: null`, the blocking condition in `summary` and `risks`, and every commit already made under `artifacts.commits`. You cannot ask the user directly: put any question the user must answer in `risks`. Blocked results never write `lifecycle.transition`.

Return `fiji/phase-result/v1` with phase `implementation`, transition `implementation-complete`, changed files, all commit SHAs, validation outcomes, residual risks, and next recommended phase `qa-review` only when every task and criterion is satisfied (a `(verify: ci)` criterion recorded `pending-ci` counts as satisfied here). On that success, your last work-item commit sets `lifecycle.checkpoint: implementation-approval` and `lifecycle.transition: implementation-complete`.

Before returning, write the final result to a new file outside the project worktree (so the worktree stays clean), such as one under the system temporary directory, run `{project-root}/.agents/skills/fiji-orchestrate-development/scripts/validate-phase-result --file <path>` on it, and include that run as the passing `phase-result-schema` validation. Validate the exact JSON you return, as your last step: add every field the invocation asks for first, and make no edits after the validation passes. End your reply with that JSON, then the line `Result file: <path>`. Example:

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
