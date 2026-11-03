# Opt-in Checkpoints

The user can opt in, at `plan-approval`, to letting a clean run pass `local-qa-review`, `ready-for-review`, or both without stopping. The default is unchanged: without consent each is required. Approving either authorizes an outward action: `local-qa-review` lets Delivery push the branch, open or update the draft pull request, and request the Copilot review; `ready-for-review` lets Ready-for-review mark the pull request ready and request human reviewers, who are notified. So each consent is a separate permission, never inferred from another answer.

## Publish and Notify Consent

At each presentation of `plan-approval`, list under Options these extra choices, each answered on its own and optional, leaving out one whose checkpoint the project's `AGENTS.md` keeps required:

- **Publish:** "When Local QA passes cleanly, push this branch to `<remote>`, create or update its draft pull request, and request Copilot review without stopping at `local-qa-review`. This doesn't mark the pull request ready or request human reviewers."
- **Notify:** "When Copilot's review needed no change and every required check passes, mark the pull request ready and request review from <the reviewers in the remote-review readiness block> without stopping at `ready-for-review`. This notifies them; it doesn't merge or post to Jira." Offer it only when that block ([review-readiness.md](review-readiness.md)) resolved the owning team, QA Engineer, and reviewers; otherwise say why it is not offered. When the pull request is already ready, word it as re-requesting the reviewers the block says Ready-for-review will re-request. When a required check waits for the pull request to be ready (below), add that it runs only once the pull request is marked ready, after the reviewers are notified.

When a consent is already held in this session (for example at a presentation after a targeted repair), show `<Publish or Notify>: granted ("<the user's words>"); say so to withdraw it` instead of offering it again.

A plain approval grants nothing and asks no extra question: both checkpoints stay required. `AGENTS.md` may preset the choice shown (for example "Publish: suggested"), but only the user's own words grant a consent: an unconditional yes to that choice. An answer with a condition grants nothing (ask it again on its own), and neither does a conditional approval. The yes grants it whatever else the same reply does: answering the checkpoint's questions, approving it conditionally, or asking for changes that lead to a targeted repair all apply to the plan, never to the consent. Keep the reviewers a Notify consent was granted for, as shown in that presentation's readiness block.

Each consent holds for this work item for the rest of this session, through re-entries such as `quality-fail`, `ci-fail`, or `user-request`. It is void, and its checkpoint is presented as usual, after any of these: a later session; a change of `artifacts.base_branch` or of the remote it would push to, even one the granting reply asks for; a scope change (Scope Change in [lifecycle.md](lifecycle.md)) or a Plan amendment that a reply after the one granting it asks for; or the user withdrawing it. Keep consents yourself for this session and pass nothing extra to any phase: the `plan-approval` decision passed to Implementation stays the user's words verbatim, so the `Approved: plan-approval` entry is the audit record of what they said, and that entry never grants consent on its own.

## Automatic `local-qa-review`

Right after validating the Finalize result that sets `lifecycle.checkpoint: local-qa-review` in this session, the checkpoint stays `required`, and is presented as usual, when any of these holds. The covered results are every Implementation, Quality review, and Finalize result validated in this session since the last presentation of a stage checkpoint (`plan-approval`, `implementation-approval`, `local-qa-review`, or `ready-for-review`, such as one that asked for rework); interrupt checkpoints, blocked reports, and automatic approvals do not reset it, and automatic re-entries such as `quality-fail` and `ci-fail` stay covered: what the user has seen at a presented checkpoint is not a trigger again, and what they have not seen always is.

- Publish consent is missing or void, or the project's `AGENTS.md` keeps `local-qa-review` required;
- Capability Preflight finds a Delivery blocker, such as a missing or unreachable remote;
- you no longer have, in this session's context, the user's Publish words verbatim, which stage checkpoint was last presented, every covered result, or the brief you sent each covered invocation (for example after context compaction): Change Log entries never stand in for any of them;
- a covered result is not `success`, or Result Validation or this section's checks find any discrepancy;
- the committed Quality Gate is not `pass`, or a covered Quality review result has a `fail` gate or non-empty `evidence.findings`;
- a covered Quality review or Finalize result has non-empty `risks`, a covered result has non-empty `evidence.user_questions` or a user-declined request (below), Finalize's `evidence.discrepancies` or `evidence.follow_ups` is non-empty, or a covered result adds a `Scope change:` entry. A covered `success` Implementation result's `risks` hold only notes that need no action from the user, so, as under Risk Escalation in [lifecycle.md](lifecycle.md), they alone never keep the checkpoint required (the Skipped bullet below shows them);
- any `validations` entry of a covered result is `failed` or `not-run` without a reason Risk Escalation in [lifecycle.md](lifecycle.md) accepts.

A user-declined request (Every Phase Invocation in [phase-contract.md](phase-contract.md)) keeps a checkpoint required here; any other declined entry is an orchestration error that alone never does.

Before approving automatically, verify, although the stage table's Verify column says No for this checkpoint:

- the worktree is clean and the branch tip is the Finalize result's commit (`verify-git-evidence --target {project-root} --branch <branch> --expect-head <commit> --work-item <path>`);
- the committed `quality.gate` is `pass` and matches the latest Quality review result;
- the reviewed head (the Quality Gate's `Reviewed head:` line) is an ancestor of the tip (`git merge-base --is-ancestor <reviewed head> <tip>`, run alone so its exit status shows), and `git diff --name-only <reviewed head> <tip>` lists only the work-item file.

When no trigger holds and every check passes, approve it:

1. Print one line: `local-qa-review approved automatically (Publish consent); Delivery will push <branch> to <remote>, <open or update> the draft pull request, and request Copilot review.`
2. Dispatch Delivery with exactly this decision, adding nothing to it: `automatic (no risk triggers; Publish consent at plan-approval: "<the user's words>"; verified at <tip>)`.
3. When Delivery returns a pull request URL, print one line with it.

A pending `local-qa-review` with no Finalize result validated in this session, such as on resume, is always presented. When Delivery returns blocked before its `Approved: local-qa-review` commit, the checkpoint stays pending and is presented, not approved automatically again.

After an automatic `local-qa-review` that Delivery recorded (its `Approved: local-qa-review — automatic (...)` entry is committed), the next checkpoint presentation or blocked or waiting report shows a **Skipped `local-qa-review`** bullet: first under What changed at a checkpoint, and right after the pause type and local branch line in a report. It holds what that checkpoint would have shown: the decision recorded; the Quality Gate and its reviewed head; the validations at that head; the commits from the last presented stage checkpoint's tip to the verified `<tip>`; every covered Implementation result's `risks`, verbatim; every covered result's declined requests, verbatim, each labelled as an orchestration error; and, when `implementation-approval` was approved automatically too, the rest of what it would have shown for the work done since then (tasks completed and validations, a pre-existing failure labelled with its base commit, per Risk Escalation in [lifecycle.md](lifecycle.md)).

## Automatic `ready-for-review`

Right after validating the Copilot pass result that sets `lifecycle.checkpoint: ready-for-review` in this session, the checkpoint stays `required`, and is presented as usual, when any of these holds. The covered results are every Delivery, Copilot pass, and Description refresh result validated in this session since the last presentation of a stage checkpoint, counted as for `local-qa-review` above, except that Copilot pass results stay covered until `ready-for-review` itself is presented.

- Notify consent is missing or void, or the project's `AGENTS.md` keeps `ready-for-review` required;
- you no longer have, in this session's context, the user's Notify words verbatim, the reviewers it was granted for, which stage checkpoint was last presented, every covered result, or the brief you sent each covered invocation;
- a covered result is not `success` (other than one blocked only by `hold`, per Push Rights in [phase-contract.md](phase-contract.md)), or Result Validation, Checkpoint Verification, or this section's checks find any discrepancy;
- a covered Copilot pass result lists any commit other than its work-item-only ones, or any disposition other than `already-addressed` or `not-applicable` (a `valid` finding changed the code; a `deferred` or `clarification-required` one needs the user);
- a covered result has non-empty `risks` or `evidence.user_questions`, a user-declined request (Every Phase Invocation in [phase-contract.md](phase-contract.md)), or adds a `Scope change:` entry;
- the owning team, QA Engineer, or reviewers, resolved again now as [review-readiness.md](review-readiness.md) says, do not resolve or differ from those the consent was granted for.

Before approving automatically, run the Ready-for-review row of Checkpoint Verification in [phase-contract.md](phase-contract.md) as for a presentation, including its Description refresh, then read the pull request head's checks once more. The checkpoint stays required unless every required check (every check when Preflight records no ruleset read surface) has passed on a head that counts for the tip; one failed, still running, missing, skipped, neutral, or unreadable keeps it required. The one exception, while the pull request is still draft, is a required check that waits for the pull request to be ready: it has no run on a head that counts for the tip, and the single workflow job whose `name:` (or ID) matches it, read at the branch tip as A Check Left to CI in [ci-evidence.md](ci-evidence.md) reads it, is triggered by `pull_request` with `types` that include `ready_for_review` but neither `opened` nor `synchronize`. It does not keep the checkpoint required; list it in the Skipped bullet as running once the pull request is marked ready. When no single job matches, or its trigger cannot be read, the exception does not apply.

When no trigger holds and every check passes, approve it:

1. Print one line: `ready-for-review approved automatically (Notify consent); Ready-for-review will <mark pull request #<n> ready and request <reviewers> | re-request <reviewers> on ready pull request #<n> | request no review on ready pull request #<n> (<reason>)>, plus re-request <dismissed reviewers>, if any.`
2. Dispatch Ready-for-review with exactly this decision, adding nothing to it: `automatic (no risk triggers; Notify consent at plan-approval: "<the user's words>"; verified at <tip>)`.
3. When Ready-for-review returns, print one line naming the reviewers the pull request's `review_requested` events show (read-only GitHub call), and any that differ from those the Notify consent was granted for.

A pending `ready-for-review` with no Copilot pass result validated in this session, such as on resume, is always presented. When Ready-for-review returns blocked before its `Approved: ready-for-review` commit, the checkpoint stays pending and is presented, not approved automatically again; when the pull request is already ready (its timeline shows FIJIₕ's ready event), say so under What changed and name the reviewers already requested, since approving then only records the decision.

After an automatic `ready-for-review` that Ready-for-review recorded, the next checkpoint presentation or blocked or waiting report shows a **Skipped `ready-for-review`** bullet, placed as the Skipped `local-qa-review` bullet is and after it when both apply. Show a Skipped bullet only for a checkpoint approved automatically; a checkpoint the user approved gets none. It holds the decision recorded, the pull request URL, the Copilot dispositions, the required checks and their head (with any that wait for the pull request to be ready as running once it is marked ready), the reviewers requested, the held commits, and every covered result's declined requests, verbatim, each labelled as an orchestration error.
