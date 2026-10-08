# After a User Decision

Read this when the invocation passes the user's answer to a `clarification-required` finding from an earlier blocked pass, or follows the user's decision at the `review-remediation` checkpoint (an approval or any other decision).

- Check this first, before any commit: when that answer, or a decision passed at the `review-remediation` checkpoint, would change an acceptance criterion or asks for work beyond fixing the open findings, apply none of it and make no commit (no `Approved:` entry, no checkpoint change, no stale mark on a `Jira handoff draft`): return `outcome: blocked` naming the scope change under `risks`, so the orchestrator routes it through Plan or Implementation.
- When the invocation passes the user's answer to a `clarification-required` finding from an earlier blocked pass, apply that answer to the finding through steps 1–6, rereading the pull request and branch state first.
- After the user's decision at the `review-remediation` checkpoint, while `lifecycle.checkpoint` still names it: your first work-item commit adds the Change Log entry `Approved: review-remediation — <decision>` with the user's decision verbatim and sets `lifecycle.checkpoint: null`; then apply the user's decision to the open findings through steps 1–6.
