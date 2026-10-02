# After a User Decision

Read this when the invocation passes the user's answer to a `clarification-required` finding from an earlier blocked pass, or follows the approved `review-remediation` checkpoint.

- When the invocation passes the user's answer to a `clarification-required` finding from an earlier blocked pass, apply that answer to the finding through steps 1–6, rereading the pull request and branch state first.
- When that answer, or a decision passed with the approved `review-remediation` checkpoint, would change an acceptance criterion or asks for work beyond fixing the open findings, apply none of it: return `outcome: blocked` naming the scope change under `risks`, so the orchestrator routes it through Plan or Implementation.
- After the approved `review-remediation` checkpoint, while `lifecycle.checkpoint` still names it: your first work-item commit adds the Change Log entry `Approved: review-remediation — <decision>` with the user's decision verbatim and sets `lifecycle.checkpoint: null`; then apply the user's decision to the open findings through steps 1–6.
- In Review remediation, when the work item holds a `Jira handoff draft`, that same first work-item commit marks it `Stale — superseded by review remediation` and, when `lifecycle.checkpoint` is `jira-handoff`, sets it to `null`.
