# Approved Scope Change

Read this before your first work-item commit when the invocation carries an approved scope change: the user's words verbatim, the question or checkpoint they answer, the branch tip they saw, and the new wording of each criterion it adds, changes, or removes. The user's answer is the approval; no `plan-approval` follows.

1. Check this first, before any commit (a resumed run whose `Scope change:` entry already exists skips this check and follows step 2's last bullet): when the change adds a `(verify: ci)` criterion; changes an existing `(verify: ci)` criterion other than by relaxing it to wording its latest Validation Evidence line already meets; needs a kind of check Testing Strategy does not already plan (paid, live, or external runs included); or changes Operational Requirements, apply none of it and make no commit: return `outcome: blocked` naming the change under `risks`, so the orchestrator routes it through a Plan amendment.
2. In your first work-item commit:
   - Apply the stated wording to Acceptance Criteria exactly, adding nothing the invocation does not state: rewrite each changed criterion, delete each removed one, keep every remaining criterion's number, and never reuse a number. Number a new criterion after the highest number the work item has ever used, read from its git history (`git log -p -- <work-item path>`) and completed tasks' `(AC: N)` references.
   - Append unchecked tasks for the work the change needs, each mapped to its criteria and referencing the `Scope change:` entry, including undoing work that a removed or changed criterion no longer wants. Leave completed tasks as they are. A change that needs no new work adds no task.
   - Drop the Validation Evidence line of each removed criterion.
   - Add the Change Log entries `Scope change: <the user's words> — <the question or checkpoint> at <branch tip>` and `Approved: scope change — <the answer>`. They are this invocation's request entry, so a targeted repair adds no other.
   - On a resumed run where that `Scope change:` entry already exists, apply nothing again: work its unchecked tasks.
3. Work the new tasks, then re-measure every criterion the change added or changed and record its Validation Evidence line, except one relaxed to wording its latest Validation Evidence line already meets, which keeps that line.
