# Default Issue Sections

Use these only when the target project has no usable sibling of the issue type (Project Conventions in SKILL.md). When siblings of another type show a heading level, use it; otherwise use the levels below. Omit an optional section that has nothing to say, and keep the Readiness Rules in SKILL.md on top of this shape.

## Story

Summary: `[<Area>] <imperative outcome>` when the project uses area prefixes, otherwise the imperative outcome alone.

```markdown
## User story
As a <role>, I want <capability>, so that <benefit>.

## Context
Current behaviour, why now, and the pages, steps, or states involved.

## Decisions
Each product decision with its source: the user, the issue, or a comment (author and date).

## Acceptance criteria
1. <observable, testable outcome>

## Notes
Files likely to change, per-environment rollout, Figma frame URLs, external dependencies and owners, open questions.
```

## Bug or Task

Summary: for a bug, a symptom-and-consequence sentence ("Columns are read by position, so a reordered sheet imports into the wrong fields"); for a task, an imperative.

```markdown
## Problem
What happens, where (page, step, or state), and who it affects.

## Evidence
Dated observations with run or log links. Secrets and personal data by name or location only: "values are not reproduced here".

## Cause
Title it Root cause once confirmed in the code; otherwise mark it suspected.

## Proposed fix

## Acceptance criteria
1. <observable, testable outcome>

## Out of scope

## Where to look
Verified file paths, symbols, and workflows.
```

Optional bug or task sections: `## Blocked on` (external dependency and its owner), `## Accepted debt`, `## Optional follow-up`, `## Open questions`.
