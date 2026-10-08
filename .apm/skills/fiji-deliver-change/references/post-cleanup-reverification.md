# Post-Cleanup Reverification

Follow this for subphase 5 (phase `remote-review`). Confirm the expected post-cleanup state:

- the branch tip is the pushed cleanup commit, or a Base Sync merge on top of it, and equals the pull request head. A Base Sync tip passes only when the cleanup commit is on the tip's first-parent chain and every commit after it on that chain (`git rev-list --first-parent <cleanup>..<tip>`) is a merge with exactly two parents whose second parent the base branch contains, so no other commit slips in after cleanup;
- the work-item path is absent at the tip;
- the pull request is open, not draft, and has no unresolved review threads opened before the recorded handoff (threads opened after it are reported under `evidence` as informational);
- when a handoff comment was posted, it reads back under its marker;
- approvals still hold: the project's approval rule from `AGENTS.md`/instructions is met by approvals the pull request still shows (without such a rule, every requested human reviewer has submitted a review since their latest review request). A push after the handoff, by Cleanup or Base Sync, can dismiss approvals under branch protection; report the missing approvals and pending reviewers as a discrepancy, so the run waits for the pull request to be reviewed again. Review threads follow the cutoff in the bullet above;
- no required check on the tip has failed. Read each check's current state once and continue: report a check still in progress under `evidence.ci_runs`; it is not a discrepancy, and while a run of a workflow that counts for the tip is still in progress, report an earlier failed run of that workflow with it instead of treating it as a discrepancy. Push Rights and CI Evidence in the skill decides which runs count as the tip's result. When the Preflight tool availability has no surface that reads check-run `isRequired`, treat every failed check on the tip as a discrepancy.

Read the Jira issue's current status once and report it under `evidence` as informational: project automation owns every status change after work started, and a status that has not caught up never blocks.

When a required check failed, also fetch the pull request's base branch into its tracking ref explicitly (`git fetch origin +refs/heads/<base>:refs/remotes/origin/<base>`) and test whether the tip contains its current tip (`git merge-base --is-ancestor origin/<base> <tip>`). When it does not, the base moved after delivery: record `evidence.base_moved` as `{ "base", "base_tip" }`, taking `base_tip` from `origin/<base>`, and put under `risks` the question "Merge `<base>` into `<branch>` to bring it up to date?", noting that the push may dismiss existing approvals under the repository's branch protection. Once the user approves, the orchestrator dispatches Base sync.

When evidence differs from the expected state, return `outcome: blocked` with each discrepancy under `risks`; the orchestrator escalates. When it matches, return `outcome: success` with transition `ready` and `next_recommended_phase: null`.
