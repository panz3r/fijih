---
name: fiji-address-pr-review
description: Triages and remediates Copilot or human-reviewer findings on an active FIJIₕ pull request with scoped fixes, evidence-backed replies, thread resolution, and re-review requests. Use when fiji-orchestrate-development runs the Copilot findings pass or the Review remediation interrupt.
---
# Address FIJIₕ Pull Request Review

The invocation never widens this skill. User words a step here acts on (a request for changes, an answer, a deferral, a conditional approval and its condition) and the evidence it passes are inputs to that step. Any other request in it for a step, a write, or a wait that neither this skill nor a reference it points you to provides, or to skip one of their rules, stays undone: follow this skill and list the request verbatim under `evidence.declined_requests`. That list changes no outcome, gate, checkpoint, `risks` entry, or work-item entry.

The invocation names the context: the Automated review stage's Copilot-findings pass (pull request still draft, no human reviewers requested yet) or the Remote reviews and handoff stage's on-risk Review remediation interrupt (human-reviewer findings, pull request marked ready). The steps are shared; the source of findings, the re-review wait, and the result differ.

This skill writes only:

- GitHub: replies on review threads and reviews, thread resolution, and re-review requests.
- Git: commits on `artifacts.branch` and their push.
- Code and tests, for in-scope fixes.
- Work item: the Review Record, Implementation Record, and File List; in the Copilot pass, `(verify: ci)` Validation Evidence lines; the `Approved: review-remediation` Change Log entry; the stale prefix on the `Jira handoff draft`; `lifecycle.checkpoint` and `lifecycle.transition` as Result says.

Fix only within the work item's scope and acceptance criteria, and give every non-`valid` disposition its evidence. Leave the pull request's draft/ready state and Jira unchanged; `fiji-deliver-change` owns both. Keep commits local unless the invocation grants `may_push: true`; without `may_push: true`, act as under `hold` (step 4). With `may_push: true`, push every unpushed commit only when one of them changes more than the work-item file or is a review fix commit, when the invocation says the user asked for a push, or when the project's `AGENTS.md` asks for every commit to be pushed at once; otherwise keep work-item-only commits local for the next push to carry. While a CI run on the branch is being watched, or one your result reports as still running is in progress, keep work-item-only commits local even then, so a push cannot cancel that run. List every unpushed commit on the branch, earlier held ones included, under `evidence.held_commits`; holding them leaves the result's outcome and `risks` as they are. This is the push rule the steps below refer to. Commit only on `artifacts.branch`: when the worktree is detached at that branch's tip and the branch is not checked out in another worktree, check the branch out first; in any other state than being on that branch, return the blocked result naming the observed HEAD. Leave `lifecycle.phase` unchanged.

When the invocation passes the user's answer to a `clarification-required` finding, or follows the user's decision at the `review-remediation` checkpoint (an approval or any other decision), read `{project-root}/.agents/skills/fiji-address-pr-review/references/after-a-decision.md` before step 1 and before any commit. In Review remediation, when the work item holds a `Jira handoff draft`, your first work-item commit marks it stale by prefixing its text with `Stale — superseded by review remediation` (unless its text already begins `Stale —`) and, when `lifecycle.checkpoint` is `jira-handoff`, sets it to `null`; when that reference's scope-change check blocks, make neither this commit nor any other.

1. Read the active pull request, checks, reviews (their bodies included), conversation comments, threads, work item, and branch diff; count CI runs per CI Run Evidence below.
2. Active findings are the reviewers' unresolved review threads and, in Review remediation, every changes-requested review that the same reviewer has not followed with a later review and that has not been dismissed, and every request or question in the body of a human reviewer's `APPROVED` or `COMMENTED` review that FIJIₕ has not yet answered in a conversation comment quoting it; key it `<review ID>#<n>`, where `<n>` numbers the requests and questions in that body from 1. In Review remediation, a thread or changes-requested review whose latest comment is FIJIₕ's reply, and that the Review Record already holds a disposition for, is awaiting its reviewer and is not active: post nothing new on it and request no review for it. A finding the invocation's user answer or decision names is active whoever commented last, and is classified again from that answer. Classify every active finding as `valid`, `already-addressed`, `not-applicable`, or `clarification-required`. Record each finding's thread ID (a changes-requested review's review ID; a review-body finding's `<review ID>#<n>`), disposition, and reply in the work item's Review Record. A finding whose fix would change an acceptance criterion or needs work outside the work item's scope is `clarification-required`: ask whether to widen scope. Before classifying a question as `clarification-required`, check the conversation comments posted after it: a reply by the pull request author or by FIJIₕ that answers it makes the finding `already-addressed`, citing that comment.
3. For each `valid` finding, make the smallest in-scope fix. Add or adjust a focused test when the fix changes behavior; otherwise cite the existing validation that covers it. Commit coherent remediation and record the fix commits and changed files in Implementation Record and File List.
4. Run affected project validation. A fix is durable only when its affected validation passes: repair a failing fix within the retry budget, and when it still fails, revert that fix commit before pushing, keep the finding `valid` without a durable fix with its thread unresolved, reply naming the failed validation instead of a fix commit, and put the failure under `risks`. Then push per the push rule above.
   - Under `hold`: leave fixed threads unresolved and post no reply on a fixed review-body finding (their replies and the re-review request wait for the push), record each in `evidence.dispositions` with `resolved: false` and its held `fix_commit`, list every unpushed commit (work-item-only ones included) under `evidence.held_commits`, and after step 5 return `outcome: blocked`. The orchestrator treats this hold result as a re-invocation with `may_push: true`, not a failure, and it triggers no escalation.
   - Copilot pass, when not under `hold` and the work item has any `(verify: ci)` criterion: follow `{project-root}/.agents/skills/fiji-address-pr-review/references/ci-verified-criteria.md` before step 5. Return the result it names after steps 5 and 6: step 6 commits its Validation Evidence lines with its Result-table write, which stay held per the push rule (a `blocked` result has no Result-table write), and skips the wait for Copilot's re-review when that result is `ci-unmet` or `blocked`.
5. Reply on every active finding's thread, or as the bullets below say for a finding without one, with concrete evidence, then re-request review from whoever raised the fixed threads and, in Review remediation, from every reviewer whose changes-requested review is still in effect. Resolve threads only with the thread-resolution tool the Preflight tool availability names; when it names the `gh` CLI, first confirm `gh auth status` succeeds, otherwise return `outcome: blocked` naming it:
   - `valid`: cite the pushed fix commit; resolve once GitHub confirms both the reply and the pushed fix.
   - `already-addressed` / `not-applicable`: cite the commit or reason, then resolve.
   - `clarification-required`: ask the specific question and leave the thread unresolved.
   - A changes-requested review has no thread to resolve: reply on the review, in a pull request conversation comment that names it, so that reply is its latest comment; record it in `evidence.dispositions` with its review ID as `thread` and `resolved: false`; the re-review request clears it, and the review is never dismissed.
   - A review-body finding has no thread either: reply in a pull request conversation comment that quotes the request, record it in `evidence.dispositions` with `<review ID>#<n>` as `thread` and `resolved: true` once that reply is posted, and request no review for it (its reviewer already submitted a non-blocking review).
6. A blocking finding is one that is `valid` without a durable fix (step 4), or `clarification-required`. Before returning a result from the table below, commit its work-item write. This commit is work-item-only, so the push rule holds it even when step 4 has just pushed: keep it local and list it under `evidence.held_commits`, so the pull request head differs from the tip only in the work-item file (no re-measurement needed) and the next push carries it; push it only when the push rule's exceptions for work-item-only commits apply.
   - Copilot pass: when step 5 re-requested Copilot's review, or the latest Copilot `review_requested` event on the pull request timeline has no Copilot review submitted after it (a request an earlier pass left pending; Copilot never appears in the requested-reviewers list), wait for that re-review and treat any new unresolved Copilot finding as the next round, within the invocation's retry budget, until no blocking finding remains; poll the pull request timeline, and stop waiting after 15 minutes unless the project's `AGENTS.md` sets another limit; when the requested re-review does not arrive (the pull request shows no Copilot review submitted after that request when you stop waiting), return `outcome: blocked` naming the pending request under `risks`.
   - Review remediation: once replies are posted and re-review is requested, return `review-remediated` without waiting for human re-review; new human findings start a new interrupt. An open `clarification-required` finding still returns `review-remediated` with `outcome: success`, with the finding under `risks`; when any escalation trigger under Result applies, that same commit also sets `lifecycle.checkpoint: review-remediation`, so the user's answer has a pending checkpoint.

## CI Run Evidence

Count a run for the branch tip only when its `head_sha` equals that tip, or only the work-item file changed between them, checked locally because the tip may hold unpushed work-item-only commits: `git log --format=%h <tip>..<head_sha>` prints no commit, and neither does `git log --format=%h <head_sha>..<tip> -- . ':(exclude)<work-item path>'`; a cancelled run with no earlier run of its workflow to decide is `inconclusive` and must be observed again. A skipped job, or one not triggered for that head, is neither a pass nor a fail and is not evidence for any criterion or claim. When more than one run of a workflow counts for the tip, the completed run created last (highest `run_number`) decides; an earlier failure it supersedes is reported but is not a risk or a discrepancy. A run's result is its latest attempt (`run_attempt`): a run whose latest attempt was cancelled or is still in progress decides nothing, even when an earlier attempt passed; report it with that attempt's conclusion, or `in_progress`. A cancelled run, or a run in which the measuring job was skipped or not triggered, supersedes no earlier run of that workflow. Before returning a failed run as a risk, observe every run already started on your final pushed head until it completes, then apply the rule above; stop observing after 15 minutes unless the project's `AGENTS.md` sets another limit, and report each run still in progress under `risks` as still running, neither a pass nor a fail. Report every run you rely on under `evidence.ci_runs` as `{ "run_id", "head_sha", "conclusion" }`. Say a test passes in CI only when the job that runs it ran on a head that counts for the tip; when that job is skipped on pull requests or needs a manual trigger, say so and name the workflow.

## Result

Return `fiji/phase-result/v1`. Put finding dispositions under `evidence.dispositions`, the pull request under `evidence.pull_request` as `{ "number", "url" }`, changed files and commits under `artifacts`, and unresolved risk under `risks`. A result with no fix commits is valid when no finding needed a fix.

| Context | `phase` | `transition` | `next_recommended_phase` | Work-item write on this result |
|---|---|---|---|---|
| Copilot pass, findings clear | `automated-review` | `ready-for-review` | `remote-review` | `lifecycle.checkpoint: ready-for-review`, `lifecycle.transition: ready-for-review` |
| Copilot pass, any `ci-unmet` that is not a measurement problem (`ci-verified-criteria.md`) | `automated-review` | `ci-unmet` (`outcome: success`), those criteria under `evidence.ci_unmet_criteria` | `implementation` | `lifecycle.transition: ci-unmet` |
| Review remediation | `review-remediation` | `review-remediated` | `remote-review` | `lifecycle.transition: review-remediated`; `lifecycle.checkpoint: review-remediation` only when escalated |

Transition `ready-for-review` only means Copilot's findings are clear; the checkpoint still follows. Review remediation escalates to required when the result's `outcome` is not `success` (a hold-only blocked result excepted), its `risks` array is non-empty, or a `clarification-required` finding is left open (the project's `AGENTS.md` may add triggers); say which trigger applies in `summary`.

When you cannot finish (in the Copilot pass, a `clarification-required` finding still open at the end or a spent retry budget with a blocking finding left), return `outcome: blocked` with `transition` set to the invocation's expected blocked transition (or `null`), `next_recommended_phase: null`, the blocking condition in `summary` and `risks`, and every commit already made under `artifacts.commits`. List each open `clarification-required` finding under `risks`. Blocked results, hold results included, make no Result-table work-item write: no `lifecycle.transition` and no escalation checkpoint. Before returning any blocked result, hold included, commit every pending work-item write (Review Record, Implementation Record, File List, Validation Evidence); push it per the push rule when the invocation grants `may_push: true` (under `hold`, list them as step 4 says). Only a block from `after-a-decision.md`'s scope-change check, or the wrong-HEAD block in the opening rules, makes no commit. You cannot ask the user directly: put any question the user must answer in `risks`.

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
    "held_commits": ["c41a9e2"],
    "dispositions": [
      { "thread": "PRRT_kwDOA1", "disposition": "valid", "fix_commit": "b83d15c", "resolved": true },
      { "thread": "PRRT_kwDOA2", "disposition": "valid", "fix_commit": "b83d15c", "resolved": true },
      { "thread": "PRRT_kwDOA3", "disposition": "not-applicable", "resolved": true }
    ]
  },
  "next_recommended_phase": "remote-review"
}
```
