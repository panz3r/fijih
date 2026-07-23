---
name: fiji-address-pr-review
description: Triage and remediate findings on an active FIJI pull request through fixes, validation, replies, thread resolution, and re-review.
---
# Address FIJI Pull Request Review

1. Read the active pull request, checks, reviews, comments, threads, work item, and branch diff.
2. Classify every active finding as valid, already addressed, not applicable, or clarification required.
3. For each valid finding, make the smallest in-scope fix, add focused verification, and commit coherent remediation with work-item evidence.
4. Reply with concrete evidence; resolve only after the provider confirms the reply and fix are durable.
5. Run affected project validation, push, and request re-review when required.
6. Repeat within workflow retry limits until no blocking finding remains.

Do not dismiss valid findings without evidence, expand product scope, alter acceptance criteria, archive the work item, or mark the PR ready.

Return `fiji/phase-result/v1` with phase `review-remediation`; put finding dispositions under `evidence`, changed files and commits under `artifacts`, and unresolved risk under `risks`.
