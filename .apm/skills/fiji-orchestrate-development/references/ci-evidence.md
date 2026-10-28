# CI Evidence

Read this when you route on, verify, or pass on a CI run or a `(verify: ci)` criterion.

## CI-Verified Acceptance Criteria

Some acceptance criteria can only be measured on CI (job timings, shard balance, coverage merged across shards). Plan tags them `(verify: ci)` and names the workflow or job that measures them; untagged criteria are verified locally. Validation Evidence holds one line per acceptance criterion, and a new measurement replaces the previous line:

- `AC-<n>: pending-ci — <what will be measured> (<workflow/job>)` until CI has measured it.
- `AC-<n>: ci-met — <measured value> (run <run_id> on <head_sha>)` or `AC-<n>: ci-unmet — <measured value> (run <run_id> on <head_sha>)` once it has.

Rules:

- `pending-ci` on a `(verify: ci)` criterion is deferred evidence, not missing evidence: Implementation may complete, Local QA may still record `pass`, and finalize does not block on it. `pending-ci` on an untagged criterion is missing evidence.
- Automated review owns the measurement. Delivery measures every tagged criterion on the head it pushed; the Copilot pass re-measures on its final head if it pushed anything beyond the work-item file.
- A commit that only records CI results is work-item-only, so it waits for the next push (Push Rights in [phase-contract.md](phase-contract.md)), at the latest Cleanup's; a head that differs from the measured one only in the work-item file needs no re-measurement.
- Any `ci-unmet` criterion re-enters Implementation with reason `ci-fail` (Attempt Counter in [lifecycle.md](lifecycle.md)), with the push rights Push Rights in [phase-contract.md](phase-contract.md) grants that re-entry. A measurement problem (a line ending `— measurement: <cause>`) is not a code failure: the measuring phase returns blocked with a question on the criterion instead, and no fix round is used. An answer that changes the criterion or tasks is routed per [scope-change.md](scope-change.md); any other answer goes back to the measuring phase per Every Phase Invocation in [phase-contract.md](phase-contract.md), or, when it says the change itself fails, goes back to the measuring phase with that answer: it drops the `— measurement:` note and returns the `ci-unmet` result, so the criterion re-enters Implementation with reason `ci-fail`.

## Which Runs Count

Every CI run a phase relies on is reported under `evidence.ci_runs` as `{ "run_id", "head_sha", "conclusion" }`.

- A run, or a measurement on head H, counts for the branch tip being verified only when its `head_sha` equals that tip, or only the work-item file changed between them, read locally because the tip may hold unpushed work-item-only commits: `git log --format=%h <tip>..<head_sha>` prints no commit, and neither does `git log --format=%h <head_sha>..<tip> -- . ':(exclude)<work-item path>'`.
- A cancelled run with no earlier run of its workflow to decide has conclusion `inconclusive`: neither a pass nor a fail, and the result must be observed again on the current tip.
- When more than one run of a workflow counts for the tip, the completed run created last (highest `run_number`) decides; an earlier failure it supersedes is reported but is not a risk or a discrepancy. A run's result is its latest attempt (`run_attempt`): a run whose latest attempt was cancelled or is still in progress decides nothing, even when an earlier attempt passed. A cancelled run, or a run in which the measuring job was skipped or not triggered, supersedes no earlier run of that workflow.
- A skipped job, or one the workflow does not trigger for that head (for example a job that runs only on `workflow_dispatch`), is neither a pass nor a fail and is not evidence for any criterion or claim.

## Verifying at Ready-for-Review

Every `(verify: ci)` criterion must be `ci-met` on a head that counts for the current tip: read-only GitHub calls on the recorded run and on any later completed run of its workflow that counts for the tip, which decides as above, and, when the heads differ, a compare showing only the work-item file changed.
