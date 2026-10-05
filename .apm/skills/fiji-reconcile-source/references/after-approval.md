# After an Approved Source Reconciliation

Follow this for steps 3–7 of the skill when its approval check after step 2 holds.

1. Use the issue step 2 of the skill fetched, and find its differences with the work item as steps 3–4 compare and classify them.
2. Continue at step 6 of the skill, adopting only the differences the user approved, and set `source.revision` to the fetched revision. Step 7's single commit also adds the Change Log entry `Approved: source-reconciliation — <decision>` with the user's decision verbatim and, unless step 3 below applies, sets `lifecycle.checkpoint: null` (`plan-approval` instead when the suspended phase is `plan`, since the Plan draft still awaits approval). The accepted risks are the `Reconciliation risk:` Change Log entries recorded since the latest `Approved: source-reconciliation` entry before this commit (all of them when there is none), the ones presented with this checkpoint: list each under `evidence.accepted_risks`; its existing entry stays its only Change Log record. Return `risks: []` only when no new risk appeared, so an approved adoption does not escalate again for risks the user already accepted.
3. A risk you would return that is not an accepted one is new and escalates again: the same commit adds it after the `Approved:` entry as `Reconciliation risk: <risk>` and keeps `lifecycle.checkpoint: source-reconciliation`; return it under `risks` with the pending-checkpoint report under Return in the skill.

An approval with no pending differences (a risks-only escalation) adopts nothing and makes step 2's single approval commit.
