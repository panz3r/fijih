# FIJIₕ Skill Review

The current quality status of every skill in the bundle for the 0.5.0 release (version 0.5.0-dev). Each skill was graded by a separate `rashomon:skill-reviewer` agent against the editing principles and the project rules in [AGENTS.md](AGENTS.md). Skills that changed in 0.5.0 were graded again; the others keep their earlier grade, shown in the Reviewed column.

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
| `fiji-orchestrate-development` | 0.5.0-dev | **B** | 9/10 | 4 P3, 1 other |
| `fiji-draft-work-item` | 0.5.0-dev | **B** | 8/10 | 2 other |
| `fiji-reconcile-source` | 0.4.0 | **B** | 9/10 | 3 P2 |
| `fiji-implement-work-item` | 0.5.0-dev | **B** | 8/10 | 0 |
| `fiji-quality-review` | 0.5.0-dev | **B** | 8/10 | 1 P3 |
| `fiji-finalize-work-item` | 0.5.0-dev | **A** | 10/10 | 4 P3 |
| `fiji-deliver-change` | 0.5.0-dev | **A** | 10/10 | 0 |
| `fiji-address-pr-review` | 0.5.0-dev | **A** | 10/10 | 0 |
| `fiji-retrospective` | 0.3.0 | **A** | 10/10 | 0 |
| `fiji-help` | 0.3.0 | **A** | 10/10 | 0 |
| `fiji-diagnostic` | 0.3.0 | **A** | 10/10 | 0 |
| `fiji-setup-project` | 0.4.0 | **B** | 9/10 | 1 P2, 2 P3 |
| `fiji-prepare-jira-issue` | 0.3.0 | **A** | 10/10 | 0 |

`fiji-orchestrate-development` and `fiji-deliver-change` were graded C and repaired to A within 0.4.0. `fiji-reconcile-source`, `fiji-implement-work-item`, and `fiji-quality-review` were graded C, had their P1 findings fixed, and were graded again. Every 0.4.0 grade records the text as it ships, and the open findings are listed in each skill's section below.

In the 0.5.0 cycle, the approval and re-entry simplifications (#81) touched seven skills. The first round graded five of them C, for gaps between the new rules and existing ones; the second round found no P1 left; and `fiji-orchestrate-development` was graded a third time after its P2s were fixed. Findings fixed after a skill's last grade are not listed as open.

The key rules behind each grade are pinned by `grep -F` assertions in [scripts/validate](scripts/validate), so removing one fails CI.

## Per-skill results

### fiji-orchestrate-development: B

- **Bindings come from a script.** Before each spawn the orchestrator runs `model-binding` with that spawn's own flags and sets the spawning tool's model and effort from its `model` and `effort` lines, so it never works a tier out of `AI-MODELS.md` by hand.
- **Every Preflight probe is reported.** A tool the run did not probe reads `not probed`, and it is probed before a phase that depends on it. GitHub can be read with read-only `gh`.
- **Approvals that state their changes hold.** A conditional approval ("approve, but change …", "fix X, then approve") routes as rework, then approves its checkpoint, and those the rework reaches first, only when verification shows the rework did exactly that: no new risk the user did not see, no other criterion, and never a rewritten Jira handoff draft or a Plan amendment the user did not see.
- **Implementation approval only on risk.** A clean Implementation is approved automatically; a non-success result, a user question, a failed or unexplained `not-run` validation (one with unchanged inputs is explained, and checked with `git log`), a scope change, an `AGENTS.md` override, or a resume still stops for the user.
- **Scope changes sized to their effect.** Only a new or changed CI-measured criterion, a new kind of check, or an Operational Requirements change runs a Plan amendment; relaxing a criterion its evidence already meets is a narrowing, and an approved amendment that adds no task returns to where it interrupted the run without an Implementation re-entry.
- **CI claims are checked before they become questions.** The orchestrator reads the CI evidence behind a phase's question itself, and a criterion unmet because of how it is measured becomes a question, not a `ci-fail` fix round.
- **Every decision is routed.** Row 7 passes any decision at `source-reconciliation` or `review-remediation` to the owning phase, and row 8 takes a conditional approval until its rework has run.
- **A terminal list that fits the checks** (#89). The read-only git list adds `git rev-list`, `git merge-base`, and `git diff` between commits; base containment is taken from a local commit, a GitHub compare, or the owning phase, and an unfetched base tip is unavailable evidence; shell readers, `git fetch`, and `git merge-tree` stay out. The modification review's P1 (a prohibition before its safe route) and three P2s were fixed, and its confirmation round graded the change A; a sample run then showed shell reads batched into allowed calls, so the list now covers every command in a shell call, names the read tool's offset and limit, and allows output filters (re-graded A); the grade above stays B for the open findings below.
- **The four commands runs still added** (#102). A dry-run fetch, `ls` and `find`, and `gh auth status` are named off the list, with the search tool for directory listings and a `gh api` GET of the repository as the GitHub probe. A session-wide permission deny was rejected because it would also bind the phases that must fetch; `fiji-retrospective` reports off-list commands instead. The ban covers working-tree reads only, so the listed `git show` and `git ls-files` stay allowed (the first round's P1); a redirect belongs to its command unless it writes a file, and commands run from the project root without `cd`. The confirmation round graded B at 9/10 on two P3-level wording gaps, both fixed after the grade. A sample run then showed `jq` read directly on phase result files as the main remaining habit, so that one use is allowed.
- **Briefs stay within the owning skill** (#95). The orchestrator passes each input as its source gives it and adds no directive; a decision that needs more than the skill allows goes through a scope change, the next checkpoint, or a block naming the user's own step; requests a phase declined (`evidence.declined_requests`) are reported as the orchestrator's error. A Ready-for-review result after a rework of a ready pull request is accepted only once every reviewer whose latest review is on pre-rework code is re-requested. The first review's three P1s (declined requests under `risks`, unreachable routes, and a re-run that overwrote the pending checkpoint) were fixed and the confirmation round graded the change A.
- **Both binding parameters on every spawn** (#97). Step 5 names the tool's model and effort parameters, maps the printed model to the tool's short name, and keeps the model when the tool cannot take the effort (only a rejected model falls back to `inherit`); dispatch reports and checkpoints name what each spawn passed, not the binding. The first round graded C at 6/10: its P1 was that an unsupported effort sent the whole spawn back to `inherit`, and its P2 was lifecycle.md still saying reports name the binding. Both were fixed with the P3s, and the confirmation round graded A at 10/10; its two P3 wording points were applied after the grade.
- **`git status` that cannot rewrite the index** (#99). The allowlist grants `git --no-optional-locks status` instead of plain `git status`, which refreshes `.git/index` when stat data is stale and can take the lock a phase's commit needs; `verify-git-evidence` uses the same form for its clean check, with a test. Graded A at 9/10 with no P1 or P2.
- **A base that is not local is not false evidence** (#100). `verify-git-evidence` reports such a base as `unknown` with exit 1, and Checkpoint Verification says what follows: a fix commit a result from this session claims is false evidence; any other commit is settled as SKILL.md says for a base tip that is not local, or blocks naming it. The first round graded C at 6/10 (P1: `unknown` had a label but no action; P2: it covered claimed fix commits too); the confirmation round graded A at 9/10, and its one P3 (a recorded fix commit) was applied.
- **A reviewed path for base conflicts after Cleanup** (#87). The new on-demand `base-merge-review.md` tells a resolved merge from a clean one with `git show --remerge-diff` (no work item exists to record the checkpoint), presents the resolution, its validations, the approvals it predates, and any stale handoff text, and routes the push, a Description refresh, and reverification; Push Rights and Resume Routing row 2 never push an unreviewed resolved merge. The first round graded C at 6/10 (P1s: Push Rights pushed before review, Base Sync's steps blocked the reviewed push, approval wording; P2s: chained merges and old Git, no route for a different resolution or a failed validation); the confirmation rounds graded B at 8/10, then A at 9/10.
- **`echo` and command substitution in shell calls** (#118). A literal separator or label `echo` is allowed, a `$(…)` substitution never is, even of a listed command (values pass as the literal an earlier call printed). The first round graded C at 7/10 (P1: `echo "exit=$?"` left ambiguous; P2: fiji-retrospective's summary of the list was stale); the confirmation round graded A at 9/10.
- **A binding run for every spawn** (#112). Step 5 names a targeted repair of any phase and a follow-on subphase of the same skill as spawns that run `model-binding` with their own flags, and exempts only a format-only re-emit and a rejected binding's `inherit` re-spawn. Graded A at 9/10 with no P1 or P2; its in-scope P3 was applied, and an older P3 (a `--retry` after an `inherit` fallback) is left for later.
- **The handoff draft verbatim** (#110). `jira-handoff` presents the drafted comment or no-handoff-needed rationale word for word before the decisions, and verification reads the whole `Jira handoff draft` entry, never a search excerpt. The first round graded C at 6/10 (P1: a partial read was labelled "unavailable evidence", which phase-contract.md defines as not applicable); the confirmation round graded A at 9/10.
- **Shell-call rules in their own list** (#118, reopened). The rules moved out of the opening paragraph into five bullets; the exit-status bullet says the tool reports the last command's status, so a command is checked alone or last with nothing piped after it, never with an appended `echo "exit: $?"`. The first round graded C at 7/10 (P1: the first draft claimed every call reports each command's status, which batching contradicts); the confirmation round graded A at 9/10.
- **A binding run after the user's answer** (#112, reopened). Step 5 anchors each `model-binding` run to after both the user's latest answer and the previous spawn, so the first spawn after an answer gets its own run; a re-spawn after the tool rejects the effort or the binding is the one allowed reuse. The first round graded B at 7/10 (P2s: "in the same turn" means different things per runtime, and "immediately" fixed an order that does not matter); the confirmation round graded A at 9/10.
- **Planned checks at plan approval (#105):** Capability Preflight records the tool each planned manual, live-app, or end-to-end check task needs as `present (permission not tested)`, `missing`, or `unknown`, never by calling it; the `plan-approval` presentation lists every such task and asks whether to defer it; Checkpoint Approval treats that answer as part of the decision and passes it with the question it answers. Review: first round C (6.5/10: a deferral answer at `plan-approval` could be routed as a request for more work; a tool present in the session could still be refused to a subagent, the #105 case, so every planned check is now asked about; a short answer did not identify its check), confirmation rounds B (8.5/10) then A (9.5/10).
- **Deferrals and handoff edits (#96):** Checkpoint Approval passes a deferral at `review-remediation` to `fiji-address-pr-review`, and treats an approval that only edits the `jira-handoff` draft's text as an approval for the Record; the Jira handoff verification row accepts a follow-up's key from the source issue's links. Reviewed together: C (6/10: a follow-up filed while `jira-handoff` is pending missed the posted comment; a deferred review finding raised again was fixed), then B (8/10: an approval that edits the handoff draft re-entered Implementation), then A (9/10).
- **Binding run placed before each spawn (#134):** step 5 names a full re-review after a `quality-fail` re-entry as a case that still needs its own `model-binding` run, and makes that run, in its own shell call, the last command before its spawn. Review: A (9/10, P3s only); applied the wording P3, left the optional move of the exceptions parenthetical.
- **Base branch resolved from its remote-tracking branch (#115):** `verify-git-evidence --expect-base` resolves a branch name with no local branch to its remote-tracking branch when every remote that has one points at the same commit, so plan approval's base check no longer reports a fetched-only base as unknown; phase-contract.md says how a branch name resolves and that `unknown` also covers remotes that disagree. Review: B (8.5/10: CHANGELOG line missing; the `unknown` explanation named one cause; no test for a fix-commit SHA once remotes exist), then A (9.5/10).
- **Pre-existing failures skip the approval (#93):** Risk Escalation no longer makes `implementation-approval` required for a `failed` validation whose `details` name the base commit, each failure, and the evidence the base gives it too; the Implementation approval row checks it with `git merge-base` and `git diff --name-only`, and the `local-qa-review` presentation labels it. Reviewed with `fiji-implement-work-item`: C (6/10), then A (9/10).
- **A check left to CI needs a pull-request job (#88):** ci-evidence.md's A Check Left to CI defines when a GitHub Actions job covers a check, and the orchestrator names that job, or says none exists, before offering CI as the judge or passing on a decision that leaves a check to CI; Risk Escalation and the Implementation approval row require the job for a Testing Strategy or project-instruction CI deferral. Reviewed with the phase skills: C (6/10: no Quality-gate rule for the user's own CI deferral, the #88 path; the trigger rule missed plain `push`, reusable workflows, and counted `pull_request_target`; a sentence regression made unchanged-input validations questions), then A (9/10); applied two of its P3s, left the optional rewording of the Risk Escalation sentence.
- **Open findings:**
  - P3: a rewritten Jira handoff draft is reported with the condition met even when later review remediation broke it.
  - P3: a decision given before row 5's stacked-pull-request step is either kept or discarded, depending on which rule is read.
  - P3: ci-evidence.md's answer routes send both branches to the measuring phase in one long sentence.
  - P3: a conditional approval that fails on a blocked result has no stated report.
  - Deduplication: the Description refresh rule is stated in more than one always-read file (the read-only `gh` list is now only in SKILL.md).

### fiji-draft-work-item: B

- **Reads CI jobs itself.** The blocking-decision check accepts the repository's CI definitions as evidence for the job behind a `(verify: ci)` criterion, so the skill never asks the user for a job it can read.
- **Ask everything once.** The first Plan result asks about each adjacent item the change touches but the issue does not name, or records it out of scope citing its source; a targeted repair asks only about what its request leaves undecided.
- **Repairs that keep moving.** A repair keeps the risks already presented, leaves a contradicting or outward-action change unapplied and asks about it, and records other choices within the requested criteria as `Defaults taken at plan approval`; a repair of a pending Plan amendment keeps the amendment's numbering rules.
- **Check runners (#105):** each manual, live-app, or end-to-end check task names what runs it, the user or the tool a phase agent needs (by its tool-list name, else by kind), so the orchestrator can ask about it at `plan-approval`. Reviewed with the orchestrator change: C, then A (9.5/10).
- **Open findings:**
  - Explicit prerequisites: the presented risks are kept by wording, but the repair invocation does not carry them, so they are rebuilt from the work item.
  - Grouping: the sources of repair questions are listed in more than one place.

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

- **Entries name their task in a fixed first line** (#106). Each Implementation Record entry starts with a line naming the task that appears nowhere else and stays as written, so `fiji-finalize-work-item` can find and cite the commit that carried it; graded with the finalize change (A at 10/10 on confirmation).
- **State before code.** The first commit holds only the work-item file, the Jira work-started transition follows it, and a re-entry is counted once per trigger, so a resumed run never counts it twice.
- **Deferred is not missing.** `pending-ci` counts only on `(verify: ci)` criteria, a check the user deferred is recorded with their words, and a planned manual, live-app, or end-to-end check is never dropped silently.
- **Unchanged inputs are not re-run.** A validation none of whose inputs (the code it exercises, its tests, configuration, and lockfile) changed since it passed stays `not-run`, naming them and the evidence, and is recorded in the Implementation Record.
- **No code task for a measurement problem.** A `ci-fail` re-entry adds tasks only for criteria the change fails, and a relaxed criterion its evidence already meets keeps its line.

- **Where a checks-only task ran** (#109). A task that changes no file outside the work item records `(checked at <hash>)`, the HEAD its checks ran on; a task whose file change is committed before its checks finish puts its entry in that commit. Graded with the Finalize change.
- **Deferral at plan approval (#105):** a check the user deferred at `plan-approval` is not run and is recorded as deferred; the `Approved: plan-approval` entry carries the question it answers. Reviewed with the orchestrator change: C, then A (9.5/10).
- **Checked environment causes (#91):** before a validation counts as unable to run for a stopped local service, Implementation starts it when the project documents how (and stops it before returning); an environment cause it names for a failed or skipped validation is checked with a probe, cited with secrets redacted, dropped when ruled out, or called unconfirmed with the check that would confirm it. Review: B (7.5/10: probe output could leak credentials; no rule for a service with no documented start; a ruled-out cause was not dropped), then A (9/10); applied its wording P3.
- **Pre-existing failures (#93):** a required validation whose every failure is in a file the branch does not change and also appears on the base commit (or whose command errors the same way there), shown by a run in a temporary base worktree or a CI run, is left unrepaired and recorded `failed` as `pre-existing on <commit>` with each failure; it is not a question and does not block. Review (with lifecycle.md and fiji-quality-review): C (6/10: the Record line lacked the failures, so the gate failed it into a re-entry loop; "same failures" read as exact equality; no checkpoint check), then A (9/10); applied its P3s.
- **CI deferral names its job (#88):** a validation left to CI is `not-run` only when a job that runs it is triggered for the pull request, named with its workflow, job, and trigger; otherwise it is run or listed as a question, not a block. Review: C (6/10: no Quality-gate rule for the user's own CI deferral, the #88 path; the trigger rule missed plain `push`, reusable workflows, and counted `pull_request_target`; a sentence regression made unchanged-input validations questions), then A (9/10); applied two of its P3s, left the optional rewording of the Risk Escalation sentence.

### fiji-quality-review: B

- **Narrow mutation boundary.** The review's only write is one work-item commit; fixes go back to Implementation through a `quality-fail` re-entry.
- **Evidence threshold.** Only reproducible or directly evidenced issues are findings; a suspicion is residual risk that names what would confirm it, and residual risk alone never fails the gate.
- **Deferred and unchanged are not missing.** A `pending-ci` criterion, a validation left to CI, and one recorded `not-run` with unchanged inputs pass, unless the diff touches a file the validation reads or exercises; a check the user deferred gives `concerns`.
- **Proportional re-review.** After user-requested rework touching only non-product files, the adversarial review covers that diff, every criterion in scope is still traced, and the review binds at `standard`.
- **Open findings:**
  - P3: the gate in step 5 depends on the carry-forward set that step 6 builds.
- **Pre-existing failures (#93):** a validation recorded `failed` as pre-existing on the base commit, with each failure and its evidence, has not failed for this change unless a failure is in a file the branch diff changes; it is noted in the acceptance trace, not as a finding or residual risk. Reviewed with `fiji-implement-work-item`: C (6/10), then A (9/10).
- **CI deferrals checked (#88):** a validation left to CI by the plan counts as deferred only with a pull-request job; one the user left to CI is residual risk naming the job or its absence. Review: C (6/10: no Quality-gate rule for the user's own CI deferral, the #88 path; the trigger rule missed plain `push`, reusable workflows, and counted `pull_request_target`; a sentence regression made unchanged-input validations questions), then A (9/10); applied two of its P3s, left the optional rewording of the Risk Escalation sentence.

### fiji-finalize-work-item: A

- **Precise evidence, asymmetric outcome.** A task is evidenced by an entry citing an in-range commit, or for a manual check by the user's quoted result or deferral; an unchecked task without evidence blocks, and a checked one is reported, never unchecked.
- **A task's own commit is its citation** (#106). An entry that cites no commit counts when the in-range commit that added its first line under `## Implementation Record` also changes a file outside the work item; Finalize adds that citation on a new line, noted once in the Change Log. The first round graded B at 7/10 (two P2s: the first `-S` hit was taken without checking it added the entry, and Implementation was not told the line must stay unique and unchanged); the confirmation round graded A at 10/10.
- **A Scope record only narrows.** It checks that the change relaxes or removes criteria and needs no new work, rewrites a relaxed CI criterion whose measurement now meets it to `ci-met`, and clears a stale `ci-unmet` route.
- **An Amendment record returns the run to where it was.** After an approved Plan amendment that adds no task, it records the approval and restores the interrupted checkpoint, or sends the run to Delivery to measure a changed CI criterion once Delivery has run; every state it writes routes without a loop or a skipped checkpoint.
- **Checks-only tasks and accepted partial checks** (#109). A `(checked at <hash>)` line counts as a citation, and a decision to defer a planned check or accept partial evidence counts only when its words identify that check, quoted into the task's entry from the Change Log as routine reconciliation. The first round graded C at 6.5/10 (P1s: "a task that changes no file" was undecidable for Finalize; an automatic or unrelated approval could count as a check's evidence); the confirmation round graded A at 9/10.
- **Deferral at plan approval (#105):** an `Approved: plan-approval` entry is a source of a check's deferral, and the question it records answering can identify the check. Reviewed with the orchestrator change: C, then A (9.5/10).
- **Open findings:**
  - P3: the Amendment record's return-to-Delivery condition reads two ways (both route validly).
  - P3: a changed criterion whose line is already `pending-ci` keeps its old measurement text.
  - P3: the scope line hands the Review Record to other skills, though both records may mark its handoff draft stale.
  - P3: the description and first line cover only the Local QA trigger.

### fiji-deliver-change: A

Graded in the 0.5.0 cycle twice: after post-cleanup reverification moved to deciding each required check across the counted heads, and again after Delivery gained the measurement-problem row and the non-product Copilot rule; that round's two P2s (finish order and the mixed case) were fixed after the grade.

- **Post-cleanup CI judged on every counted head.** Each required check is decided by its latest completed result where it actually ran, on the tip or on an earlier head that differs only in the work-item file, so Cleanup's push can neither hide nor fake a result. A check that is not required never blocks.
- **Measurement problems ask, real failures fix.** A criterion unmet because of how it is measured waits for the others and blocks with a question; a real failure still takes precedence and re-enters Implementation. A measuring run still going after 15 minutes blocks instead of waiting forever.
- **Approvals per reviewer.** Each human reviewer's latest review that is not `COMMENTED` counts, and only when it is `APPROVED`; author and bot reviews never count.
- **One handoff comment, one final push.** The handoff posts exactly one comment under its marker and reads it back; Cleanup deletes the work item in one commit and pushes it with the Record's held commit. Copilot review is requested again only when rework changed a product file.
- **One push rule.** From Delivery on, work-item-only commits stay local until a push that carries a real change or a review fix, at the latest Cleanup's; run counting compares heads locally with the orchestrator's `git log` check, because GitHub cannot see held commits (#66, re-graded after its two P2s were fixed). Ready-for-review and the handoff Draft say at their own step that their commit stays local; real runs showed Ready-for-review pushing it and cancelling the runs the ready event started (re-graded after that round's P2 was fixed).
- **Commit messages in the project's style.** Every commit follows the commit convention of `AGENTS.md` (or the repository's recent commits), and each `Approved:` string is labelled as a Change Log entry where a commit is made, after a light-tier Record used one as its commit subject in a sample run. The first round's two P2s (the label far from Record step 6, the style rule under the approval condition) were fixed, and the confirmation round graded the skill A at 10/10.
- **Re-runs and cancelled runs.** A run's result is its latest attempt, so a re-run cancelled by Cleanup's push no longer passes on its first attempt (seen in a sample run); a cancelled run falls back to an earlier deciding run, and reverification blocks with `CI not decided` only at its watch limit, or earlier when the workflow's triggers show no run will start. The first round's P2 (the rule only in the reference) was fixed in both phase skills, and the confirmation round's P3 (an early stop on a prediction) after it.
- **Base Sync resolves conflicts on approval** (#87). With the user's approval to resolve, Base Sync keeps both sides (or follows the user's direction), runs the project's validations, and keeps the merge local; Push a Reviewed Merge pushes it after `base-merge-review` and posts an approved Jira correction once. Cleanup's push-only re-run pushes nothing but the cleanup commit, held work-item-only commits, and clean merges. Graded with the orchestrator change below.
- **Base Sync validation runs** (#117). Each run of a validation on the merged tree is its own entry, the last run decides, and a re-run is the same command on the same tree at most twice; a fail-then-pass is reported as a possible flaky test with the failed run's errors for `base-merge-review`, and a failure on the last run still blocks. The first round graded C at 7/10 (P1s: runs and the deciding run undefined, re-run undefined); the confirmation round graded A at 9/10, and its P3 was applied.
- **Filed follow-ups in the handoff (#96):** the Draft reads the originating issue's links and lists each follow-up already filed with its key, never calling it unfiled. Reviewed together: C (6/10: a follow-up filed while `jira-handoff` is pending missed the posted comment; a deferred review finding raised again was fixed), then B (8/10: an approval that edits the handoff draft re-entered Implementation), then A (9/10).
- **CI claims read the workflow (#88):** the pull request body says a test runs in CI only after reading its workflow and naming file, job, and trigger; the Jira handoff names the job for a check left to CI. Review: C (6/10: no Quality-gate rule for the user's own CI deferral, the #88 path; the trigger rule missed plain `push`, reusable workflows, and counted `pull_request_target`; a sentence regression made unchanged-input validations questions), then A (9/10); applied two of its P3s, left the optional rewording of the Risk Escalation sentence.
- **Open findings:** none. The Description refresh now reads the pull request's own diff (`gh pr diff` or a three-dot diff), closing the earlier P3, and the confirmation round's two principle notes (a purpose clause that fit only the default case, and the Draft hold missing its exceptions) were fixed after the grade. Graded again after Delivery's record commit gained the same hold and post-cleanup reverification began watching a check no counted run has decided for up to 15 minutes, keeping #23's no-wait rule for decided checks: 9/10 with no P1 or P2; its P3 (a mergeability read gone stale during the watch) and principle note (the Draft hold lacked the `may_push` clarification) were fixed after the grade.

### fiji-address-pr-review: A

Graded in the 0.5.0 cycle after review-body findings were added (earlier rounds found and fixed three P1 gaps), after the Copilot pass gained measurement problems, where the first round's P1 (a mixed real and measurement failure) was fixed, and after work-item-only commits began to wait (#66).

- **Complete review coverage.** Unresolved threads, changes-requested reviews still in effect, and each request or question in an approving or commented review's body (keyed `<review ID>#<n>`) are findings, each with its own reply route.
- **Durable fixes only.** A fix counts only when its affected validation passes; otherwise it is reverted before the push, the thread stays open, and the reply names the failed validation.
- **One push rule, stated once.** A pass pushes only with a fix or a change beyond the work item, never while a run it reports could be cancelled; its result commit otherwise waits, and holding it changes neither the outcome nor `risks` (#66; the first round's two P1s, an unconditional push in step 4 and a second push after fixes, were fixed and graded again). Step 6 says at its own step that the result commit stays local even right after the fix push, after a real run pushed it and cancelled the run on the fix head; that round's P1 (prohibition before the safe action) and P2 (an exception list missing the watched-run guard) were fixed and graded again, at 9/10.
- **CI outcomes in one order.** A real `ci-unmet` re-enters Implementation; measurement problems, skipped jobs, and runs still going return one blocked result naming each; only all criteria met gives `ready-for-review`.
- **Runs count by their latest attempt.** A run whose latest attempt was cancelled or is still in progress decides nothing even when an earlier attempt passed, and a cancelled run supersedes no earlier run, matching `fiji-deliver-change` and the orchestrator's CI evidence rules; graded A at 10/10 in a confirmation round that covered the CI Run Evidence paragraph and the steps that use it, after the earlier full round's last principle note was fixed.
- **`deferred` disposition (#96):** a finding the user leaves for a follow-up, from the invocation's answer, the `local-qa-review` approval for a repeated Quality Gate finding, or an earlier `deferred` disposition for a repeated review finding, is replied to and resolved without a fix, with the follow-up's key or `follow-up not filed yet`, under `evidence.dispositions`, not `risks`; `after-a-decision.md` says it is neither a scope change nor more work. Reviewed together: C (6/10: a follow-up filed while `jira-handoff` is pending missed the posted comment; a deferred review finding raised again was fixed), then B (8/10: an approval that edits the handoff draft re-entered Implementation), then A (9/10).
- **CI claims read the workflow (#88):** same rule as `fiji-deliver-change` for a description it writes. Review: C (6/10: no Quality-gate rule for the user's own CI deferral, the #88 path; the trigger rule missed plain `push`, reusable workflows, and counted `pull_request_target`; a sentence regression made unchanged-input validations questions), then A (9/10); applied two of its P3s, left the optional rewording of the Risk Escalation sentence.
- **Open findings:** none; the last round's principle note (step 6 said "push" before "hold") was fixed after the grade.

### fiji-retrospective: A

- **Classification section.** Items are classified as learnings, feedback, or both, or as product follow-ups that go to `/fiji-prepare-jira-issue follow-up from <Jira ID>`.
- **Diagnostic gate.** The skill runs `fiji-diagnostic` read-only before classifying an install problem. A `mismatch`, `restart needed`, or APM-side issue stays out of FIJIₕ feedback.
- **Off-list orchestrator commands are feedback** (#102). Run in the orchestrator's session, the feedback step checks each shell command the orchestrator ran against its terminal-command list and reports the off-list ones, by command and options only, as one problem; when the session no longer shows them it says the check could not run. Commands are named by command and option names only, and `feedback-issues.md` admits those names to a public draft only for bundle-named or standard shell, `git`, and `gh` commands (the first round's P2).

- **Command list matches the orchestrator's** (#118). The summary of what the orchestrator may run names the literal `echo` and reports a command substitution as off the list even when its command is listed.
- **An `echo` of `$?` is off the list** (#118, reopened). The summary of the orchestrator's allowed commands names it explicitly.
- **No duplicate follow-ups (#96):** the wrap-up names a follow-up already filed (a `deferred` disposition or a link on the Jira issue) instead of suggesting it again. Reviewed together: C (6/10: a follow-up filed while `jira-handoff` is pending missed the posted comment; a deferred review finding raised again was fixed), then B (8/10: an approval that edits the handoff draft re-entered Implementation), then A (9/10).
### fiji-help: A

- **Install state goes to setup.** A missing lock or a lock that disagrees with `apm.yml` routes to `/fiji-setup-project`. A missing prerequisite goes to setup, to diagnostic, or gets `restart needed`.
- **One recommendation.** An install or prerequisite fix comes first, followed by the routed command to run after it.
- **Missing work items match resume.** The three step 5 cases are reported the same way the orchestrator handles them.

- **Reports `base-merge-review`** (#87). Stage names that checkpoint when an unpushed resolved merge follows Cleanup.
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
- **A direct answer to an open question is written** (#120). Step 8 writes an answer that settles an open question in approved text (a decision or a value) without a new approval round, then shows the diff and refreshed Readiness and Next; scope, another criterion or field, a new readiness gap, or an answer that needs interpreting is still re-proposed. The first round graded B at 8/10 (P2s: no readiness re-check, the answer not stated to be the approval); the confirmation round graded A at 9/10.
- **Follow-up during a run (#96):** after creating a follow-up while the run's work item exists, step 4 of `follow-up-from-run.md` tells the user how it reaches the run: through the link for a later handoff Draft, an edit at a pending `jira-handoff`, or the key in the answer to a review finding. Reviewed together: C (6/10: a follow-up filed while `jira-handoff` is pending missed the posted comment; a deferred review finding raised again was fixed), then B (8/10: an approval that edits the handoff draft re-entered Implementation), then A (9/10).
