# Full Story Lifecycle

| Phase | Owning agent | Success transition | Default checkpoint |
|---|---|---|---|
| Preflight | FIJI Orchestrator | `preflight-complete` | Automatic unless blocked |
| Source reconciliation | FIJI Work Item Author | `source-reconciled` | On risk |
| Draft | FIJI Work Item Author | `draft-complete` | Required approval |
| Implementation | FIJI Developer | `implementation-complete` | Required approval |
| Quality review | FIJI Quality Advisor | `quality-reviewed` | Required approval |
| Targeted remediation | FIJI Developer | `remediation-complete` | On risk |
| Finalization | FIJI Developer | `finalization-complete` | Automatic |
| Delivery | FIJI Delivery Manager | `delivery-complete` | Automatic |
| Review remediation | FIJI Reviewer | `review-remediation-complete` | On risk |
| Jira archival | FIJI Delivery Manager | `jira-archived` | Automatic when Jira is configured; skipped for local tracking |
| Work-item cleanup | FIJI Delivery Manager | `work-item-cleaned` | Automatic |
| Ready transition | FIJI Delivery Manager | `ready` | Required approval |

## Transition Rules

- Preflight is read-only and checks policy, repository state, source identity, active work items, and runtime availability of every provider read and mutation operation required by the selected path.
- Source drift always enters Source reconciliation before another mutating phase.
- A quality gate of `FAIL` enters Targeted remediation. `CONCERNS` follows workflow policy. `PASS` may proceed to Finalization after approval.
- Targeted remediation returns to Quality review; it does not skip re-review.
- GitHub delivery must request review before Review remediation. Git delivery skips pull-request and review-remediation phases.
- Jira archival is required only for Jira-backed work and requires final implementation or review-remediation evidence plus the original issue identity. Local tracking skips Jira archival.
- Cleanup requires a verified Jira archive comment ID and exact archive marker for Jira-backed work; local work requires finalized durable git evidence instead.
- GitHub Ready transition uses post-cleanup checks, approvals, threads, branch state, and reviewer evidence. Git Ready transition uses post-cleanup branch, commit, worktree, and configured remote evidence.
- Any missing or contradictory required evidence transitions to `blocked`, not success.

## Provider Graph Selection

| Work tracking | Code host | Conditional path |
|---|---|---|
| Jira | GitHub | Full lifecycle including Jira archival and PR review remediation |
| Jira | Git | Skip PR review remediation; retain Jira archival |
| Local | GitHub | Skip Jira mutations and archival; retain PR review remediation |
| Local | Git | Skip Jira and PR-specific phases; retain committed work item, cleanup, and Ready verification |

## Provider Capability Preflight

For each configured provider, resolve the required semantic operations from its installed contract and probe the runtime tool surface before the first mutation. A probe may invoke only a harmless read against known repository or issue identity; mutation capability is checked by tool availability and schema discovery, never by performing a test mutation.

Preflight records a capability map under `evidence.provider_capabilities`, including provider, semantic operation, resolved runtime tool, availability, and probe result. Missing or ambiguous required operations block only paths that require that provider. FIJI must not substitute a broader wildcard tool or silently skip a required verification operation.
