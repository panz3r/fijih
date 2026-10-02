---
name: fiji-draft-work-item
description: Drafts and commits an execution-ready FIJIₕ work item from a Jira issue. Use during the FIJIₕ Plan stage, when dispatched by fiji-orchestrate-development to plan a Jira story.
---
# Draft FIJIₕ Work Item

## Inputs

- Jira issue key.
- The project's `AGENTS.md` and applicable `.github/instructions/*.instructions.md` (or equivalent root instructions).
- Template `{project-root}/.agents/skills/fiji-orchestrate-development/assets/templates/work-item.md` and destination `_plans/fiji-work-items/`.
- Invocation-supplied: `may_push`; the Preflight tool availability (Jira, GitHub including the read surface for rulesets, branch protection, and `isRequired`, and Figma when the issue references a Figma URL); the active work items, used to detect an earlier item for the same Jira issue; the user's description of a media-only issue or of media that cannot be viewed, when the orchestrator obtained one; the user's answers to an earlier Plan block's blocking decisions, verbatim.

## Procedure

When the invocation carries a `plan-approval` request for changes or a checkpoint-verification repair, this is a targeted repair, not a new item: check out `artifacts.branch`, edit the existing work item to apply the request, add a Change Log entry quoting it, keep `lifecycle.checkpoint: plan-approval` and `lifecycle.transition: plan-complete`, commit, and return the same result. The item under repair is never an earlier item.

When the invocation carries a scope change (the user's words verbatim, the question or checkpoint they answer, and the branch tip the user saw it at), this is a Plan amendment of the existing, approved work item: check out `artifacts.branch` and change only what the scope change needs. Add, rewrite, or remove the affected acceptance criteria under steps 5 and 9: delete a removed criterion, keep every remaining criterion's number, never reuse a number, and number new ones after the highest ever used. Append unchecked tasks for the work the change needs, each mapped to its criteria, including undoing work that a removed or changed criterion no longer wants (a task that undoes a removed criterion's work references the `Scope change:` entry instead), and leave completed tasks as they are. Confirm step 3's blocking decisions for each added or changed `(verify: ci)` criterion, and return the blocked result when one is missing. Add the Change Log entry `Scope change: <the user's words> — <the question or checkpoint> at <branch tip>`. Keep `lifecycle.status`, `lifecycle.phase`, and `lifecycle.attempt` as they are, set `lifecycle.checkpoint: plan-approval` and `lifecycle.transition: plan-complete`, commit, and return the Plan result. A `plan-approval` request for changes after that is a targeted repair of the amendment.

1. Read the full Jira issue, including its comments. When a Jira attachment or a file the user supplies holds personal data (for example a real CV), refer to it by its local path, describe its shape, and use invented values in the work item; quote real values only when the user asks you to. Assign the issue to the current user unless it already is, then record the issue's last-updated timestamp, read after that assignment, as frontmatter `source.revision`. When the description has no text (only embedded images), the issue carries only attachments, or its media cannot be viewed and the text alone does not say which page, step, or state is affected, list those media and attachment names in Product Context, quote the user's description the invocation passes verbatim in Product Context as a product source and plan from it, and when it passes none, record a question for the user under `risks`, such as "Describe the symptom shown in the attached media".
2. Inspect only the project context needed to identify controlling code, conventions, tests, dependencies, and design constraints.
3. Before creating the branch or writing any file, confirm every blocking decision is known (from the Jira issue, project instructions, or the user's answer the invocation passes): for a later work item, its suffix and whether it stacks (see Multiple Work Items per Jira Issue); for each criterion only CI can measure, the workflow or job that measures it and that it runs on pull requests for this branch, or, when a task in this work item adds or changes that job, the task and the pull-request trigger it will have. If any is missing, return the blocked result (see Result). Then create and check out the branch per the project's branching convention in `AGENTS.md`/instructions, from the tip of `artifacts.base_branch` when set, otherwise from the default branch.
4. Create `_plans/fiji-work-items/<id>.md` from the template. Set frontmatter `id`, `source.key`, `source.revision`, `artifacts.branch`, `artifacts.base_branch`, and `lifecycle` (`status: draft`, `phase: plan`); keep the other template values. Fill Story, Product Context, Acceptance Criteria, Tasks and Subtasks, Engineering Context, Testing Strategy, and Operational Requirements; later phases own File List through Review Record.
5. Make acceptance criteria measurable and map each task to one or more criteria. Tag a criterion that only CI can measure (job timings, shard balance, coverage merged across shards) `(verify: ci)` and name the workflow or job confirmed in step 3.
6. Include required happy, unhappy, integration, migration, design, and release work per the project's testing conventions. Every manual, live-app, or end-to-end check in Testing Strategy is also a task mapped to one or more criteria, so Implementation cannot finish without it; a check that only CI can run instead measures a `(verify: ci)` criterion (step 5) and is not a task.
7. If the issue references a Figma URL, read its design context, screenshots, and metadata, and incorporate relevant requirements without copying unrelated design content.
8. Answer, with read-only evidence, whether delivery depends on configuration outside this repository (see External Delivery Requirements), and record the answer in Operational Requirements.
9. Record unresolved scope and open product decisions in the work item and under `risks`, taking product decisions only from the issue or the user. Before returning, check that every product decision you record agrees with the acceptance criteria, and resolve or ask about any conflict.
10. Set `lifecycle.checkpoint: plan-approval` and `lifecycle.transition: plan-complete`, commit the draft work item, and return its path and commit SHA.

Change only the work-item file and its commit, the work-item branch, and the Jira issue's assignee; source code belongs to `fiji-implement-work-item`. Leave Plan approval to the user at the `plan-approval` checkpoint. Keep commits local unless the invocation grants `may_push: true`.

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

One Jira issue can need several work items, e.g. a frontend pull request and a stacked backend pull request. The first work item uses the Jira key as its `id`. An earlier item exists when the invocation's active work items include one with this `source.key`, or a Jira comment on the issue contains `FIJI-CONTEXT:<KEY>` (marker format `FIJI-CONTEXT:<work-item-id>:<workflow-version>`, where `<workflow-version>` is the work item's `workflow` value). Each later one:

- uses `id: <KEY>-<suffix>` with a short lowercase kebab-case suffix (e.g. `PROJ-123-backend`), path `_plans/fiji-work-items/<id>.md`, and the same `source.key: <KEY>`;
- gets its own handoff marker automatically, since the marker is built from the work-item id;
- sets `artifacts.base_branch` to the earlier item's branch when its pull request stacks on that one's, or `null` when it targets the default branch.

Take the suffix and stacking decision from the invocation or the Jira issue; when either is missing, block per step 3.

## Result

Return `fiji/phase-result/v1` with phase `plan`, transition `plan-complete`, the work-item path under `artifacts.changed_files` and `evidence.work_item_path`, the commit SHA, the branch and `source_revision` under `evidence`, validations performed, risks, and `next_recommended_phase: implementation`; the orchestrator holds it at the Plan approval checkpoint.

When you cannot finish, return `outcome: blocked` with `transition` set to the invocation's expected blocked transition (or `null`), `next_recommended_phase: null`, the blocking condition in `summary` and `risks`, and every commit already made under `artifacts.commits`. You cannot ask the user directly: put any question the user must answer in `risks`. Blocked results never write `lifecycle.transition`.

Before returning, write the final result to a new file outside the project worktree (so the worktree stays clean), such as one under the system temporary directory, run `{project-root}/.agents/skills/fiji-orchestrate-development/scripts/validate-phase-result --file <path>` on it, and include that run as the passing `phase-result-schema` validation. Validate the exact JSON you return, as your last step: add every field the invocation asks for first, and make no edits after the validation passes. End your reply with that JSON, then the line `Result file: <path>`. Example:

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
