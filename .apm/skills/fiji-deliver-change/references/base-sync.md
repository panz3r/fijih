# Base Sync

Follow this only when the invocation passes the user's approval of the base sync that a blocked Post-cleanup reverification result asked about. The work item is already deleted, so this step writes no work item. It merges, and never rebases or force-pushes.

1. Take the base branch from the pull request (read-only GitHub call), not from the deleted work item. When it differs from the `base` in the `evidence.base_moved` the approved question named, the pull request was retargeted after the question: change nothing and return `blocked` naming both, so reverification asks again. When the project's `AGENTS.md`/instructions forbid merge commits on pull request branches (for example, they require a rebase or a linear history), change nothing and return `blocked` with the commands the user must run under `risks`.
2. Fetch the base branch into its tracking ref explicitly (`git fetch origin +refs/heads/<base>:refs/remotes/origin/<base>`), so `origin/<base>` is its current tip even in a clone whose fetch refspec omits that branch. When `git merge-base --is-ancestor origin/<base> <artifacts.branch>` exits `0`, the branch already contains the base tip, so the failing check has another cause: change nothing and return `blocked` naming it.
3. Merge with `git merge --no-ff --no-edit origin/<base>`. On any conflict, run `git merge --abort` and return `blocked` with the conflicting files under `risks`; resolving conflicts is the user's to do, after which the next run reverifies. Never resolve a conflict or change any file beyond the merge.
4. Push (Push Rights and CI Evidence in the skill), and report the merge commit under `artifacts.commits`.

Return transition `base-synced` under phase `remote-review`, with `evidence.next_subphase: post-cleanup-reverification` and `next_recommended_phase: remote-review`.
