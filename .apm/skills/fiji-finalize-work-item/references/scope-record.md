# Scope Record

Follow this instead of the steps when the invocation carries an approved narrowing scope change to record: the user's words verbatim, the question or checkpoint they answer, the branch tip they saw, and the new wording of each criterion it changes or removes. The user's answer is the approval. A Scope record writes no new work, so it may run in any phase after Implementation.

1. Before any commit, check each criterion the change touches:
   - the change only relaxes or removes the criterion, or adds an exception to it;
   - it asks for no change to code, tests, tasks, Testing Strategy, or Operational Requirements;
   - for a changed criterion, its latest Validation Evidence line already meets the new wording; for a `(verify: ci)` criterion that line is a `ci-met` or `ci-unmet` measurement, whose measured value is what must meet it.

   When any check fails, change nothing and make no commit: return `outcome: blocked` naming each failing criterion and check under `risks` and `evidence.blocking`, so the orchestrator routes the change as more work.
2. Make one work-item commit: rewrite each changed criterion to the stated wording exactly, keeping its number, and rewrite a changed `(verify: ci)` criterion's `ci-unmet` line to `ci-met` with the same value, run, and head (dropping any `— measurement:` note); delete each removed criterion, keeping every other criterion's number, and drop its Validation Evidence line; add the Change Log entries `Scope change: <the user's words> — <the question or checkpoint> at <branch tip>` and `Approved: scope change — <the answer>`. When the work item holds a `Jira handoff draft`, mark it `Stale — superseded by scope change` in the same commit. Leave every `lifecycle` field, the tasks, and every other section as found. Push it with any other unpushed work-item-only commit when the invocation grants `may_push: true`.
3. Return `fiji/phase-result/v1` with `phase` and `next_recommended_phase` both set to the work item's `lifecycle.phase`, `outcome: success`, transition `scope-recorded`, the commit under `artifacts.commits`, and `evidence.discrepancies: []`.
