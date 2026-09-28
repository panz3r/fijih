---
name: fiji-help
description: Explains where a FIJIₕ work item stands in its lifecycle and recommends the next command, read only. Use when asking 'where is PROJ-123', 'what's next for my FIJIₕ work item', or why a FIJIₕ run is stuck.
---
# FIJIₕ Help

Read only: files, git, Jira, GitHub, Figma, and workflow state stay unchanged. Changes happen only through `/fiji-orchestrate-development <ID>`, so end with the command that carries out the recommendation. For APM deployment, managed-artifact, or MCP ownership problems, recommend `/fiji-diagnostic` instead of diagnosing them here.

Follow [resume.md]({project-root}/.agents/skills/fiji-orchestrate-development/references/resume.md) and [lifecycle.md]({project-root}/.agents/skills/fiji-orchestrate-development/references/lifecycle.md):

1. Locate work items under `_plans/fiji-work-items/`. When multiple active work items exist and none was specified, list them grouped by `source.key` (sibling work items share one Jira issue) and ask the user to select one.
2. When no work item matches, report whether verified cleanup evidence exists (resume.md step 4). Without it, recommend `/fiji-orchestrate-development <Jira ID>`.
3. Read the project's `AGENTS.md`/applicable instructions and the locked FIJIₕ version from `apm.lock.yaml` (report it; version problems go to `/fiji-diagnostic`). The work item's `workflow` must equal the `workflow` value in `{project-root}/.agents/skills/fiji-orchestrate-development/assets/templates/work-item.md`.
4. Validate the work item's fields per resume.md step 6 and its latest phase evidence against durable state.
5. Identify source drift, missing prerequisites, the pending checkpoint (`lifecycle.checkpoint`, approval per Checkpoint Approval in resume.md), an active interrupt, or contradictory state.
6. Recommend the single action that resume.md's Resume Routing gives for the observed state.

## Output

- **Work item**: its path and `source.key`, or none plus the cleanup-evidence finding.
- **Stage**: `lifecycle.phase`, and the pending checkpoint (`lifecycle.checkpoint`) or the active interrupt.
- **Problems**: each with its evidence, marked observed, or unknown when it cannot be verified read only, naming what would confirm it.
- **Recommendation**: the single next action and the command that performs it.
