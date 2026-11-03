# User-Request Re-Entry

Read this before your first work-item commit when the re-entry reason is `user-request`.

Check these cases in this order and apply the first that matches, then apply the last bullet in every case:

1. Plan amendment: When the invocation follows the approved `plan-approval` checkpoint with reason `user-request` (an approved Plan amendment), or a resumed run finds that the latest `Re-entry` is a `user-request` whose reference names `plan-approval`, the amendment already appended the tasks: work its unchecked tasks, re-measure every criterion it added or changed, and drop the Validation Evidence line of each criterion it removed. After an approved Plan amendment, its first commit writes both `Approved: plan-approval — <decision>` and the `Re-entry` entry.
2. Approved scope change: When the invocation carries an approved scope change, or a resumed run finds a recorded scope change as SKILL.md's Entry Gate describes, apply and work it per `{project-root}/.agents/skills/fiji-implement-work-item/references/scope-change.md`; its `Scope change:` entry and your `Re-entry` entry go in the same first commit.
3. Answer to a blocked question: When the entry's reference is an answer to a blocked result's question, apply the answer to the tasks it affects instead: append, rewrite, or remove each one, referencing that entry, then work the new and rewritten tasks. On a resumed run where tasks referencing that entry already exist, work their unchecked ones instead of applying the answer again.
4. Default: Append the requested changes as new tasks referencing the `Re-entry` entry in your first commit, and work only those (then the stale-statement sweep, as SKILL.md describes). On a resumed run where tasks referencing that entry already exist, work their unchecked ones instead of appending them again.

- In every case: If the work item holds a Jira handoff draft, mark it stale by prefixing its text (the first line below its `Jira handoff draft:` label) with `Stale — superseded by re-entry <attempt>` in your first commit.
