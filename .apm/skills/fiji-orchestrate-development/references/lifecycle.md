# Full Story Lifecycle

FIJIₕ groups the story lifecycle into five sequential stages, each ending at exactly one checkpoint. Two on-risk interrupts can suspend the current stage without becoming stages of their own. This stage grouping (and the verify rule below) replaced an earlier 12-phase-per-story model after real shadow runs showed independent verification running after every phase — including automatic, never-shown-to-a-user phases — exhausted the AI budget for no safety benefit. Automated review and Remote reviews and handoff later split out of one original Push-and-remote-reviews stage once a second shadow run showed the PR needs a Copilot automated-review pass, resolved before it is ever marked ready or shown to a human reviewer, and the Jira context handoff needs its own approval rather than firing automatically. Checkpoint verification is performed by the orchestrator itself, inline, rather than by a separate subagent — a later change that also let it check only the evidence each stage actually claims to have produced (see [phase-contract.md](phase-contract.md)'s Checkpoint Verification section).

| Stage | Owning skill(s) | Success transition | Default checkpoint | Verify before checkpoint |
|---|---|---|---|---|
| Preflight | `fiji-orchestrate-development` | `preflight-complete` | Automatic unless blocked | No |
| Plan | `fiji-draft-work-item` | `plan-complete` | Required approval | Yes |
| Implementation | `fiji-implement-work-item` | `implementation-complete` | Required approval | Yes |
| Local QA review | `fiji-quality-review` then `fiji-finalize-work-item` | `qa-reviewed` | Required approval | **No** |
| Automated review | `fiji-deliver-change` (Delivery subphase) then `fiji-address-pr-review` (Copilot findings) | `ready-for-review` | Required approval | Yes |
| Remote reviews and handoff | `fiji-deliver-change` (+ `fiji-address-pr-review` interrupt) | `ready` | Required approval | Yes |

| Interrupt | Owning skill | Suspends which stage | Default checkpoint |
|---|---|---|---|
| Source reconciliation | `fiji-reconcile-source` | Plan or Implementation | On risk |
| Review remediation | `fiji-address-pr-review` | Remote reviews and handoff | On risk |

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
- Local QA review's quality gate of `FAIL` re-enters Implementation (same stage, same skill, `lifecycle.attempt` incremented) rather than a separate remediation phase; it does not skip re-review, since Implementation's success transition always returns to Local QA review. `CONCERNS` follows Local QA review's own default checkpoint. `PASS` proceeds through `fiji-finalize-work-item`'s reconciliation to the (unverified) Local QA review checkpoint.
- `fiji-quality-review` and `fiji-finalize-work-item` run back-to-back inside the Local QA review stage; only one checkpoint is presented after both return, not one per skill.
- Automated review pushes, opens a **draft** PR, and requests a GitHub Copilot automated review; `fiji-address-pr-review` then triages and fixes Copilot's findings — this is a routine part of the stage, not an on-risk interrupt, since every story goes through it. The PR is not marked ready and no human reviewer is requested until Copilot's findings are clean and the Ready-for-review checkpoint is approved.
- Only once the Ready-for-review checkpoint is approved does Remote reviews and handoff begin: `fiji-deliver-change` marks the PR ready and requests human review (owning team plus its QA Engineer, per `AGENTS.md`/`TEAMS.md`). This must request review before it can be suspended into the Review remediation interrupt (now scoped to human-reviewer findings only, Copilot's pass having already cleared in Automated review); a review with no findings proceeds without triggering the interrupt.
- Jira context handoff is reachable only once Review remediation has no unresolved human-reviewer findings remaining. It is never automatic: `fiji-deliver-change` drafts the handoff comment or the no-handoff-needed rationale from final evidence and presents it at the Jira handoff checkpoint for approval before posting or recording it — requires final implementation or review-remediation evidence plus the original issue identity, and results in either a verified handoff comment or an explicit recorded no-handoff-needed decision, posted only when there is significant deferred work or notable implementation rationale worth preserving before the work item is deleted, never merely because the story completed.
- Cleanup requires the handoff decision to be recorded before it may delete the work item. Post-cleanup reverification checks post-cleanup checks, approvals, threads, and branch state automatically, with no separate checkpoint; any discrepancy transitions to `blocked` and escalates per the workflow's risk-escalation rules rather than silently completing. Delivery, Ready-for-review, Jira context handoff, Cleanup, and post-cleanup reverification remain internal subphases of the Automated review and Remote-reviews-and-handoff stages, not separate top-level lifecycle phases — `lifecycle.phase` stays `automated-review` for the first and `remote-review` for the rest. FIJIₕ marks the pull request ready but never writes Jira status here; the observed Jira status is informational evidence only.
- Any missing or contradictory required evidence transitions to `blocked`, not success.

## Capability Preflight

Before the first mutation, probe the required Jira (Atlassian MCP), GitHub, and Figma tool surface with a harmless read against known repository or issue identity, including the GitHub Copilot automated-review tool; mutation capability is checked by tool availability and schema discovery, never by performing a test mutation.

Preflight records available tool names and probe results under `evidence.tool_availability`. A missing or ambiguous required tool blocks the phases that depend on it. FIJIₕ must not substitute a broader wildcard tool or silently skip a required verification operation.
