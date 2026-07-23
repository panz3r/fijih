# FIJI Workflow Policy

## Checkpoint Policy

| Transition | Policy |
|---|---|
| Preflight | `automatic` |
| Source reconciliation | `on-risk` |
| Draft approval | `required` |
| Implementation approval | `required` |
| Quality gate | `required` |
| Finalization | `automatic` |
| Delivery | `automatic` |
| Review remediation | `on-risk` |
| Mark ready | `required` |

## Retry Limits

| Operation | Maximum retries |
|---|---|
| Phase-agent invocation failure | 1 |
| Quality fix and re-review rounds | 2 |

## Optional Phases

List disabled optional phases here. FIJI safety phases, Jira archival for Jira-backed work, cleanup, and required checkpoints cannot be disabled.
