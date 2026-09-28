---
name: fiji-help
description: Inspect FIJIₕ project policy and active work-item state to explain the current lifecycle position and recommend the next valid action.
---
# FIJIₕ Help

Read-only procedure:

1. Locate active work items under `_plans/fiji-work-items/`.
2. Read the project's `AGENTS.md`/applicable instructions and the locked FIJIₕ package identity.
3. Validate the selected work item's lifecycle fields and durable evidence.
4. Identify source drift, missing prerequisites, pending checkpoints, or contradictory state.
5. Recommend one next valid phase, checkpoint decision, or recovery action.

Do not mutate files, git, Jira, GitHub, or workflow state. When multiple active work items exist and none was specified, list them grouped by `source.key` (sibling work items share one Jira issue) and ask the user to select one.
