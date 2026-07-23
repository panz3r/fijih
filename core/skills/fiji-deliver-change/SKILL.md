---
name: fiji-deliver-change
description: Deliver a finalized FIJI change through change intent, push, pull request, Jira archival, cleanup, post-cleanup verification, and ready transition.
---
# Deliver FIJI Change

Follow project and provider policy exactly. Own these ordered subphases, skipping only phases that the installed lifecycle explicitly marks inapplicable to the configured providers:

1. **Delivery:** create required change intent, commit it, push when configured, and for GitHub create or update the draft pull request, request review, and record durable IDs and URLs.
2. **Jira archival:** for Jira-backed work only, after review remediation or final Git delivery succeeds, build the structured completion comment from final evidence. Search the original issue for `FIJI-ARCHIVE:<work-item-id>:<workflow-version>`; create, update, or supersede idempotently and verify by reading the durable comment.
3. **Cleanup:** record the verified Jira comment ID when applicable, mark complete, delete only the exact work item, commit, and push when configured.
4. **Ready transition:** reverify provider-applicable post-cleanup evidence; mark a GitHub PR ready and apply configured tracker status, or report a verified ready Git branch.

Any failed or ambiguous provider mutation is `blocked`. Never duplicate the archival comment, delete before archival verifies, implement product changes, or mark ready on pre-cleanup evidence.

Return `fiji/phase-result/v1` for the completed subphase. Put provider IDs and URLs under `evidence`, commits under `artifacts.commits`, and use `next_recommended_phase` for the next valid subphase.
