---
name: fiji-draft-work-item
description: Create an execution-ready, committed FIJIₕ work item from a Jira issue. Use during the FIJIₕ Plan stage.
---
# Draft FIJIₕ Work Item

## Inputs

- Jira issue key.
- The project's `AGENTS.md` and applicable `.github/instructions/*.instructions.md` (or equivalent root instructions).
- `_plans/fiji-work-items/` destination.

## Procedure

1. Read the full Jira issue and record its revision. Assign it to the current user unless it already is.
2. Inspect only the project context needed to identify controlling code, conventions, tests, dependencies, and design constraints.
3. Create the branch per the project's branching convention in `AGENTS.md`/instructions, from the tip of `artifacts.base_branch` when set (see Multiple Work Items per Jira Issue), otherwise from the default branch.
4. Populate every required work-item section from the installed template.
5. Make acceptance criteria measurable and map each task to one or more criteria. Tag a criterion that only CI can measure (job timings, shard balance, coverage merged across shards) `(verify: ci)` and name the workflow or job that measures it; ask rather than guess when unsure.
6. Include required happy, unhappy, integration, migration, design, and release work per the project's testing conventions.
7. If the issue references a Figma URL, read its design context, screenshots, and metadata, and incorporate relevant requirements without copying unrelated design content.
8. Answer, with read-only evidence, whether delivery depends on configuration outside this repository (see External Delivery Requirements), and record the answer in Operational Requirements.
9. Mark unresolved scope explicitly; never invent product decisions.
10. Commit the draft work item and return its path and commit SHA.

Do not implement source code, approve the draft checkpoint, or push unless the invocation grants `may_push: true`.

## External Delivery Requirements

Delivery can depend on configuration this repository does not contain: required status checks, repository or organization rulesets, branch protection, merge-queue settings, environments, secrets, deploy configuration, or other repositories. Record each dependency in Operational Requirements as:

`- <requirement> — where: <location>; evidence: <read-only call and result>; owner: <who can change it>`

Keep the section's explicit "None" line only when you found no such dependency.

When the change adds, removes, or renames CI check contexts, also:

1. Read the repository rulesets and branch protection for the target branch.
2. Query `isRequired(pullRequestNumber: <N>)` on the check runs of a recently merged pull request. It reveals contexts required by rules the token cannot read, such as organization-level rulesets.
3. Compare the two, and record the exact contexts to add or remove and who can change them.

Use the GitHub MCP tools recorded at Preflight for these reads; use read-only `gh api` calls only when the project's `AGENTS.md`/instructions allow the `gh` CLI. A read you cannot perform makes that entry `evidence: unverified (<reason>)` and a named risk. Never state an unverified requirement as fact.

## Multiple Work Items per Jira Issue

One Jira issue can need several work items, e.g. a frontend pull request and a stacked backend pull request. The first work item uses the Jira key as its `id`. Each later one, drafted when an item for the same `source.key` is already active or has already posted its `FIJI-CONTEXT` comment:

- uses `id: <KEY>-<suffix>` with a short lowercase kebab-case suffix (e.g. `PROJ-123-backend`), path `_plans/fiji-work-items/<id>.md`, and the same `source.key: <KEY>`;
- gets its own handoff marker automatically, since the marker is built from the work-item id;
- sets `artifacts.base_branch` to the earlier item's branch when its pull request stacks on that one's, or `null` when it targets the default branch.

Ask the user for the suffix and whether the item stacks; never guess either.

## Result

Return `fiji/phase-result/v1` with phase `plan`, transition `plan-complete`, changed work-item path, commit SHA, validations performed, risks, and next recommended phase `implementation` only after Plan approval.

Before returning, run `{project-root}/.agents/skills/fiji-orchestrate-development/scripts/validate-phase-result` on the final result and include it as the passing `phase-result-schema` validation. Example:

```json
{
  "schema": "fiji/phase-result/v1",
  "phase": "plan",
  "outcome": "success",
  "transition": "plan-complete",
  "summary": "Drafted work item PROJ-123 on branch proj-123-export-csv.",
  "artifacts": {
    "changed_files": ["_plans/fiji-work-items/PROJ-123.md"],
    "commits": ["3f9c2a1"]
  },
  "validations": [
    { "name": "phase-result-schema", "outcome": "passed" }
  ],
  "risks": ["AC 3 depends on an unresolved product decision."],
  "evidence": {
    "work_item_path": "_plans/fiji-work-items/PROJ-123.md",
    "branch": "proj-123-export-csv",
    "source_revision": "2026-09-20T10:00:00.000+0000"
  },
  "next_recommended_phase": "implementation"
}
```
