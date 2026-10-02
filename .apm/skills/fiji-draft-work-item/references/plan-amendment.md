# Plan Amendment

Follow this when the invocation carries a scope change: the user's words verbatim, the question or checkpoint they answer, and the branch tip the user saw it at. This amends the existing, approved work item instead of drafting a new one.

1. Check out `artifacts.branch` and change only what the scope change needs.
2. Add, rewrite, or remove the affected acceptance criteria under steps 5 and 9 of the skill: delete a removed criterion, keep every remaining criterion's number, never reuse a number, and number new ones after the highest ever used.
3. Append unchecked tasks for the work the change needs, each mapped to its criteria, including undoing work that a removed or changed criterion no longer wants (a task that undoes a removed criterion's work references the `Scope change:` entry instead), and leave completed tasks as they are.
4. Confirm step 3's blocking decisions for each added or changed `(verify: ci)` criterion, and return the blocked result when one is missing.
5. Add the Change Log entry `Scope change: <the user's words> — <the question or checkpoint> at <branch tip>`.
6. Keep `lifecycle.status`, `lifecycle.phase`, and `lifecycle.attempt` as they are, set `lifecycle.checkpoint: plan-approval` and `lifecycle.transition: plan-complete`, commit, and return the Plan result.

A `plan-approval` request for changes after that is a targeted repair of the amendment.
