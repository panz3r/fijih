# Late Drift

Follow this for steps 3–7 of the skill when the invocation says `late: report` or `late: decision`. The work item is in phase `qa-review`, `automated-review`, or `remote-review`.

Late drift never suspends that phase, so in either mode:

- you write no `lifecycle` field, and you report no `evidence.suspended_phase`;
- the result's `next_recommended_phase` names only the work this answer starts;
- you write no `Approved:`, `Rejected:`, or `Reconciliation risk:` entry.

Compare and classify as steps 3–4 of the skill say. Treat the suspended phase as `implementation` only to map tasks in step 6, and skip step 6's checkpoint write.

Return each difference under `evidence.pending_differences` as `{ "kind", "field", "old", "new", "summary", "proposed_change" }`. Put `new` as the comment text for an added comment, and `old` as `null`.

## `late: report`

- **Every difference is editorial, or nothing differs:** adopt them as step 6 of the skill says. Set `source.revision` to the fetched revision, add a `Late drift adopted: <summary>` Change Log entry for each one, make one commit, and return `evidence.pending_differences: []`.
- **Otherwise:** commit nothing. Return the fetched revision under `evidence.source_revision`, and every difference, the editorial ones included, under `evidence.pending_differences`.
- **In both cases:** return `next_recommended_phase: null` and `risks: []`.

## `late: decision`

Run this when the issue you fetched shows no source drift after the revision passed as `evidence.source_revision`. Source drift is a change that the issue's changelog and comments attribute to something other than FIJIₕ's own writes or a status change by project automation; a newer last-updated timestamp alone is not drift. When there is drift after that revision, do what `late: report` does with the fetched issue instead, and add under `risks` that the decision was not applied because Jira changed again after the user saw it.

Apply the decision to each pending difference, in one commit:

- **Editorial:** adopt it as step 6 of the skill says, with a `Late drift adopted: <summary>` entry.
- **Adopt now:** adopt it using only the adoption rules of step 2 of `{project-root}/.agents/skills/fiji-reconcile-source/references/after-approval.md`:
  - adopt it in the form the decision states;
  - for a difference that touches a section that is not yours, add a `Plan amendment pending:` entry instead of adopting it. Place that entry directly after the `Late drift decision` entry, ahead of any `Late drift kept:` or `Late drift left out:` entry.

  Do not use that step's `Approved:`, `Rejected:`, checkpoint, or accepted-risk writes, or its step 3. Map each added or changed criterion to an unchecked task that the same commit adds or reopens, as step 6 of the skill says. An undo task references the `Late drift decision` entry.
- **Keep as a follow-up:** add `Late drift kept: <summary> — Jira <field>: "<text>"`.
- **Leave out:** add `Late drift left out: <summary> — Jira <field>: "<text>"`.

When the decision's effect on a difference is unclear, or the decision leaves a difference unanswered, return `outcome: blocked` with the question under `risks`, and make no commit.

The commit also adds `Late drift decision (<checkpoint>): <the answers verbatim>` before those entries, and sets `source.revision` to the fetched revision. Return any new risk under `risks`, without a Change Log entry: the orchestrator shows it at the next checkpoint.

Return `next_recommended_phase`:

- `implementation` when the commit added or reopened a task;
- `plan` when it added a `Plan amendment pending:` entry, even if it also added or reopened tasks;
- `null` otherwise.
