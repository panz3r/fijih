---
name: fiji-reconcile-source
description: Detect and reconcile drift between approved FIJIₕ execution intent and its Jira product source. Use when the source revision changed after drafting.
---
# Reconcile FIJIₕ Source

1. Read the approved work item and its recorded source revision.
2. Fetch the current Jira issue without mutating it.
3. Compare product intent only: title, description, acceptance criteria, priority, links, and design references.
4. Classify each difference as editorial, additive, conflicting, or scope-removing.
5. Present conflicting or scope-changing differences at a required checkpoint.
6. After approval, update normalized acceptance criteria, tasks, source revision, and Change Log together.
7. Commit the reconciled work item.

Never silently overwrite approved execution decisions or synchronize implementation-only details back to the source. Do not push unless the invocation grants `may_push: true`.

Return `fiji/phase-result/v1` with phase `source-reconciliation` and transition `source-reconciled`; put adopted differences under `evidence`, the commit SHA under `artifacts.commits`, and unresolved risk under `risks`. Set `next_recommended_phase` to the phase this interrupt suspended, `plan` or `implementation`, and name it under `evidence.suspended_phase`; never recommend `implementation` for drift found during Plan, since Plan approval has not happened yet.

Before returning, run `{project-root}/.agents/skills/fiji-orchestrate-development/scripts/validate-phase-result` on the final result and include it as the passing `phase-result-schema` validation. Example:

```json
{
  "schema": "fiji/phase-result/v1",
  "phase": "source-reconciliation",
  "outcome": "success",
  "transition": "source-reconciled",
  "summary": "Adopted one additive acceptance criterion from the updated Jira issue; resuming the suspended Implementation.",
  "artifacts": {
    "changed_files": ["_plans/fiji-work-items/PROJ-123.md"],
    "commits": ["8b41d0e"]
  },
  "validations": [
    { "name": "phase-result-schema", "outcome": "passed" }
  ],
  "risks": [],
  "evidence": {
    "source_revision": "2026-09-22T08:30:00.000+0000",
    "suspended_phase": "implementation",
    "adopted_differences": [{ "kind": "additive", "summary": "New AC 4: export includes a header row." }]
  },
  "next_recommended_phase": "implementation"
}
```
