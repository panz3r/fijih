---
name: fiji-reconcile-source
description: Detect and reconcile drift between approved FIJI execution intent and its Jira or local product source. Use when the source revision changed after drafting.
---
# Reconcile FIJI Source

1. Read the approved work item and its recorded source revision.
2. Fetch the current source without mutating it.
3. Compare product intent only: title, description, acceptance criteria, priority, links, and design references.
4. Classify each difference as editorial, additive, conflicting, or scope-removing.
5. Present conflicting or scope-changing differences at a required checkpoint.
6. After approval, update normalized acceptance criteria, tasks, source revision, and Change Log together.
7. Commit the reconciled work item.

Never silently overwrite approved execution decisions or synchronize implementation-only details back to the source.

Return `fiji/phase-result/v1` with phase `source-reconciliation`; put adopted differences under `evidence`, the commit SHA under `artifacts.commits`, and unresolved risk under `risks`.
