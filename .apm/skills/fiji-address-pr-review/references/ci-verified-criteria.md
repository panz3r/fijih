# CI-Verified Criteria in the Copilot Pass

Follow this in the Copilot pass when the work item has any `(verify: ci)` criterion, after step 4 and its push, if any. The CI Run Evidence rules in SKILL.md apply. Your final head is the latest head you pushed (the pull request head), which counts for the tip when the tip differs from it only in the work-item file.

If you pushed anything beyond the work-item file, any `ci-met` line was measured on a head that no longer counts for the current tip, or any `(verify: ci)` criterion is still `pending-ci`, re-measure every `(verify: ci)` criterion on your final head and record `AC-<n>: ci-met — <value> (run <run_id> on <head_sha>)` or `ci-unmet` in Validation Evidence (one line per criterion; a new measurement replaces the previous line).

A measurement problem is a criterion measured unmet because of how it is measured, not because of the change: its baseline or comparison value is stale or read from outside this branch, or its measuring job exercises nothing the branch changes. Whatever else is unmet, record its line as `AC-<n>: ci-unmet — <value> (run <run_id> on <head_sha>) — measurement: <cause>`. When the invocation passes the user's answer that such a criterion fails because of the change, it is not a measurement problem: drop the note.

Then return the first result that applies:

1. Any `ci-unmet` criterion that is not a measurement problem takes precedence, even when another criterion's job was skipped: return the `ci-unmet` result with only those criteria under `evidence.ci_unmet_criteria`, and any measurement-problem criteria under `evidence.measurement_issues` with their question under `risks`.
2. Otherwise, when any condition below holds, return `blocked`, keeping each unmeasured criterion `pending-ci` and writing no `lifecycle.transition`, and name every condition that holds:
   - a `ci-unmet` criterion, every one of which is then a measurement problem: each such criterion, its cause, run, and the log lines showing it under `evidence.measurement_issues`, and a question per criterion under `risks`: relax it (stating the wording its measured value meets) or change how it is measured;
   - a criterion whose measuring job is skipped or not triggered for your final head, when no run of it on a head that differs from your final head only in the work-item file measured it: the workflow and the trigger it needs;
   - a measuring run on your final head still in progress after 15 minutes (or the limit the project's `AGENTS.md` sets): that run, as still running.
3. Return `ready-for-review` only when every `(verify: ci)` criterion is `ci-met`.
