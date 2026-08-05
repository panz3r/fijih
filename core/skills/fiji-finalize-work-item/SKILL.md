---
name: fiji-finalize-work-item
description: Reconcile a FIJI work item's tasks, files, implementation evidence, validation, quality gate, and change history before delivery.
---
# Finalize FIJI Work Item

1. Require an approved quality gate per the quality-review phase contract.
2. Reconcile every task and acceptance criterion against committed evidence.
3. Correct stale File List, Implementation Record, Validation Evidence, Review Record, and Change Log entries.
4. Record residual risks, follow-ups, leftovers, deferred scope, and operational or documentation actions explicitly.
5. Set lifecycle phase to `finalization`; do not set terminal completion yet.
6. Commit the reconciled work item.

Do not change product source, erase unresolved findings, or delete the work item.

Return `fiji/phase-result/v1` with phase `finalization`; put the work-item commit under `artifacts.commits`, the follow-up summary under `evidence`, residual risk under `risks`, and `delivery` in `next_recommended_phase`.
