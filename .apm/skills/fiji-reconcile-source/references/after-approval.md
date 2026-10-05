# After an Approved Source Reconciliation

Follow this when the invocation follows the approved `source-reconciliation` checkpoint and `lifecycle.checkpoint` still names it.

1. Re-fetch the Jira issue.
2. When its revision equals the one the escalation reported under `evidence.source_revision` (passed with the approval), continue at step 6 of the skill, adopting only the differences the user approved, and set `source.revision` to that revision. Step 7's single commit also adds the Change Log entry `Approved: source-reconciliation — <decision>` with the user's decision verbatim, records each residual risk in the Change Log and under `evidence.accepted_risks`, and sets `lifecycle.checkpoint: null` (`plan-approval` instead when the suspended phase is `plan`, since the Plan draft still awaits approval). Return `risks: []` so the approved adoption does not escalate again.
3. Otherwise re-run from step 3 against the current issue and escalate again with the new differences.

An approval with no pending differences (a risks-only escalation) adopts nothing and makes step 2's single approval commit.
