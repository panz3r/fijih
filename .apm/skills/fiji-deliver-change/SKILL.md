---
name: fiji-deliver-change
description: Deliver a finalized FIJI change through change intent, push, pull request, Jira archival, cleanup, post-cleanup verification, and ready transition.
---
# Deliver FIJI Change

Follow project and workflow policy exactly. Own these ordered subphases:

1. **Delivery:** create required change intent, commit it, push, then create or update the draft GitHub pull request, request review, and record durable IDs and URLs.
2. **Jira archival:** after review remediation or final delivery succeeds, build the structured completion comment from final evidence. Search the original Jira issue for `FIJI-ARCHIVE:<work-item-id>:<workflow-version>`; create, update, or supersede idempotently and verify by reading the durable comment.
3. **Cleanup:** record the verified Jira comment ID, mark complete, delete only the exact work item, commit, and push.
4. **Ready transition:** reverify post-cleanup evidence; mark the GitHub PR ready and apply the configured Jira status.

Any failed or ambiguous Jira or GitHub mutation is `blocked`. Never duplicate the archival comment, delete before archival verifies, implement product changes, or mark ready on pre-cleanup evidence.

Return `fiji/phase-result/v1` for the completed subphase. Put Jira comment and PR IDs and URLs under `evidence`, commits under `artifacts.commits`, and use `next_recommended_phase` for the next valid subphase.
