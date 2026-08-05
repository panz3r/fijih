# FIJI Provider Policy

## Work Tracking

| Setting | Value |
|---|---|
| Provider | `local` |
| Project key | None |
| Work started status | None |
| In review status | None |

## Code Host

| Setting | Value |
|---|---|
| Provider | `git` |
| Default branch | `main` |

## Jira Mutation Allowlist

| FIJI operation | Allowed mutation |
|---|---|
| Assign work item | Assignee only |
| Transition work started | Configured status only |
| Archive work item | Marked comment on original issue only |
| Transition in review | Configured status only |

## Jira Archival Comment

Marker: `FIJI-ARCHIVE:<work-item-id>:<workflow-version>`

The comment includes implementation outcome, validation, durable links, follow-ups, leftovers, residual risks, and remaining operational or documentation work. Empty categories state `None identified`.
