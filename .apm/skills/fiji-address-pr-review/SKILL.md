---
name: fiji-address-pr-review
description: Triage and remediate findings on an active FIJIₕ pull request through fixes, validation, replies, thread resolution, and re-review.
---
# Address FIJIₕ Pull Request Review

This skill runs in two distinct contexts, told by the orchestrator's invocation: the Automated review stage's Copilot-findings pass (PR still draft, no human reviewers requested yet) and the Remote reviews and handoff stage's on-risk Review remediation interrupt (human-reviewer findings, after the PR has been marked ready). The procedure is identical in both; only the source of findings and the reported phase differ.

1. Read the active pull request, checks, reviews, comments, threads, work item, and branch diff.
2. Classify every active finding as valid, already addressed, not applicable, or clarification required.
3. For each valid finding, make the smallest in-scope fix, add focused verification, and commit coherent remediation with work-item evidence.
4. Reply with concrete evidence; resolve only after GitHub confirms the reply and fix are durable.
5. Run affected project validation, push, and request re-review when required.
6. Repeat within workflow retry limits until no blocking finding remains.

Do not dismiss valid findings without evidence, expand product scope, alter acceptance criteria, hand off Jira context, or mark the PR ready — marking ready stays owned by `fiji-deliver-change`'s Ready-for-review subphase, gated by its own checkpoint, in both contexts.

Return `fiji/phase-result/v1` with phase `automated-review` when remediating Copilot's findings, or `review-remediation` when remediating human-reviewer findings; put finding dispositions under `evidence`, changed files and commits under `artifacts`, and unresolved risk under `risks`.
