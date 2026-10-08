---
name: fiji-help
description: Explains where a FIJIₕ work item stands in its lifecycle and recommends the next command, read only. Use when asking 'where is PROJ-123', 'what's next for my FIJIₕ work item', or why a FIJIₕ run is stuck.
---
# FIJIₕ Help

Read only: files, git, Jira, GitHub, Figma, and workflow state stay unchanged. Inspect files with read and search tools; for terminal commands, use only those that the role statement of [fiji-orchestrate-development]({project-root}/.agents/skills/fiji-orchestrate-development/SKILL.md) allows. Changes to a work item happen only through `/fiji-orchestrate-development <ID>`, so end with the command that carries out the recommendation. For APM deployment, managed-artifact, or MCP ownership problems, recommend `/fiji-diagnostic` instead of diagnosing them here. To write, refine, or readiness-check a Jira issue before its first run, recommend `/fiji-prepare-jira-issue <Jira ID>`. For a run blocked on a missing project convention (such as the owning team or its QA Engineer), or to install or upgrade FIJIₕ, recommend `/fiji-setup-project`.

Follow [resume.md]({project-root}/.agents/skills/fiji-orchestrate-development/references/resume.md) and [lifecycle.md]({project-root}/.agents/skills/fiji-orchestrate-development/references/lifecycle.md):

1. Locate work items per resume.md steps 1-3; when several match, or none is named and several are active, list them grouped by `source.key` and ask the user to select one.
2. When no work item matches, report whether verified cleanup evidence exists (resume.md step 4). Without it, check branch history for a committed copy of the named item (resume.md step 5): report one as a **Problem** (unexpectedly missing; the orchestrator restores it), otherwise report that none exists yet. Either way, recommend `/fiji-orchestrate-development <Jira ID>`.
3. Read the project's `AGENTS.md`/applicable instructions and report the locked FIJIₕ version from `apm.lock.yaml` under **Stage** (a missing lock, or a lock that disagrees with `apm.yml` on FIJIₕ, goes to `/fiji-diagnostic`). A work item whose `schema` is not `fiji/work-item/v1`, or whose `workflow` differs from the `workflow` value in `{project-root}/.agents/skills/fiji-orchestrate-development/assets/templates/work-item.md`, is a **Problem**: report it with its evidence and route it as contradictory state (Resume Routing's last row), not to `/fiji-diagnostic`.
4. Validate the work item's fields and its latest phase evidence against durable state per resume.md steps 6-7.
5. Identify source drift, missing prerequisites (a tool or push access that Capability Preflight in lifecycle.md requires), the pending checkpoint (`lifecycle.checkpoint`, approval per Checkpoint Approval in resume.md), an active interrupt, or contradictory state.
6. Recommend the single action that resume.md's Resume Routing gives for the observed state.

## Output

- **Work item**: its path and `source.key`, or none plus the cleanup-evidence and committed-copy findings.
- **Stage**: the locked FIJIₕ version, `lifecycle.phase`, `lifecycle.transition`, and the pending checkpoint (`lifecycle.checkpoint`) or the active interrupt.
- **Problems**: each with its evidence, marked observed, or unknown when it cannot be verified read only, naming what would confirm it.
- **Recommendation**: the single next action and the command that performs it; when routing blocks or waits (Block, pending human reviewers), name the evidence or user action that unblocks it, then the command to run afterwards.
