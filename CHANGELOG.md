# Changelog

All notable changes to FIJIₕ are recorded here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [0.9.1] - 2026-11-05

### Fixed

- Ready-for-review follows the project's review process. When `AGENTS.md` puts a step, such as a pre-review check, between marking the pull request ready and the first reviewer request, or has a check, a bot, or the author make that request, FIJIₕ marks the pull request ready, requests no one, and records the rule it followed. The waiting report then names the next step and who starts it. Re-requests after a fix stay FIJIₕ's, and projects without such a rule keep today's behaviour ([#240](https://github.com/panz3r/fijih/issues/240)).

## [0.9.0] - 2026-11-05

### Added

- Jira changes made from Local QA review on are no longer missed: before each checkpoint and report, the orchestrator reads Jira for drift and shows what changed at the next checkpoint without stopping the run. You choose for each change whether to adopt it now (Implementation re-enters, or a Plan amendment runs), keep it as a follow-up that the Jira handoff comment lists, or leave it out; wording-only changes are adopted without asking. A `jira-handoff` approval is not posted over a change you have not seen ([#230](https://github.com/panz3r/fijih/issues/230)).

## [0.8.5] - 2026-11-05

### Fixed

- A human review whose findings are only in its body, with no review threads, is no longer taken as clear: the orchestrator, the Jira handoff, and Review remediation now read every page of the pull request's submitted reviews with their bodies, not only its threads ([#235](https://github.com/panz3r/fijih/issues/235)).
- Phase agents no longer put work-item values such as `branch`, `base_branch`, or `jira_context_comment_id` in a result's `artifacts`, and `validate-phase-result` now says where such a value belongs, so these results no longer need a retry ([#236](https://github.com/panz3r/fijih/issues/236)).

## [0.8.4] - 2026-11-05

### Changed

- The orchestrator reads about 740 fewer words on every run: the review-fix re-review, the reviewer re-request check after a rework of a ready pull request, and the base-sync routing after Cleanup moved from its always-read files to on-demand references read only when those cases apply ([#228](https://github.com/panz3r/fijih/issues/228)).

## [0.8.3] - 2026-11-04

### Fixed

- At `source-reconciliation`, a decision that also asks to change a criterion no Jira difference names is no longer applied or dropped silently: reconciliation adopts only the Jira differences and declines the extra part, which the orchestrator then routes as a scope change (a task-only extra request is declined and shown at the next checkpoint). An approved removal of a criterion that a Testing Strategy check or Operational Requirements entry names now goes through a Plan amendment, so neither is left stale ([#225](https://github.com/panz3r/fijih/issues/225)).
- The retrospective's routing review no longer reports a missing `Re-entry 1`: the first re-entry is numbered 2 because the first pass is attempt 1 ([#224](https://github.com/panz3r/fijih/issues/224)).
- The orchestrator's always-read rules agree on verifying an Implementation result before an automatic `implementation-approval`, on acting without waiting when routing passes a pending checkpoint, on routing a verified cleanup through rows 1–2, on not presenting `local-qa-review` after Finalize when Publish consent approves it, and on source drift suspending only Plan, a pending Plan amendment, or Implementation ([#226](https://github.com/panz3r/fijih/issues/226)).
- Orchestrator wording: `Approved:` entries are described as records, the build version is reread before every phase spawn even without model routing, Quality review's `implementation-approval` entry is written only after that approval, and a review fix commit is defined ([#227](https://github.com/panz3r/fijih/issues/227)).
- The effort class no longer rates nearly every work item `deep`. Plan records an Operational Requirements entry only for configuration this change needs added, changed, or newly relied on, not rules already in force such as a required check. It marks its `risks` as `Question:`, `Permission:`, or `Unverified:`, and the rubric no longer counts questions or permissions as open risks. Plan asks only about adjacent items the change touches, and judges its own estimate at its stated defaults. The `Routed: implementation` line records the signals that scored, and the retrospective flags a `deep` item with no `fail` gate as a possible over-estimate ([#223](https://github.com/panz3r/fijih/issues/223)).

## [0.8.2] - 2026-11-04

### Fixed

- Quality review records an edge case that no entry point (route, CLI, UI, scheduled job, or what a package makes importable outside the repository) can reach as a Quality Gate note, with its repro and the callers it traced. A note never changes the gate, so a clean Local QA with Publish consent now goes straight to Delivery; notes are shown at the checkpoint and stay out of follow-ups and the Jira handoff ([#221](https://github.com/panz3r/fijih/issues/221)).

## [0.8.1] - 2026-11-04

### Fixed

- A targeted repair that changes only the work item no longer makes `implementation-approval` required by leaving its unchanged validations `not-run` without listing their input paths: naming the commit where each passed, and that only the work-item file changed since, now counts, and the orchestrator checks it with `git diff --name-only` ([#218](https://github.com/panz3r/fijih/issues/218)).
- Finalize no longer lists what the source issue, or your answer to Plan's question about an adjacent item, puts out of scope as a follow-up, so a clean Local QA with Publish consent now goes straight to Delivery; work you postponed at `plan-approval` or later still counts ([#217](https://github.com/panz3r/fijih/issues/217)).
- A Publish or Notify consent, or an effort-class correction, given together with the `plan-approval` decision is no longer declined by Implementation and reported as an orchestration error: every phase keeps those words in the decision it records and leaves them to the orchestrator ([#213](https://github.com/panz3r/fijih/issues/213)).

## [0.8.0] - 2026-11-04

### Added

- With an `AI-MODELS.md`, `plan-approval` shows an effort class (`light`, `standard`, or `deep`) computed by the new `estimate-effort` script, which you can correct. Implementation records it in an optional `routing` block in the work item and a `Routed: implementation` Change Log line, for calibration only: it changes no model yet ([#52](https://github.com/panz3r/fijih/issues/52)).
- `/fiji-retrospective` reviews a run's recorded effort class against its Local QA gates and re-entries, says whether it looks right in hindsight, and offers a likely miss as a redacted calibration comment on panz3r/fijih. `/fiji-help` shows the recorded class, and `/fiji-setup-project` says what `shadow` mode records ([#53](https://github.com/panz3r/fijih/issues/53)).

### Fixed

- Finalize no longer lists a step FIJIₕ runs later, such as Delivery opening the pull request, as a follow-up, so Publish consent now skips a clean `local-qa-review` ([#210](https://github.com/panz3r/fijih/issues/210)).

## [0.7.1] - 2026-11-03

### Fixed

- When a Review remediation fix changes product code after the `ready-for-review` approval, a scoped Quality review now runs before the Jira handoff draft instead of the handoff reporting a stale gate; a `fail` re-enters Implementation, and asking for a Local QA re-review while waiting on reviewers has a defined start; Copilot-pass fixes, which `ready-for-review` already presents, do not trigger it ([#181](https://github.com/panz3r/fijih/issues/181)).
- Every phase reports under `validations` only checks it ran, with results taken from output it read, never from an exit status after discarding the output; a Base Sync push had reported a clean remerge diff it never looked at ([#153](https://github.com/panz3r/fijih/issues/153)).
- Running the orchestrator again in the session that presented a checkpoint evaluates Resume Routing from the top, so a change since then (a sibling pull request merged, source drift, new reviews) is acted on instead of the checkpoint being re-presented from memory ([#176](https://github.com/panz3r/fijih/issues/176)).
- Before acting on a decision given in a new turn, including an approval, the orchestrator reads the Jira issue's changes since the plan's source revision, so drift is reconciled before Implementation starts instead of after its commits ([#151](https://github.com/panz3r/fijih/issues/151)).
- Delivery, Ready-for-review, and Review remediation request reviews with one named call per surface (`gh pr edit --add-reviewer @copilot` for Copilot and the REST `requested_reviewers` POST for people on `gh`) and count a request as made only from the timeline (a `review_requested` event, or Copilot's review), so a call that errors but still requests the reviewer is no longer reported as a risk ([#203](https://github.com/panz3r/fijih/issues/203)).

## [0.7.0] - 2026-11-03

### Added

- At `plan-approval` you can also grant **Notify**: when Copilot's review needed no change, every required check passes, and the reviewers still match those shown at `plan-approval`, FIJIₕ marks the pull request ready and requests them without stopping at `ready-for-review`; the next stop shows what was skipped ([#160](https://github.com/panz3r/fijih/issues/160)).
- Opt-in **Publish** consent at `plan-approval`: when Local QA then passes cleanly (gate `pass`, no findings, no risks from Quality review or Finalize, no questions or scope change from any phase, and the branch verified; Implementation's notes are shown, not a reason to stop), the orchestrator approves `local-qa-review` automatically and starts Delivery, and the next stop shows what it would have; a plain approval grants nothing, `AGENTS.md` can only preset the choice or keep the checkpoint required, and the consent ends with the session or a scope or base change ([#160](https://github.com/panz3r/fijih/issues/160)).

### Changed

- The README opens with a quick start (install, `/fiji-setup-project`, restart when setup asks, first run), pins the install example to the latest release, which each release now moves and `scripts/validate` checks, and states correctly when a conditional approval also approves later checkpoints in the same session ([#156](https://github.com/panz3r/fijih/issues/156)).
- Every checkpoint is presented as a fixed decision card (Decision, What happens next, What changed, Questions, Options), keeping failed or deferred checks, risks, held commits, and the Jira handoff text visible, and `plan-approval` asks the per-task defer-or-keep question at every presentation, including one after a targeted repair ([#158](https://github.com/panz3r/fijih/issues/158), [#154](https://github.com/panz3r/fijih/issues/154)).
- `plan-approval` previews remote-review readiness: the owning team, QA Engineer, the reviewers Ready-for-review will request, and the approval rule with its source; an unresolved mapping shows as a future delivery blocker with `/fiji-setup-project` as the repair, without blocking the local stages ([#157](https://github.com/panz3r/fijih/issues/157)).
- Every blocked or waiting report, and `/fiji-help`, names its pause type (decision needed, waiting on someone else, configuration missing, or repair needed), who must act, the last event, and how to resume, and checkpoints, reports, and help show the work-item branch's worktree and its local ahead/behind against its upstream ([#159](https://github.com/panz3r/fijih/issues/159)).

### Fixed

- The bundled scripts (`validate-phase-result`, `model-binding`, `verify-git-evidence`, `find-ai-models`) print their usage on `--help` and with an unknown argument, and exit non-zero, so a wrong flag no longer costs guesses ([#189](https://github.com/panz3r/fijih/issues/189)).
- With Publish or Notify consent, a finding or risk you accepted as a follow-up at a presented checkpoint no longer keeps later `local-qa-review` or `ready-for-review` stops required when a phase restates it or a scoped re-review carries it into a `concerns` gate; the next stop lists it instead ([#199](https://github.com/panz3r/fijih/issues/199)).
- A `review-remediation` reply that answers a finding and asks for more work is split: the rework gets only the request, and the finding's answer waits for the Review remediation run after it, so it is no longer declined, does not hold a Publish stop, and is not asked for again; repairs and re-entries also stop receiving Publish or Notify answers ([#197](https://github.com/panz3r/fijih/issues/197)).
- An unconditional Publish or Notify yes now counts when the same reply answers `plan-approval`'s questions or approves it conditionally; before, a reply whose answers changed a criterion dropped both consents ([#196](https://github.com/panz3r/fijih/issues/196)).
- After a `user-request` rework of a ready pull request, Ready-for-review re-requests human review only when a product file changed and the user did not ask it not to, so a rework that only updates the work item (such as a check the user asked for) notifies no one; a reviewer whose approval was dismissed is always re-requested, and the Jira handoff check expects re-requests only when they were due ([#182](https://github.com/panz3r/fijih/issues/182)).
- A check in the running app, or another manual, live-app, or end-to-end check the user asks for once Plan is approved, now has a route: it is a request for more work that Implementation runs or blocks on and records, so the Jira handoff can include it; the orchestrator never runs it itself, and while it waits on human review it says how the request will be routed ([#173](https://github.com/panz3r/fijih/issues/173)).
- Every phase that adds tasks now puts them at the end of the work item's Tasks and Subtasks section, and Review remediation keeps its notes in the Review Record and Implementation Record, so re-entries and review fixes no longer write into Operational Requirements or the Quality Gate ([#172](https://github.com/panz3r/fijih/issues/172)).
- The orchestrator summarises a pull request's check states with `gh pr view --json statusCheckRollup` and a `jq` filter, instead of reaching for `gh pr checks`, `awk`, `sort`, `uniq`, or `wc`, which are off its command list ([#170](https://github.com/panz3r/fijih/issues/170)).
- With Publish or Notify consent, a request the orchestrator itself added to a phase's instructions, which the phase then declined, no longer keeps `local-qa-review` or `ready-for-review` as a stop; only a declined request quoting the user's words does, and the next stop shows the other as an orchestration error. The orchestrator also rereads each brief before sending it and no longer tells Quality review whether a re-review is full or scoped, which the review decides itself, and phases list only the requests in their own instructions, not ones copied from earlier results ([#190](https://github.com/panz3r/fijih/issues/190)).
- The posted Jira handoff comment no longer starts with the work item's internal `Jira handoff draft:` label: the draft entry keeps the label on its own line as the Review Record's last entry, Record posts the `FIJI-CONTEXT` marker line, then only the text below the label (also for drafts an earlier version wrote), and checks the read-back has both, and every stale prefix goes on that text ([#171](https://github.com/panz3r/fijih/issues/171)).
- Implementation cites a task's change commit in its Implementation Record entry when the entry lands in a later commit, and checks before returning that Finalize can match every task it checked off, so a rework round no longer leaves a Finalize discrepancy that stops the run at `local-qa-review` ([#184](https://github.com/panz3r/fijih/issues/184)).
- `verify-git-evidence` fails with an error when it cannot read a worktree's status (for example, a corrupt index), instead of reporting the worktree as clean ([#164](https://github.com/panz3r/fijih/issues/164)).
- Model routing reads an empty cell in an `AI-MODELS.md` tier row as that column's own empty value, so the runtimes after it no longer shift one column left and pick another runtime's model ([#163](https://github.com/panz3r/fijih/issues/163)).
- Retargeting a stacked pull request after its parent merged now requires the child branch to contain the parent's landing commit, or, for a merge commit, to fork from a commit that merge brought in; a child whose parent was rebased after it was cut blocks with a history rewrite that drops the old parent commits, instead of being retargeted with them still in its diff ([#165](https://github.com/panz3r/fijih/issues/165)).

## [0.6.0] - 2026-10-31

### Added

- Work items can run in their own linked worktree, opt-in through an `AGENTS.md` convention (a path pattern and an optional setup command), the user's request, or a branch already checked out in one: Plan creates the worktree and runs the setup command, every phase runs there with the main checkout's FIJIₕ build, resume finds the work item in any worktree, and the completion report names the worktree and how to remove it ([#61](https://github.com/panz3r/fijih/issues/61)).

### Fixed

- An approved Jira change that needs a `(verify: ci)` tag, a Testing Strategy check, or an Operational Requirements change is no longer half-adopted by Source reconciliation: it records a durable `Plan amendment pending:` entry, and Resume Routing sends it to Plan (a targeted repair or a Plan amendment) before anything else, even after a resume ([#149](https://github.com/panz3r/fijih/issues/149)).
- The `ready-for-review` checkpoint lists the required checks on the pull request head as passed, failed, or still running; the orchestrator keeps its own read-only limits (no fetch, no merge preview) out of phase briefs, names only commits a result reported as held, and tightens conditional approvals at `jira-handoff` and around the stacked-pull-request retarget; `/fiji-setup-project` reports model routing as `available` or `unavailable` and `off` when `AI-MODELS.md` names no model for the runtime; the wrap-up counts a phase result the orchestrator rejected as FIJIₕ feedback ([#121](https://github.com/panz3r/fijih/issues/121)).
- The Copilot pass commits each finding's fix separately, so reverting a failing one cannot undo another, reports CI-measurement problems together with an open clarification question, blocks on late valid Copilot findings after its last round, and replaces a stale `ci-met` line it cannot re-measure with `pending-ci`; Delivery and the Copilot pass block with the log when a measuring job fails before producing a value; Cleanup and post-cleanup reverification find the handoff decision after the work item is deleted ([#121](https://github.com/panz3r/fijih/issues/121)).
- Implementation no longer repeats a retried targeted repair's Change Log entry and tasks, makes no task for a repair that only fixes the work item's own records (so Finalize stops listing it as a discrepancy), and drops the Validation Evidence line of a removed criterion; Source reconciliation removes tasks that only a removed criterion needed; a Plan repair receives the risks the rejected presentation showed ([#121](https://github.com/panz3r/fijih/issues/121)).
- Quality review records each failed required validation in the Quality Gate and scopes a re-review by the tasks and evidence lines the new commits change; Finalize keeps the Change Log append-only, no longer pushes a Scope or Amendment record on its own (the next push carries it), and names `phase` on a blocked record ([#121](https://github.com/panz3r/fijih/issues/121)).
- Implementation sweeps the repository after its last task for documentation, agent instructions, code comments, and test descriptions the change makes untrue and corrects them in one commit, recording the terms searched; the Quality gate reports any it still finds as one finding listing every location, so one re-entry fixes them all ([#92](https://github.com/panz3r/fijih/issues/92)).
- Post-cleanup reverification offers to re-run the failed jobs of a failed required check and reverify, besides accepting it or stopping: the question names the failing job, test, and error and whether the branch touches them, and the reverification phase makes the re-run, never the orchestrator ([#94](https://github.com/panz3r/fijih/issues/94)).
- Plan names each write a task makes to a system outside the repository (other than Jira and GitHub), with its targets, environments, change, and tool, and asks for permission at `plan-approval`; Implementation makes a granted write without asking again, reads the target before and after it, and a refused write sends the task back to a Plan repair ([#90](https://github.com/panz3r/fijih/issues/90)).
- A check left to CI counts as covered only when a GitHub Actions job that runs it is triggered for the pull request: the orchestrator names that job, or says none exists, before offering or accepting CI as the judge; Implementation, the Quality gate, and Risk Escalation require it; and the pull request description and Jira handoff no longer say a check runs on CI without naming its job ([#88](https://github.com/panz3r/fijih/issues/88)).
- A required validation that fails only with failures the base branch already has, in files the branch does not change, is recorded as a pre-existing failure with its base commit: Implementation leaves it unrepaired, it no longer makes `implementation-approval` required, and the Quality gate does not fail on it ([#93](https://github.com/panz3r/fijih/issues/93)).
- Implementation starts a local service a validation needs when the project documents how, before reporting the validation as unable to run, and checks an environment cause it names for a failed or skipped validation with a probe, or calls it unconfirmed and names what would confirm it ([#91](https://github.com/panz3r/fijih/issues/91)).
- Plan approval no longer reports the base as unknown when the base branch was fetched but never checked out: `verify-git-evidence` resolves a base branch name to its remote-tracking branch when every remote that has one points at the same commit ([#115](https://github.com/panz3r/fijih/issues/115)).
- The orchestrator runs `model-binding` in its own shell call as the last command before each spawn, so a full re-review after a re-entry no longer reuses the first review's binding ([#134](https://github.com/panz3r/fijih/issues/134)).
- A review finding you leave for a follow-up is recorded as `deferred`, with the follow-up's key when you give it, replied to and resolved without a fix, including a Copilot finding that repeats a Quality Gate finding you kept as a follow-up; the Jira handoff and the wrap-up read the source issue's links, so they no longer call a filed follow-up unfiled or suggest filing it again ([#96](https://github.com/panz3r/fijih/issues/96)).
- The `plan-approval` checkpoint lists each planned manual, live-app, or end-to-end check with what runs it and whether the tool it needs is present, and asks whether to defer it now, so Implementation no longer blocks on it only after every other task is done; a check you defer there is not run ([#105](https://github.com/panz3r/fijih/issues/105)).
- Finalize no longer reports a checks-only task, or a planned live check whose partial evidence you accepted, as an Implementation Record discrepancy: Implementation records where a checks-only task ran as `(checked at <hash>)`, and Finalize quotes your decision on a live check into its entry when the Change Log records it ([#109](https://github.com/panz3r/fijih/issues/109)).
- The orchestrator runs `model-binding` for a spawn after both the user's latest answer and the previous spawn, so the first spawn after you answer no longer reuses the previous turn's binding ([#112](https://github.com/panz3r/fijih/issues/112)).
- The orchestrator's shell-call rules have their own list, which says the tool reports the exit status of a call's last command: it runs a command alone or last in the call to check it, instead of appending `echo "exit: $?"` ([#118](https://github.com/panz3r/fijih/issues/118)).
- The orchestrator rejects a work item whose frontmatter repeats a key under the same parent, such as a second `lifecycle.checkpoint` line a phase added instead of replacing the first: `verify-git-evidence --work-item` reports each repeated key, Result Validation runs it after every result that changes the work item, and resume runs it before validating the frontmatter fields; either blocks with both lines and the one-line repair, and every phase that writes the work item now replaces a field's line instead of adding a second one ([#152](https://github.com/panz3r/fijih/issues/152)).

## [0.5.1] - 2026-10-29

### Changed

- `fiji-prepare-jira-issue` writes an answer that settles an open question in text you approved (a decision or a value) without asking again, then shows the diff and the updated readiness; an answer that adds scope, changes another criterion or field, opens a readiness gap, or needs interpreting is still presented first ([#120](https://github.com/panz3r/fijih/issues/120)).

## [0.5.0] - 2026-10-29

### Added

- When the base branch moved after Cleanup and the merge conflicts, you can approve Base Sync resolving the conflicts. It resolves them at the standard tier, runs the project's validations (one that fails and then passes on a re-run is shown at the checkpoint as a possible flaky test; one that fails on its last run still blocks), and keeps the merge local; a new `base-merge-review` checkpoint shows every change beyond Git's own merge, the validations, and the approvals the push may dismiss, and drafts a Jira correction when the posted handoff no longer matches. The merge is pushed only on approval, followed by a Description refresh ([#87](https://github.com/panz3r/fijih/issues/87), [#117](https://github.com/panz3r/fijih/issues/117)).

### Changed

- The Figma MCP server is configured under the name `figma`, instead of `mcp` (Claude Code) or `com.figma.mcp/mcp` (VS Code); an upgrade replaces the old entry.
- An approval that states its changes exactly, such as "approve, but change AC 3 to …" or "fix X, then approve", now holds once the rework is verified to have done exactly that and nothing else, so the checkpoint is not presented again. Plan asks about adjacent scope in its first result, a Plan repair asks only about what your answer left open and records other choices as defaults, and repairs run at the `standard` tier ([#81](https://github.com/panz3r/fijih/issues/81)).
- Relaxing a `(verify: ci)` criterion that the recorded CI measurement already meets is now a narrowing scope change, with no Plan amendment. An approved Plan amendment that adds no task returns the run to where it was interrupted (the checkpoint it answered, or Delivery to measure a changed CI criterion) instead of re-entering Implementation and Local QA. A criterion that CI measures unmet because of how it is measured, such as a stale baseline, now asks you about the criterion instead of starting a `ci-fail` fix round. Before asking a question based on a phase's reading of CI logs, the orchestrator reads them itself, and Delivery runs at the `standard` tier when it measures CI criteria ([#81](https://github.com/panz3r/fijih/issues/81)).
- A validation not run because none of its inputs changed (named, with the commit since which they are unchanged) no longer stops the run at `implementation-approval`. Rework that changes only non-product files (the work item, ignore and allow lists, CI configuration, and paths your `AGENTS.md` adds) gets a Local QA review of that diff at the `standard` tier, and no new Copilot review request ([#81](https://github.com/panz3r/fijih/issues/81)).
- From Delivery on, commits that change only the work item (checkpoint approvals, CI measurements, review records, the handoff draft) stay local until the next push of real changes, at the latest Cleanup's, so a clean run pushes twice and starts no CI run for bookkeeping. Each checkpoint names the commits held locally, and a project can keep immediate pushes with a rule in its `AGENTS.md`. Ready-for-review and a review pass's result commit no longer push on their own, so they cannot cancel the CI runs on the pushed head, Delivery's record commit stays local too, and the Description refresh reads the pull request's own diff, so a moved base no longer shows its changes as the pull request's. Post-cleanup reverification watches a required check that no counted run has decided yet for up to 15 minutes (or the project's limit) before blocking, so the user no longer has to watch CI and re-run the orchestrator ([#66](https://github.com/panz3r/fijih/issues/66)).

### Fixed

- The orchestrator's shell calls may print a literal separator or label with `echo`, and never wrap a command in a `$(…)` substitution (it passes values such as a commit SHA as the literal an earlier call printed), so runtimes that check each command prompt on fewer of its calls; appending `echo` to print an exit status is still seen and tracked in [#118](https://github.com/panz3r/fijih/issues/118); `fiji-retrospective` reports a substitution as off the list ([#118](https://github.com/panz3r/fijih/issues/118)).
- The orchestrator's rules require a `model-binding` run for every phase spawn, including a targeted repair of any phase and a follow-on subphase of the skill it just spawned; the first spawn after a user's answer can still reuse the previous one, tracked in [#112](https://github.com/panz3r/fijih/issues/112).
- At `jira-handoff` the orchestrator shows the drafted Jira comment, or the no-handoff-needed rationale, word for word as it will be posted, before the decisions, and checks the draft only after reading it whole, so approval can no longer post text you saw only as a summary ([#110](https://github.com/panz3r/fijih/issues/110)).
- `verify-git-evidence` reports a base that is not a local commit as `expect_base unknown` with exit 1 instead of `missing` with exit 2, so a base tip never fetched no longer reads as a contradicted claim; the orchestrator settles containment another way or blocks naming the commit ([#100](https://github.com/panz3r/fijih/issues/100)).
- The orchestrator's `git status` and the clean-worktree check in `verify-git-evidence` no longer rewrite `.git/index`, so they can no longer break a phase's commit in the same repository with an `index.lock` error ([#99](https://github.com/panz3r/fijih/issues/99)).
- Each phase spawn now sets both the model and the effort that `model-binding` prints, using the spawning tool's short model name where it takes only those; a tool that cannot take the effort still gets the model, and checkpoints report what each spawn actually passed rather than the binding, so a dropped effort is visible ([#97](https://github.com/panz3r/fijih/issues/97)).
- Finalize no longer reports every task as a discrepancy because its Implementation Record entry cites no commit: it finds the task's own commit (the one that added the entry together with the code) and adds the citation. Implementation starts each entry with a line naming the task that it leaves unchanged, so that commit can be found ([#106](https://github.com/panz3r/fijih/issues/106)).
- The orchestrator no longer runs a dry-run `git fetch`, `ls`, `find`, or `gh auth status` alongside its allowed commands: it lists directories with its search tool and probes GitHub with a `gh api` GET of the repository, and it may read a phase result file with `jq`. The FIJIₕ feedback step of the wrap-up now checks the orchestrator's own shell commands in the session against its list and reports any off-list ones as one problem ([#102](https://github.com/panz3r/fijih/issues/102)).
- A phase brief can no longer widen or waive the skill it launches: the orchestrator writes no instruction of its own into a brief and routes a decision that needs more than the skill allows through a scope change or a checkpoint, and each phase skill follows itself over its brief and lists what it declined under `evidence.declined_requests`, which the orchestrator reports as its own error without changing the phase's outcome. A Ready-for-review result after a rework of a ready pull request is accepted only once every reviewer whose latest review is on pre-rework code has been re-requested ([#95](https://github.com/panz3r/fijih/issues/95)).
- The orchestrator may run the read-only `git rev-list`, `git merge-base`, `git diff` between commits, `git ls-files`, and `git branch --show-current` that its checks need, and filter an allowed command's output through `head`, `grep`, or `jq`; it reads files only with its read tools, takes base containment from a local commit, a GitHub compare, or the owning phase, and never fetches or previews merges ([#89](https://github.com/panz3r/fijih/issues/89)).
- Delivery's work-item commits use the project's commit style for their messages; the `Approved: <checkpoint> — <decision>` entry goes in the work item's Change Log, not the commit subject.
- Review remediation and the Jira handoff no longer miss or repeat reviewer feedback. A request or question in the body of an approving or commented review counts as a finding, so human review is not clear until FIJIₕ has replied to it ([#59](https://github.com/panz3r/fijih/issues/59)). A question the pull request author already answered in a conversation comment is recorded as addressed instead of being asked again ([#68](https://github.com/panz3r/fijih/issues/68)). An escalated Review remediation always leaves `review-remediation` pending, so your answer is routed to it ([#69](https://github.com/panz3r/fijih/issues/69)). Before the `jira-handoff` checkpoint, the orchestrator checks the draft against the work item's Quality Gate, Validation Evidence, Review Record, and Change Log, the draft lists every residual risk still open, and the approvals it states are checked against the pull request ([#60](https://github.com/panz3r/fijih/issues/60), [#82](https://github.com/panz3r/fijih/issues/82)). Each phase spawn runs `model-binding` with its own flags, so a light subphase no longer inherits another subphase's model. Choosing no handoff over a drafted comment records your decision as the rationale, and requested edits are carried out as you asked, keeping any text you supplied verbatim. `fiji-address-pr-review` resolves a thread only for a fix whose validation passes, and stops watching CI after 15 minutes unless `AGENTS.md` sets another limit.
- Post-cleanup reverification decides each required check from its results on the tip and on earlier heads that differ only in the work-item file, including checks from outside GitHub Actions: the latest completed result in which the check actually ran decides it, so a run Cleanup's push starts no longer blocks it when an earlier run already passed, and a run that skipped the job cannot hide an earlier failure. A check that is not required never blocks. A failed job whose workflow is still running waits for that run, so one question covers every failed check; accepting them holds for the rest of the session. A pull request GitHub reports as conflicting is a discrepancy, one whose mergeability is still being computed is read again next time, with the same offer to merge the moved base, and a Base Sync conflict lists each file and the commands to resolve it. A re-run counts by its latest attempt, so a cancelled re-run no longer passes on an earlier attempt's result. A merged pull request with a failed check no longer blocks ([#56](https://github.com/panz3r/fijih/issues/56), [#58](https://github.com/panz3r/fijih/issues/58), [#77](https://github.com/panz3r/fijih/issues/77)).
- Cleanup makes a single commit that deletes the work item, instead of a status commit that nothing checked followed by the deletion ([#83](https://github.com/panz3r/fijih/issues/83)).
- FIJIₕ ships its version in `.agents/skills/fiji-orchestrate-development/assets/VERSION`, and `fiji-retrospective` reports that installed version in feedback issues instead of the version the lockfile records, which differs for a local or development install.

## [0.4.0] - 2026-10-22

### Added

- Model routing: an `AI-MODELS.md` file at the project root maps three tiers (`light`, `standard`, `deep`) to models, with one column per runtime, and the orchestrator runs each phase on its tier ([#51](https://github.com/panz3r/fijih/issues/51)).
  - Plan runs at `deep`; source reconciliation, the Jira handoff draft, and post-cleanup reverification at `standard`; `fiji-finalize-work-item` and the other `fiji-deliver-change` subphases at `light`; the other phases keep the session's model.
  - A `## Skills` table raises any phase's tier, an optional `critic` row picks the model for `fiji-quality-review`, and a failed phase's one retry runs one tier higher.
  - FIJIₕ reads the file even when git does not track it, so you can try routing locally first; a run in a linked git worktree falls back to the main checkout's copy.
  - Preflight reports routing as `off`, `available`, or `unavailable`, and an unavailable runtime never blocks a run. `fiji-setup-project` proposes the file from the models the runtime accepts, and on a runtime that pins models only through agent files it offers to create them, writing them only when you accept.
- Description refresh: before `ready-for-review` and `jira-handoff` are presented, unless no commit beyond the work-item file landed since the last refresh, `fiji-deliver-change` updates the pull request description to match the branch when it no longer does, and a request at `ready-for-review` or `jira-handoff` to update only the description runs the same step instead of a new Implementation round ([#57](https://github.com/panz3r/fijih/issues/57)).

### Changed

- A change to an acceptance criterion after Plan approval no longer always runs a Plan amendment and a second `plan-approval`. The orchestrator asks a question that states the new wording, and your answer approves it. A narrowing change that the recorded evidence already meets is recorded by `fiji-finalize-work-item` with no new work; any other change is applied by Implementation, in a targeted repair or a `user-request` re-entry. A full Plan amendment remains for a new or changed CI-only criterion, a new kind of check, a change to Operational Requirements, or when you ask to see the plan ([#57](https://github.com/panz3r/fijih/issues/57)).
- `implementation-approval` is now on risk: after a clean Implementation (success, every validation passed, no question for you, no scope change, verification passed), FIJIₕ approves it itself, records `Approved: implementation-approval — automatic (no risk triggers)`, and starts Local QA review, whose checkpoint also shows the implementation summary. Implementation now lists what needs you, including a planned check that ran only in part, under `evidence.user_questions` (a check that could not run at all still blocks); that, a failed validation, a validation not run that you did not defer and that is not left to CI, a failed verification, a resumed run, or `AGENTS.md` keeping it required still stops for you, while residual risks are shown at `local-qa-review` ([#63](https://github.com/panz3r/fijih/issues/63)).

### Fixed

- The orchestrator reads GitHub with read-only `gh` calls (`gh pr view`, `gh api` GET requests, read-only GraphQL queries) when the project has no GitHub MCP tool and its instructions allow the `gh` CLI, so it can route and verify instead of stopping. The first checkpoint or blocked report opens with one Preflight line covering Jira, GitHub and its surface, `jq`, the remote, the ruleset read surface and model routing, and a probe the run skipped reads `not probed` and is made before any phase that needs it. While routing is on, the orchestrator takes each phase's model and effort from a bundled `model-binding` script, which reads both `AI-MODELS.md` tables, instead of reading the file by hand, and each dispatch names that binding ([#65](https://github.com/panz3r/fijih/issues/65)). The orchestrator's always-read spawn step runs `model-binding` itself, so an orchestrator that skips the model routing reference still binds each phase to its tier.
- The orchestrator no longer stops on contradictions in its own rules: a discrepancy found while verifying an Implementation result goes back for a targeted repair or blocks instead of asking you to approve it, and each dispatch names the model binding it runs with ([#73](https://github.com/panz3r/fijih/pull/73)).
- A check or validation you decide to defer, for example "defer E2E tests to PR CI", no longer blocks Implementation or comes back as a question: Implementation records your decision in the work item as `AC-<n>: deferred — <your words> (<where>)`, Local QA treats it as a residual risk (gate `concerns`), and Finalize accepts it as the check's evidence. A validation the plan or project leaves to CI is not a question either. A Jira work-started transition Implementation could not make now stops at `implementation-approval` as a question for you instead of appearing only as a residual risk, and Implementation's result rules are a numbered checklist it confirms before returning ([#74](https://github.com/panz3r/fijih/pull/74)).
- Delivery's handoff and final checks are more reliable. Approvals are counted once per reviewer, from each reviewer's latest review, by both the orchestrator and `fiji-deliver-change`. A rewritten Jira handoff draft replaces the earlier one, takes every statement from a source it read, and posts your approved text with your edits verbatim; a stale draft is rewritten without recording an approval for text that was never posted. Post-cleanup reverification reports a running check as `in_progress`, returns blocked with `CI still running` while a required check has no completed run (a run Cleanup's push starts does not block when an earlier completed run still counts, and reverification reads the runs on every commit since the last one that changed more than the work item, which the pull request's checks do not show), and accepts a pull request your reviewers already merged. The Jira handoff Record no longer pushes on its own: Cleanup pushes it with its own commits, so the end of a run starts one CI run instead of two. The pull request description refresh no longer blocks when the branch is ahead only by work-item commits ([#76](https://github.com/panz3r/fijih/pull/76)).
- Local QA no longer fails the gate on a validation your Testing Strategy or `AGENTS.md` leaves to CI. After you answer a blocked Implementation question by adding tasks, Implementation also finishes the tasks it had not reached. Source reconciliation no longer re-adopts a criterion your recorded decision removed, or an addition you rejected, when Jira still shows it; it escalates a new Jira requirement that needs CI, a new Testing Strategy check, or an Operational Requirements entry instead of adopting it; and it now compares new Jira comments too ([#76](https://github.com/panz3r/fijih/pull/76)).

## [0.3.0] - 2026-10-08

### Added

- `fiji-setup-project`: install or upgrade FIJIₕ through APM and add the conventions it reads to the project's own instructions. It infers each convention from the repository and asks only about what blocks a run, such as the owning team and its QA Engineer. On an upgrade, it reviews the changelog between the installed and the target version and proposes the project-side changes; it can also do that review alone, without installing.
- `fiji-prepare-jira-issue`: write, refine, split, or readiness-check Jira stories, tasks, and bugs before a run, in the format the project's own issues use, so Plan does not block on them. It also files a follow-up issue for a problem found in an earlier run, and writes to Jira only the text you approve.

### Fixed

- When a required check fails after cleanup because the base branch moved, post-cleanup reverification now asks whether to merge the base branch into the work-item branch. Once you approve, `fiji-deliver-change` merges it, blocks on any conflict, pushes, and reverifies. Reverification also blocks when a push after the handoff dismissed approvals, until the pull request is reviewed again ([#46](https://github.com/panz3r/fijih/issues/46)).
- `fiji-help`, `fiji-diagnostic`, and `fiji-retrospective` send FIJIₕ install and upgrade problems (a missing lock, a lock that disagrees with `apm.yml`, a missing prerequisite) to `fiji-setup-project`, instead of suggesting a bare `apm install` that skips the upgrade review or drops FIJIₕ.
- `fiji-setup-project` installs the version you chose when `apm.yml` already declares a different one, completes a version bump when invoked with no mode, stops before installing a version that needs a newer APM (when the target's changelog is readable only after the install, it reports the minimum as unchecked), and lists the deploy and MCP files outside `git status` it could not compare.
- The orchestrator starts Plan for a new Jira issue instead of treating its absent work item as lost; for a work item that is missing although branch history or a branch shows it existed, it blocks and names the commit to restore instead of rebuilding it. It also blocks on an unknown work-item `schema` or `workflow` version, and passes any decision at the Source reconciliation or Review remediation checkpoint to its phase instead of presenting the checkpoint again. Its blocked reports name `fiji-setup-project` or `fiji-prepare-jira-issue` when they repair the cause.
- `fiji-reconcile-source` adopts pending differences per your decision: an additive change is no longer lost when you approve only part of a reconciliation.
- `fiji-address-pr-review` handles a changes-requested review with no inline threads, stops waiting for a Copilot re-review after 15 minutes (or the limit your `AGENTS.md` sets), and commits its work-item records before returning blocked.
- A `ci-fail` re-entry completes only once CI measures the criterion met, and records CI results in the canonical evidence line.
- `fiji-quality-review` replaces the Quality Gate section on a re-review, so fixed findings from an earlier round are not turned into tasks again; a scoped re-review keeps the earlier findings and risks outside its scope.
- `fiji-finalize-work-item` no longer writes the Implementation Record entries whose absence it reports.
- `fiji-draft-work-item` reads CI jobs from the repository's workflow files instead of asking, and blocks on a media-only issue with no description from you.
- `fiji-deliver-change` keeps exactly one marked Jira handoff comment (it blocks with the approved text when it can neither edit nor delete an existing one), counts a changes-requested review as an open finding, and fetches the base branch before checking a Base Sync merge.
- `fiji-retrospective` points product follow-ups found in a run to `fiji-prepare-jira-issue`.

## [0.2.0] - 2026-10-06

### Added

- A scope change after Plan approval: when your answer or decision changes an acceptance criterion, Plan amends the work item and asks you to approve the plan again, then Implementation reworks it. An answer that only adds or changes tasks re-enters Implementation ([#36](https://github.com/panz3r/fijih/issues/36)).

### Changed

- The orchestrator reads about 17% less on every run: rules needed only for scope changes, CI-verified criteria, and pre-0.1.0 work items moved to files it reads only when that case applies.
- `fiji-deliver-change` is a third shorter: stacked pull requests, the Jira handoff comment guidance, and post-cleanup reverification moved to files under its `references/`, read only when that step runs.
- `fiji-address-pr-review`, `fiji-draft-work-item`, and `fiji-reconcile-source` are 14–21% shorter: what to do after a user decision, Plan amendments, multiple work items per Jira issue, CI check contexts, and an approved source reconciliation moved to files under each skill's `references/`.
- `fiji-implement-work-item` and `fiji-retrospective` are 22% and 35% shorter: `user-request` and `ci-fail` re-entries and feedback filing moved to files under each skill's `references/`.

### Fixed

- `fiji-address-pr-review` waits for a Copilot re-review that an earlier, timed-out pass left pending, instead of moving on without it.
- `fiji-finalize-work-item` reads a manual check's passing result from the task's Implementation Record entry, where Implementation records it.
- Ready-for-review verification no longer requires a change-intent summary from a project that has no change-intent convention.
- `fiji-quality-review` records residual risks in the Quality Gate section, so Finalize still has them after a resume with lost context.
- `fiji-draft-work-item` updates Operational Requirements when a Plan repair changes whether delivery depends on configuration outside the repository.
- `fiji-draft-work-item` defines what a checkpoint-verification repair fixes, gates a repair's CI-only criteria like a new plan, blocks on a dirty worktree or a branch checked out elsewhere, reuses the branch of an earlier blocked run, and notes an unread Figma design as a risk.
- `fiji-deliver-change` lists exactly what it writes, creates no change-intent file when the project has no such convention, and decides Delivery's CI outcome from one first-match table.
- `fiji-address-pr-review` asks before widening scope for a valid finding whose fix would change an acceptance criterion, commits a `ci-unmet` result's work-item write before returning, and blocks instead of waiting forever when a requested Copilot re-review does not arrive.
- `fiji-implement-work-item` turns `quality-fail` and `ci-fail` re-entry work into tasks, so a resumed run cannot finish with blocking findings or unmet CI criteria open (minor findings stay optional), and records a missing or failed Jira work-started transition as a risk.
- `fiji-reconcile-source` defines editorial, additive, scope-removing, and conflicting differences, so a Jira change to what a criterion requires always reaches you; after you approve a reconciliation, a risk you have not seen escalates again instead of being marked accepted.
- `fiji-orchestrate-development` verifies a checkpoint only against what it can observe, checks a resumed checkpoint against the work item's recorded state when no phase result survives, blocks `git log`/`git show --output` from writing files, and accepts an Implementation result that explains why no Jira work-started transition was made.
- `fiji-quality-review` names where a failing validation comes from (the work item's Testing Strategy or the project's instructions), records an `unverified` Operational Requirements entry as `concerns` instead of `fail`, and keeps a suspected issue it cannot reproduce as a residual risk.
- `fiji-retrospective` started in a new session finds the run to review, including one whose work item cleanup deleted, and asks the user to check for duplicates when it cannot search FIJIₕ issues.
- `fiji-help` reports a run stuck on a missing tool or push access, limits itself to the orchestrator's read-only commands, and reports a work item that cleanup did not remove as one the orchestrator will restore, not as a fresh start.
- `fiji-diagnostic` reports MCP ownership per runtime and, when it cannot find a runtime's configuration file, checks the runtime's documented default (evidence `inferred`) or reports `unknown`, instead of guessing a file and recommending a reinstall.
- `fiji-diagnostic` tells FIJIₕ's MCP servers apart from other packages' by the lock's `mcp_config_provenance` (including a server shared with another package) instead of a list of server names, and reports MCP ownership as `unknown` for a lock without it.
- `fiji-deliver-change` names results as `outcome: success` with a transition (it said "return `ready`"), counts a CI run on a head that differs only in the work-item file when saying a test passes, and lets a `ci-unmet` criterion take precedence over a skipped measuring job.
- `fiji-address-pr-review`: a blocked result writes neither a transition nor the escalation checkpoint. `fiji-reconcile-source`: a changed revision with no product difference commits, while an unchanged revision with a pending checkpoint only reports; the two cases overlapped.
- `fiji-implement-work-item` now also observes every run already started on its final pushed head before reporting a failed CI run, as the other phases do. `fiji-finalize-work-item` blocks on any quality gate other than `pass` or `concerns`, including a missing one.

## [0.1.0] - 2026-10-02

The first release. FIJIₕ takes a Jira issue through planning, implementation, local QA, pull request delivery, human review, and the Jira handoff, stopping at a checkpoint for your decision after each stage.

### Added

- `fiji-orchestrate-development`, the read-only orchestrator, and phase skills for each stage: `fiji-draft-work-item`, `fiji-implement-work-item`, `fiji-quality-review`, `fiji-finalize-work-item`, `fiji-deliver-change`, `fiji-address-pr-review`, and `fiji-reconcile-source`.
- A work item under `_plans/fiji-work-items/` that records the phase, the last transition, and the pending checkpoint. Running the same command again resumes from that state, not from chat history.
- Checkpoint approvals that count only for the checkpoint they answer, with each approval recorded in the work item's Change Log. An approval that also asks for changes is a request for more work, and the checkpoint is presented again.
- Your answer, verbatim, passed to a phase that blocked on a question when it runs again.
- Orchestrator checks of each phase's evidence before a checkpoint: git state, pull request state, CI runs, and Jira.
- CI evidence rules: only a run on the tip counts (or one on a head that differs only in the work-item file), a skipped job is never a pass, and the run created last decides.
- Product decisions checked against the acceptance criteria: Plan checks them before it returns, and quality review reports a contradiction as a finding.
- Personal data kept out of the work item: when a Jira attachment or a file you supply holds it, Plan refers to the file by its local path, describes its shape, and uses invented values, quoting real values only when you ask.
- A Jira handoff comment marked `FIJI-CONTEXT:<work-item-id>:<workflow-version>`, where the version is the work item's `workflow` value, so later runs can find it.
- Conventions taken from the project's `AGENTS.md` and instructions: branch naming, change intent, pull request title, labels, reviewers, the approval rule for human review, and the Jira status for work started.
- `fiji-help`, a read-only status and next-step report, and `fiji-diagnostic`, a read-only install check.
- `fiji-retrospective`, an optional wrap-up that saves learnings for the project and files redacted feedback issues on this repository, each only with your approval.
- Official GitHub, Atlassian, and Figma MCP servers configured through APM.

### Known limitations

- Real runs so far used one project and one agent runtime (Claude Code). Other runtimes that APM supports need skills and subagents, and have not been run end to end.
- These paths have not yet run in a real project: source reconciliation, `quality-fail` and `ci-fail` re-entry, the block for a skipped CI-verified job, stacked work items for one Jira issue, Figma designs, and the question for a Jira issue whose media cannot be viewed.
- After Plan is approved, an answer or a request for more work that changes the acceptance criteria has no route that updates them yet ([#36](https://github.com/panz3r/fijih/issues/36)).
- The Jira MCP tools cannot download attachments, so FIJIₕ asks you to describe media it needs but cannot see.

[0.9.1]: https://github.com/panz3r/fijih/releases/tag/v0.9.1
[0.9.0]: https://github.com/panz3r/fijih/releases/tag/v0.9.0
[0.8.5]: https://github.com/panz3r/fijih/releases/tag/v0.8.5
[0.8.4]: https://github.com/panz3r/fijih/releases/tag/v0.8.4
[0.8.3]: https://github.com/panz3r/fijih/releases/tag/v0.8.3
[0.8.2]: https://github.com/panz3r/fijih/releases/tag/v0.8.2
[0.8.1]: https://github.com/panz3r/fijih/releases/tag/v0.8.1
[0.8.0]: https://github.com/panz3r/fijih/releases/tag/v0.8.0
[0.7.1]: https://github.com/panz3r/fijih/releases/tag/v0.7.1
[0.7.0]: https://github.com/panz3r/fijih/releases/tag/v0.7.0
[0.6.0]: https://github.com/panz3r/fijih/releases/tag/v0.6.0
[0.5.1]: https://github.com/panz3r/fijih/releases/tag/v0.5.1
[0.5.0]: https://github.com/panz3r/fijih/releases/tag/v0.5.0
[0.4.0]: https://github.com/panz3r/fijih/releases/tag/v0.4.0
[0.3.0]: https://github.com/panz3r/fijih/releases/tag/v0.3.0
[0.2.0]: https://github.com/panz3r/fijih/releases/tag/v0.2.0
[0.1.0]: https://github.com/panz3r/fijih/releases/tag/v0.1.0
