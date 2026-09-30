---
name: fiji-help
description: Explains where a FIJIₕ work item stands in its lifecycle and recommends the next command, read only. Use when asking 'where is PROJ-123', 'what's next for my FIJIₕ work item', or why a FIJIₕ run is stuck.
---
# FIJIₕ Help

Read only: files, git, Jira, GitHub, Figma, and workflow state stay unchanged. Changes happen only through `/fiji-orchestrate-development <ID>`, so end with the command that carries out the recommendation. For APM deployment, managed-artifact, or MCP ownership problems, recommend `/fiji-diagnostic` instead of diagnosing them here.

Follow [resume.md]({project-root}/.agents/skills/fiji-orchestrate-development/references/resume.md) and [lifecycle.md]({project-root}/.agents/skills/fiji-orchestrate-development/references/lifecycle.md):

1. Locate work items under `_plans/fiji-work-items/` per resume.md steps 1-3: when the request matches several work items (siblings share `source.key`) or names none while several are active, list them grouped by `source.key` and ask the user to select one.
2. When no work item matches, report whether verified cleanup evidence exists (resume.md step 4). Without it, recommend `/fiji-orchestrate-development <Jira ID>`.
3. Read the project's `AGENTS.md`/applicable instructions and report the locked FIJIₕ version from `apm.lock.yaml` under **Stage**. Send install problems (lock absent, or lock and `apm.yml` disagree on FIJIₕ) to `/fiji-diagnostic`. A work item whose `schema` is not `fiji/work-item/v1`, or whose `workflow` differs from the `workflow` value in `{project-root}/.agents/skills/fiji-orchestrate-development/assets/templates/work-item.md`, is a **Problem**: report it with its evidence and route it as contradictory state (Resume Routing's last row), not to `/fiji-diagnostic`.
4. Validate the work item's fields per resume.md step 6 and its latest phase evidence against durable state.
5. Identify source drift, missing prerequisites, the pending checkpoint (`lifecycle.checkpoint`, approval per Checkpoint Approval in resume.md), an active interrupt, or contradictory state.
6. Recommend the single action that resume.md's Resume Routing gives for the observed state.

## Output

- **Work item**: its path and `source.key`, or none plus the cleanup-evidence finding.
- **Stage**: the locked FIJIₕ version, `lifecycle.phase`, `lifecycle.transition`, and the pending checkpoint (`lifecycle.checkpoint`) or the active interrupt.
- **Problems**: each with its evidence, marked observed, or unknown when it cannot be verified read only, naming what would confirm it.
- **Recommendation**: the single next action and the command that performs it; when routing blocks or waits (Block, pending human reviewers), name the evidence or user action that unblocks it, then the command to run afterwards.
