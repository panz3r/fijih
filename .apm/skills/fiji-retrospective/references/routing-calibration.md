# Routing Calibration

Read this when the reviewed work item has a `routing` block or a `Routed: implementation` Change Log line. In this version the effort class changes no model: FIJIₕ records it while model routing is on, so that real runs show whether the rubric in `{project-root}/.agents/skills/fiji-orchestrate-development/references/model-routing.md` (Effort Class) picks the right class. This review reads that record back.

## Evidence

Read it from the work item's history, which still exists after cleanup deleted the file (`git log -p --all -- _plans/fiji-work-items/<id>.md`):

- **Class:** the `routing` block's `class`, `source` (`rubric`, `plan`, or `user`), and `implementation_tier`.
- **Score and binding:** the latest `Routed: implementation — <class> (score <score>; source <source>; binding <binding>; signals <signals>)` Change Log line (older lines end after `binding`).
- **Estimate:** the class the score alone gives (0–1 `light`, 2–4 `standard`, 5 or more `deep`). When `source` is `user`, the user overrode the estimate: name both classes. When `source` is `plan`, Plan's estimate raised it: name both and say so.
- **Signals:** when the latest `Routed: implementation` line has `signals`, show those: they are what `plan-approval` counted. Otherwise, the work item as `plan-approval` scored it is the copy at the parent of the commit that added the latest `Routed: implementation` line. Write that copy (`git show <commit>^:<work-item path>`) to a new file outside the project, such as one under the system temporary directory, run the bundled, read-only `{project-root}/.agents/skills/fiji-orchestrate-development/scripts/estimate-effort --work-item <that file>`, and show its `signals`. Without a Plan result, `open_risks` reads 0 and `plan_estimate` null: say the recorded score may include up to one point for open risks and two for Plan's estimate that these signals do not show. When no such commit is found, say the signals are not available (the score still is).
- **Quality:** each gate `fiji-quality-review` recorded, in order, including a review-fix re-review's: the `gate:` value each commit to the work item sets under `quality` (the history above shows each one; `pending` is not a gate). A `fail` gate is followed by no Finalize, so the Change Log may not mention it.
- **Re-entries:** the number of `Re-entry <attempt>: <reason> — <reference>` entries, and each reason (`quality-fail`, `ci-fail`, `user-request`, and so on). `<attempt>` is the attempt the re-entry starts, and the first pass is attempt 1, so the first re-entry is numbered 2; count the entries, and report no gap for a missing `Re-entry 1`.

## Verdict

State in one line whether the class looks right in hindsight:

- **Likely under-estimate:** a `light` class with at least one `fail` gate, or a `standard` class with two or more. Count `fail` gates, not re-entries: each `quality-fail` re-entry follows a `fail` gate already counted. A `ci-fail` re-entry counts as one `fail` gate.
- **Possible over-estimate:** a `deep` class with no `fail` gate and no `quality-fail` or `ci-fail` re-entry. A `concerns` gate from `minor` findings or residual risks does not count against it.
- **Consistent:** anything else. `user-request` re-entries never change the verdict.

When the user overrode the estimate, say which of the two classes the outcome supports. With more than one `Routed: implementation` line (after a Plan amendment), judge the latest class on the gates and re-entries after the commit that added it, and name the earlier classes.

## Feedback

On a likely under-estimate or a possible over-estimate, add one item to FIJIₕ feedback (action 2): a calibration data point, filed as a comment on the open `panz3r/fijih` issue titled `Effort class calibration`, found and redacted per `{project-root}/.agents/skills/fiji-retrospective/references/feedback-issues.md`. When no such issue is open, propose a new one with that title whose body says it collects calibration data points for Effort Class in `.apm/skills/fiji-orchestrate-development/references/model-routing.md`, followed by this data point; never reopen or comment on a closed one. The data point holds only: the FIJIₕ version, the class, its source and the estimate, the score, each signal's value, the gates in order, the re-entry reasons, and the verdict. These are FIJIₕ values and counts, which redaction keeps. Leave out task, criterion, and Change Log text. A consistent class adds nothing to feedback. A class never becomes a project learning: the rubric's thresholds are fixed in FIJIₕ, and no project file changes them.
