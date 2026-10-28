# CI-Fail Re-Entry

Read this when the re-entry reason is `ci-fail`.

A `ci-fail` re-entry invocation grants `may_push: true` so you can push to the existing pull request branch and measure on CI. Replace the criterion's Validation Evidence line with `AC-<n>: ci-met — <measured value> (run <run_id> on <head_sha>)` or `AC-<n>: ci-unmet — <measured value> (run <run_id> on <head_sha>)`. Keep a commit that only records CI results local: it goes out with your next push, or after this re-entry with Delivery's. A run on a head that differs from the tip only in the work-item file counts through the compare rule below and needs no new observation.

`pending-ci` does not satisfy a criterion this re-entry targets: check its task off only when a run that counts for your pushed head records it `ci-met`. When the invocation does not grant `may_push: true`, keep the task unchecked and return blocked, naming the push right needed. The runs you watch are, for each targeted criterion, the latest run of its measuring workflow that counts for your last code-changing pushed head; watch each until it completes. When one is still queued or in progress once the invocation's wait budget is spent, return blocked naming the run ID and its status; re-invoking after it completes resumes the measurement.

Apply these rules to every run:

- Count a run for the branch tip only when its `head_sha` equals that tip, or only the work-item file changed between them, checked locally because the tip may hold unpushed work-item-only commits: `git log --format=%h <tip>..<head_sha>` prints no commit, and neither does `git log --format=%h <head_sha>..<tip> -- . ':(exclude)<work-item path>'`; a cancelled run with no earlier run of its workflow to decide is `inconclusive` and must be observed again.
- A skipped job, or one not triggered for that head, is neither a pass nor a fail and is not evidence for any criterion or claim.
- When more than one run of a workflow counts for the tip, the completed run created last (highest `run_number`) decides; an earlier failure it supersedes is reported but is not a risk or a discrepancy.
- A run's result is its latest attempt (`run_attempt`): a run whose latest attempt was cancelled or is still in progress decides nothing, even when an earlier attempt passed.
- A cancelled run, or a run in which the measuring job was skipped or not triggered, supersedes no earlier run of that workflow.
- Before returning a failed run as a risk, observe every run already started on your final pushed head until it completes, then apply the rules above.
- Report every run you rely on under `evidence.ci_runs` as `{ "run_id", "head_sha", "conclusion" }`.
- Your remote work is limited to pushing the branch: leave the pull request's draft or ready state and its reviewers as they are; creating it, marking it ready, and requesting review belong to `fiji-deliver-change`.
