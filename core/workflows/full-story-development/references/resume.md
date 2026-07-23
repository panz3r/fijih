# Resume Protocol

1. Search `_plans/fiji-work-items/` for the explicit path, source key, or work-item ID.
2. When exactly one active item matches, read it completely.
3. When multiple items match or no identifier was supplied, ask the user to select one.
4. When the item is absent, first test for verified cleanup evidence: a cleanup commit that deletes the exact work-item path, final archive evidence when applicable, and a branch tip containing that cleanup commit. If verified, do not restore the item; route to Ready transition.
5. Only when verified cleanup evidence is absent is the work item unexpectedly missing. Restore the latest committed copy from branch history through the owning mutation agent. If no committed copy exists, reconstruct conservatively from Jira, git, GitHub, and project policy, mark unknowns, and require confirmation before mutation.
6. Validate schema version, workflow version, status, phase, checkpoint, attempt count, source revision, branch, pull request, and Jira archive comment ID.
7. Verify the latest phase evidence against durable state.

Expected absence after verified cleanup always takes precedence over restoration or reconstruction.

## Resume Routing

| Observed state | Action |
|---|---|
| No work item and source ID supplied | Preflight, then Draft |
| Draft with pending approval | Present Draft checkpoint |
| Approved Draft | Implementation |
| Active Implementation | Resume Implementation from first incomplete task |
| Implementation complete with pending approval | Present Implementation checkpoint |
| Quality review with `FAIL` | Targeted remediation |
| Quality review with `PASS` or policy-accepted `CONCERNS` | Present Quality checkpoint or Finalization |
| Finalized with no delivery evidence | Delivery according to code-host provider |
| GitHub draft pull request with pending findings | Review remediation |
| Review clear and Jira-backed with no archive comment ID | Jira archival |
| Review clear and local-tracked, or Jira archive verified | Work-item cleanup |
| Work item absent and cleanup commit verified | Ready transition |
| Ready GitHub pull request or verified Git branch, plus configured tracker state | Complete |
| Contradictory or unverifiable state | Block and present evidence |

Never infer checkpoint approval from phase completion, commit existence, Jira status, or pull-request state.
