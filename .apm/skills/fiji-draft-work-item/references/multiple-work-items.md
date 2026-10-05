# Multiple Work Items per Jira Issue

Follow this when an earlier work item exists for the same Jira issue. One Jira issue can need several work items, e.g. a frontend pull request and a stacked backend pull request. The first work item uses the Jira key as its `id`; each later one:

- uses `id: <KEY>-<suffix>` with a short lowercase kebab-case suffix (e.g. `PROJ-123-backend`), path `_plans/fiji-work-items/<id>.md`, and the same `source.key: <KEY>`;
- sets `artifacts.base_branch` to the earlier item's branch when its pull request stacks on that one's, or `null` when it targets the default branch.

Take the suffix and stacking decision from the invocation or the Jira issue; when either is missing, block per step 3.
