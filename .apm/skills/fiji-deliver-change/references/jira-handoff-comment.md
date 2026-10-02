# Jira Context Handoff Comment

Read this for the Jira context handoff Draft and Record.

Cleanup deletes the local work item a few steps later, so this comment is the only durable place its context survives. Propose it when there is a genuinely significant follow-up, deferred scope, known limitation, residual risk, required operational or documentation action, **or** a non-obvious implementation decision, trade-off, or discovered constraint that explains why the change was built the way it was. Draft a one-line no-handoff-needed rationale instead only when genuinely nothing in either category exists.

The comment includes, only for categories with genuine content: the implementation outcome, validation, durable links, notable implementation decisions, trade-offs, and discovered constraints and why they were resolved that way (from the work item's Engineering Context and Implementation Record), follow-ups, leftovers, residual risks, and remaining operational or documentation work (operational steps copied from the work item's Operational Requirements, keeping their `unverified` markers).

When several work items share the Jira issue, each posts under its own marker, since the marker uses the work-item id rather than the Jira key. A later item's comment links to the earlier item's comment, found by that item's marker, instead of repeating its content.

Describe what structurally happened: say "created" or "deleted", not "moved", "migrated", or "renamed", unless you checked that the underlying object (same file, resource ID, or record) stayed the same one. A reader of the Jira card cannot see the work item's history to catch the error.
