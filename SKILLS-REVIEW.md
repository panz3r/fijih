# FIJIₕ Skill Review

The current quality status of every skill in the bundle for the 0.4.0 release (version 0.4.0-dev). Each skill was graded by a separate `rashomon:skill-reviewer` agent against the editing principles and the project rules in [AGENTS.md](AGENTS.md). Skills that changed in 0.4.0 were graded again; the others keep their 0.3.0 grade, shown in the Reviewed column.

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

| Skill | Reviewed | Grade | Principles | Open findings |
|---|:---:|:---:|:---:|:---:|
| `fiji-orchestrate-development` | 0.4.0 | **A** | 10/10 | 0 |
| `fiji-draft-work-item` | 0.3.0 | **A** | 10/10 | 0 |
| `fiji-reconcile-source` | 0.4.0 | **B** | 9/10 | 3 P2 |
| `fiji-implement-work-item` | 0.4.0 | **B** | 8/10 | 1 P2, 1 P3, 2 other |
| `fiji-quality-review` | 0.4.0 | **B** | 9/10 | 2 P2, 1 P3, 1 other |
| `fiji-finalize-work-item` | 0.4.0 | **B** | 8/10 | 3 P2, 2 P3 |
| `fiji-deliver-change` | 0.5.0-dev | **B** | 9/10 | 1 P3, 1 other |
| `fiji-address-pr-review` | 0.5.0-dev | **B** | 9/10 | 3 P2, 1 P3 |
| `fiji-retrospective` | 0.3.0 | **A** | 10/10 | 0 |
| `fiji-help` | 0.3.0 | **A** | 10/10 | 0 |
| `fiji-diagnostic` | 0.3.0 | **A** | 10/10 | 0 |
| `fiji-setup-project` | 0.4.0 | **B** | 9/10 | 1 P2, 2 P3 |
| `fiji-prepare-jira-issue` | 0.3.0 | **A** | 10/10 | 0 |

`fiji-orchestrate-development` and `fiji-deliver-change` were graded C and repaired to A within 0.4.0. `fiji-reconcile-source`, `fiji-implement-work-item`, and `fiji-quality-review` were graded C, had their P1 findings fixed, and were graded again. Every 0.4.0 grade records the text as it ships, and the open findings are listed in each skill's section below.

The key rules behind each grade are pinned by `grep -F` assertions in [scripts/validate](scripts/validate), so removing one fails CI.

## Per-skill results

### fiji-orchestrate-development: A

- **Bindings come from a script.** Before each spawn the orchestrator runs `model-binding` and passes its `model` and `effort` lines as printed, so it never works a tier out of `AI-MODELS.md` by hand.
- **Every Preflight probe is reported.** A tool the run did not probe reads `not probed`, and it is probed before a phase that depends on it. GitHub can be read with read-only `gh`.
- **Implementation approval only on risk.** A clean Implementation is approved automatically and recorded as such; a non-success result, a user question, a failed or unexplained `not-run` validation, a scope change, an `AGENTS.md` override, or a resume still stops for the user.
- **Three kinds of scope change.** A change needing new kinds of checks goes through a Plan amendment, a narrowing is recorded by Finalize, and any other settled change is applied inline by Implementation, with the user's words passed on verbatim.
- **New issues are not lost items.** Resume step 5 tells three cases apart:
  - A Jira issue with no work-item history is new, and routing row 3 starts Plan.
  - A work item that branch history shows existed blocks, naming the commit to restore.
  - When a branch or pull request exists but no work-item commit, the run blocks with that evidence, so the user decides how to continue.
- **Explicit version check.** `schema` must be `fiji/work-item/v1` and `workflow` must match the template. Any other value is contradictory state, reported with the found and installed values.
- **Every decision is routed.** Row 7 passes any decision at `source-reconciliation` or `review-remediation` to the owning phase, so no decision presents the checkpoint again. Row 8 defers to Checkpoint Approval for its exceptions, which are stated once.
- **Blocked reports name the fix.** A missing convention or tool names `/fiji-setup-project`, and a gap in the Jira issue names `/fiji-prepare-jira-issue`.
- *Optional notes (0.3.0):*
  - lifecycle.md's subphase list leaves out Base Sync and Stacked Pull Requests.
  - `lifecycle.checkpoint` is a free string in the frozen v1 schema.

### fiji-draft-work-item: A

- **Reads CI jobs itself.** The blocking-decision check accepts the repository's CI definitions as evidence for the job behind a `(verify: ci)` criterion, so the skill never asks the user for a job it can read.
- **Media-only issues.** With no description from the user and none already quoted, Plan blocks before creating a branch and never plans with no product source.
- **Targeted Repair section.** The repair procedure has its own section after the steps, with a one-line route at the top.

### fiji-reconcile-source: B

- **Settled differences stay settled.** A Jira difference that restores what a recorded user decision removed, or that matches a `Rejected:` Change Log entry, is listed as settled instead of adopted again; when Jira changes that item again, the new wording is a difference.
- **Unclear cases go to the user.** A difference that fits no kind, fits more than one, or needs a `(verify: ci)` tag, a new Testing Strategy check, or an Operational Requirements entry is conflicting. An unclear decision discards uncommitted edits and blocks with a question.
- **Decisions are tied to a revision.** A decision applies only while its checkpoint is pending and Jira still shows the revision the user saw; otherwise it is not applied, and the result says why.
- **The pending checkpoint survives lost context.** An escalation commits the checkpoint and its `Reconciliation risk:` entries before returning, and risks the user already accepted do not escalate again.
- **Open findings:**
  - P2: an approved difference that needs CI, Testing Strategy, or Operational Requirements changes has no route to a Plan amendment, and this skill cannot edit those sections.
  - P2: a decision that asks for more than the pending differences (for example, relaxing another criterion) has no rule.
  - P2: tasks mapped only to a criterion removed by an adopted difference have no rule.

### fiji-implement-work-item: B

- **State before code.** The first commit holds only the work-item file, the Jira work-started transition follows it, and a re-entry is counted once per trigger, so a resumed run never counts it twice.
- **Deferred is not missing.** `pending-ci` counts only on `(verify: ci)` criteria, a check the user deferred is recorded with their words, and a planned manual, live-app, or end-to-end check is never dropped silently: one that ran only in part becomes a user question, and one that could not run at all blocks.
- **Repairs finish the work.** A Targeted repair works its new tasks, then any earlier task still unchecked.
- **Strict CI evidence on `ci-fail`.** A run counts only on the same head or on one that differs only in the work-item file, and the newest completed run decides.
- **Open findings:**
  - P2: a retried Targeted repair has no check for its own earlier Change Log entry and tasks, so it can add them twice.
  - P3: a resumed run is not told it may skip the first commit when its writes are already recorded.
  - Grouping and ordering: the rules for a check that cannot run are spread over four places, and the numbered entry steps are not the order they run in.

### fiji-quality-review: B

- **Narrow mutation boundary.** The review's only write is one work-item commit; fixes go back to Implementation through a `quality-fail` re-entry.
- **Evidence threshold.** Only reproducible or directly evidenced issues are findings; a suspicion is residual risk that names what would confirm it, and residual risk alone never fails the gate.
- **Deferred is not missing.** A `(verify: ci)` criterion recorded `pending-ci` and a validation the Testing Strategy or project instructions leave to CI are deferred; a check the user deferred gives `concerns`.
- **Scoped re-review.** After user-requested rework the review is anchored on the recorded `Reviewed head`, and the gate is selected from its findings plus the earlier ones still present.
- **Open findings:**
  - P2: the Quality Gate section is not required to record a required validation that has not passed, which Implementation reads to add its re-entry task.
  - P2: on a scoped review, the criteria "the new tasks touch" have no observable test.
  - P3: no bound on the effort, or the location of scratch code, when reproducing a suspected blocking issue.
  - Grouping: the scoped-review rules are spread over three steps.

### fiji-finalize-work-item: B

- **Precise evidence, asymmetric outcome.** A task is evidenced by an entry citing an in-range commit, or for a manual check by the user's quoted result or deferral; an unchecked task without evidence blocks, and a checked one is reported, never unchecked.
- **Never makes up evidence.** Only records lagging behind committed evidence are updated.
- **A Scope record only narrows.** It checks that the change relaxes or removes criteria and needs no new work, keeps the user's wording and criterion numbers, and marks a handoff draft stale in the same commit.
- **Open findings:**
  - P2: "follow scope-record.md instead of the steps below" does not say which general rules (HEAD check, blocked result, result validation) still apply.
  - P2: a blocked Scope record result has no stated `phase`.
  - P2: "stale" records in step 3 have no observable test, and the Change Log is not stated to be append-only.
  - P3: `may_push: hold` and `evidence.held_commits` are not handled; a Scope record push has no rule for an unpushed commit that changes more than the work item.

### fiji-deliver-change: B

Graded again in the 0.5.0 cycle, after post-cleanup reverification moved to deciding each required check across the counted heads; the rounds before found and fixed gaps for checks from outside GitHub Actions, skipped jobs, checks that are not required, a merged pull request's mergeability, and the `isRequired` fallback. The final round's P2 (a required workflow never triggered on the branch) was fixed after the grade.

- **Post-cleanup CI judged on every counted head.** Each required check is decided by its latest completed result where it actually ran, on the tip or on an earlier head that differs only in the work-item file, so Cleanup's push can neither hide nor fake a result. A check that is not required never blocks.
- **One question, then stop.** A conflicting pull request, or a failed check on a branch behind its base, offers one merge; failed checks get one question that accepts them for the session or stops. Base Sync only merges, and aborts on a conflict with the exact commands to resolve it.
- **Approvals per reviewer.** Each human reviewer's latest review that is not `COMMENTED` counts, and only when it is `APPROVED`; author and bot reviews never count.
- **One handoff comment, one final push.** The handoff posts exactly one comment under its marker and reads it back; Cleanup deletes the work item in one commit and pushes it with the Record's held commit.
- **Open findings:**
  - P3: when Cleanup re-runs after the work item is deleted, its handoff-decision gate does not say where to look for the decision.
  - Deduplication: the merged-pull-request approvals exemption and the run-counting rule are each stated twice.
### fiji-address-pr-review: B

Graded again in the 0.5.0 cycle, after review-body findings were added; earlier rounds found and fixed three P1 gaps between them and the reply, escalation, and hold paths.

- **Complete review coverage.** Unresolved threads, changes-requested reviews still in effect, and each request or question in an approving or commented review's body (keyed `<review ID>#<n>`) are findings, each with its own reply route. A question already answered in a later conversation comment is `already-addressed`, and a finding already awaiting its reviewer gets no duplicate reply.
- **Durable fixes only.** A fix counts only when its affected validation passes; otherwise it is reverted before the push, the thread stays open, and the reply names the failed validation.
- **Scoped writes.** One list states everything the skill may change, and draft/ready state and Jira stay with `fiji-deliver-change`.
- **Open findings:**
  - P2: a decision at `review-remediation` that does not answer an open `clarification-required` question has no rule for that finding.
  - P2: in the Copilot pass, no precedence between a `ci-unmet` criterion and an open `clarification-required` finding.
  - P2: reverting a failing fix commit that also holds another finding's working fix has no rule.
  - P3: no stop rule when Copilot posts new findings after the last allowed round.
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
- **Separate statuses.** Artifact presence and audit-proven integrity are separate checks. `restart needed` is an MCP ownership status, and drift that `--frozen` does not clear is reported for a manual fix, with no repeated command.

### fiji-setup-project: B

- **One confirmation.** Conventions are inferred from repository evidence with their source cited, and the user is asked only about gaps that block a run or sources that conflict.
- **Accurate change reports.** Snapshots before and after each APM command, including gitignored deploy directories and user-level MCP files, keep the report from blaming APM for the user's edits.
- **No unrequested writes.** APM-managed files change only through APM, nothing is committed, and agent files for model routing are created only on a separate, explicit acceptance.
- **Open findings:**
  - P2: the model-routing status (`available`, `unavailable`, `off`) has no rule for when each applies and does not match the Output statuses or what the orchestrator's Preflight reports.
  - P3: no fallback when the reference files are not installed yet; no route for reading the target version's routing reference in an upgrade preview.

### fiji-prepare-jira-issue: A

- **Deterministic format.** The skill reads the 10 most recent issues of the same type, and defines the target's author for a new issue, a follow-up, and a split slice.
- **Readiness matches Plan.** A Rule 1 gap (media only) is reported with the description question the orchestrator will ask.
- **Fallbacks.** A follow-up with no matching run, or with no GitHub tools, still drafts and reports what it could not read under Grounding. The output covers checked-but-unchanged issues and drafts not yet in Jira.
- *Optional notes:* the description has no trigger phrase for follow-ups, and the Bug/Task skeleton has no Decisions heading.
