# Full Story Lifecycle

FIJIₕ groups the story lifecycle into five sequential stages, each ending at exactly one checkpoint, plus two on-risk interrupts that can suspend the current stage without becoming stages of their own. Checkpoint verification is performed by the orchestrator itself, inline, rather than by a separate subagent, and checks only the evidence each stage actually claims to have produced (see [phase-contract.md](phase-contract.md)'s Checkpoint Verification section).

| Stage | Owning skill(s) | Success transition | Default checkpoint | Verify before checkpoint |
|---|---|---|---|---|
| Preflight | `fiji-orchestrate-development` | `preflight-complete` | Automatic unless blocked | No |
| Plan | `fiji-draft-work-item` | `plan-complete` | Required approval | Yes |
| Implementation | `fiji-implement-work-item` | `implementation-complete` | Required approval | Yes |
| Local QA review | `fiji-quality-review` then `fiji-finalize-work-item` | `qa-reviewed` | Required approval | **No** |
| Automated review | `fiji-deliver-change` (Delivery subphase) then `fiji-address-pr-review` (Copilot findings) | `ready-for-review` | Required approval | Yes |
| Remote reviews and handoff | `fiji-deliver-change` (+ `fiji-address-pr-review` interrupt) | `ready` | Required approval | Yes |

| Interrupt | Owning skill | Suspends which stage | Success transition | Default checkpoint |
|---|---|---|---|---|
| Source reconciliation | `fiji-reconcile-source` | Plan or Implementation | `source-reconciled` | On risk |
| Review remediation | `fiji-address-pr-review` | Remote reviews and handoff | `review-remediated` | On risk |

## The Verify Rule

The orchestrator verifies directly, at most once per stage or interrupt, immediately before its checkpoint is presented to the user — never before an `automatic` transition, and never merely because a phase or subphase completed. Concretely:

- Plan, Implementation, Automated review, and Remote-reviews-and-handoff checkpoints are `required`: verify always runs first.
- The Local QA review checkpoint is `required` but is the one explicit exception: `fiji-quality-review` already performs an independent adversarial review, so a second verify pass there is redundant. No verify call precedes it.
- Source reconciliation and Review remediation are `on-risk`: verify runs only if risk escalation (see the parent skill's checkpoint policy) converts that interrupt's checkpoint to `required`. It never runs for an interrupt that resolves without escalation.
- Preflight is `automatic unless blocked`: verify never runs before it, since there is no prior phase evidence yet to check.
- What gets checked at each checkpoint is stage-specific, not a fixed universal list — see [phase-contract.md](phase-contract.md)'s Checkpoint Verification section for the per-stage evidence checklist.

## Transition Rules

- Preflight is read-only and checks policy, repository state, source identity, active work items, and runtime availability of every required Jira, GitHub, and Figma tool, including Copilot automated review.
- Source drift always suspends the current stage into the Source reconciliation interrupt before another mutating action.
- Local QA review's quality gate of `FAIL` re-enters Implementation (same stage, same skill) as a `quality-fail` re-entry, per the Attempt Counter below, rather than a separate remediation phase; it does not skip re-review, since Implementation's success transition always returns to Local QA review. `CONCERNS` follows Local QA review's own default checkpoint. `PASS` proceeds through `fiji-finalize-work-item`'s reconciliation to the (unverified) Local QA review checkpoint.
- `fiji-quality-review` and `fiji-finalize-work-item` run back-to-back inside the Local QA review stage; only one checkpoint is presented after both return, not one per skill.
- **User-requested rework**: at the Local QA review, Ready-for-review, or Jira handoff checkpoint, the user may ask for more work instead of approving. That re-enters Implementation with reason `user-request` (see the Attempt Counter); it is a backward re-entry, not an interrupt. At the Plan or Implementation checkpoint the same request is a targeted repair within that phase instead. The lifecycle then runs forward again, skipping what is already satisfied:
  - Implementation works only the newly requested tasks; Local QA review is scoped to the commits since the last reviewed head.
  - Automated review pushes and re-requests Copilot review on the existing pull request, if there is one, instead of opening a new one. A pull request that is already ready stays ready; it is never converted back to draft.
  - Remote reviews and handoff does not mark an already-ready pull request ready again, and re-requests review only from human reviewers whose reviews predate the rework commits.
  - A Jira handoff draft written before the re-entry is stale: it is rewritten from current evidence before the Jira handoff checkpoint is presented again.
- Automated review pushes, opens a **draft** PR, and requests a GitHub Copilot automated review; `fiji-address-pr-review` then triages and fixes Copilot's findings — this is a routine part of the stage, not an on-risk interrupt, since every story goes through it. The PR is not marked ready and no human reviewer is requested until Copilot's findings are clean and the Ready-for-review checkpoint is approved.
- Only once the Ready-for-review checkpoint is approved does Remote reviews and handoff begin: `fiji-deliver-change` marks the PR ready and requests human review (owning team plus its QA Engineer, per `AGENTS.md`/`TEAMS.md`). This must request review before it can be suspended into the Review remediation interrupt (now scoped to human-reviewer findings only, Copilot's pass having already cleared in Automated review); a review with no findings proceeds without triggering the interrupt.
- Jira context handoff is reachable only once Review remediation has no unresolved human-reviewer findings remaining. It is never automatic: `fiji-deliver-change` drafts the handoff comment or the no-handoff-needed rationale from final evidence and presents it at the Jira handoff checkpoint for approval before posting or recording it — requires final implementation or review-remediation evidence plus the original issue identity, and results in either a verified handoff comment or an explicit recorded no-handoff-needed decision, posted only when there is significant deferred work or notable implementation rationale worth preserving before the work item is deleted, never merely because the story completed.
- Cleanup requires the handoff decision to be recorded before it may delete the work item. Post-cleanup reverification checks post-cleanup checks, approvals, threads, and branch state automatically, with no separate checkpoint; any discrepancy transitions to `blocked` and escalates per the workflow's risk-escalation rules rather than silently completing. Delivery, Ready-for-review, Jira context handoff, Cleanup, and post-cleanup reverification remain internal subphases of the Automated review and Remote-reviews-and-handoff stages, not separate top-level lifecycle phases — `lifecycle.phase` stays `automated-review` for the first and `remote-review` for the rest. FIJIₕ marks the pull request ready but never writes Jira status here; the observed Jira status is informational evidence only.
- Any missing or contradictory required evidence transitions to `blocked`, not success.

## CI-Verified Acceptance Criteria

Some acceptance criteria can only be measured on CI (job timings, shard balance, coverage merged across shards). Plan tags them `(verify: ci)` and names the workflow or job that measures them; untagged criteria are verified locally. Every phase records them in Validation Evidence with one wording:

- `AC-<n>: pending-ci — <what will be measured> (<workflow/job>)` until CI has measured it.
- `AC-<n>: ci-met — <measured value> (run <run_id> on <head_sha>)` or `AC-<n>: ci-unmet — <measured value> (run <run_id> on <head_sha>)` once it has.

Rules:

- `pending-ci` on a `(verify: ci)` criterion is deferred evidence, not missing evidence: Implementation may complete, Local QA may still `PASS`, and finalize does not block on it. `pending-ci` on an untagged criterion is missing evidence.
- Automated review owns the measurement. Delivery measures every tagged criterion on the head it pushed; the Copilot pass re-measures on its final head if it pushed anything beyond the work-item file.
- A measurement on head H counts for the current branch tip only when the tip is H, or a read-only GitHub compare of H to the tip shows that only the work-item file changed. A commit that only records CI results is never pushed while a CI run is being watched; it goes out with the next push, and at the latest as the Copilot pass's final push, which needs no re-measurement since only the work-item file changed.
- Any `ci-unmet` criterion re-enters Implementation with reason `ci-fail` (see the Attempt Counter). On that re-entry the draft pull request exists, so Implementation is granted `may_push: true` to measure on CI (see Push Rights in [phase-contract.md](phase-contract.md)); it still never creates the pull request, marks it ready, or requests review.

## Attempt Counter

`lifecycle.attempt` is a single rework-cycle counter for the whole work item, not a per-stage counter:

- It starts at `1` and increments by one only on a **backward re-entry**, when the lifecycle returns to an earlier stage. Backward re-entries are a Local QA `FAIL` into Implementation (reason `quality-fail`), a CI-verified criterion measured unmet (reason `ci-fail`), and User-requested rework (reason `user-request`).
- `user-request` re-entries always run: they never consume the quality fix/re-review budget, which counts only `quality-fail` and `ci-fail` re-entries.
- Forward transitions never change it. Interrupts (Source reconciliation, Review remediation) never change it: they suspend and resume a stage rather than re-entering one.
- A rejected Plan or Implementation checkpoint that returns to the same owning phase for targeted repair is not a re-entry and never changes it.
- The re-entered phase agent increments it and records the reason in the work item's Change Log in the same commit, as `Re-entry <attempt>: <reason> — <reference>`, where `<reference>` identifies the trigger (for `quality-fail`, the commit that recorded the `FAIL` gate; for `ci-fail`, the CI run ID and head SHA that measured the criterion unmet; for `user-request`, the checkpoint, the branch tip it was presented at, and the user's decision). An entry with the same reference already present means the re-entry was already counted; it is never counted twice. Agents read the reason from that entry, never infer it from `attempt > 1`. On resume, `attempt` must equal one plus the number of `Re-entry` entries.

## Capability Preflight

Before the first mutation, probe the required Jira (Atlassian MCP), GitHub, and Figma tool surface with a harmless read against known repository or issue identity, including the GitHub Copilot automated-review tool; mutation capability is checked by tool availability and schema discovery, never by performing a test mutation.

Preflight records available tool names and probe results under `evidence.tool_availability`. A missing or ambiguous required tool blocks the phases that depend on it. FIJIₕ must not substitute a broader wildcard tool or silently skip a required verification operation.

Preflight also runs the bundled, read-only `{project-root}/.agents/skills/fiji-orchestrate-development/scripts/validate-phase-result --check` to confirm `jq` is available, and records its output under `evidence.tool_availability`. Phase agents and the orchestrator both validate every result with that script, so a missing `jq` blocks every phase.

Preflight also records which read-only surface can read repository rulesets, branch protection, and check-run `isRequired`: GitHub MCP tools, or read-only `gh api` calls when the project's instructions allow the `gh` CLI. Unlike other tools, its absence never blocks. Plan marks the affected Operational Requirements entries `unverified` instead.
