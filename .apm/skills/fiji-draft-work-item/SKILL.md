---
name: fiji-draft-work-item
description: Create an execution-ready, committed FIJI work item from a Jira issue. Use during the FIJI Draft phase.
---
# Draft FIJI Work Item

## Inputs

- Jira issue key.
- The project's `AGENTS.md` and applicable `.github/instructions/*.instructions.md` (or equivalent root instructions).
- `_plans/fiji-work-items/` destination.

## Procedure

1. Read the full Jira issue, record its revision, and assign it to the current user.
2. Inspect only the project context needed to identify controlling code, conventions, tests, dependencies, and design constraints.
3. Create the branch per the project's branching convention in `AGENTS.md`/instructions.
4. Populate every required work-item section from the installed template.
5. Make acceptance criteria measurable and map each task to one or more criteria.
6. Include required happy, unhappy, integration, migration, design, and release work per the project's testing conventions.
7. If the issue references a Figma URL, read its design context, screenshots, and metadata, and incorporate relevant requirements without copying unrelated design content.
8. Mark unresolved scope explicitly; never invent product decisions.
9. Commit the draft work item and return its path and commit SHA.

Do not implement source code or approve the draft checkpoint.

## Result

Return `fiji/phase-result/v1` with phase `draft`, changed work-item path, commit SHA, validations performed, risks, and next recommended phase `implementation` only after draft approval.
