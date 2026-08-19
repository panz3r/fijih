# Full Story Lifecycle

| Phase | Owning skill | Success transition | Default checkpoint |
|---|---|---|---|
| Preflight | `fiji-orchestrate-development` | `preflight-complete` | Automatic unless blocked |
| Source reconciliation | `fiji-reconcile-source` | `source-reconciled` | On risk |
| Draft | `fiji-draft-work-item` | `draft-complete` | Required approval |
| Implementation | `fiji-implement-work-item` | `implementation-complete` | Required approval |
| Quality review | `fiji-quality-review` | `quality-reviewed` | Required approval |
| Targeted remediation | `fiji-implement-work-item` | `remediation-complete` | On risk |
| Finalization | `fiji-finalize-work-item` | `finalization-complete` | Automatic |
| Delivery | `fiji-deliver-change` | `delivery-complete` | Automatic |
| Review remediation | `fiji-address-pr-review` | `review-remediation-complete` | On risk |
| Jira archival | `fiji-deliver-change` | `jira-archived` | Automatic |
| Work-item cleanup | `fiji-deliver-change` | `work-item-cleaned` | Automatic |
| Ready transition | `fiji-deliver-change` | `ready` | Required approval |

## Transition Rules

- Preflight is read-only and checks policy, repository state, source identity, active work items, and runtime availability of every required Jira, GitHub, and Figma tool.
- Source drift always enters Source reconciliation before another mutating phase.
- A quality gate of `FAIL` enters Targeted remediation. `CONCERNS` follows the Quality review row's default checkpoint above. `PASS` may proceed to Finalization after approval.
- Targeted remediation returns to Quality review; it does not skip re-review.
- Delivery must request GitHub review before Review remediation.
- Jira archival requires final implementation or review-remediation evidence plus the original issue identity; it results in either a verified archive comment or an explicit recorded decision that no comment is needed because nothing significant is deferred.
- Cleanup requires the Jira archival decision to be recorded: either a verified Jira archive comment ID and exact archive marker, or an explicit no-archival-needed rationale in the Change Log.
- Ready transition uses post-cleanup checks, approvals, threads, branch state, and reviewer evidence. FIJI marks the pull request ready but never writes Jira status here; the observed Jira status is informational evidence only.
- Any missing or contradictory required evidence transitions to `blocked`, not success.

## Capability Preflight

Before the first mutation, probe the required Jira (Atlassian MCP), GitHub, and Figma tool surface with a harmless read against known repository or issue identity; mutation capability is checked by tool availability and schema discovery, never by performing a test mutation.

Preflight records available tool names and probe results under `evidence.tool_availability`. A missing or ambiguous required tool blocks the phases that depend on it. FIJI must not substitute a broader wildcard tool or silently skip a required verification operation.
