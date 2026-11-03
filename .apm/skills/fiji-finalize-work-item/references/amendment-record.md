# Amendment Record

Follow this instead of the steps when the invocation follows the approved `plan-approval` checkpoint of a Plan amendment and asks for an Amendment record, with the user's decision verbatim. It records the approval and returns the work item to where the amendment interrupted it, without an Implementation re-entry, so `lifecycle.attempt` stays as found.

1. Before any commit, find the amendment: the latest `Scope change:` Change Log entry and the commit that added it (`git log -p -- <work-item path>`). Check that, between that commit's parent and the branch tip:
   - only the work-item file changed;
   - no unchecked task was added;
   - each criterion added or changed is tagged `(verify: ci)`, or its latest Validation Evidence line already meets its new wording.

   When any check fails, change nothing and make no commit: return `outcome: blocked` naming each failing check under `risks` and `evidence.blocking`, so the orchestrator re-enters Implementation instead.
2. Make one work-item commit:
   - Add the Change Log entry `Approved: plan-approval — <decision>`.
   - For each `(verify: ci)` criterion the amendment changed whose latest line is a `ci-unmet` measurement whose value meets the new wording, rewrite that line to `ci-met` with the same value, run, and head, dropping any `— measurement:` note. For each other `(verify: ci)` criterion the amendment added, or changed so that its latest line is `pending-ci` or no longer meets it, write `AC-<n>: pending-ci — <what will be measured> (<workflow/job>)`. Drop the line of each criterion it removed.
   - When the work item holds a `Jira handoff draft` whose text (below its `Jira handoff draft:` label) does not already begin `Stale —`, prefix that text with `Stale — superseded by scope change`.
   - Set `lifecycle`: when the parent commit's `lifecycle.phase` is `automated-review` or `remote-review` (Delivery has run) and either this commit writes a `pending-ci` line or that parent's `transition` is `ci-unmet` and this commit leaves no `ci-unmet` line without a `— measurement:` note, `phase: automated-review`, `checkpoint: null`, and `transition: qa-reviewed`, so Delivery runs again and measures; otherwise the `checkpoint` and `transition` the work item held in that parent commit (Delivery measures a `pending-ci` line after `local-qa-review`), except that a `jira-handoff` checkpoint becomes `checkpoint: null` with `transition: handoff-drafted`, so the draft is rewritten. Leave `lifecycle.status` and `lifecycle.attempt` as found.

   Leave it unpushed; when `artifacts.pull_request` is set, list it under `evidence.held_commits`, so the next push carries it.
3. Return `fiji/phase-result/v1` with `phase` and `next_recommended_phase` both set to the work item's `lifecycle.phase` after this commit, `outcome: success`, transition `amendment-recorded`, the commit under `artifacts.commits`, and `evidence.discrepancies: []`.
