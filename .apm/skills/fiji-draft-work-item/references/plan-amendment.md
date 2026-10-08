# Plan Amendment

Follow this when the invocation carries a scope change: the user's words verbatim, the question or checkpoint they answer, and the branch tip the user saw it at. This amends the existing, approved work item instead of drafting a new one; the skill's entry rule (the first paragraph of its Procedure), its change limits (the paragraph after its step 10 that starts "Change only the work-item file"), and its Result section still apply.

1. Check out `artifacts.branch`. Before editing any file, confirm step 3's blocking decisions for each criterion the change adds or changes that only CI can measure, and return the blocked result when one is missing.
2. Change only what the scope change needs. Add, rewrite, or remove the affected acceptance criteria under steps 5 and 9 of the skill: delete a removed criterion, keep every remaining criterion's number, never reuse a number, and number new ones after the highest number the work item has ever used, read from its git history (`git log -p -- <work-item path>`) and completed tasks' `(AC: N)` references.
3. Append unchecked tasks for the work the change needs, each mapped to its criteria, including undoing work that a removed or changed criterion no longer wants (a task that undoes a removed criterion's work references the `Scope change:` entry instead), and leave completed tasks as they are. When the change alters what Testing Strategy plans or whether delivery depends on configuration outside this repository, apply steps 6 and 8 of the skill to the changed criteria and update Testing Strategy and Operational Requirements.
4. Add the Change Log entry `Scope change: <the user's words> — <the question or checkpoint> at <branch tip>`.
5. Keep `lifecycle.status`, `lifecycle.phase`, and `lifecycle.attempt` as they are, set `lifecycle.checkpoint: plan-approval` and `lifecycle.transition: plan-complete`, commit, and return the Plan result.

A `plan-approval` request for changes after that is a targeted repair of the amendment.
