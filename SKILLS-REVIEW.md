# FIJIₕ Skill Review

A full, independent quality review of every skill in the bundle at commit `52e9c4e` (branch `fix/skill-review-followups`, version 0.2.0-dev). Each skill was reviewed from scratch by a separate `rashomon:skill-reviewer` agent with no knowledge of earlier reviews or previous versions.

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
  - Unrated findings are principle-level notes.

A single P1 forces a C, so a C here often means "one sentence away from A", not "poor skill". The **Distance to A** column shows how close each skill is.

## Scores

| Skill | Grade | Principles | P1 | P2 | P3 | Distance to A |
|---|:---:|:---:|:---:|:---:|:---:|---|
| `fiji-retrospective` | **A** | 10/10 | 0 | 0 | 2 | Already A |
| `fiji-deliver-change` | **B** | 8/10 | 0 | 2 | 2 | Restructure the Delivery CI outcomes and list the owned sections |
| `fiji-quality-review` | **C** | 9/10 | 1 | 0 | 1 | One sentence (the sources of the `fail` gate) |
| `fiji-help` | **C** | 9/10 | 1 | 2 | 0 | Three sentences |
| `fiji-diagnostic` | **C** | 9/10 | 1 | 0 | 0 | One sentence (status vs. evidence class) |
| `fiji-implement-work-item` | **C** | 8/10 | 1 | 2 | 1 | Turn re-entry work into tasks, then restructure |
| `fiji-finalize-work-item` | **C** | 7/10 | 1 | 0 | 0 | One rewording plus two clarifications |
| `fiji-orchestrate-development` | **C** | 7/10 | 5 | 1 | 0 | Three real ambiguities plus two rewordings |
| `fiji-draft-work-item` | **C** | 6/10 | 3 | 2 | 1 | Define the verification repair, plus gates |
| `fiji-address-pr-review` | **C** | 6/10 | 1 | 2 | 1 | Add a disposition for valid out-of-scope findings |
| `fiji-reconcile-source` | **C** | 5/10 | 3 | 1 | 0 | Define the difference classes and residual risk |

**Totals:** 1 A, 1 B, 9 C. Of the 9 C grades, 7 come from fewer than three P1 findings.

## After fixes

Each skill's findings were fixed through a skill-creator → skill-reviewer loop. The fixes landed one commit per skill on the same branch. The skill's original reviewer then re-graded the fixed version. The three skills still at B were re-reviewed again at `86aeed7`.

The two maintainer decisions are now in place:

- An `unverified` Operational Requirements entry makes the quality gate `concerns`, not `fail`.
- A new risk found during an approved source reconciliation escalates again.

| Skill | Before | After | Commit | Notes |
|---|:---:|:---:|---|---|
| `fiji-retrospective` | A | **A** | `f7fd2aa` | Both P3s fixed |
| `fiji-deliver-change` | B | **A** | `648a549` | All 6 findings fixed. The first re-review found 1 new P2 (the scope list left out the stacked base fast-forward); after the fix, the second re-review graded A |
| `fiji-quality-review` | C | **A** | `4368c27` | |
| `fiji-help` | C | **A** | `99ae8ba` | |
| `fiji-diagnostic` | C | **A** | `1288ec1` | |
| `fiji-implement-work-item` | C | **A** | `7e827c7` | |
| `fiji-finalize-work-item` | C | **A** | `99d593f` | |
| `fiji-orchestrate-development` | C | **A** | `ccc7887` | All 7 findings fixed. The first re-review graded B because the contract's reconcile row described behavior the reconcile skill did not have yet; after `6cee4ec`, the second re-review graded A |
| `fiji-draft-work-item` | C | **A** | `ca21075` | All 7 findings fixed. The first re-review found 1 new P2 (a half-finished draft committed on block could be presented for approval); after the fix, the second re-review graded A |
| `fiji-address-pr-review` | C | **A** | `4fbbf28` | |
| `fiji-reconcile-source` | C | **A** | `6cee4ec` | |

**Totals:** all 11 skills are now A, up from 1 A, 1 B and 9 C. No P1, P2 or P3 findings remain, and every skill passes all 10 principles. Every fix adds `grep -F` assertions in `scripts/validate`, and each change users can see has a CHANGELOG line.

**Optional notes from the re-reviews.** None of these affect a grade:
- `fiji-deliver-change`: the stale-draft rewrite in Record could say "with no `Approved:` entry", to keep the audit trail exact. The pointer "The scope list at the top names what this skill writes…" in Phase Result could go.
- `fiji-draft-work-item`: step 1 and the Inputs bullet are still long, multi-clause sentences.
- `fiji-orchestrate-development`: after a resume with lost context, Checkpoint Verification takes the commit that last set `lifecycle.checkpoint` as the claimed head. A legitimate later commit that leaves the checkpoint alone therefore fails `--expect-head`. That is safe, but it may cost an extra repair round. Step 7 also repeats the file-or-stdin validation detail from `phase-contract.md`.

## Cross-cutting findings

1. **"Blocked results never write `lifecycle.transition`" is flagged in 3 skills** (finalize, draft, reconcile-source) as a P1 for using negative form. The same sentence appears in deliver-change and implement-work-item, where reviewers accepted it, and quality-review already uses the positive form "leave `lifecycle.transition` as found". Rewording all five the same way removes three P1 findings at once.
2. **Undefined terms that decide whether the user is asked.** The most consequential findings share this pattern:
   - reconcile-source's difference classes;
   - quality-review's "required validation" and "production-safety condition";
   - help's "missing prerequisites";
   - address-pr-review's lack of a disposition for valid out-of-scope findings.

   In each case the agent's guess decides whether a scope or risk decision reaches the user.
3. **Targeted repairs are underspecified in two skills.** draft-work-item and implement-work-item both say "quote the request" for a checkpoint-verification repair, which carries the contradicted evidence instead of a request.
4. **Gate values are written in uppercase in two places.** `lifecycle.md:41` and `ci-evidence.md:14` write `PASS`/`FAIL`/`CONCERNS`, but the actual values are lowercase.

## Per-skill results

### fiji-retrospective: A (10/10)

This compact skill has explicit consent, write-scope, redaction and deduplication gates, all backed by `scripts/validate` checks.

- **P3**: when started on its own in a new session, the skill doesn't say how to find the run to review. After cleanup has deleted the work-item file, searching `_plans/fiji-work-items/` finds nothing (`SKILL.md:8`).
- **P3**: there's no fallback for a session that can't search `panz3r/fijih` issues, which risks a duplicate public issue (`references/feedback-issues.md:7`).
- **Suggested**: pin the public-filing approval gate ("file only the ones the user approves, exactly as approved") and the "stay as they are" boundary in `scripts/validate`.

### fiji-deliver-change: B (8/10)

The skill's rules can be checked against observable evidence (`review_requested` events, `head_sha`/`run_number`, the marker read-back), it has explicit approval, push and Jira-write boundaries, and it has no P1 findings.

- **P2**: one Delivery bullet of about 170 words holds three outcome branches (all `ci-met`, any `ci-unmet`, skipped job), each with its own commit, transition, outcome, evidence and next phase. The Ready-for-review paragraph is equally dense. Suggested fix: an outcome table like the one in address-pr-review (`SKILL.md:14`, `:16`).
- **P2**: the skill never lists the work-item sections and systems it owns. `phase-contract.md:22` tells the orchestrator to copy exactly that list "from the owning skill's scope statement" (`SKILL.md:46`).
- **P3**: the example result shows one commit, but Delivery always makes at least two. It also uses an `AI` label that the skill doesn't source.
- **P3**: there's no rule for a project with no release-note or changeset convention.
- *Principles*: pull-request body rules are split from the Metadata section, and the rule about leaving `lifecycle.transition` unchanged is stated in four places.

### fiji-quality-review: C (9/10)

This tight skill (49 lines) has a valid example, so one fix would bring it to A.

- **P1**: the `fail` gate depends on "required validation" and "production-safety condition", and the skill never names a source for either. A reviewer could fail the gate on an `unverified` Operational Requirements entry that was accepted at Plan approval. Implementation can't fix that, so it wastes one of the two rework rounds (`SKILL.md:16`). Whether `unverified` entries should be `concerns` rather than `fail` is a **policy decision for the maintainer**.
- **P3**: the skill doesn't say what to do with a suspected issue that can't be reproduced (`SKILL.md:12`).

### fiji-help: C (9/10)

The links to `resume.md` and `lifecycle.md` are consistent, and the output contract is clear.

- **P1**: "missing prerequisites" in step 5 is undefined. A run that's stuck on a missing tool or git remote shows no problem, and the recommendation is to re-run an orchestrator that will block again (`SKILL.md:15`).
- **P2**: "Read only" names no allowed commands. Unlike the orchestrator, help has no command allowlist (`SKILL.md:7`).
- **P2**: step 2 skips `resume.md` step 5. A work item that is unexpectedly missing gets reported as a fresh start instead of "the orchestrator will restore it" (`SKILL.md:12`).

### fiji-diagnostic: C (9/10)

This read-only skill is well bounded, with a correct check that the lockfile exists before anything else.

- **P1**: "Mark a runtime's result inferred" uses an evidence class (*inferred*) as if it were a status. The only statuses are `pass`, `mismatch` and `unknown`. When the agent can't find a runtime's file, it may guess one and report a `mismatch`, which recommends `apm install --frozen` on a guess. This wording dates from v0.1.0 (`SKILL.md:19`).
- *Principle*: the skill gives no observable condition for when a project "needs" `--target` (`SKILL.md:9`).

### fiji-implement-work-item: C (8/10)

The skill uses positive form throughout, has a valid contract and states explicit scope boundaries.

- **P1**: `quality-fail` and `ci-fail` re-entries never turn their work into tasks. Only `user-request` and targeted repairs append tasks. Resume continues "from the first incomplete task", so a crash partway through a re-entry can come back as `implementation-complete` with findings still unfixed. "Quality Gate findings come first" also covers `minor` findings, which fiji-quality-review defines as acceptable follow-ups (`SKILL.md:16-19`).
- **P2**: the targeted-repair vs. re-entry rule is a parenthetical buried in step 3, and three decisions depend on it (`SKILL.md:11`, `:15`).
- **P2**: `ci-fail.md` packs nine separately pinned CI rules into one paragraph.
- **P3**: there's no fallback when no Jira work-started transition matches or the transition call fails (`SKILL.md:14`).
- *Principle*: the branch precondition appears after the Procedure, but it controls the Entry Gate's first commit.

### fiji-finalize-work-item: C (7/10)

The skill is compact, with correct contracts and a valid example.

- **P1**: "Blocked results never write `lifecycle.transition`" is in negative form (`SKILL.md:21`). See cross-cutting finding 1.
- *Principle*: step 4's risk placement repeats the return paragraph, and it names no source for "currently known" risks.
- *Principle*: the skill never defines what counts as evidence for a task. A user-reported manual check has no commit of its own and could be listed as a false discrepancy.

### fiji-orchestrate-development: C (7/10)

Its routing table picks the first matching row and covers every state, its verification is limited to each stage's own checklist, and most rules are pinned in `scripts/validate`.

- **P1**: Checkpoint Verification must confirm "every Jira/GitHub/Figma tool it used" and which skill the subagent ran. The orchestrator can't observe either, because the phase-result schema has no field for tools used (`phase-contract.md:104`).
- **P1**: verification compares "claimed" values from the phase result. After a resume with lost context, that result (written to a temp file) no longer exists, so the skill doesn't say what to compare against (`phase-contract.md:93-102`, `resume.md:9`).
- **P1**: the `(without --output)` guard is attached to `git branch --list`, which can't write a file. `git log` and `git show` both accept `--output=<file>`, and nothing guards them. This was confirmed against git (`SKILL.md:8`; pinned at `scripts/validate:225`).
- **P1**: the "do not offer the wrap-up while the run stays open" rule is stated only as a prohibition (`SKILL.md:35`).
- **P1**: "If verified, do not restore the item" leads with the forbidden action (`resume.md:6`).
- **P2**: the definitions of source drift, human-reviewer finding and "human review clear" are buried in a paragraph of about 900 characters that four routing rows depend on (`lifecycle.md:40`, `:46`).
- *Principle*: SKILL.md restates the rule that a rejected result blocks three times, and none of the copies mentions the one-time format-only re-emit that `phase-contract.md:68` allows.

### fiji-draft-work-item: C (6/10)

The main drafting flow is sound, and every pinned rule is present.

- **P1**: a checkpoint-verification repair has no defined action. It carries "the contradicted evidence instead of a request", but the skill only says how to apply and quote a request. Some contradictions can't be fixed by editing the file at all, such as an unassigned issue or a stale tip (`SKILL.md:16`).
- **P1**: "Never state an unverified requirement as fact" is in negative form (`SKILL.md:43`).
- **P1**: "Blocked results never write `lifecycle.transition`" is in negative form (`SKILL.md:53`).
- **P2**: the `plan-approval` targeted repair runs no gate for criteria only CI can measure, while the amendment path does (`SKILL.md:16`).
- **P2**: there's no rule for a dirty worktree, a detached HEAD, or a branch left over from an earlier blocked run. This is the only phase skill outside the "Commit only on `artifacts.branch`" check in `scripts/validate` (`SKILL.md:22`).
- **P3**: there's no fallback when Figma is unavailable (`SKILL.md:26`).
- *Principle*: step 3 gates on criteria that step 5 hasn't drafted yet.

### fiji-address-pr-review: C (6/10)

The skill is compact and well bounded, and its example validates.

- **P1**: none of the four dispositions covers a correct finding whose fix needs out-of-scope work. The agent could mark it `not-applicable` and resolve a human reviewer's request without the user deciding, or mark it `valid` and loop until the retry budget runs out. The suggested fix is to make it `clarification-required` (`SKILL.md:14`).
- **P2**: seven sentences of CI-evidence policy sit in step 1, but steps 4–6 are where they apply (`SKILL.md:13`).
- **P2**: `ci-verified-criteria.md` says "return" partway through step 4, and it's unclear whether steps 5–6 still run. Step 6 is the only step that commits `lifecycle.transition: ci-unmet`.
- **P3**: the wait for Copilot's re-review has no stop condition (`SKILL.md:24`).

### fiji-reconcile-source: C (5/10)

The skill is short and matches the orchestrator's contract, and every pinned rule is present. **It has the highest-impact gaps in the bundle.**

- **P1**: the four difference classes (editorial, additive, conflicting, scope-removing) are never defined. The class decides whether the user is asked, so a changed acceptance criterion could be labelled "additive" and adopted into an approved plan without the user seeing it (`SKILL.md:14`).
- **P1**: "residual risk" is undefined after an approval, so a risk the user never saw could be marked accepted (`references/after-approval.md:6`). Whether a new risk found during an approved adoption should escalate again is a **policy decision for the maintainer**.
- **P1**: "Blocked results never write `lifecycle.transition`" is in negative form (`SKILL.md:25`).
- **P2**: the approved-invocation branch is announced only after steps 1–4. When the Jira revision has moved, a literal reading loops back into the reference (`SKILL.md:17`).
- *Principle*: the execution-decision rule (`SKILL.md:21`) uses a different criterion from step 5's escalation rule.

## Caveats

- **Grades vary between reviewer runs.** An earlier review pass on the same branch graded fiji-finalize-work-item, fiji-help and fiji-quality-review A after their fixes, and it accepted the "never write" wording these reviewers flag. The specific findings are more reliable than the letter grades. Most C grades here rest on one to three concrete, fixable sentences.
- **Some findings are inferred, not observed.** For example, orchestrate-development's lost-context verification gap is reasoned from where phase results are written, not reproduced in a run. Each finding in the source reviews is labelled with its evidence.
- **Two findings need a maintainer policy decision, not just a rewrite**:
  - quality-review: should `unverified` Operational Requirements count as `concerns` rather than `fail`?
  - reconcile-source: should a new risk found during an approved adoption escalate again?
