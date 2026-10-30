# Phase Contract Protocol

## Every Phase Invocation

Every phase invocation must include:

- The phase's owning skill, given to the spawned subagent as its complete instructions.
- Work-item path and source identity.
- Current lifecycle state and accepted `from` states.
- When the invocation follows an approved checkpoint, or a decision Resume Routing row 7 passes on at `source-reconciliation` or `review-remediation`, the checkpoint name and the user's decision verbatim; for `plan-approval`, also each planned-check question and each outside-write question the decision answers, verbatim; for `source-reconciliation`, also the `evidence.source_revision` its escalating result reported.
- For a targeted repair, the rejected checkpoint and the user's request verbatim (after a failed checkpoint verification, the contradicted evidence instead of a request), and, for a conditional approval (Checkpoint Approval in [resume.md](resume.md)), that it is one.
- The re-entry reason (e.g. `quality-fail`) when the invocation is a backward re-entry per [lifecycle.md](lifecycle.md)'s Attempt Counter; for `user-request`, also the checkpoint, the branch tip it was presented at, and the user's decision verbatim, or, after an answer to a blocked result's question, the question, the branch tip, and the answer verbatim.
- For a Plan amendment, an Inline scope change, a Scope record, or an Amendment record, its inputs per [scope-change.md](scope-change.md).
- Expected success and blocked transitions.
- Applicable `AGENTS.md`/project instructions and the phase's default checkpoint.
- Required inputs and prior evidence, including the user's words verbatim in these cases:
  - For Plan, when the Jira description has no text (only embedded media or attachments), or the issue's media or attachments cannot be viewed and its text alone does not say which page, step, or state is affected: the user's own description of the issue, unless the work item's Product Context already quotes one; ask the user for it before dispatching Plan.
  - For Plan after a block on a missing blocking decision (suffix, stacking, or a CI-only criterion's pull-request-triggered job or the task that adds it): the user's answer.
  - For Post-cleanup reverification after the user accepted failed checks a blocked reverification named: every check accepted so far in this session, with the user's words.
  - For Post-cleanup reverification after the user chose to re-run failed checks a blocked reverification named: those checks with their deciding runs and the attempts the question named, and the user's words; the choice answers that one question and is not passed again. The re-run is the phase's, never yours.
  - For Implementation after a block on a planned manual, live-app, or end-to-end check task: the user's reported result for that check, verbatim, naming the task it answers.
  - For any phase re-invoked after a blocked result whose `risks` asked the user a question, such as a Copilot pass blocked on a `clarification-required` finding: present the question, wait for the answer, and pass it naming the question it answers. When the question rests on the phase's reading of CI logs, job output, or other evidence, read that evidence yourself with your read-only tools first and say in the question what you read; when it does not support the phase's reading, present what you read beside the phase's reading and ask which holds, then pass the answer, your reading, and the question to the phase. An answer that changes an acceptance criterion, or tasks when the phase that asked is neither Plan nor Implementation, goes where [scope-change.md](scope-change.md) routes it instead.
- The verified Jira/GitHub/Figma tool availability produced by Preflight.
- The model tier and binding it runs with, and the routing mode, per [model-routing.md](model-routing.md); `off` when the project has no `AI-MODELS.md`.
- Exact mutation systems and work-item sections owned by the phase, copied from the owning skill's scope statement and Entry Gate, including its Jira writes from Jira Mutations by Phase below. Never narrow them, except through Push Rights.
- Push rights for the work-item branch: `may_push` of `true`, `false`, or `hold` (see Push Rights).
- Required validations and retry budget.
- Required `fiji/phase-result/v1` output.

The owning skill bounds every invocation. The other inputs choose among what it allows (a subphase, Push Rights, the user's answers), and never add a step, a write, or a wait the skill does not name, or waive one of its rules: write each input as its source gives it (the user's words verbatim, evidence as read, and subphases, contexts, and transitions by the names the skill uses), and add no directive beyond them. When a user decision needs more than the skill allows, route it through [scope-change.md](scope-change.md) when it changes an acceptance criterion; otherwise present it at the next checkpoint, or, when none remains or the step is the user's own (resolving a conflict Base Sync aborts on, or re-running a CI job other than the failed jobs Post-cleanup reverification re-runs on the user's choice), report a block naming the step the user takes. A result's `evidence.declined_requests` lists brief content its skill refused: present each entry at the next checkpoint or report as an orchestration error, never as the phase's risk.

## Jira Mutations by Phase

Pass each phase exactly its Jira writes; every other phase gets none:

| Phase | Jira write |
|---|---|
| Plan (`fiji-draft-work-item`) | Assign the issue to the current user, unless it already is |
| Implementation (`fiji-implement-work-item`) | One transition to the work-started status, only while the issue's status category is still "To Do" |
| Remote reviews and handoff (`fiji-deliver-change` Jira context handoff Record) | The one marked handoff comment, after the `jira-handoff` approval |
| `fiji-deliver-change` Base Sync push of a reviewed merge | One correction comment, exactly as approved at `base-merge-review` |

## Every Phase Result

Every result is a `fiji/phase-result/v1` object matching [phase-result.schema.json](../assets/schemas/phase-result.schema.json), which `validate-phase-result` enforces. Beyond the schema:

- `transition` is the name in Result Transitions below. The result commit records it as `lifecycle.transition`, with the fields in that table's last column. Blocked results never write it, and a re-entry's first commit leaves it as it is. A `blocked` or `failed` result sets `transition` to the invocation's expected blocked transition, or `null`.
- `next_recommended_phase` is a lifecycle phase or `null`, never a skill or subphase name; a next subphase goes under `evidence.next_subphase`.
- Durable IDs, such as the pull request or Jira comment ID, go under `evidence`.

## Result Transitions

| Result from | `transition` on success | Result commit also writes |
|---|---|---|
| `fiji-draft-work-item` | `plan-complete` | `checkpoint: plan-approval` |
| `fiji-reconcile-source` | `source-reconciled` | After an approved `source-reconciliation`: `Approved: source-reconciliation — <decision>`, with no separate approval commit, and `checkpoint: null` (`plan-approval` during Plan), or `checkpoint: source-reconciliation` again when it finds a new risk. A difference escalation (step 5) writes only `checkpoint: source-reconciliation`, not the transition; a risks escalation (step 7) writes both |
| `fiji-implement-work-item` | `implementation-complete` | `checkpoint: implementation-approval` |
| `fiji-quality-review` | `quality-gate-recorded` (the gate itself goes under `evidence.gate`) | `Approved: implementation-approval — <decision>`, `phase: qa-review`, `checkpoint: null`, `quality.gate` |
| `fiji-finalize-work-item` | `qa-reviewed` | `checkpoint: local-qa-review` |
| `fiji-finalize-work-item` Scope record | `scope-recorded` | The changed criteria, `Scope change:`, and `Approved: scope change`; no `lifecycle` field, except `transition: qa-reviewed` when it clears the last `ci-unmet` line that is not a measurement problem |
| `fiji-finalize-work-item` Amendment record | `amendment-recorded` | `Approved: plan-approval — <decision>`, any `pending-ci` lines, and the `lifecycle` it returns to |
| `fiji-deliver-change` Delivery | `delivery-complete` | Written in Delivery's final commit; the earlier commit after pull-request creation writes `Approved: local-qa-review — <decision>`, `phase: automated-review`, `checkpoint: null`, `artifacts.pull_request` |
| `fiji-address-pr-review` Copilot pass | `ready-for-review` | `checkpoint: ready-for-review` |
| `fiji-deliver-change` Ready-for-review | `review-requested` | One commit after marking ready and requesting reviewers: `Approved: ready-for-review — <decision>`, `phase: remote-review`, `checkpoint: null` |
| `fiji-address-pr-review` Review remediation | `review-remediated` | `checkpoint: review-remediation` only when escalated |
| `fiji-deliver-change` Jira context handoff | `handoff-drafted` before approval, `handoff-recorded` after | Draft: `checkpoint: jira-handoff`. Record: one commit after posting and verifying the comment (or recording no-handoff-needed): `Approved: jira-handoff — <decision>`, `checkpoint: null`, `artifacts.jira_context_comment_id`. A Record whose `Jira handoff draft` is marked stale (its text begins `Stale —`) returns `handoff-drafted` with Draft's writes and no `Approved:` entry |
| `fiji-deliver-change` Cleanup | `cleanup-complete` | Does not write `lifecycle.transition` |
| `fiji-deliver-change` Post-cleanup reverification | `ready` | Does not write `lifecycle.transition` |
| `fiji-deliver-change` Base Sync | `base-synced` | Writes no work item (already deleted) |
| `fiji-deliver-change` Base Sync Resolve Conflicts | `base-merge-resolved` (checkpoint `base-merge-review`) | Writes no work item (already deleted) |
| `fiji-deliver-change` Description refresh | `description-refreshed` | Writes no work item |
| `fiji-deliver-change` Stacked Pull Requests step | `base-retargeted` (reported under the current `lifecycle.phase`) | Does not write `lifecycle.transition` |
| `fiji-deliver-change` Delivery or `fiji-address-pr-review` Copilot pass with a `ci-unmet` criterion | `ci-unmet` (routes a `ci-fail` re-entry) | No checkpoint |

The external actions of Ready-for-review and of the Jira handoff Record happen before their single commit. A crash before that commit leaves the checkpoint pending, and re-approving it re-runs them idempotently.

## Result Validation

Each phase agent validates the result file it writes outside the worktree and ends its reply with the result and a `Result file: <path>` line; that self-report is informational only. Before accepting or routing any result, the orchestrator itself runs `{project-root}/.agents/skills/fiji-orchestrate-development/scripts/validate-phase-result --file <path>` and treats the file's content as the result, never a copy typed from the reply. When the reply names no readable result file, pass the result on stdin exactly as returned, through a quoted heredoc (`<<'FIJI_RESULT'`) so the shell cannot alter it. A rejected result may go back once to the same agent for a format-only re-emit (no re-run, no mutation), which does not consume the failed-invocation retry; a second malformed result blocks.

Before accepting a Ready-for-review result after a `user-request` rework of a pull request already marked ready, confirm that each human reviewer whose latest review's `commit_id` is the branch tip presented at the checkpoint that asked for the rework, or an ancestor of it, has a `review_requested` event after that review. When one lacks it, the invocation failed: retry it once with the same inputs, then block, naming those reviewers.

## Push Rights

Every invocation states `may_push` for the work-item branch:

- `true`: the agent may push the branch.
- `false`: the agent's commits stay local.
- `hold`: the agent commits locally and reports its commits under `evidence.held_commits`; the next push the rule below allows carries them. A result blocked only because it ran under `hold` is not a failure and triggers no Risk Escalation: once no CI run on the branch is being watched, re-invoke the same skill with `may_push: true`.

| Phase or subphase | Default `may_push` |
|---|---|
| Plan, Source reconciliation | `false` |
| Implementation, Local QA review | `false` |
| Automated review (Delivery, Copilot pass) | `true` |
| Remote reviews and handoff, Review remediation | `true` |
| Base Sync with the user's approval to resolve conflicts | `false` |
| Jira context handoff Record | `hold`: Cleanup, which follows it with no checkpoint between, pushes its commit with Cleanup's own |

The orchestrator may narrow a default, and widens one only for a `ci-fail` re-entry into Implementation, which gets `may_push: true` to measure on CI against the existing pull request; its remote work stays limited to pushing the branch. At most one running invocation per branch has `may_push: true`, and while any invocation is watching a CI run on the branch, every other one gets `hold`, so a push cannot cancel the watched run. Before presenting a checkpoint that compares the branch tip with the pull request head, other than `base-merge-review` (its merge is pushed only on its approval), let an invocation with `may_push: true` push every local commit the head lacks that changes more than the work-item file; work-item-only commits may stay held.

**Work-item-only commits wait.** From Delivery on, an invocation with `may_push: true` pushes only when an unpushed commit changes more than the work-item file or is a review fix commit; until then its work-item-only commits stay local, listed under `evidence.held_commits`, and the next push carries them. Cleanup always pushes, as the run's final push. An invocation the user asked to push, and every invocation in a project whose `AGENTS.md` asks for each commit to be pushed at once, pushes as before, except while a push could cancel a CI run being watched or reported as still running. Each checkpoint presented while commits are held names them, since a run resumed in another clone cannot see them. `may_push: true` grants the push rule, not a push: never brief an invocation to push held commits or the commit it makes, and never call its commit pushed. The Ready-for-review, Description refresh, and Jira handoff Draft and Record commits, and a Copilot pass or Review remediation result commit made after its fixes are pushed, are work-item-only, so they wait for the next push, at the latest Cleanup's.

## CI Evidence

Every CI run a phase relies on is reported under `evidence.ci_runs`; which runs count, and how `(verify: ci)` criteria are measured, is in [ci-evidence.md](ci-evidence.md).

## Checkpoint Verification

The Verify Rule in [lifecycle.md](lifecycle.md) says *when* verification runs; this section says *what* the orchestrator itself checks, with no separate verify subagent. It checks only that stage's list: evidence absent by design at a stage (such as a pull request at the Plan checkpoint) is not checked and is never missing, contradictory, or a reason to escalate.

| Checkpoint | Checked |
|---|---|
| Plan approval | Work-item file exists at the claimed path and its frontmatter matches the claimed `lifecycle.phase`/`status` (Read). Claimed branch tip equals the claimed commit and, if the branch is checked out in any worktree, that worktree is clean (`verify-git-evidence --branch <branch> --expect-head <commit>`, adding `--expect-base <base_branch>` when `artifacts.base_branch` is set). Jira issue is assigned to the current user and it shows no source drift since the recorded source revision (Definitions in [lifecycle.md](lifecycle.md); read-only Jira calls on the issue, its changelog and its comments). The Operational Requirements section is present: either its "None" line, or entries that each name their evidence, or are marked `unverified` and listed under the result's `risks`. An amended plan also gets the checks in [scope-change.md](scope-change.md). |
| Implementation approval | Claimed branch tip equals the latest claimed commit, clean where checked out (`verify-git-evidence --branch <branch> --expect-head <commit>`). Claimed commit SHAs and changed files match the work item's File List. Every task the phase claims complete is checked off with matching Implementation Record evidence. Claimed validations appear in Validation Evidence; a criterion may be `pending-ci` only when it is tagged `(verify: ci)`. A `not-run` validation whose `details` name its unchanged inputs: `git log --format=%h <commit>..<tip> -- <inputs>` prints no commit, and the named commit is `artifacts.base_branch` (the default branch when `null`) or one where the validation passed, as a result validated in this session reports or as the work item records in its Implementation Record or Validation Evidence (`git show <commit>:<work-item path>`), or as a CI run on that commit shows by a job running that validation that concluded `success` (read-only GitHub call; Which Runs Count in [ci-evidence.md](ci-evidence.md)). A `not-run` validation left to CI: the workflow job its `details` name runs it and is triggered for the pull request, per A Check Left to CI in [ci-evidence.md](ci-evidence.md); otherwise the exception does not apply. A `failed` validation whose `details` say `pre-existing on <commit>`: `git merge-base <base> <tip>` (with `<base>` as `artifacts.base_branch`, the default branch when `null`, or its remote-tracking branch when there is no local one) prints a commit that `<commit>` equals or abbreviates, and `git diff --name-only <commit> <tip>` lists none of the files its failures name; otherwise the exception does not apply. The Jira issue is no longer in a "To Do" status category, unless the result lists under `evidence.user_questions` why no work-started transition was made: ambiguous, none available, or failed (read-only Jira call). |
| Ready-for-review | Claimed branch tip equals the latest claimed commit, clean where checked out (`verify-git-evidence --branch <branch> --expect-head <commit>`), and equals the pull request's head SHA (read-only GitHub call) or differs from it only by held work-item-only commits: `git log --format=%h <tip>..<head>` prints no commit, and neither does `git log --format=%h <head>..<tip> -- . ':(exclude)<work-item path>'`. A read-only GitHub call confirms the pull request exists at the claimed URL/number and is draft, or already ready when FIJIₕ marked it ready earlier (the pull request timeline shows the ready event, from an interrupted Ready-for-review or before a later Re-entry), has a title that carries the Jira key and, unless the Change Log records "no change intent required", matches the change-intent summary, carries the claimed assignee and the labels the project's instructions require, targets `artifacts.base_branch` (the default branch when `null`), and Copilot's automated review has no unresolved findings. Every `(verify: ci)` criterion is `ci-met` on a head that counts for the current tip ([ci-evidence.md](ci-evidence.md)). A `fiji-deliver-change` Description refresh has run since the latest commit that changes more than the work-item file; when none has in this session, run it before presenting, after any push Push Rights requires, so the pull request description still matches the branch. |
| Jira handoff | A read-only GitHub call confirms the pull request is ready (not draft) and human review is clear (Definitions in [lifecycle.md](lifecycle.md)). The drafted handoff comment, or the no-handoff-needed rationale, in the work item is not marked stale and matches what will be posted or recorded. Read the whole `Jira handoff draft` entry first, continuing with offset and limit to its end, never from a search excerpt; a draft not read whole is not verified, so neither present nor summarize it. Every outcome, decision, deferred item, and residual risk the draft states matches the work item's Quality Gate, Validation Evidence, Review Record, and Change Log (a follow-up's key may also come from the source issue's links, read-only Jira call, and a follow-up the draft calls still to be filed has no covering link there), each residual risk in the current Quality Gate appears in it unless a later Change Log or Review Record entry resolves it, and every approval it states matches the pull request's counted approvals (Definitions in [lifecycle.md](lifecycle.md)); on a mismatch, re-run the Draft as a targeted repair naming each mismatch instead of presenting. Every reviewer the Ready-for-review check under Result Validation names has a `review_requested` event after their latest review; when one is missing, block, naming the reviewers. The work item still exists — cleanup runs only after this checkpoint is approved. A `fiji-deliver-change` Description refresh has run since the latest commit that changes more than the work-item file; when none has in this session, run it before presenting, after any push Push Rights requires, so the pull request description still matches the branch. |
| Source reconciliation (only if escalated to `required`) | The source revision recorded in the result matches a fresh read-only Jira fetch. Any claimed pending differences match that fetch and are not yet adopted. Any claimed adopted differences appear in the work item's acceptance criteria, tasks, and Change Log. |
| Review remediation (only if escalated to `required`) | For a `review-remediated` result, the work item's `lifecycle.checkpoint` is `review-remediation`; when it is not, re-invoke the phase as a targeted repair for that write before presenting, so the user's answer has a pending checkpoint (a blocked result writes no checkpoint and is reported as a block). Claimed finding dispositions match current thread/comment state (read-only GitHub call); claimed fix commits are contained in the branch tip (`verify-git-evidence --branch <branch> --expect-base <fix-commit>`, once per fix commit) and recorded in the work item's Implementation Record. |
| Base merge review | The branch tip equals the merge commit, clean where checked out (`verify-git-evidence --branch <branch> --expect-head <merge>`), and is a merge with exactly two parents whose first parent (`git rev-parse <merge>^1`) is the pull request's head (read-only GitHub call). With a Base Sync result from this session whose `artifacts.commits` names this merge, every file its remerge diff lists (`git show --remerge-diff --format= --name-only <merge>`) has a `resolved_conflicts` or `other_changes` entry, and every entry names such a file. |

Within that list, verification also compares the result with what the phase may do: the work item before the phase's first commit was in an accepted `from` state for the claimed transition; the result's `changed_files`, and the files its `commits` change, stay within the work-item sections and systems the phase owns; the Jira, GitHub, and Figma IDs and writes it reports fit its row in Jira Mutations by Phase and the Preflight tool availability; required validation passed, is `not-run` or `failed` as an exception under Risk Escalation in [lifecycle.md](lifecycle.md) allows, or is explicitly blocking; and project checkpoint policy is met (escalating an interrupt per Risk Escalation in [lifecycle.md](lifecycle.md)).

When no phase result from this session backs a pending checkpoint, the claims are the work item's recorded state: its frontmatter, File List, Implementation Record, Validation Evidence, and the commit that last set `lifecycle.checkpoint` (the branch tip it was written at). Present the risks the work item records, and state that the original result's risks are not available.

Checkpoint verification uses read-only Jira and GitHub operations, plus `{project-root}/.agents/skills/fiji-orchestrate-development/scripts/verify-git-evidence --target {project-root}` for local git state. Add `--branch <name>` to inspect a named branch without a checkout (e.g. one checked out in another worktree, or not at all), `--expect-head <commit>` to assert its tip, and `--expect-base <commit>` to assert its tip contains a commit; a branch name there resolves to the local branch, else to its remote-tracking branch when every remote that has one points at the same commit. Exit `2` means an expectation failed: that is false evidence, not unavailable evidence. Exit `1` is a usage or environment error. With exit `1` and an `expect_base` of `unknown`, the commit is not local, or the remotes that track a base branch name disagree on its tip: for a fix commit that a result from this session claims, that is false evidence; otherwise, decide containment as [SKILL.md](../SKILL.md) says for a base tip that is not local, and when that gives no answer the check is unavailable and the transition blocks, naming the commit. If a required read capability is unavailable, verification is unavailable and the transition blocks; FIJIₕ never grants itself a generic mutating namespace for this purpose. Distinguish unavailable evidence (not applicable to this stage) from false evidence (claimed but contradicted).

A transient read-tool failure during checkpoint verification may be retried once. Contradictory or missing evidence gets no retry: it blocks or returns to the same owning phase for a targeted repair.
