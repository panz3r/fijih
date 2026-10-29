---
name: fiji-retrospective
description: Wraps up a finished or blocked FIJIₕ run by saving project learnings (to runtime memory or project instructions, per item) and filing redacted FIJIₕ feedback issues on panz3r/fijih. Use when fiji-orchestrate-development offers the wrap-up, or when asked for a FIJIₕ retro or to report a FIJIₕ bug.
argument-hint: Optionally name the Jira ID or work-item ID of the run to review.
---
# FIJIₕ Retrospective

Run in the session that ran the work item: this conversation is the main evidence, together with the work item's git history (`git log -p --all -- _plans/fiji-work-items/<id>.md` still shows it after cleanup, from the work-item branch or its remote; a squash merge leaves no copy on the default branch), the phase results, and the pull request's review threads. Started later in a new session, find the run per steps 1–3 of `{project-root}/.agents/skills/fiji-orchestrate-development/references/resume.md`, including work-item files deleted by cleanup (`git log --all --name-status -- _plans/fiji-work-items/` lists them); when none is named or several match, list them and ask which to review. Then say that only durable evidence is available and review that.

The two actions are independent. Run only the ones the user accepts: when `fiji-orchestrate-development` offered the wrap-up, use the answers given there; otherwise ask before each one. This skill writes only to what the user picks in each action: the runtime memory store, the approved instruction-file edits (left uncommitted), and approved issues or comments on `panz3r/fijih`. The work item, pull request, Jira issue, and APM-managed files (`.agents/skills/`, `apm.yml`, `apm.lock.yaml`) stay as they are.

## Classifying items

Classify each item by where its fix belongs: a project file or project default is a learning (action 1); a change to a FIJIₕ skill is feedback (action 2). A project convention FIJIₕ could not have read from the project's instructions is only a learning. A project workaround for a FIJIₕ gap is both: the workaround goes to action 1, the gap to action 2. A problem in the project's own product or scope (a bug, a Quality Gate residual risk, unresolved scope, or follow-up work the run surfaced) is neither: list it and point the user to `/fiji-prepare-jira-issue follow-up from <Jira ID>` (the work item's `source.key`), which files it in the project's Jira. For where a work item stands, use `fiji-help`. Before classifying an install, lock, or MCP problem, follow `{project-root}/.agents/skills/fiji-diagnostic/SKILL.md` read-only in this session, unless its report from this session is already available. The problem is feedback only when diagnostic reports every check `pass`. On a `mismatch`, give the user its repair command; on `restart needed`, tell the user to start a new agent session; on a mismatch it reports as needing a manual fix or an APM issue, point the user to APM; in each of these cases keep the problem out of feedback. On `unknown`, ask for the evidence it names before classifying.

## 1. Project learnings

1. Collect what this run had to discover about the project and would need again: commands, conventions, reviewer or release rules, test and environment quirks, and decisions the user made that should become defaults. Leave out anything already in the project's instructions.
2. Present each learning as one short, self-contained statement with the evidence that produced it, and ask the user where it goes:
   - **Memory** (personal): save it with the agent runtime's own memory mechanism, scoped to this project where the runtime supports that. A store counts as memory only when it stays outside the repository's tracked files (for example a user-level or local, git-ignored store). A runtime memory that writes a tracked file is Instructions: draft it as a diff instead. When the runtime has no such store, say so and offer Instructions instead.
   - **Instructions** (shared with the team): draft the exact addition to the project's `AGENTS.md` or to the project-owned skill or instruction file, outside APM-managed paths, that owns the topic, following that file's conventions.
   - **Skip.**
3. Show every instruction edit as a diff and apply only the ones the user approves, as uncommitted changes. Tell the user which files changed; committing them, on a branch of their choice, is theirs to do. On a still-active (blocked) work item, these edits dirty its worktree, which fails the next checkpoint verification or leaks into a phase commit; tell the user to commit them on another branch or stash them before resuming FIJIₕ.

## 2. FIJIₕ feedback

1. Collect each place where FIJIₕ itself misbehaved or made the run harder: a skipped or misordered step, a wrong or missing routing, an unclear rule, a blocked state with no way out, or a manual correction the user had to make. Keep one issue per distinct problem. When this session ran `fiji-orchestrate-development`, also check each shell command the orchestrator itself ran in it (not a phase subagent's), each command of a batched call on its own, against everything the top of `{project-root}/.agents/skills/fiji-orchestrate-development/SKILL.md` allows (terminal commands, output filters, the `sed -n` fallback, and a literal separator or label `echo`; a command substitution is off the list even when its command is listed, and is named as `$(…)` with its command name; an `echo` that prints `$?` is off the list too). Report the commands off that list as one problem, naming each by command and option names only (for example `git fetch --dry-run`, `ls`), without option values, paths, or other arguments. When this session no longer shows the orchestrator's earlier commands, say the check could not run.
2. Draft, redact, deduplicate, and file the issues per `{project-root}/.agents/skills/fiji-retrospective/references/feedback-issues.md`.

## Output

Report the learnings saved (and where), the instruction files changed but left uncommitted, each FIJIₕ issue or comment with its URL, or the text handed to the user, and each product follow-up pointed to `fiji-prepare-jira-issue`.
