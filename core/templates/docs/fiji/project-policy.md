# FIJI Project Policy

## Repository

| Setting | Value |
|---|---|
| Default branch | `main` |
| Work-item directory | `_plans/fiji-work-items` |
| Commit convention | Conventional Commits |

## Validation

| Validation | Command | Required |
|---|---|---|
| Lint | Project-defined | Yes |
| Type check | Project-defined | Yes |
| Unit tests | Project-defined | Yes |

## Delivery

| Setting | Value |
|---|---|
| Draft pull requests | Yes |
| Change-intent command | None |
| Reviewer source | Project-defined |

## Jira

| Setting | Value |
|---|---|
| Project key | Project-defined |
| Work-started status | Project-defined |
| In-review status | Project-defined |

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

## Story Requirements

Document project-specific testing, design, migration, and release requirements here. Reference existing project instructions instead of duplicating them.
