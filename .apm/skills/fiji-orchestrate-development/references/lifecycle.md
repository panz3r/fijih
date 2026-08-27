# Full Story Lifecycle

FIJI groups the story lifecycle into four sequential stages, each ending at exactly one checkpoint. Two on-risk interrupts can suspend the current stage without becoming stages of their own. This stage grouping (and the verify rule below) replaced an earlier 12-phase-per-story model after real shadow runs showed independent verification running after every phase — including automatic, never-shown-to-a-user phases — exhausted the AI budget for no safety benefit.

| Stage | Owning skill(s) | Success transition | Default checkpoint | Verify before checkpoint |
|---|---|---|---|---|
| Preflight | `fiji-orchestrate-development` | `preflight-complete` | Automatic unless blocked | No |
| Plan | `fiji-draft-work-item` | `plan-complete` | Required approval | Yes |
| Implementation | `fiji-implement-work-item` | `implementation-complete` | Required approval | Yes |
| Local QA review | `fiji-quality-review` then `fiji-finalize-work-item` | `qa-reviewed` | Required approval | **No** |
| Push and remote reviews | `fiji-deliver-change` (+ `fiji-address-pr-review` interrupt) | `ready` | Required approval | Yes |

| Interrupt | Owning skill | Suspends which stage | Default checkpoint |
|---|---|---|---|
| Source reconciliation | `fiji-reconcile-source` | Plan or Implementation | On risk |
| Review remediation | `fiji-address-pr-review` | Push and remote reviews | On risk |

## The Verify Rule

`fiji-verify-evidence` runs at most once per stage or interrupt, immediately before its checkpoint is presented to the user — never before an `automatic` transition, and never merely because a phase or subphase completed. Concretely:

- Plan, Implementation, and Push-and-remote-reviews checkpoints are `required`: verify always runs first.
- The Local QA review checkpoint is `required` but is the one explicit exception: `fiji-quality-review` already performs an independent adversarial review, so a second verify pass there is redundant. No verify call precedes it.
- Source reconciliation and Review remediation are `on-risk`: verify runs only if risk escalation (see the parent skill's checkpoint policy) converts that interrupt's checkpoint to `required`. It never runs for an interrupt that resolves without escalation.
- Preflight is `automatic unless blocked`: verify never runs before it, since there is no prior phase evidence yet to check.

## Transition Rules

- Preflight is read-only and checks policy, repository state, source identity, active work items, and runtime availability of every required Jira, GitHub, and Figma tool.
- Source drift always suspends the current stage into the Source reconciliation interrupt before another mutating action.
- Local QA review's quality gate of `FAIL` re-enters Implementation (same stage, same skill, `lifecycle.attempt` incremented) rather than a separate remediation phase; it does not skip re-review, since Implementation's success transition always returns to Local QA review. `CONCERNS` follows Local QA review's own default checkpoint. `PASS` proceeds through `fiji-finalize-work-item`'s reconciliation to the (unverified) Local QA review checkpoint.
- `fiji-quality-review` and `fiji-finalize-work-item` run back-to-back inside the Local QA review stage; only one checkpoint is presented after both return, not one per skill.
- Push and remote reviews must request GitHub review before it can be suspended into the Review remediation interrupt; a review with no findings proceeds without triggering the interrupt.
- Inside Push and remote reviews, `fiji-deliver-change` still owns its own internal delivery → Jira context handoff → cleanup → ready sequence exactly as before: Jira context handoff requires final implementation or review-remediation evidence plus the original issue identity and results in either a verified handoff comment or an explicit recorded no-handoff-needed decision — posted when there is significant deferred work or notable implementation rationale worth preserving before the work item is deleted, never merely because the story completed; cleanup requires that decision to be recorded before it may delete the work item; the final Ready checkpoint uses post-cleanup checks, approvals, threads, branch state, and reviewer evidence. These remain internal subphases of one stage, not separate top-level lifecycle phases — `lifecycle.phase` stays `delivery` throughout. FIJI marks the pull request ready but never writes Jira status here; the observed Jira status is informational evidence only.
- Any missing or contradictory required evidence transitions to `blocked`, not success.

## Capability Preflight

Before the first mutation, probe the required Jira (Atlassian MCP), GitHub, and Figma tool surface with a harmless read against known repository or issue identity; mutation capability is checked by tool availability and schema discovery, never by performing a test mutation.

Preflight records available tool names and probe results under `evidence.tool_availability`. A missing or ambiguous required tool blocks the phases that depend on it. FIJI must not substitute a broader wildcard tool or silently skip a required verification operation.
