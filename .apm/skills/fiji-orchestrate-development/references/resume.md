# Resume Protocol

1. Search `_plans/fiji-work-items/` for the explicit path, source key, or work-item ID.
2. When exactly one active item matches, read it completely.
3. When multiple items match or no identifier was supplied, ask the user to select one. Several items matching one source key is expected when a Jira issue has sibling work items (`<KEY>` and `<KEY>-<suffix>`, same `source.key`).
4. When the item is absent, first test for verified cleanup evidence: a cleanup commit that deletes the exact work-item path, final context-handoff evidence when applicable, and a branch tip containing that cleanup commit. If verified, do not restore the item; route to post-cleanup reverification.
5. Only when verified cleanup evidence is absent is the work item unexpectedly missing. Restore the latest committed copy from branch history through the owning mutation agent. If no committed copy exists, reconstruct conservatively from Jira, git, GitHub, and the project's `AGENTS.md`/instructions, mark unknowns, and require confirmation before mutation.
6. Validate schema version, workflow version, status, phase, checkpoint, attempt count (one plus the number of `Re-entry` Change Log entries, per [lifecycle.md](lifecycle.md)'s Attempt Counter), source revision, branch, base branch (read a missing `artifacts.base_branch` as `null`: work items created before the field existed lack it), pull request, and Jira context handoff comment ID.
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
| Local QA review with `FAIL` | Re-enter Implementation with reason `quality-fail` (Attempt Counter in [lifecycle.md](lifecycle.md)) |
| Local QA review, Ready-for-review, or Jira handoff checkpoint answered with a request for more work | Re-enter Implementation with reason `user-request` (User-requested rework in [lifecycle.md](lifecycle.md)) |
| Local QA review with `PASS` or `CONCERNS`, finalize not yet run | Run `fiji-finalize-work-item`, then present the Local QA review checkpoint |
| Local QA review checkpoint pending (finalize already complete) | Present Local QA review checkpoint (no verify) |
| Approved Local QA review with no delivery evidence | Automated review stage: push, draft PR, request Copilot review |
| Approved Local QA review after `user-request` rework, pull request already open | Continue Automated review: push, re-request Copilot review on the existing pull request |
| Draft PR with pending Copilot findings | Continue Automated review: `fiji-address-pr-review` remediates Copilot's findings |
| `(verify: ci)` criterion still `pending-ci`, or measured on a head that no longer counts for the tip | Continue Automated review: measure on the current head |
| `(verify: ci)` criterion `ci-unmet` | Re-enter Implementation with reason `ci-fail` and `may_push: true` (CI-Verified Acceptance Criteria in [lifecycle.md](lifecycle.md)) |
| Copilot findings clear, checkpoint pending | Present Ready-for-review checkpoint (verify first) |
| Approved Ready-for-review with PR still draft | Remote reviews and handoff stage: mark PR ready, request human reviewers |
| Approved Ready-for-review with PR already ready after `user-request` rework | Continue Remote reviews and handoff: skip marking ready; re-request review from human reviewers whose reviews predate the rework commits |
| GitHub ready pull request with pending human-reviewer findings | Review remediation interrupt |
| Human review clear with no recorded handoff decision | Continue Remote reviews and handoff: draft Jira context handoff |
| Human review clear with a handoff draft marked stale | Continue Remote reviews and handoff: rewrite the handoff draft from current evidence, then present the Jira handoff checkpoint |
| Jira handoff checkpoint pending | Present Jira handoff checkpoint (verify first) |
| Jira handoff decision recorded (verified comment or no-handoff-needed rationale) | Continue Remote reviews and handoff: cleanup |
| Work item absent and cleanup commit verified | Post-cleanup reverification (automatic) |
| Post-cleanup reverification clean | Complete |
| Source revision drifted after Plan approval | Source reconciliation interrupt |
| `artifacts.base_branch` names a sibling branch whose pull request has merged | Run `fiji-deliver-change`'s Stacked Pull Requests step (retarget or block), then resume the current stage |
| Contradictory or unverifiable state | Block and present evidence |

Never infer checkpoint approval from phase completion, commit existence, Jira status, or pull-request state.
