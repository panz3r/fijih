# FIJIₕ Skill Review

The current quality status of every skill in the bundle, as reviewed for the 0.3.0 release (version 0.3.0-dev). The review started at commit `7cb44f2` and ran three rounds:

1. A separate `rashomon:skill-reviewer` agent graded each skill against the editing principles and the project rules in [AGENTS.md](AGENTS.md). This was the first review of `fiji-prepare-jira-issue`.
2. The findings were fixed, and every skill was graded again from scratch.
3. A final check, limited to P1 and P2 findings, confirmed the fixes from round 2 and the ones it prompted.

## How to read the scores

- **Grade** is the reviewer's verdict:
  - **A**: no P1 or P2 findings, and all 10 editing principles pass.
  - **B**: no P1 findings, and at least 7 principles pass.
  - **C**: any P1 finding, or fewer than 7 principles passing.
- **Principles** counts how many of the 10 editing principles pass fully: context efficiency, deduplication, grouping, measurability, positive form, consistent notation, explicit prerequisites, priority ordering, scope boundaries, and work proportionality.
- **Finding severity**:
  - **P1**: an agent can plausibly take a different, wrong action, or a rule is stated only as a prohibition.
  - **P2**: a structural or gating gap.
  - **P3**: a missing stop condition or fallback.

## Scores

| Skill | First grade | Grade | Principles | Open findings |
|---|:---:|:---:|:---:|:---:|
| `fiji-orchestrate-development` | C (7/10) | **A** | 10/10 | 0 |
| `fiji-draft-work-item` | B (9/10) | **A** | 10/10 | 0 |
| `fiji-reconcile-source` | C (9/10) | **A** | 10/10 | 0 |
| `fiji-implement-work-item` | C (7/10) | **A** | 10/10 | 0 |
| `fiji-quality-review` | C (10/10) | **A** | 10/10 | 0 |
| `fiji-finalize-work-item` | C (9/10) | **A** | 10/10 | 0 |
| `fiji-deliver-change` | B (9/10) | **A** | 10/10 | 0 |
| `fiji-address-pr-review` | C (7/10) | **A** | 10/10 | 0 |
| `fiji-retrospective` | B (8/10) | **A** | 10/10 | 0 |
| `fiji-help` | B (9/10) | **A** | 10/10 | 0 |
| `fiji-diagnostic` | C (8/10) | **A** | 10/10 | 0 |
| `fiji-setup-project` | C (9/10) | **A** | 10/10 | 0 |
| `fiji-prepare-jira-issue` | A (10/10) | **A** | 10/10 | 0 |

Most of the first-round findings came from the two skills added in 0.3.0, `fiji-setup-project` and `fiji-prepare-jira-issue`. Older skills still routed install, upgrade, and follow-up work the way they did before those skills existed.

The key rules behind each grade, including every rule a review fix added, are pinned by `grep -F` assertions in [scripts/validate](scripts/validate), so removing one fails CI.

## Per-skill results

### fiji-orchestrate-development: A

- **New issues are not lost items.** Resume step 5 now tells three cases apart:
  - A Jira issue with no work-item history is new, and routing row 3 starts Plan.
  - A work item that branch history shows existed blocks, naming the commit to restore.
  - When a branch or pull request exists but no work-item commit, the run blocks with that evidence, so the user decides how to continue.
- **Explicit version check.** `schema` must be `fiji/work-item/v1` and `workflow` must match the template. Any other value is contradictory state, reported with the found and installed values.
- **Every decision is routed.** Row 7 passes any decision at `source-reconciliation` or `review-remediation` to the owning phase, so a decision other than an approval no longer presents the checkpoint again. Row 8 defers to Checkpoint Approval for its exceptions, which are stated once.
- **Blocked reports name the fix.** A missing convention or tool names `/fiji-setup-project`, and a gap in the Jira issue names `/fiji-prepare-jira-issue`.
- *Optional notes:*
  - lifecycle.md's subphase list leaves out Base Sync and Stacked Pull Requests.
  - `lifecycle.checkpoint` is a free string in the frozen v1 schema.

### fiji-draft-work-item: A

- **Reads CI jobs itself.** The blocking-decision check accepts the repository's CI definitions as evidence for the job behind a `(verify: ci)` criterion, so the skill no longer asks the user for a job it can read.
- **Media-only issues.** With no description from the user and none already quoted, Plan blocks before creating a branch, instead of planning with no product source.
- **Targeted Repair section.** The repair procedure has its own section after the steps, with a one-line route at the top.

### fiji-reconcile-source: A

- **Write scope in one place.** One statement lists what the skill changes. It stages only the work-item file and blocks on uncommitted work-item changes, so it never commits another phase's edits.
- **Every decision is applied.** After any decision, editorial and additive differences are adopted unless rejected, and conflicting or scope-removing ones only when approved. An unclear decision blocks with a question.
- **Risks survive.** A pending risk keeps the checkpoint over step 6's reset. A step-5 escalation records its new risks, so they are not escalated a second time.

### fiji-implement-work-item: A

- **One first commit.** The entry gate says which writes go in the first work-item commit and that the Jira transition follows it.
- **`ci-fail` re-entries measure on CI.** `pending-ci` does not satisfy a criterion the re-entry targets. The re-entry:
  - blocks without push rights;
  - names the runs it watches, and blocks when one is still running once the wait budget is spent;
  - records results in the canonical `ci-met`/`ci-unmet` line.

### fiji-quality-review: A

- **One current gate.** Each review replaces the Quality Gate section. A scoped `user-request` review carries forward the earlier findings and risks still present outside its scope, so Implementation never re-tasks fixed findings and Finalize keeps accepted follow-ups.
- **Non-overlapping gates.** `pass` excludes residual risk. Residual risk never makes the gate `fail`: a suspected blocker must be reproduced as a `blocking` finding first.

### fiji-finalize-work-item: A

- **Checks evidence without writing it.** A task's evidence must cite a commit in range. A missing Implementation Record entry, commit citation, or Validation Evidence line stays missing and is reported, never backfilled.

### fiji-deliver-change: A

- **Exactly one handoff comment.**
  - Before posting, the skill confirms it can edit or delete the existing marked comment.
  - When it can do neither, or when several marked comments exist, it posts nothing and blocks with the approved text.
- **Human-reviewer findings defined in the skill.** Both the Jira handoff gate and post-cleanup reverification count changes-requested reviews, not only threads.
- **Base checks against a fetched base.** Post-cleanup reverification and Base Sync:
  - fetch `origin/<base>` first and block when the fetch fails;
  - treat every `merge-base` exit code other than 0 and 1 as an error;
  - take the head branch from the pull request.
- *Optional notes:* the case where the QA Engineer is the pull request author is not settled, and the description does not mention Stacked Pull Requests.

### fiji-address-pr-review: A

- **Changes-requested reviews are findings.** In Review remediation, the skill classifies a changes-requested review with no threads, replies to it, records it, and requests its reviewer again; it never dismisses the review.
- **Bounded Copilot wait.** The skill polls for 15 minutes, or the limit `AGENTS.md` sets, before blocking.
- **No lost writes on a block.** Every blocked result, hold included, commits its pending work-item writes. The only exceptions are the scope-change block and the wrong-HEAD block.

### fiji-retrospective: A

- **Classification section.** Items are classified as learnings, feedback, or both, or as product follow-ups that go to `/fiji-prepare-jira-issue follow-up from <Jira ID>`.
- **Diagnostic gate.** The skill runs `fiji-diagnostic` read-only before classifying an install problem. A `mismatch`, `restart needed`, or APM-side issue stays out of FIJIₕ feedback.

### fiji-help: A

- **Install state goes to setup.** A missing lock or a lock that disagrees with `apm.yml` routes to `/fiji-setup-project`. A missing prerequisite goes to setup, to diagnostic, or gets `restart needed`.
- **One recommendation.** An install or prerequisite fix comes first, followed by the routed command to run after it.
- **Missing work items match resume.** The three step 5 cases are reported the same way the orchestrator handles them.

### fiji-diagnostic: A

- **Scope boundary.** Install, upgrade, and readiness belong to `fiji-setup-project`. This skill checks only that the install matches its lock.
- **No destructive repair.** A lock-only install or a version bump routes to `/fiji-setup-project`, so `apm install` cannot silently drop FIJIₕ or skip the upgrade review.
- **Separate statuses.** Artifact presence and audit-proven integrity are separate checks. `restart needed` is an MCP ownership status, and drift that `--frozen` does not clear is reported for a manual fix instead of repeating the command.

### fiji-setup-project: A

- **Installs the chosen version.** When `apm.yml` already declares FIJIₕ, its ref is set to the target before `apm install`.
- **Mode from repository state.** A bare invocation (for example, one routed from help or diagnostic) takes its mode from repository state, so a version bump is completed rather than audited in a loop.
- **APM minimum.** A changelog delta that raises the minimum APM version stops APM commands. When the delta can only be read after the install, the minimum is reported as `unchecked before install`.
- **Complete change list.** Change attribution hashes gitignored deploy directories and user-level MCP files, or lists them as `not checked`. Figma is reported as `conditional`.
- *Optional notes:*
  - The description is about 365 characters, against a 200-character target.
  - A readiness check runs `apm install --frozen` on drift without asking.
  - Whether the lock-only drop path also needs `apm prune` was not verified against APM's documentation.

### fiji-prepare-jira-issue: A

- **Deterministic format.** The skill reads the 10 most recent issues of the same type, and defines the target's author for a new issue, a follow-up, and a split slice.
- **Readiness matches Plan.** A Rule 1 gap (media only) is reported with the description question the orchestrator will ask.
- **Fallbacks.** A follow-up with no matching run, or with no GitHub tools, still drafts and reports what it could not read under Grounding. The output covers checked-but-unchanged issues and drafts not yet in Jira.
- *Optional notes:* the description has no trigger phrase for follow-ups, and the Bug/Task skeleton has no Decisions heading.
