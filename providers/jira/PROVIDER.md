# Jira Provider Contract

## Required Capabilities

- Read the original issue and its revision-relevant product fields.
- Resolve the current user and assign the issue.
- List valid transitions and apply one policy-mapped transition.
- Search issue comments for an exact FIJI archive marker.
- Create, read, and when supported edit a marked archival comment.

Preflight resolves each semantic capability to an available runtime tool and harmlessly probes issue reads before enabling Jira phases. Missing comment search/read capability blocks archival even when comment creation is available.

## Narrow Operations

| FIJI operation | Allowed Jira mutation |
|---|---|
| `assign-work-item` | Assignee only on the original issue |
| `transition-work-started` | Policy-mapped work-started transition only |
| `archive-work-item-comment` | One marked comment on the original issue |
| `transition-in-review` | Policy-mapped in-review transition only |

Product-intent fields may change only during explicit Source reconciliation. Generic issue updates are forbidden in other phases.

## Verification

Read the issue after every mutation. A transition verifies by status identity. Archival verifies by original issue key, durable comment ID, exact `FIJI-ARCHIVE:<work-item-id>:<workflow-version>` marker, and required sections. Ambiguous responses are not success; search by marker before retrying.
