---
name: fiji-retrospective
description: Wraps up a finished or blocked FIJIₕ run by saving project learnings (to runtime memory or project instructions, per item) and filing redacted FIJIₕ feedback issues on panz3r/fijih. Use when fiji-orchestrate-development offers the wrap-up, or when asked for a FIJIₕ retro or to report a FIJIₕ bug.
argument-hint: Optionally name the Jira ID or work-item ID of the run to review.
---
# FIJIₕ Retrospective

Run in the session that ran the work item: this conversation is the main evidence, together with the work item's git history (`git log -p --all -- _plans/fiji-work-items/<id>.md` still shows it after cleanup, from the work-item branch or its remote; a squash merge leaves no copy on the default branch), the phase results, and the pull request's review threads. Started later in a new session, say that only durable evidence is available and review that.

The two actions are independent. Run only the ones the user accepts: when `fiji-orchestrate-development` offered the wrap-up, use the answers given there; otherwise ask before each one. This skill writes only to what the user picks in each action: the runtime memory store, the approved instruction-file edits (left uncommitted), and approved issues or comments on `panz3r/fijih`. The work item, pull request, Jira issue, and APM-managed files (`.agents/skills/`, `apm.yml`, `apm.lock.yaml`) stay as they are. Classify each item by where its fix belongs: a project file or project default is a learning (action 1); a change to a FIJIₕ skill is feedback (action 2). A project convention FIJIₕ could not have read from the project's instructions is only a learning. A project workaround for a FIJIₕ gap is both: the workaround goes to action 1, the gap to action 2. For where a work item stands, use `fiji-help`; treat install, lock, or MCP problems as feedback only after `/fiji-diagnostic` passes.

## 1. Project learnings

1. Collect what this run had to discover about the project and would need again: commands, conventions, reviewer or release rules, test and environment quirks, and decisions the user made that should become defaults. Leave out FIJIₕ defects (action 2) and anything already in the project's instructions.
2. Present each learning as one short, self-contained statement with the evidence that produced it, and ask the user where it goes:
   - **Memory** (personal): save it with the agent runtime's own memory mechanism, scoped to this project where the runtime supports that. A store counts as memory only when it stays outside the repository's tracked files (for example a user-level or local, git-ignored store). A runtime memory that writes a tracked file is Instructions: draft it as a diff instead. When the runtime has no such store, say so and offer Instructions instead.
   - **Instructions** (shared with the team): draft the exact addition to the project's `AGENTS.md` or to the project-owned skill or instruction file, outside APM-managed paths, that owns the topic, following that file's conventions.
   - **Skip.**
3. Show every instruction edit as a diff and apply only the ones the user approves, as uncommitted changes. Tell the user which files changed; committing them, on a branch of their choice, is theirs to do. While the work item is still active (a blocked run), these edits leave the work-item branch's worktree dirty. The next checkpoint verification then fails, and a phase commit can pick them up. Tell the user to commit them on another branch or stash them before resuming FIJIₕ.

## 2. FIJIₕ feedback

1. Collect each place where FIJIₕ itself misbehaved or made the run harder: a skipped or misordered step, a wrong or missing routing, an unclear rule, a blocked state with no way out, or a manual correction the user had to make that the project's instructions could not have prevented. Keep one issue per distinct problem.
2. Draft each issue as: the FIJIₕ version locked in `apm.lock.yaml` and the agent runtime, what happened, the expected behaviour, the FIJIₕ skill and rule involved (file and section in the FIJIₕ bundle), and a minimal generic reproduction.
3. Redact every draft before showing it, comments included. `panz3r/fijih` may be public and the consuming project may be private, so a draft may contain only: FIJIₕ skill names, paths and section names inside the FIJIₕ bundle, and FIJIₕ rule text quoted verbatim; lifecycle values (`lifecycle.phase`, checkpoint, transition, attempt); the locked FIJIₕ version and the agent runtime; and placeholders such as `<KEY>`, `<work-item>`, `<path>`, `<command>`. Paraphrase everything else generically. That includes text quoted from the project's `AGENTS.md`, instructions or project skills; command, test, CI and tool output (FIJIₕ script output included, since it echoes project paths and values); work-item content (tasks, acceptance criteria, Change Log); repository, organisation, host and URL names; commit SHAs and pull-request, issue or run numbers; people's names; and languages, frameworks or services that narrow down the project. Before showing a draft, check each remaining specific term against the FIJIₕ bundle and replace any term that does not come from it. Tell the user the issue or comment will be public under their GitHub account.
4. Search `panz3r/fijih` issues, open and closed, for each problem. Propose a comment on a matching open issue in place of a new one. When a matching closed issue's fix is in a release later than the locked version, name that release and tell the user to upgrade instead of filing. Otherwise (closed without a released fix, or a regression of a shipped fix), show it to the user and let them choose between a comment on it and a new issue that links it.
5. Show each redacted draft and file only the ones the user approves, exactly as approved, with the GitHub tools the session has. When the session cannot write to `panz3r/fijih`, give the user the final title and body to file.

## Output

Report the learnings saved (and where), the instruction files changed but left uncommitted, and each FIJIₕ issue or comment with its URL, or the text handed to the user.
