# Full Story Lifecycle

FIJIₕ runs Preflight, then five sequential stages that each end at exactly one checkpoint, plus two on-risk interrupts that suspend the current stage without becoming stages of their own. `lifecycle.checkpoint` holds the name of the pending checkpoint, or `null`. `lifecycle.transition` holds the last success transition a phase recorded in its result commit (Result Transitions in [phase-contract.md](phase-contract.md)), or `null`. Resume routes on these two fields.

| Stage | Owning skill(s) | `lifecycle.phase` | Success transition | Checkpoint | Verify before checkpoint |
|---|---|---|---|---|---|
| Preflight | `fiji-orchestrate-development` | `preflight` | `preflight-complete` | Automatic unless blocked | No |
| Plan | `fiji-draft-work-item` | `plan` | `plan-complete` | `plan-approval` (required) | Yes |
| Implementation | `fiji-implement-work-item` | `implementation` | `implementation-complete` | `implementation-approval` (required) | Yes |
| Local QA review | `fiji-quality-review` then `fiji-finalize-work-item` | `qa-review` | `qa-reviewed` | `local-qa-review` (required) | **No** |
| Automated review | `fiji-deliver-change` (Delivery subphase) then `fiji-address-pr-review` (Copilot findings) | `automated-review` | `ready-for-review` | `ready-for-review` (required) | Yes |
| Remote reviews and handoff | `fiji-deliver-change` (+ `fiji-address-pr-review` interrupt) | `remote-review` | `ready` | `jira-handoff` (required) | Yes |

Subphases are not lifecycle phases and keep their stage's `lifecycle.phase`: Delivery and the Copilot pass stay `automated-review`; Ready-for-review, Jira context handoff, Cleanup, and post-cleanup reverification stay `remote-review`. Interrupts keep the suspended stage's `lifecycle.phase`.

| Interrupt | Owning skill | Suspends which stage | Success transition | Checkpoint |
|---|---|---|---|---|
| Source reconciliation | `fiji-reconcile-source` | Plan (including a pending Plan amendment) or Implementation | `source-reconciled` | `source-reconciliation` (on risk) |
| Review remediation | `fiji-address-pr-review` | Remote reviews and handoff | `review-remediated` | `review-remediation` (on risk) |

## The Verify Rule

The orchestrator verifies immediately before each presentation of a checkpoint whose Verify column says Yes, whenever the branch tip, or the phase result whose claims the checkpoint presents, differs from what was last verified for it. An `automatic` transition or a completed phase or subphase on its own never triggers verification.

- Local QA review is the one `required` checkpoint without verify: `fiji-quality-review` is already an independent adversarial review.
- Interrupts verify only when [Risk Escalation](#risk-escalation) turns their `on-risk` checkpoint into `required`.
- What gets checked is stage-specific: see Checkpoint Verification in [phase-contract.md](phase-contract.md).

## Risk Escalation

An interrupt's `on-risk` checkpoint becomes `required` when the result's `outcome` is not `success` (other than a result blocked only by `hold`, per Push Rights in [phase-contract.md](phase-contract.md)), its `risks` array is non-empty, Source reconciliation reports a `conflicting` or `scope-removing` difference, or Review remediation leaves a `clarification-required` finding. The project's `AGENTS.md` may add triggers. Otherwise the interrupt resumes the suspended stage automatically.

## Transition Rules

- Preflight is read-only and checks policy, repository state, source identity, and active work items; tool availability follows Capability Preflight below.
- Source drift always suspends the current stage into the Source reconciliation interrupt before another mutating action. Source drift is a change to the Jira issue after `source.revision` that the issue's changelog and comments attribute to something other than FIJIₕ's own writes in Jira Mutations by Phase ([phase-contract.md](phase-contract.md)) or a status change by project automation; a newer last-updated timestamp alone is not drift.
- Local QA review runs `fiji-quality-review` then `fiji-finalize-work-item` back-to-back, with one checkpoint for the pair. A `FAIL` gate re-enters Implementation as a `quality-fail` re-entry (see the Attempt Counter). Implementation always returns to Local QA review, so every re-entry is reviewed again. `PASS` and `CONCERNS` both go through finalize to the Local QA review checkpoint.
- **User-requested rework**: at the Local QA review, Ready-for-review, Jira handoff, or Review remediation checkpoint, the user may ask for more work instead of approving (at Review remediation, work beyond fixing the open findings). That re-enters Implementation with reason `user-request` (see the Attempt Counter); it is a backward re-entry, not an interrupt. At the Plan or Implementation checkpoint the same request is instead a targeted repair within that phase, invoked with the rejected checkpoint and the user's request verbatim (Every Phase Invocation in [phase-contract.md](phase-contract.md)). The lifecycle then runs forward again, skipping what is already satisfied:
  - Implementation works only the newly requested tasks; Local QA review is scoped to the commits since the last reviewed head.
  - Automated review pushes and re-requests Copilot review on the existing pull request, if there is one, instead of opening a new one. A pull request that is already ready stays ready; it is never converted back to draft.
  - Remote reviews and handoff keeps an already-ready pull request as it is, and re-requests review only from human reviewers whose reviews predate the rework commits.
  - A Jira handoff draft written before the re-entry is stale: it is rewritten from current evidence before the Jira handoff checkpoint is presented again.
- **Scope change**: once Plan is approved, a user's answer or decision that changes an acceptance criterion (adds one, removes one, or changes what one requires) is a scope change, wherever it arrives: as the answer to a question a blocked result asked, as a request for more work, or with an approval. Source reconciliation is the exception: it already adopts the differences the user approves. The orchestrator never passes a scope change to the phase that asked or to the checkpoint's usual action. Instead:
  1. `fiji-draft-work-item` amends the approved work item (a Plan amendment), invoked with the user's words verbatim, what they answer (the question, or the checkpoint), and the branch tip the user saw it at. It keeps `lifecycle.phase` and sets `lifecycle.checkpoint: plan-approval`. The amendment stays pending until a later `Approved: plan-approval` entry follows its `Scope change:` entry in the Change Log, and source drift meanwhile suspends it like Plan.
  2. The orchestrator presents `plan-approval`, verifying first. A request for more work there is a targeted repair of the amendment.
  3. Once it is approved, Implementation re-enters with reason `user-request`, recording both the approval and the re-entry, and the lifecycle runs forward as User-requested rework does.

  An answer to a blocked result's question that adds or changes tasks but no criterion re-enters Implementation with reason `user-request`, unless the phase that asked is Plan, which applies it itself, or Implementation, which applies it as a targeted repair without a re-entry.
- Automated review pushes, opens a **draft** PR, and requests a Copilot automated review; `fiji-address-pr-review` then fixes Copilot's findings. This pass is routine for every story, not an interrupt. The PR stays draft, with no human reviewer requested, until the Ready-for-review checkpoint is approved.
- Remote reviews and handoff starts only after that approval: `fiji-deliver-change` marks the PR ready and requests human review, which must happen before the stage can be suspended into Review remediation. That interrupt covers human-reviewer findings only; a review with no findings never triggers it.
- Jira context handoff starts only once human review is clear: no human-reviewer finding is unresolved, and the project's approval rule is met. The rule comes from `AGENTS.md` or its instructions (for example, how many approvals are needed and which roles they must come from) and counts only approvals the pull request still shows; when the project states none, every requested human reviewer must have submitted a review since their latest review request. A human-reviewer finding is an unresolved review thread opened by a human reviewer, or a changes-requested review that the same reviewer has not followed with a later review and that has not been dismissed; it is awaiting the reviewer when FIJIₕ's reply is its latest comment, and pending otherwise, whoever wrote that latest comment. Both are unresolved. `fiji-deliver-change` drafts a handoff comment or a no-handoff-needed rationale from final evidence and presents it at the Jira handoff checkpoint; it is posted or recorded only after approval. When a comment is warranted is defined in that skill.
- Cleanup deletes the work item only after the handoff decision is recorded. Post-cleanup reverification runs automatically with no checkpoint; any discrepancy is `blocked` (see [Risk Escalation](#risk-escalation)). Jira status is only observed here, as information: after the work-started transition, FIJIₕ writes no status change (Jira Mutations by Phase in [phase-contract.md](phase-contract.md)).
- Any missing, contradictory, or ambiguous required evidence transitions to `blocked`, not success.

## CI-Verified Acceptance Criteria

Some acceptance criteria can only be measured on CI (job timings, shard balance, coverage merged across shards). Plan tags them `(verify: ci)` and names the workflow or job that measures them; untagged criteria are verified locally. Every phase records them in Validation Evidence with one wording:

- `AC-<n>: pending-ci — <what will be measured> (<workflow/job>)` until CI has measured it.
- `AC-<n>: ci-met — <measured value> (run <run_id> on <head_sha>)` or `AC-<n>: ci-unmet — <measured value> (run <run_id> on <head_sha>)` once it has.

Rules:

- Validation Evidence holds one line per acceptance criterion; a new measurement replaces the previous line.
- `pending-ci` on a `(verify: ci)` criterion is deferred evidence, not missing evidence: Implementation may complete, Local QA may still `PASS`, and finalize does not block on it. `pending-ci` on an untagged criterion is missing evidence.
- Automated review owns the measurement. Delivery measures every tagged criterion on the head it pushed; the Copilot pass re-measures on its final head if it pushed anything beyond the work-item file.
- A measurement on head H counts for the current branch tip only when the tip is H, or a read-only GitHub compare of H to the tip shows that only the work-item file changed. A commit that only records CI results is never pushed while a CI run is being watched; it goes out with the next push, and at the latest as the Copilot pass's final push, which needs no re-measurement since only the work-item file changed.
- Any `ci-unmet` criterion re-enters Implementation with reason `ci-fail` (see the Attempt Counter), with the push rights that Push Rights in [phase-contract.md](phase-contract.md) grants that re-entry.

## Attempt Counter

`lifecycle.attempt` is a single rework-cycle counter for the whole work item, not a per-stage counter:

- It starts at `1` and increments by one only on a **backward re-entry**, when the lifecycle returns to an earlier stage. Backward re-entries are a Local QA `FAIL` into Implementation (reason `quality-fail`), a CI-verified criterion measured unmet (reason `ci-fail`), and User-requested rework (reason `user-request`).
- The quality fix/re-review budget is two rounds; a round is one `quality-fail` or `ci-fail` re-entry. `user-request` re-entries always run and never consume it. When the budget is spent, the next `quality-fail` or `ci-fail` blocks and presents the gate history instead of re-entering Implementation; a user request for more work at that block re-enters Implementation with reason `user-request`.
- Forward transitions never change it. Interrupts (Source reconciliation, Review remediation) never change it: they suspend and resume a stage rather than re-entering one.
- A rejected Plan or Implementation checkpoint that returns to the same owning phase for targeted repair is not a re-entry and never changes it.
- The re-entered phase agent increments it and records the reason in the work item's Change Log in the same commit, as `Re-entry <attempt>: <reason> — <reference>`, where `<reference>` identifies the trigger (for `quality-fail`, the commit that recorded the `FAIL` gate; for `ci-fail`, the CI run ID and head SHA that measured the criterion unmet; for `user-request`, the checkpoint, the branch tip it was presented at, and the user's decision, or, for an answer to a blocked result's question, the question, the branch tip, and the answer). An entry with the same reference already present means the re-entry was already counted, so it is counted once. Agents read the reason from that entry, not from `attempt > 1`. On resume, `attempt` must equal one plus the number of `Re-entry` entries.

## Capability Preflight

Every run, before the first mutation, probe Jira (Atlassian MCP) and GitHub, including the GitHub Copilot automated-review tool and a way to resolve pull-request review threads (a GitHub MCP tool found by schema discovery, or, when the project's instructions allow the `gh` CLI, `gh` recorded as allowed by instructions; the orchestrator does not run `gh`, so the phase that resolves threads confirms it), with a harmless read against known repository or issue identity; probe Figma as well when the source issue references a Figma URL. Check mutation capability through tool availability and schema discovery only, never by performing a test mutation.

Preflight records available tool names and probe results under `evidence.tool_availability`. A missing or ambiguous required tool blocks every phase that depends on it; the orchestrator stops before the first such phase and reports the missing tool. FIJIₕ uses only the probed tools, never a broader wildcard substitute, and runs every required verification operation.

Preflight also runs the bundled, read-only `{project-root}/.agents/skills/fiji-orchestrate-development/scripts/validate-phase-result --check` to confirm `jq` is available, and records its output under `evidence.tool_availability`. Phase agents and the orchestrator both validate every result with that script, so a missing `jq` blocks every phase.

Preflight also checks that the work-item branch can be pushed: the repository has a remote (`git remote -v`) and a read-only `git ls-remote <remote>` succeeds. It records the result under `evidence.tool_availability`. A missing or unreachable remote blocks the phases that push (Automated review onward, and a `ci-fail` re-entry); Plan, Implementation, and Local QA review continue, and the Local QA review checkpoint names the missing remote as a blocker for Delivery.

Preflight also records which read-only surface can read repository rulesets, branch protection, and check-run `isRequired`: GitHub MCP tools, or read-only `gh api` calls when the project's instructions allow the `gh` CLI. Unlike other tools, its absence never blocks. Plan marks the affected Operational Requirements entries `unverified` instead.
