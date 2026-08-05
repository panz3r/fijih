# Local Provider Contract

Use this provider when no external product tracker is configured.

- The user-supplied intent is the product source.
- The initial committed work item records `provider: local` and an explicit source revision.
- Source reconciliation compares later user-provided intent against the approved work item.
- Jira assignment, transition, and archival phases are skipped by policy.
- Work-item cleanup still requires durable git and pull-request evidence when a code host is configured.
