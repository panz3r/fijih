# Resume Protocol

1. Search `_plans/fiji-work-items/` for the explicit path, source key, or work-item ID.
2. When exactly one active item matches, read it completely.
3. When multiple items match or no identifier was supplied, ask the user to select one.
4. When the item is absent, first test for verified cleanup evidence: a cleanup commit that deletes the exact work-item path, final context-handoff evidence when applicable, and a branch tip containing that cleanup commit. If verified, do not restore the item; route to Ready transition.
5. Only when verified cleanup evidence is absent is the work item unexpectedly missing. Restore the latest committed copy from branch history through the owning mutation agent. If no committed copy exists, reconstruct conservatively from Jira, git, GitHub, and the project's `AGENTS.md`/instructions, mark unknowns, and require confirmation before mutation.
6. Validate schema version, workflow version, status, phase, checkpoint, attempt count, source revision, branch, pull request, and Jira context handoff comment ID.
7. Verify the latest phase evidence against durable state.

Expected absence after verified cleanup always takes precedence over restoration or reconstruction.

## Resume Routing

| Observed state | Action |
|---|---|
| No work item and source ID supplied | Preflight, then Plan |
| Plan with pending approval | Present Plan checkpoint (verify first) |
| Approved Plan | Implementation |
| Active Implementation | Resume Implementation from first incomplete task |
| Implementation complete with pending approval | Present Implementation checkpoint (verify first) |
| Local QA review with `FAIL` | Re-enter Implementation (same stage, `lifecycle.attempt` incremented) |
| Local QA review with `PASS` or policy-accepted `CONCERNS`, finalize not yet run | Run `fiji-finalize-work-item`, then present the Local QA review checkpoint |
| Local QA review checkpoint pending (finalize already complete) | Present Local QA review checkpoint (no verify) |
| Approved Local QA review with no delivery evidence | Push and remote reviews (Delivery stage) |
| GitHub draft pull request with pending findings | Review remediation interrupt |
| Review clear with no recorded handoff decision | Continue Delivery stage: Jira context handoff |
| Jira context handoff decision recorded (verified comment or no-handoff-needed rationale) | Continue Delivery stage: cleanup |
| Work item absent and cleanup commit verified | Present Ready checkpoint (verify first) |
| Ready GitHub pull request | Complete |
| Source revision drifted after Plan approval | Source reconciliation interrupt |
| Contradictory or unverifiable state | Block and present evidence |

Never infer checkpoint approval from phase completion, commit existence, Jira status, or pull-request state.
