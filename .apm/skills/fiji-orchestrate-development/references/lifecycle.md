# Full Story Lifecycle

FIJIₕ runs Preflight, then five sequential stages that each end at exactly one checkpoint, plus two on-risk interrupts that suspend the current stage without becoming stages of their own. `lifecycle.checkpoint` names the pending checkpoint, or `null`. `lifecycle.transition` holds the last success transition a phase recorded in its result commit (Result Transitions in [phase-contract.md](phase-contract.md)), or `null`. Resume routes on these two fields.

| Stage | Owning skill(s) | `lifecycle.phase` | Success transition | Checkpoint | Verify before checkpoint |
|---|---|---|---|---|---|
| Preflight | `fiji-orchestrate-development` | `preflight` | `preflight-complete` | Automatic unless blocked | No |
| Plan | `fiji-draft-work-item` | `plan` | `plan-complete` | `plan-approval` (required) | Yes |
| Implementation | `fiji-implement-work-item` | `implementation` | `implementation-complete` | `implementation-approval` (on risk) | Yes |
| Local QA review | `fiji-quality-review` then `fiji-finalize-work-item` | `qa-review` | `qa-reviewed` | `local-qa-review` (required) | **No** |
| Automated review | `fiji-deliver-change` (Delivery subphase) then `fiji-address-pr-review` (Copilot findings) | `automated-review` | `ready-for-review` | `ready-for-review` (required) | Yes |
| Remote reviews and handoff | `fiji-deliver-change` (+ `fiji-address-pr-review` interrupt) | `remote-review` | `ready` | `jira-handoff` (required) | Yes |

Subphases keep their stage's `lifecycle.phase`: Delivery and the Copilot pass stay `automated-review`; Ready-for-review, Jira context handoff, Cleanup, and post-cleanup reverification stay `remote-review`. Interrupts keep the suspended stage's `lifecycle.phase`.

| Interrupt | Owning skill | Suspends which stage | Success transition | Checkpoint |
|---|---|---|---|---|
| Source reconciliation | `fiji-reconcile-source` | Plan (including a pending Plan amendment) or Implementation | `source-reconciled` | `source-reconciliation` (on risk) |
| Review remediation | `fiji-address-pr-review` | Remote reviews and handoff | `review-remediated` | `review-remediation` (on risk) |

## On-Demand References

Read each only when its case applies:

- [scope-change.md](scope-change.md): once Plan is approved, the user's answer or decision changes an acceptance criterion, or an answer to a blocked result's question changes tasks; or the work item holds a pending Plan amendment or an open `Plan amendment pending:` entry (Resume Routing row 6a in [resume.md](resume.md)).
- [ci-evidence.md](ci-evidence.md): you route on, verify, or pass on a CI run or a `(verify: ci)` criterion, or offer, accept, or verify a check left to CI.
- [legacy-work-items.md](legacy-work-items.md): the work item has no `lifecycle.transition`.
- [worktrees.md](worktrees.md): the project's `AGENTS.md` sets work-item worktrees, the user asks to run the work item in a separate worktree, or `git worktree list --porcelain` (run once at Activation) lists a linked worktree; read it before Preflight.
- [base-merge-review.md](base-merge-review.md): a blocked Post-cleanup reverification asks to merge a moved base that will conflict, or the branch tip is an unpushed merge on top of the cleanup commit.
- [review-readiness.md](review-readiness.md): you are about to present `plan-approval`; it previews the reviewers and approval rule Ready-for-review will use.
- [model-routing.md](model-routing.md): Preflight's `find-ai-models` printed a path; read it then, before recording model routing, and apply it to every phase invocation.

## The Verify Rule

The orchestrator verifies immediately before each presentation of a checkpoint whose Verify column says Yes, whenever the branch tip, or the phase result whose claims the checkpoint presents, differs from what was last verified for it. An `automatic` transition or a completed phase or subphase never triggers verification on its own. Local QA review is the one `required` checkpoint without it, because `fiji-quality-review` is already an independent adversarial review. Interrupts verify only when [Risk Escalation](#risk-escalation) makes their checkpoint `required`. What gets checked: Checkpoint Verification in [phase-contract.md](phase-contract.md).

## Risk Escalation

An interrupt's `on-risk` checkpoint becomes `required` when the result's `outcome` is not `success` (other than a result blocked only by `hold`, per Push Rights in [phase-contract.md](phase-contract.md)), its `risks` array is non-empty, Source reconciliation reports a `conflicting` or `scope-removing` difference, or Review remediation leaves a `clarification-required` finding. The project's `AGENTS.md` may add triggers. Otherwise the interrupt resumes the suspended stage automatically, routed by Resume Routing in [resume.md](resume.md) (row 6a sends an open `Plan amendment pending:` entry to Plan first).

`implementation-approval` is the one stage checkpoint that is `on-risk`. Right after validating an Implementation result in this session, verify it per the Verify Rule. It becomes `required`, and is presented as usual, when any of these holds:

- the result's `outcome` is not `success`;
- its `evidence.user_questions` is non-empty: a decision or assumption for the user, or a planned check that did not fully run;
- any of its `validations` is `failed`, unless its `details` name the base commit, each of its failures, and the evidence that the base commit gives each one too (a pre-existing failure, per `fiji-implement-work-item`), or `not-run` unless its `details`: quote the user's decision to defer it; or name the Testing Strategy entry or project instruction that leaves it to CI and the workflow job that runs it on the pull request (A Check Left to CI in [ci-evidence.md](ci-evidence.md)); or name its inputs (paths or globs) and the commit since which none of them changed (one where it passed, or the base branch);
- the result's commits add a `Scope change:` Change Log entry;
- the project's `AGENTS.md` keeps `implementation-approval` required, or adds a trigger that holds.

A discrepancy that verification finds is not one of these triggers: Checkpoint Verification in [phase-contract.md](phase-contract.md) rejects the result, which blocks or returns to `fiji-implement-work-item` for a targeted repair.

When none of these holds, it is approved automatically, with the decision `automatic (no risk triggers)`, and Local QA review starts without presenting it. The `local-qa-review` presentation that follows also shows what `implementation-approval` would have: the tasks completed, the commits, the validations (a pre-existing failure labelled as such, with its base commit), and the result's residual `risks`, which alone never make the checkpoint `required`. A pending `implementation-approval` with no Implementation result validated in this session, such as on resume, is always presented.

## Definitions

- **Source drift** is a change to the Jira issue after `source.revision` that the issue's changelog and comments attribute to something other than FIJIₕ's own writes in Jira Mutations by Phase ([phase-contract.md](phase-contract.md)) or a status change by project automation; a newer last-updated timestamp alone is not drift.
- A **human-reviewer finding** is an unresolved review thread opened by a human reviewer, a changes-requested review that the same reviewer has not followed with a later review and that has not been dismissed, or a request or question in the body of a human reviewer's `APPROVED` or `COMMENTED` review (a review-body finding). For a thread or a changes-requested review, it is awaiting the reviewer when FIJIₕ's reply is its latest comment, and pending otherwise, whoever wrote that latest comment; both are unresolved. A review-body finding is pending until the Review Record holds a disposition for it under that review's ID and FIJIₕ's reply to it is posted; it is then resolved, with no wait for the reviewer.
- **Non-product files** are the work item, ignore and allow lists (such as `.gitignore` or a secret scanner's ignore file), CI workflow configuration, and any path the project's `AGENTS.md` names as non-product.
- **Human review is clear** when no human-reviewer finding is unresolved and the project's approval rule is met. The rule comes from `AGENTS.md` or its instructions (for example, how many approvals from which roles) and counts only approvals the pull request still shows (a pending review re-request voids none), one per human reviewer: that reviewer's latest review that is not `COMMENTED`, counted only when it is `APPROVED`; the author's and bots' reviews never count; without such a rule, every requested human reviewer must have submitted a review since their latest review request.

## Transition Rules

- Preflight is read-only and checks policy, repository state, source identity, and active work items; tool availability follows Capability Preflight below.
- Source drift ([Definitions](#definitions)) always suspends the current stage into the Source reconciliation interrupt before another mutating action.
- Local QA review runs `fiji-quality-review` then `fiji-finalize-work-item` back-to-back under one checkpoint. A `fail` gate re-enters Implementation as a `quality-fail` re-entry (see the Attempt Counter); `pass` and `concerns` go through finalize to the checkpoint. Implementation always returns to Local QA review, so every re-entry is reviewed again.
- **User-requested rework**: at the Local QA review, Ready-for-review, Jira handoff, or Review remediation checkpoint, the user may ask for more work instead of approving (at Review remediation, work beyond fixing the open findings). That re-enters Implementation with reason `user-request` (see the Attempt Counter); it is a backward re-entry, not an interrupt. At the Plan or Implementation checkpoint the same request is a targeted repair within that phase, invoked with the rejected checkpoint and the user's request verbatim. The lifecycle then runs forward again and each phase skips what is already satisfied: the existing pull request is reused and never returned to draft, and a Jira handoff draft written before the re-entry is rewritten before the Jira handoff checkpoint is presented again.
- **Scope change**: once Plan is approved, a user's answer or decision that changes an acceptance criterion (adds, removes, or changes what one requires) is a scope change, wherever it arrives: as the answer to a blocked result's question, as a request for more work, or with an approval. Route it by its kind (Full, Narrowing, or Inline) per [scope-change.md](scope-change.md); at a checkpoint, Checkpoint Approval in [resume.md](resume.md) decides first. Only a Full change runs a Plan amendment and a new `plan-approval`; what follows its approval is in Plan Amendment in [scope-change.md](scope-change.md).
- Automated review pushes, opens a **draft** pull request, and requests a Copilot automated review; `fiji-address-pr-review` then fixes Copilot's findings, as a routine pass for every story, not an interrupt. The pull request stays draft, with no human reviewer requested, until the Ready-for-review checkpoint is approved. Before Ready-for-review and Jira handoff are presented, the pull request description is refreshed per their rows of Checkpoint Verification in [phase-contract.md](phase-contract.md).
- Remote reviews and handoff starts only after that approval: `fiji-deliver-change` marks the pull request ready and requests human review, which must happen before the stage can be suspended into Review remediation. That interrupt covers human-reviewer findings only; a review with no findings never triggers it.
- Jira context handoff starts only once human review is clear ([Definitions](#definitions)). `fiji-deliver-change` drafts a handoff comment or a no-handoff-needed rationale from final evidence, presents it at the Jira handoff checkpoint, and posts or records it only after approval.
- Cleanup deletes the work item only after the handoff decision is recorded. Post-cleanup reverification runs automatically with no checkpoint; any discrepancy is `blocked`. A Base Sync that resolved conflicts adds the `base-merge-review` checkpoint before its push ([base-merge-review.md](base-merge-review.md)). Jira status is only observed there: after the work-started transition, FIJIₕ writes no status change.
- Any missing, contradictory, or ambiguous required evidence transitions to `blocked`, not success.

## Attempt Counter

`lifecycle.attempt` is one rework-cycle counter for the whole work item, not per stage:

- It starts at `1` and increments by one only on a **backward re-entry**, when the lifecycle returns to an earlier stage: a Local QA `fail` into Implementation (reason `quality-fail`), a CI-verified criterion measured unmet (reason `ci-fail`), and User-requested rework (reason `user-request`). Forward transitions, interrupts (which suspend and resume a stage), and targeted repairs within the same phase never change it.
- The quality fix/re-review budget is two rounds; a round is one `quality-fail` or `ci-fail` re-entry. `user-request` re-entries always run and never consume it. When the budget is spent, the next `quality-fail` or `ci-fail` blocks and presents the gate history instead of re-entering Implementation; a request for more work at that block re-enters with reason `user-request`.
- The re-entered phase agent increments it and records `Re-entry <attempt>: <reason> — <reference>` in the Change Log in the same commit. The reference identifies the trigger: for `quality-fail`, the commit that recorded the `fail` gate; for `ci-fail`, the CI run ID and head SHA that measured the criterion unmet; for `user-request`, the checkpoint, the branch tip it was presented at, and the user's decision, or, for an answer to a blocked result's question, the question, the branch tip, and the answer. An entry with the same reference already present means the re-entry was already counted. Agents read the reason from that entry, not from `attempt > 1`. On resume, `attempt` must equal one plus the number of `Re-entry` entries.

## Capability Preflight

Every run, before the first mutation, Preflight records under `evidence.tool_availability`:

- Jira (Atlassian MCP) and GitHub, probed with a harmless read against known repository or issue identity, including the GitHub Copilot automated-review tool and a way to resolve pull-request review threads: a GitHub MCP tool found by schema discovery or, when the project's instructions allow the `gh` CLI, `gh` recorded as allowed by instructions (the orchestrator never runs a mutating `gh` command, so the phase that resolves threads confirms `gh` can). When GitHub has no MCP tool and `gh` is recorded, the orchestrator itself reads GitHub with read-only `gh` calls only (those its SKILL.md lists), for this probe, Resume Routing, and Checkpoint Verification. Figma too when the source issue references a Figma URL. Mutation capability is checked through tool availability and schema discovery only, never a test mutation.
- The output of the bundled, read-only `{project-root}/.agents/skills/fiji-orchestrate-development/scripts/validate-phase-result --check`, which confirms `jq` is available. Every result is validated with that script, so a missing `jq` blocks every phase.
- Whether the work-item branch can be pushed: the repository has a remote (`git remote -v`) and a read-only `git ls-remote <remote>` succeeds. A missing or unreachable remote blocks the phases that push (Automated review onward, and a `ci-fail` re-entry); Plan, Implementation, and Local QA review continue, and the Local QA review checkpoint names the missing remote as a blocker for Delivery.
- Which read-only surface can read repository rulesets, branch protection, and check-run `isRequired`: GitHub MCP tools, or read-only `gh api` calls when the project's instructions allow the `gh` CLI. Its absence never blocks; Plan marks the affected Operational Requirements entries `unverified` instead.
- Model routing: run the bundled, read-only `{project-root}/.agents/skills/fiji-orchestrate-development/scripts/find-ai-models --target {project-root}`. It prints the `AI-MODELS.md` path, from the project root or, in a linked git worktree, the main worktree's root, or `none`. On `none`, record `off` with the reason `no AI-MODELS.md`. Otherwise record `off`, with the reason, when its Tiers section names no model for this runtime or `default`; `available` when the subagent-spawning tool's schema accepts a model choice, or the runtime defines every agent this runtime's cells name; and `unavailable`, with the reason, when neither holds. It never blocks. In the Preflight line below it reads `available` with the mode from the file's `FIJIₕ routing:` line (for example `available, shadow`), or `off` or `unavailable` with the reason; each phase dispatch report names what that spawn passed, per Routing Status in [model-routing.md](model-routing.md).
- Planned check tools, recorded later, before each presentation of `plan-approval` (not at Preflight): for each planned manual, live-app, or end-to-end check task that names a tool a phase agent needs, and for each outside write's tool, record `present (permission not tested)` when this session's tools include it, or for a tool named by kind a tool of that kind (schema discovery), and the subagent-spawning tool gives its subagents this session's tools; `missing` when this session's tools do not include it; and `unknown` otherwise, including for a check task that names no runner. Never call the tool to probe it: whether a phase agent may use it is settled only when that agent calls it. It never blocks; the `plan-approval` presentation reports it (Output in [SKILL.md](../SKILL.md)).

The first checkpoint or blocked report this run presents opens with one Preflight line: Jira, GitHub with the surface it uses (MCP or `gh`), `jq`, the remote, the ruleset read surface, and model routing, each with its result. A probe this run did not make reads `not probed`, never left out, so a skipped probe is visible. Before dispatching a phase that depends on a tool the line shows as `not probed`, probe that tool, and treat a failed probe as a missing tool.

Any other missing or ambiguous required tool blocks every phase that depends on it: stop before the first such phase and report the missing tool. FIJIₕ uses only the probed tools, never a broader wildcard substitute, and runs every required verification operation.
