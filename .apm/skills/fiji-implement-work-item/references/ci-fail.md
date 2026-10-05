# CI-Fail Re-Entry

Read this when the re-entry reason is `ci-fail`.

A `ci-fail` re-entry invocation grants `may_push: true` so you can push to the existing pull request branch and measure on CI; record each measurement as `ci-met` or `ci-unmet` with its run ID and head SHA. Apply these rules to every run:

- Count a run for the branch tip only when its `head_sha` equals that tip, or a read-only GitHub compare of its `head_sha` to the tip shows only the work-item file changed; a run cancelled by a newer push is `inconclusive` and must be observed again.
- A skipped job, or one not triggered for that head, is neither a pass nor a fail and is not evidence for any criterion or claim.
- When more than one run of a workflow counts for the tip, the completed run created last (highest `run_number`) decides; an earlier failure it supersedes is reported but is not a risk or a discrepancy.
- A run in which the measuring job was skipped or not triggered supersedes no earlier run of that workflow.
- Before returning a failed run as a risk, observe every run already started on your final pushed head until it completes, then apply the rules above.
- Report every run you rely on under `evidence.ci_runs` as `{ "run_id", "head_sha", "conclusion" }`.
- Your remote work is limited to pushing the branch: leave the pull request's draft or ready state and its reviewers as they are; creating it, marking it ready, and requesting review belong to `fiji-deliver-change`.
