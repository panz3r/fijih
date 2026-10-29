---
name: fijih-iteration
description: Takes a FIJIₕ change from fix to merge - branch, fix, skill review, guards and changelog, draft pull request, a headless scenario run on fijih-sample with an audit, then merge and follow-up issues. Use when fixing a panz3r/fijih issue or testing a FIJIₕ change on the sample project.
argument-hint: The panz3r/fijih issue number to fix, or the pull request to test.
---
# FIJIₕ iteration

One loop per issue: fix, review, record, draft pull request, test on the sample, land. [AGENTS.md](../../../AGENTS.md) holds the contributor rules this loop applies; this skill holds the order and the parts that are not in it.

**Needs:** a checkout of `panz3r/fijih-sample` (`<sample>` below; a sibling `../fijih-sample` by default, otherwise ask for its path) with its script secrets in `${FIJIH_SAMPLE_ENV:-~/.config/fijih-sample.env}` per its `scenarios/README.md`, and a skill-review agent (`rashomon:skill-reviewer`). `<fijih>` is this checkout; the sample's `apm.yml` installs FIJIₕ from it.

**Stop for the user before:**
- running a scenario: say which one, how far, and its rough cost; the approval covers the actions its note calls for on the sample (`seed-jira`, `review-as-qa`, the run's own pushes and pull requests);
- posting an issue or a comment to `panz3r/fijih`: show the exact text first;
- marking a pull request ready and merging;
- pushing to the sample's `main`, and any sample cleanup (`scripts/reset`, closing its pull requests or Jira issues).

## 1. Fix

1. Read the issue (`gh issue view <n>`). When a recent sample run exists under `${FIJIH_RUNS_DIR:-${TMPDIR:-/tmp}/fijih-runs}`, check with `<sample>/scripts/run-audit <run>` whether it still shows the problem, and say so either way.
2. Branch from an up-to-date `main` as `<type>/<slug>`, with the Conventional Commits type the change will be committed as (`fix`, `feat`, `chore`, `docs`).
3. Change the rule where it lives, then search `.apm/skills/` for every other place that states the old wording and align it or replace it with a link.

## 2. Review

1. Spawn the skill reviewer with the changed files, a summary of the change, the failure from the issue, who reads each file (Architecture in AGENTS.md), and the files to check for conflicts. Ask for a grade, a score out of 10, and findings by priority with fix wording. Give it the change, not your verdict.
2. Apply each P1 and P2 that holds for the file's readers, and a P3 when it is cheap. Decline, with one line of evidence, a finding that adds scope, duplicates an existing rule, or has no observable effect. Send the same reviewer the applied changes and the declines for a confirmation round, and stop when it reports no P1 or P2 apart from accepted declines. When a second confirmation round still reports one, show the user the remaining findings and ask.

## 3. Record and guard

- **Guards.** Run `bash scripts/validate`: an existing `grep -F` guard on text you changed fails, so update that guard rather than adding a second. Place each guard AGENTS.md calls for next to related guards. In a guard: a `# shellcheck disable=SC2016 # literal backticks are part of the searched text` line above any pattern with backticks; an apostrophe inside the single-quoted pattern as `'"'"'`, but a plain one inside the double-quoted `fiji_die` message; `$CONTRACT_ROOT` for orchestrator files and `$SKILLS_ROOT/<skill>` for the others. Validate rejects vendor model names inside skills, so write examples without them.
- **CHANGELOG.md**, when a consumer would notice the change: one line under `## [Unreleased]`, in the section that fits, ending with the issue link.
- **SKILLS-REVIEW.md.** In each changed skill's section, one bullet: what changed and why (`(#<n>)`), the first round's grade and main findings, and the confirmation round's grade. Reword an existing bullet the change makes false.
- Run the full Build and Test set from AGENTS.md.

## 4. Draft pull request

Commit as `<type>: <what changed>`, the type matching the branch prefix, with `Closes #<n>` in the body. Push and open a draft whose title is the same subject (the squash merge commits it, and releases compute the version bump from its type), with Summary, Review (first and final grade), and a Test plan: the suite item ticked, and one unticked item naming the scenario and the observable result that proves the fix. All text on `panz3r/fijih` follows the redaction rules in `.apm/skills/fiji-retrospective/references/feedback-issues.md` step 2: the sample repository, its pull request numbers, and its `FIJIH-*` keys may appear; other projects, people, and their keys may not.

## 5. Test on the sample

1. **Deploy**, while no run is in progress and `<fijih>` is on the fix branch: `(cd <sample> && apm install --force)`, then `diff -rq <fijih>/.apm/skills <sample>/.agents/skills` prints nothing.
2. **Pick the scenario** from the catalogue in `<sample>/scenarios/README.md`, as short as proves the fix. S1 stopped at `local-qa-review` covers rules in Plan, Implementation, Quality review, and Finalize (about $3); S17 covers user-requested rework and reviewer re-requests; S20 runs the whole lifecycle with every Delivery subphase and held pushes (about $4-5 on a standard-tier orchestrator).
3. **Start clean.** Check that `<sample>` is on `main` with a clean tree and no run in progress; when it is not, report what you found and ask. Do not run `<sample>/scripts/reset` unless the user asks: it force-resets the sample's `main` to `baseline`, deletes every `FIJIH-*` branch locally and on the remote, closes every open pull request, and moves every `scenario-*` Jira issue to Done and archives it (`--keep-prs` and `--keep-issues` narrow this). Seed a fresh issue with `<sample>/scripts/seed-jira scenario <id>` and use the key it prints.
4. **Run turns** in the background with `<sample>/scripts/scenario-turn [--model <model>] <run> "<message>"`: first `/fiji-orchestrate-development <KEY>`, then one answer per checkpoint, from the scenario note. Answer every open question explicitly ("approve with the proposed answers" leaves a question with no proposal open). The headless session has no browser tools, so defer a live page check when asked. For human review, load the secrets (`set -a; . <secrets file>; set +a`) and run `<sample>/scripts/review-as-qa <pr> approve` (or the variant the note names), then send the orchestrate command again.
5. **Audit** after each turn with `<sample>/scripts/run-audit <run>`: spawns marked anything but `ok`, and orchestrator commands that are not on the command list at the top of the installed `fiji-orchestrate-development/SKILL.md`. It prints each turn's own cost; the transcripts carry the session's running total.
6. **Stop early** when a reply does not match the note's next checkpoint, a turn fails, the audit flags something, or the running cost passes the estimate the user approved: send no more turns, report the turn, the audit, and the cost, and ask.
7. **Check the claim.** Inspect what the test-plan item names: the work item on the branch (`git show <branch>:_plans/fiji-work-items/<KEY>.md`, or `git log -p` after Cleanup), the pull request, Jira. Note any other FIJIₕ misbehaviour you see, for step 6.
8. **Report** the result, the audit, the cost, and the side findings, and ask before landing. When the claim is not proved, say whether the cause is the fix, the scenario, or the test setup; with the user's go-ahead, go back to step 1 on the same branch, update the pull request, and redeploy. A re-run is a new paid run and needs its own approval.

## 6. Land

1. With the user's approval: tick the test-plan item and add one evidence line under it (`gh pr view <n> --json body -q .body`, edit, `gh pr edit <n> --body-file <file>`), then `gh pr ready`, `gh pr merge --squash --delete-branch`, switch to `main` and pull, and confirm the issue closed.
2. **Scenario notes.** When the change alters what a scenario note expects, or the run exposed a path no note covers, run the sample's `/add-scenario` skill with the issue and pull request. It commits to the sample's `main` and moves `baseline`: show the diff and push only with the user's approval, never while a FIJIₕ run there is between Cleanup and post-cleanup reverification.
3. **Follow-ups.** For each side finding, search open issues first and comment on a matching one instead of filing a duplicate. Draft each issue or comment, redact it, and remove every claim you did not check. Leave out problems your own test setup caused. Show the drafts and post only what the user approves.
4. List the sample leftovers (pull request, branches, Jira issue) for the user; cleaning them up is theirs.
