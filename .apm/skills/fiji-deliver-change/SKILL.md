---
name: fiji-deliver-change
description: Deliver a finalized FIJI change through change intent, push, pull request, Jira archival, cleanup, post-cleanup verification, and ready transition.
---
# Deliver FIJI Change

Follow the project's `AGENTS.md` and applicable `.github/instructions/*.instructions.md` (or equivalent) for branch, change-intent, and reviewer conventions. Own these ordered subphases:

1. **Delivery:** create required change intent, commit it, push, then create or update the draft GitHub pull request, request review, and record durable IDs and URLs. Always assign the pull request to the authenticated GitHub user and apply the `AI` label (every FIJI-authored change contains AI-generated code); also apply exactly one of `bug` (source Jira issue type is Bug/Defect) or `enhancement` (every other issue type).
2. **Jira archival:** after review remediation or final delivery succeeds, decide whether there is significant deferred work to report (see Jira Archival Comment). Only when there is, build the structured completion comment from final evidence, search the original Jira issue for `FIJI-ARCHIVE:<work-item-id>:<workflow-version>`, create/update/supersede idempotently, and verify by reading the durable comment. Otherwise skip posting and record the no-archival-needed decision in the Change Log.
3. **Cleanup:** record the archival decision (verified comment ID, or the no-archival-needed rationale), mark complete, delete only the exact work item, commit, and push.
4. **Ready transition:** reverify post-cleanup evidence and mark the GitHub PR ready. Do not transition the Jira issue: project automation owns every status change after `work-started`. Read the issue's current status once and report it under `evidence` as informational only; a status that has not caught up yet never blocks the transition.

## GitHub Pull Request Metadata

Every pull request FIJI creates or updates carries:

- Assignee: the authenticated GitHub user.
- Labels: `AI` always, plus exactly one of `bug` or `enhancement` derived from the source Jira issue's type.

## Jira Mutation Allowlist

| FIJI operation | Allowed mutation |
|---|---|
| Assign work item (Draft) | Assignee only |
| Transition work started (Implementation) | One status transition, matched dynamically |
| Archive work item (here) | At most one marked comment on the original issue, only when there is significant deferred work to report |

No other Jira field may be written by any phase. `work-started` is the only status FIJI ever writes; every later status change belongs to project automation and is read-only to FIJI.

## Jira Archival Comment

Post the archival comment only when there is a genuinely significant follow-up, deferred scope, known limitation, residual risk, or required operational/documentation action the user decided to leave for later. When implementation and review close out clean with nothing meaningful deferred, skip the comment entirely and record that decision (with a one-line rationale) in the work item's Change Log instead.

When posted, marker: `FIJI-ARCHIVE:<work-item-id>:<workflow-version>`. The comment includes implementation outcome, validation, durable links, follow-ups, leftovers, residual risks, and remaining operational or documentation work; only categories with genuine content are included.

Any failed or ambiguous Jira or GitHub mutation is `blocked`. Never duplicate the archival comment, delete before the archival decision (posted-and-verified comment, or recorded no-archival-needed rationale) is recorded, implement product changes, decide the quality gate, or mark ready on pre-cleanup evidence.

Return `fiji/phase-result/v1` for the completed subphase. Put Jira comment and PR IDs and URLs under `evidence`, commits under `artifacts.commits`, and use `next_recommended_phase` for the next valid subphase.
