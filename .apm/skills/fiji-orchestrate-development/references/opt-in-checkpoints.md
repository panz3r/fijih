# Opt-in Checkpoints

The user can opt in, at `plan-approval`, to letting a clean run pass `local-qa-review` without stopping. The default is unchanged: without that consent the checkpoint is required. Approving `local-qa-review` authorizes an outward action (Delivery pushes the branch, opens or updates the draft pull request, and requests the Copilot review), so the consent is a separate permission, never inferred from another answer.

## Publish Consent

At each presentation of `plan-approval`, unless the project's `AGENTS.md` keeps `local-qa-review` required, list under Options one extra choice, answered on its own and optional:

- **Publish:** "When Local QA passes cleanly, push this branch to `<remote>`, create or update its draft pull request, and request Copilot review without stopping at `local-qa-review`. This doesn't mark the pull request ready or request human reviewers."

When consent is already held in this session (for example at a presentation after a targeted repair), show `Publish: granted ("<the user's words>"); say so to withdraw it` instead of offering it again.

A plain approval grants nothing and asks no extra question: `local-qa-review` stays required. `AGENTS.md` may preset the choice shown (for example "Publish: suggested"), but only the user's own words grant it: an unconditional yes to the Publish choice. A Publish answer with a condition grants nothing (ask it again on its own), and a conditional approval of any checkpoint never grants it.

Consent holds for this work item for the rest of this session, through re-entries such as `quality-fail`, `ci-fail`, or `user-request`. It is void, and `local-qa-review` is presented as usual, after any of these: a later session; a change of `artifacts.base_branch` or of the remote it would push to; a scope change (Scope Change in [lifecycle.md](lifecycle.md)) or a Plan amendment; or the user withdrawing it. Keep it yourself for this session and pass nothing extra to any phase: the `plan-approval` decision passed to Implementation stays the user's words verbatim, so the `Approved: plan-approval` entry is the audit record of what they said, and that entry never grants consent on its own.

## Automatic `local-qa-review`

Right after validating the Finalize result that sets `lifecycle.checkpoint: local-qa-review` in this session, the checkpoint stays `required`, and is presented as usual, when any of these holds. The covered results are every Implementation, Quality review, and Finalize result validated in this session since the last presentation of a stage checkpoint (`plan-approval`, `implementation-approval`, or `local-qa-review`, such as one that asked for rework); interrupt checkpoints, blocked reports, and automatic approvals do not reset it, and automatic re-entries such as `quality-fail` and `ci-fail` stay covered: what the user has seen at a presented checkpoint is not a trigger again, and what they have not seen always is.

- Publish consent is missing or void, or the project's `AGENTS.md` keeps `local-qa-review` required;
- Capability Preflight finds a Delivery blocker, such as a missing or unreachable remote;
- you no longer have, in this session's context, the user's Publish words verbatim, which stage checkpoint was last presented, or every covered result (for example after context compaction): Change Log entries never stand in for either;
- a covered result is not `success`, or Result Validation or this section's checks find any discrepancy;
- the committed Quality Gate is not `pass`, or a covered Quality review result has a `fail` gate or non-empty `evidence.findings`;
- a covered result has non-empty `risks`, `evidence.user_questions`, or `evidence.declined_requests`, Finalize's `evidence.discrepancies` or `evidence.follow_ups` is non-empty, or a covered result adds a `Scope change:` entry;
- any `validations` entry of a covered result is `failed` or `not-run` without a reason Risk Escalation in [lifecycle.md](lifecycle.md) accepts.

Before approving automatically, verify, although the stage table's Verify column says No for this checkpoint:

- the worktree is clean and the branch tip is the Finalize result's commit (`verify-git-evidence --target {project-root} --branch <branch> --expect-head <commit> --work-item <path>`);
- the committed `quality.gate` is `pass` and matches the latest Quality review result;
- the reviewed head (the Quality Gate's `Reviewed head:` line) is an ancestor of the tip (`git merge-base --is-ancestor <reviewed head> <tip>`, run alone so its exit status shows), and `git diff --name-only <reviewed head> <tip>` lists only the work-item file.

When no trigger holds and every check passes, approve it:

1. Print one line: `local-qa-review approved automatically (Publish consent); Delivery will push <branch> to <remote>, <open or update> the draft pull request, and request Copilot review.`
2. Dispatch Delivery with exactly this decision, adding nothing to it: `automatic (no risk triggers; Publish consent at plan-approval: "<the user's words>"; verified at <tip>)`.
3. When Delivery returns a pull request URL, print one line with it.

A pending `local-qa-review` with no Finalize result validated in this session, such as on resume, is always presented. When Delivery returns blocked before its `Approved: local-qa-review` commit, the checkpoint stays pending and is presented, not approved automatically again.

After an automatic `local-qa-review` that Delivery recorded (its `Approved: local-qa-review — automatic (...)` entry is committed), the next checkpoint presentation or blocked or waiting report shows a **Skipped `local-qa-review`** bullet: first under What changed at a checkpoint, and right after the pause type and local branch line in a report. It holds what that checkpoint would have shown: the decision recorded; the Quality Gate and its reviewed head; the validations at that head; the commits from the last presented stage checkpoint's tip to the verified `<tip>`; and, when `implementation-approval` was approved automatically too, the implementation summary of the work done since then.
