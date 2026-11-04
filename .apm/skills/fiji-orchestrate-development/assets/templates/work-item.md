---
schema: fiji/work-item/v1
id: WORK-ITEM-ID
workflow: fiji/orchestrate-development/v1
source:
  provider: jira
  key: WORK-ITEM-ID
  revision: initial
lifecycle:
  status: draft
  phase: plan
  checkpoint: plan-approval
  transition: null
  attempt: 1
quality:
  gate: pending
artifacts:
  branch: work-item-id-short-description
  base_branch: null
  pull_request: null
  jira_context_comment_id: null
---

# Work Item WORK-ITEM-ID: Title

## Story

As a user,
I want a capability,
so that I receive value.

## Product Context

## Acceptance Criteria

1. Define measurable behavior.
2. (verify: ci) Define behavior only CI can measure — measured by <workflow/job>.

## Tasks and Subtasks

- [ ] Implement the first task (AC: 1)

## Engineering Context

## Testing Strategy

## Operational Requirements

None — this change needs no configuration outside the repository added, changed, or newly relied on.

## File List

## Implementation Record

## Validation Evidence

## Quality Gate

## Review Record

## Change Log
