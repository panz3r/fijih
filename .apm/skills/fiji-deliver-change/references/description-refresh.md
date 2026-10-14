# Description Refresh

Follow this only when the invocation asks for a Description refresh: after a Copilot pass or Review remediation pushed a fix, or with the user's request at `ready-for-review` or `jira-handoff` to update only the pull request description. It writes only the pull request body: no commit, no push, no work-item change, and no change to the title, labels, reviewers, or draft or ready state.

1. Read the pull request, the work item, and the branch diff against `artifacts.base_branch` (the default branch when `null`). When the pull request head is not the branch tip, change nothing and return `blocked` naming both.
2. Rewrite only what the description no longer states correctly, or what the user's request names: what the branch changes, how it was tested, and its operational notes, per GitHub Pull Request Metadata in the skill. Keep the rest of the description as written. When nothing is out of date and the user asked for nothing, leave it unchanged.
3. Read the pull request back to confirm the new body, then return `fiji/phase-result/v1` with `phase` set to the work item's `lifecycle.phase`, `outcome: success`, transition `description-refreshed`, no commits, `evidence.pull_request` as `{ "number", "url" }`, and `next_recommended_phase` set to the work item's `lifecycle.phase`.
