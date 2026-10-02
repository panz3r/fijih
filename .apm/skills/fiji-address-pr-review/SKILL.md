---
name: fiji-address-pr-review
description: Triages and remediates Copilot or human-reviewer findings on an active FIJIₕ pull request with scoped fixes, evidence-backed replies, thread resolution, and re-review requests. Use when fiji-orchestrate-development runs the Copilot findings pass or the Review remediation interrupt.
---
# Address FIJIₕ Pull Request Review

This skill runs in two distinct contexts, told by the orchestrator's invocation: the Automated review stage's Copilot-findings pass (PR still draft, no human reviewers requested yet) and the Remote reviews and handoff stage's on-risk Review remediation interrupt (human-reviewer findings, after the PR has been marked ready). The procedure is identical in both; only the source of findings, the re-review wait, and the result differ.

Fix only within the work item's scope and acceptance criteria, and give every non-`valid` disposition its evidence. Leave the pull request's draft/ready state and Jira as you found them: marking ready belongs to `fiji-deliver-change`'s Ready-for-review subphase after its checkpoint, and Jira handoff to its Jira context handoff subphase. Keep commits local unless the invocation grants `may_push: true`. Commit only on `artifacts.branch`: when the worktree is detached at that branch's tip and the branch is not checked out in another worktree, check the branch out first; in any other state than being on that branch, return the blocked result naming the observed HEAD. Leave `lifecycle.phase` unchanged.

When the invocation passes the user's answer to a `clarification-required` finding from an earlier blocked pass, apply that answer to the finding through steps 1–6, rereading the pull request and branch state first. When that answer, or a decision passed with the approved `review-remediation` checkpoint, would change an acceptance criterion or asks for work beyond fixing the open findings, apply none of it: return `outcome: blocked` naming the scope change under `risks`, so the orchestrator routes it through Plan or Implementation. When the invocation follows the approved `review-remediation` checkpoint and `lifecycle.checkpoint` still names it, your first work-item commit adds the Change Log entry `Approved: review-remediation — <decision>` with the user's decision verbatim and sets `lifecycle.checkpoint: null`; then apply the user's decision to the open findings through steps 1–6. In Review remediation, when the work item holds a `Jira handoff draft`, that same first work-item commit marks it `Stale — superseded by review remediation` and, when `lifecycle.checkpoint` is `jira-handoff`, sets it to `null`.

1. Read the active pull request, checks, reviews, comments, threads, work item, and branch diff. Count a run for the branch tip only when its `head_sha` equals that tip, or a read-only GitHub compare of its `head_sha` to the tip shows only the work-item file changed; a run cancelled by a newer push is `inconclusive` and must be observed again. A skipped job, or one not triggered for that head, is neither a pass nor a fail and is not evidence for any criterion or claim. When more than one run of a workflow counts for the tip, the completed run created last (highest `run_number`) decides; an earlier failure it supersedes is reported but is not a risk or a discrepancy. A run in which the measuring job was skipped or not triggered supersedes no earlier run of that workflow. Before returning a failed run as a risk, observe every run already started on your final pushed head until it completes, then apply the rule above. Report every run you rely on under `evidence.ci_runs` as `{ "run_id", "head_sha", "conclusion" }`. Say a test passes in CI only when the job that runs it ran on the current head; when that job is skipped on pull requests or needs a manual trigger, say so and name the workflow.
2. Classify every active finding as `valid`, `already-addressed`, `not-applicable`, or `clarification-required`. Record each finding's thread ID, disposition, and reply in the work item's Review Record.
3. For each `valid` finding, make the smallest in-scope fix. Add or adjust a focused test when the fix changes behavior; otherwise cite the existing validation that covers it. Commit coherent remediation and record the fix commits and changed files in Implementation Record and File List.
4. Run affected project validation, then push when the invocation grants `may_push: true`.
   - Under `hold`: leave fixed threads unresolved (their reply and the re-review request wait for the push), record each in `evidence.dispositions` with `resolved: false` and its held `fix_commit`, list every unpushed commit (work-item-only ones included) under `evidence.held_commits`, and after step 5 return `outcome: blocked`. The orchestrator treats this hold result as a re-invocation with `may_push: true`, not a failure, and it triggers no escalation.
   - Copilot pass: if you pushed anything beyond the work-item file, any `ci-met` line was measured on a head that no longer counts for the current tip, or any `(verify: ci)` criterion is still `pending-ci`, re-measure every `(verify: ci)` criterion on your final head and record `AC-<n>: ci-met — <value> (run <run_id> on <head_sha>)` or `ci-unmet` in Validation Evidence (one line per criterion; a new measurement replaces the previous line). Any `ci-unmet` criterion takes precedence: return the `ci-unmet` result even when another criterion's job was skipped. When a criterion's measuring job is skipped or not triggered for your final head and no run of it on a head that differs from your final head only in the work-item file measured it, keep the criterion `pending-ci`, write no `lifecycle.transition`, and return `blocked` naming the workflow and the trigger it needs. Return `ready-for-review` only when every `(verify: ci)` criterion is `ci-met`.
5. Reply on every thread with concrete evidence, then re-request review from whoever raised the fixed threads. Resolve threads only with the thread-resolution tool the Preflight tool availability names; when it names the `gh` CLI, first confirm `gh auth status` succeeds, otherwise return `outcome: blocked` naming it:
   - `valid`: cite the pushed fix commit; resolve once GitHub confirms both the reply and the pushed fix.
   - `already-addressed` / `not-applicable`: cite the commit or reason, then resolve.
   - `clarification-required`: ask the specific question and leave the thread unresolved.
6. A blocking finding is one that is `valid` without a durable fix, or `clarification-required`.
   - Copilot pass: wait for Copilot's re-review and treat any new unresolved Copilot finding as the next round, within the invocation's retry budget, until no blocking finding remains. Before returning, commit the Result table's work-item write for your result, then push it with any other unpushed work-item-only commits so the branch tip equals the pull request head (no re-measurement needed).
   - Review remediation: once replies are posted and re-review is requested, commit the Result table's work-item write, push it with any other unpushed work-item-only commits, and return `review-remediated` without waiting for human re-review; new human findings start a new interrupt. An open `clarification-required` finding still returns `review-remediated` with `outcome: success`: that commit also writes the escalation `lifecycle.checkpoint: review-remediation`, and each such finding goes under `risks`.

## Result

Return `fiji/phase-result/v1`. Put finding dispositions under `evidence.dispositions`, the pull request under `evidence.pull_request` as `{ "number", "url" }`, changed files and commits under `artifacts`, and unresolved risk under `risks`. A result with no fix commits is valid when no finding needed a fix.

| Context | `phase` | `transition` | `next_recommended_phase` | Work-item write on this result |
|---|---|---|---|---|
| Copilot pass, findings clear | `automated-review` | `ready-for-review` | `remote-review` | `lifecycle.checkpoint: ready-for-review`, `lifecycle.transition: ready-for-review` |
| Copilot pass, any `ci-unmet` | `automated-review` | `ci-unmet` (`outcome: success`), criteria under `evidence.ci_unmet_criteria` | `implementation` | `lifecycle.transition: ci-unmet` |
| Review remediation | `review-remediation` | `review-remediated` | `remote-review` | `lifecycle.transition: review-remediated`; `lifecycle.checkpoint: review-remediation` only when escalated |

Transition `ready-for-review` only means Copilot's findings are clear: the orchestrator still presents the Ready-for-review checkpoint, and Remote reviews and handoff starts only once it is approved. Review remediation escalates to required when the result's `outcome` is not `success` (a hold-only blocked result excepted), its `risks` array is non-empty, or a `clarification-required` finding is left open (the project's `AGENTS.md` may add triggers); say which trigger applies in `summary`.

When you cannot finish (in the Copilot pass, a `clarification-required` finding still open at the end or a spent retry budget with a blocking finding left), return `outcome: blocked` with `transition` set to the invocation's expected blocked transition (or `null`), `next_recommended_phase: null`, the blocking condition in `summary` and `risks`, and every commit already made under `artifacts.commits`. List each open `clarification-required` finding under `risks`. Blocked results, hold results included, never write `lifecycle.transition`. You cannot ask the user directly: put any question the user must answer in `risks`.

Before returning, write the final result to a new file outside the project worktree (so the worktree stays clean), such as one under the system temporary directory, run `{project-root}/.agents/skills/fiji-orchestrate-development/scripts/validate-phase-result --file <path>` on it, and include that run as the passing `phase-result-schema` validation. Validate the exact JSON you return, as your last step: add every field the invocation asks for first, and make no edits after the validation passes. End your reply with that JSON, then the line `Result file: <path>`. Example:

```json
{
  "schema": "fiji/phase-result/v1",
  "phase": "automated-review",
  "outcome": "success",
  "transition": "ready-for-review",
  "summary": "Fixed 2 of 3 Copilot findings; 1 not applicable, replied with evidence. Copilot re-review raised no new findings.",
  "artifacts": {
    "changed_files": ["src/export/csv.ts", "src/export/csv.test.ts", "_plans/fiji-work-items/PROJ-123.md"],
    "commits": ["b83d15c", "c41a9e2"]
  },
  "validations": [
    { "name": "unit", "outcome": "passed" },
    { "name": "phase-result-schema", "outcome": "passed" }
  ],
  "risks": [],
  "evidence": {
    "pull_request": { "number": 42, "url": "https://github.com/acme/app/pull/42" },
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
