# Post-Cleanup Reverification

Follow this for subphase 5 (phase `remote-review`). Confirm the expected post-cleanup state:

- the branch tip is the pushed cleanup commit, or a Base sync merge commit whose first parent leads back to it, and equals the pull request head;
- the work-item path is absent at the tip;
- the pull request is open, not draft, and has no unresolved review threads opened before the recorded handoff (threads opened after it are reported under `evidence` as informational);
- when a handoff comment was posted, it reads back under its marker;
- no required check on the tip has failed. Read each check's current state once and continue: report a check still in progress under `evidence.ci_runs`; it is not a discrepancy, and while a run of a workflow that counts for the tip is still in progress, report an earlier failed run of that workflow with it instead of treating it as a discrepancy. Push Rights and CI Evidence in the skill decides which runs count as the tip's result. When the Preflight tool availability has no surface that reads check-run `isRequired`, treat every failed check on the tip as a discrepancy.

Read the Jira issue's current status once and report it under `evidence` as informational: project automation owns every status change after work started, and a status that has not caught up never blocks.

When a required check failed, also fetch the pull request's base branch into its tracking ref explicitly (`git fetch origin +refs/heads/<base>:refs/remotes/origin/<base>`) and test whether the tip contains its current tip (`git merge-base --is-ancestor origin/<base> <tip>`). When it does not, the base moved after delivery: record `evidence.base_moved` as `{ "base", "base_tip" }`, taking `base_tip` from `origin/<base>`, and put under `risks` the question "Merge `<base>` into `<branch>` to bring it up to date?", noting that the push may dismiss existing approvals under the repository's branch protection. Once the user approves, the orchestrator dispatches Base sync.

When evidence differs from the expected state, return `outcome: blocked` with each discrepancy under `risks`; the orchestrator escalates. When it matches, return `outcome: success` with transition `ready` and `next_recommended_phase: null`.
