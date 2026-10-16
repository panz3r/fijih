# User-Request Re-Entry

Read this before your first work-item commit when the re-entry reason is `user-request`.

Apply exactly one of the first four cases, then the last:

- By default: Append the requested changes as new tasks referencing the `Re-entry` entry in your first commit, and work only those. On a resumed run where tasks referencing that entry already exist, work their unchecked ones instead of appending them again.
- Instead: When the entry's reference is an answer to a blocked result's question, apply the answer to the tasks it affects instead: append, rewrite, or remove each one, referencing that entry, then work the new and rewritten tasks. On a resumed run where tasks referencing that entry already exist, work their unchecked ones instead of applying the answer again.
- Instead: When the invocation carries an approved scope change, or a resumed run finds a `Scope change:` entry in the same commit as the latest `Re-entry`, apply and work it per `{project-root}/.agents/skills/fiji-implement-work-item/references/scope-change.md`; its `Scope change:` entry and your `Re-entry` entry go in the same first commit.
- Instead: When the invocation follows the approved `plan-approval` checkpoint with reason `user-request` (an approved Plan amendment), or a resumed run finds that the latest `Re-entry` is a `user-request` whose reference names `plan-approval`, the amendment already appended the tasks: work its unchecked tasks, re-measure every criterion it added or changed, and drop the Validation Evidence line of each criterion it removed. After an approved Plan amendment, its first commit writes both `Approved: plan-approval — <decision>` and the `Re-entry` entry.
- In every case: If the work item holds a Jira handoff draft, mark it `Stale — superseded by re-entry <attempt>` in your first commit.
