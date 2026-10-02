# Legacy Work Items

Read this when a work item has no `lifecycle.transition` (it was created before the field existed).

Infer the transition for routing from fields those items already have:

- C `plan-approval` → `plan-complete`
- C `implementation-approval` → `implementation-complete`
- C `local-qa-review` → `qa-reviewed`
- C `ready-for-review` → `ready-for-review`
- C `jira-handoff` → `handoff-drafted`
- phase `qa-review` with C `null` and `quality.gate` other than `pending` → `quality-gate-recorded`
- phase `remote-review` with C `null` → `handoff-recorded` when `artifacts.jira_context_comment_id` is set or the Change Log records a no-handoff-needed decision, otherwise `review-requested`
- anything else → `null`

The orchestrator stays read-only: the next phase's result commit writes the real value. When the inferred value contradicts other durable state, route as contradictory state.
