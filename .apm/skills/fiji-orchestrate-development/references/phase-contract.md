# Phase Contract Protocol

## Every Phase Invocation

Every phase invocation must include:

- The phase's owning skill, given to the spawned subagent as its complete instructions.
- Work-item path and source identity.
- Current lifecycle state and accepted `from` states.
- When the invocation follows an approved checkpoint, the checkpoint name and the user's decision verbatim; for `source-reconciliation`, also the `evidence.source_revision` its escalating result reported.
- For a targeted repair, the rejected checkpoint and the user's request verbatim (after a failed checkpoint verification, the contradicted evidence instead of a request).
- The re-entry reason (e.g. `quality-fail`) when the invocation is a backward re-entry per [lifecycle.md](lifecycle.md)'s Attempt Counter; for `user-request`, also the checkpoint, the branch tip it was presented at, and the user's decision verbatim, or, after an answer to a blocked result's question, the question, the branch tip, and the answer verbatim.
- For a Plan amendment, the user's words verbatim, what they answer (the question, or the checkpoint), and the branch tip the user saw it at (Scope change in [lifecycle.md](lifecycle.md)).
- Expected success and blocked transitions.
- Applicable `AGENTS.md`/project instructions and the phase's default checkpoint.
- Required inputs and prior evidence. For Plan, when the Jira description has no text (only embedded media or attachments), or the issue's media or attachments cannot be viewed and its text alone does not say which page, step, or state is affected, the user's own description of the issue, verbatim, unless the work item's Product Context already quotes one: ask the user for it before dispatching Plan. For Plan after a block on a missing blocking decision (suffix, stacking, or a CI-only criterion's pull-request-triggered job or the task that adds it), the user's answer, verbatim. For Implementation after a block on a planned manual, live-app, or end-to-end check task, the user's reported result for that check, verbatim, naming the task it answers. For any phase re-invoked after a blocked result whose `risks` asked the user a question, such as a Copilot pass blocked on a `clarification-required` finding, present the question, wait for the answer, and pass it verbatim, naming the question it answers. An answer that changes an acceptance criterion, or tasks when the phase that asked is neither Plan nor Implementation, goes where Scope change in [lifecycle.md](lifecycle.md) routes it instead.
- The verified Jira/GitHub/Figma tool availability produced by Preflight.
- Exact mutation systems and work-item sections owned by the phase, copied from the owning skill's scope statement and Entry Gate, including its Jira writes from Jira Mutations by Phase below. Never narrow them, except through Push Rights.
- Push rights for the work-item branch: `may_push` of `true`, `false`, or `hold` (see Push Rights).
- Required validations and retry budget.
- Required `fiji/phase-result/v1` output.

## Jira Mutations by Phase

Pass each phase exactly its Jira writes; every other phase gets none:

| Phase | Jira write |
|---|---|
| Plan (`fiji-draft-work-item`) | Assign the issue to the current user, unless it already is |
| Implementation (`fiji-implement-work-item`) | One transition to the work-started status, only while the issue's status category is still "To Do" |
| Remote reviews and handoff (`fiji-deliver-change` Jira context handoff Record) | The one marked handoff comment, after the `jira-handoff` approval |

## Every Phase Result

Every result is a `fiji/phase-result/v1` object matching [phase-result.schema.json](../assets/schemas/phase-result.schema.json), which `validate-phase-result` enforces. Beyond the schema:

- `transition` is the name in Result Transitions below.
- The result commit records `lifecycle.transition` as the success transition, together with the fields in that table's last column. Blocked results never write it, and a re-entry's first commit leaves it as it is.
- `next_recommended_phase` is a lifecycle phase or `null`, never a skill or subphase name; a next subphase goes under `evidence.next_subphase`.
- Durable IDs, such as the pull request or Jira comment ID, go under `evidence`.

## Result Transitions

| Result from | `transition` on success | Result commit also writes |
|---|---|---|
| `fiji-draft-work-item` | `plan-complete` | `checkpoint: plan-approval` |
| `fiji-reconcile-source` | `source-reconciled` | After an approved `source-reconciliation`: `Approved: source-reconciliation — <decision>` and `checkpoint: null` (`plan-approval` during Plan), with no separate approval commit. A difference escalation (step 5) writes only `checkpoint: source-reconciliation`, not the transition; a risks escalation (step 7) writes both |
| `fiji-implement-work-item` | `implementation-complete` | `checkpoint: implementation-approval` |
| `fiji-quality-review` | `quality-gate-recorded` (the gate itself goes under `evidence.gate`) | `Approved: implementation-approval — <decision>`, `phase: qa-review`, `checkpoint: null`, `quality.gate` |
| `fiji-finalize-work-item` | `qa-reviewed` | `checkpoint: local-qa-review` |
| `fiji-deliver-change` Delivery | `delivery-complete` | Written in Delivery's final commit; the earlier commit after pull-request creation writes `Approved: local-qa-review — <decision>`, `phase: automated-review`, `checkpoint: null`, `artifacts.pull_request` |
| `fiji-address-pr-review` Copilot pass | `ready-for-review` | `checkpoint: ready-for-review` |
| `fiji-deliver-change` Ready-for-review | `review-requested` | One commit after marking ready and requesting reviewers: `Approved: ready-for-review — <decision>`, `phase: remote-review`, `checkpoint: null` |
| `fiji-address-pr-review` Review remediation | `review-remediated` | `checkpoint: review-remediation` only when escalated |
| `fiji-deliver-change` Jira context handoff | `handoff-drafted` before approval, `handoff-recorded` after | Draft: `checkpoint: jira-handoff`. Record: one commit after posting and verifying the comment (or recording no-handoff-needed): `Approved: jira-handoff — <decision>`, `checkpoint: null`, `artifacts.jira_context_comment_id` |
| `fiji-deliver-change` Cleanup | `cleanup-complete` | Does not write `lifecycle.transition` |
| `fiji-deliver-change` Post-cleanup reverification | `ready` | Does not write `lifecycle.transition` |
| `fiji-deliver-change` Stacked Pull Requests step | `base-retargeted` (reported under the current `lifecycle.phase`) | Does not write `lifecycle.transition` |
| `fiji-deliver-change` Delivery or `fiji-address-pr-review` Copilot pass with a `ci-unmet` criterion | `ci-unmet` (routes a `ci-fail` re-entry) | No checkpoint |

The external actions of Ready-for-review and of the Jira handoff Record happen before their single commit. A crash before that commit leaves the checkpoint pending, and re-approving it re-runs them idempotently.

A `blocked` or `failed` result sets `transition` to the invocation's expected blocked transition, or `null`.

## Result Validation

Each phase agent writes the exact result it returns to a file outside the project worktree, validates that file as its last step, reports that run as the `phase-result-schema` validation, and ends its reply with the result and a `Result file: <path>` line; the self-report is informational only. Before accepting or routing any result, the orchestrator itself runs `{project-root}/.agents/skills/fiji-orchestrate-development/scripts/validate-phase-result --file <path>` on that file and treats the file's content as the result, never a copy typed from the reply. When the reply names no readable result file, it passes the result on stdin, exactly as returned, through a quoted heredoc (`<<'FIJI_RESULT'`) so the shell cannot alter it. If the orchestrator's run rejects a result, it may return it once to the same agent for a format-only re-emit, in which the agent changes only the result's format, without re-running the phase or mutating anything. The re-emit does not consume the failed-invocation retry. A second malformed result blocks.

## Push Rights

Every invocation states `may_push` for the work-item branch:

- `true`: the agent may push the branch.
- `false`: the agent's commits stay local.
- `hold`: the agent may commit, keeps its commits local, and reports them under `evidence.held_commits`. A later invocation with `may_push: true` pushes them with its own work. A result that is `outcome: blocked` only because it ran under `hold` is not a failure and does not trigger Risk Escalation in [lifecycle.md](lifecycle.md): once no CI run on the branch is being watched, the orchestrator re-invokes the same skill with `may_push: true`.

| Phase or subphase | Default `may_push` |
|---|---|
| Plan, Source reconciliation | `false` |
| Implementation, Local QA review | `false` |
| Automated review (Delivery, Copilot pass) | `true` |
| Remote reviews and handoff, Review remediation | `true` |

The orchestrator may narrow a default and widens one only for a `ci-fail` re-entry into Implementation. That re-entry gets `may_push: true` so it can measure on CI against the existing pull request (see CI-Verified Acceptance Criteria in [lifecycle.md](lifecycle.md)). Its remote work stays limited to pushing the branch, while creating the pull request, marking it ready, and requesting review stay with `fiji-deliver-change`. At most one running invocation per branch has `may_push: true`. While any invocation is watching a CI run on the branch, every other invocation on that branch gets `hold`, so a push cannot cancel the run being watched. Before presenting a checkpoint that compares the branch tip with the pull request head, the orchestrator lets an invocation with `may_push: true` push every local commit the pull request head lacks: held commits, and after lost context any work-item-only commit ahead of the head. At `ready-for-review` that invocation is the `fiji-address-pr-review` Copilot pass with `may_push: true`: its step 6 pushes every unpushed work-item-only commit and rewrites the same checkpoint.

## CI Evidence

Every CI run a phase relies on is reported under `evidence.ci_runs` as `{ "run_id", "head_sha", "conclusion" }`. A run counts as evidence for the branch tip being verified only when its `head_sha` equals that tip, or a read-only GitHub compare of its `head_sha` to the tip shows that only the work-item file changed (CI-Verified Acceptance Criteria in [lifecycle.md](lifecycle.md)). A run cancelled because a newer push superseded it has conclusion `inconclusive`: it is neither a pass nor a fail, and the result must be observed again on the current tip. When more than one run of a workflow counts for the tip, the completed run created last (highest `run_number`) decides; an earlier failure it supersedes is reported but is not a risk or a discrepancy. A run in which the measuring job was skipped or not triggered supersedes no earlier run of that workflow. A skipped job, or one the workflow does not trigger for that head (for example a job that runs only on `workflow_dispatch`), is neither a pass nor a fail and is not evidence for any criterion or claim.

## Checkpoint Verification

See [lifecycle.md](lifecycle.md)'s Verify Rule for *when* checkpoint verification runs. This section defines *what* the orchestrator itself checks, directly, with no separate verify subagent.

### Per-stage evidence checklist

Each stage's owning skill(s) only claim to have produced certain evidence; the orchestrator only checks that stage's list. An evidence type absent by design at a given stage (e.g. no pull request yet at the Plan checkpoint) is never treated as missing, contradictory, or a reason to escalate — it simply isn't checked.

| Checkpoint | Checked |
|---|---|
| Plan approval | Work-item file exists at the claimed path and its frontmatter matches the claimed `lifecycle.phase`/`status` (Read). Claimed branch tip equals the claimed commit and, if the branch is checked out in any worktree, that worktree is clean (`verify-git-evidence --branch <branch> --expect-head <commit>`, adding `--expect-base <base_branch>` when `artifacts.base_branch` is set). Jira issue is assigned to the current user and it shows no source drift since the recorded source revision (Transition Rules in [lifecycle.md](lifecycle.md); read-only Jira calls on the issue, its changelog and its comments). The Operational Requirements section is present: either its "None" line, or entries that each name their evidence, or are marked `unverified` and listed under the result's `risks`. No pull request, check, review, or comment evidence is checked — none exists yet by design, and after a Plan amendment it belongs to later checkpoints. After a Plan amendment, also: the Change Log's latest `Scope change:` entry quotes the user's words, and every added or changed criterion maps to at least one task. |
| Implementation approval | Claimed branch tip equals the latest claimed commit, clean where checked out (`verify-git-evidence --branch <branch> --expect-head <commit>`). Claimed commit SHAs and changed files match the work item's File List. Every task the phase claims complete is checked off with matching Implementation Record evidence. Claimed validations appear in Validation Evidence; a criterion may be `pending-ci` only when it is tagged `(verify: ci)`. The Jira issue is no longer in a "To Do" status category, unless the result lists ambiguous work-started transitions under `risks` (read-only Jira call). Still no pull request or review evidence expected. |
| Ready-for-review | Claimed branch tip equals the latest claimed commit, clean where checked out (`verify-git-evidence --branch <branch> --expect-head <commit>`), and equals the pull request's head SHA (read-only GitHub call). A read-only GitHub call confirms the pull request exists at the claimed URL/number and is draft, or already ready when FIJIₕ marked it ready earlier (the pull request timeline shows the ready event, from an interrupted Ready-for-review or before a later Re-entry), has a title that carries the Jira key and matches the change-intent summary, carries the claimed assignee and the labels the project's instructions require, targets `artifacts.base_branch` (the default branch when `null`), and Copilot's automated review has no unresolved findings. Every `(verify: ci)` criterion is `ci-met` on a head that counts for the current tip (read-only GitHub calls on the recorded run and on any later completed run of its workflow that counts for the tip, which decides per CI Evidence, and, when the heads differ, a compare showing only the work-item file changed). No human-reviewer evidence is checked — that belongs to the next checkpoint. |
| Jira handoff | A read-only GitHub call confirms the pull request is ready (not draft) and human review is clear (Transition Rules in [lifecycle.md](lifecycle.md)). The drafted handoff comment, or the no-handoff-needed rationale, in the work item is not marked stale and matches what will be posted or recorded. The work item still exists — cleanup runs only after this checkpoint is approved. |
| Source reconciliation (only if escalated to `required`) | The source revision recorded in the result matches a fresh read-only Jira fetch. Any claimed pending differences match that fetch and are not yet adopted. Any claimed adopted differences appear in the work item's acceptance criteria, tasks, and Change Log. |
| Review remediation (only if escalated to `required`) | Claimed finding dispositions match current thread/comment state (read-only GitHub call); claimed fix commits are contained in the branch tip (`verify-git-evidence --branch <branch> --expect-base <fix-commit>`, once per fix commit) and recorded in the work item's Implementation Record. |

### What checkpoint verification confirms, scoped to that stage's checklist above

1. A subagent running the phase's owning skill performed the phase.
2. The starting state allowed the claimed transition.
3. Mutations stayed within the phase's described scope.
4. Required files, commits, and Jira/GitHub IDs for that stage's checklist exist.
5. Required validation passed or is explicitly blocking.
6. Work-item evidence matches durable state.
7. Project checkpoint policy is satisfied, and any interrupt checkpoint is escalated per Risk Escalation in [lifecycle.md](lifecycle.md).
8. Every Jira/GitHub/Figma tool used by the phase was present in the Preflight tool-availability evidence.

Checkpoint verification uses read-only Jira and GitHub operations, plus `{project-root}/.agents/skills/fiji-orchestrate-development/scripts/verify-git-evidence --target {project-root}` for local git state. Add `--branch <name>` to inspect a named branch without a checkout (e.g. one checked out in another worktree, or not at all), `--expect-head <commit>` to assert its tip, and `--expect-base <commit>` to assert its tip contains a commit. Exit `2` means an expectation failed: that is false evidence, not unavailable evidence. Exit `1` is a usage or environment error. If a required read capability is unavailable, verification is unavailable and the transition blocks; FIJIₕ never grants itself a generic mutating namespace for this purpose. Distinguish unavailable evidence (not applicable to this stage) from false evidence (claimed but contradicted).

A transient read-tool failure during checkpoint verification may be retried once. Contradictory or missing evidence gets no retry: it blocks or returns to the same owning phase for a targeted repair.
