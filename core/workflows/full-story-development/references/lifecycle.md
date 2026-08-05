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
| Jira archival | FIJI Delivery Manager | `jira-archived` | Automatic |
| Work-item cleanup | FIJI Delivery Manager | `work-item-cleaned` | Automatic |
| Ready transition | FIJI Delivery Manager | `ready` | Required approval |

## Transition Rules

- Preflight is read-only and checks policy, repository state, source identity, active work items, and runtime availability of every required Jira, GitHub, and Figma tool.
- Source drift always enters Source reconciliation before another mutating phase.
- A quality gate of `FAIL` enters Targeted remediation. `CONCERNS` follows the Quality review row's default checkpoint above. `PASS` may proceed to Finalization after approval.
- Targeted remediation returns to Quality review; it does not skip re-review.
- Delivery must request GitHub review before Review remediation.
- Jira archival requires final implementation or review-remediation evidence plus the original issue identity.
- Cleanup requires a verified Jira archive comment ID and exact archive marker.
- Ready transition uses post-cleanup checks, approvals, threads, branch state, and reviewer evidence.
- Any missing or contradictory required evidence transitions to `blocked`, not success.

## Capability Preflight

Before the first mutation, probe the required Jira (Atlassian MCP), GitHub, and Figma tool surface with a harmless read against known repository or issue identity; mutation capability is checked by tool availability and schema discovery, never by performing a test mutation.

Preflight records available tool names and probe results under `evidence.tool_availability`. A missing or ambiguous required tool blocks the phases that depend on it. FIJI must not substitute a broader wildcard tool or silently skip a required verification operation.
