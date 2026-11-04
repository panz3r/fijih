# Work-Item Worktrees

Read this when the project's `AGENTS.md` sets work-item worktrees, the user asks to run the work item in a separate worktree, or `git worktree list --porcelain` (run once at Activation) lists a linked worktree.

## When a Work Item Runs in a Worktree

A work item runs in its own linked worktree only when one of these says so; otherwise everything runs in the current checkout, as before:

- The project's `AGENTS.md` states work-item worktrees: a path pattern for the worktree (such as `../<repo>-<KEY>`, with `<KEY>` the work-item ID), and optionally a setup command the project uses to prepare a worktree (environment files, ports, local services). The setup command owns any resource parallel runs share; FIJIₕ does not allocate ports or services.
- The user asks for it in this session, naming the path or accepting the one you propose (the pattern above when stated, otherwise `../<repo>-<work-item ID>`). When the path is outside the session's working directory, say in the Plan dispatch report that the session must allow edits there (for example Claude Code's `/add-dir <path>`).
- The work item's branch is already checked out in a linked worktree (`git worktree list --porcelain`): that worktree is the work item's.

The worktree path is the work item's project root for every phase: the work item, its commits, and every validation live there. The work item stores nothing new: on resume, the branch's entry in `git worktree list --porcelain` gives the path.

## Skills in a Linked Worktree

APM output is git-ignored, so a new linked worktree usually has no `.agents/skills/`. The skills root is the `.agents/skills/` your own Preflight scripts ran from, whether or not the linked worktree has one, so you and every phase run one build; when your checkout has none, use the main worktree's (the first `worktree` line of `git worktree list --porcelain`), as `find-ai-models` does for `AI-MODELS.md`. At Preflight, Read `<skills root>/fiji-orchestrate-development/assets/VERSION` and put both on the Preflight line as `Skills root: <path> (FIJIₕ <version>)`. Before each phase spawn (before its `model-binding` run when there is one), Read that file again; when it differs, the install changed mid-run: block before the spawn, naming both versions, and continue on the installed build once the user confirms.

## Creating and Using It

- Plan creates the worktree when it does not exist. Pass the worktree path, the skills root, and for Plan the setup command per Every Phase Invocation in [phase-contract.md](phase-contract.md); each phase skill says how it uses them.
- Read the work item at the worktree path, and run `git --no-optional-locks status`, `git ls-files`, and `git branch --show-current` with `-C <worktree path>`; branch-named reads (`git log <branch>`, `verify-git-evidence --branch`) work from your own checkout, since branches are shared.

## Resume

Search for the work item in the current checkout and in every worktree `git worktree list --porcelain` reports, by the same identifiers as Resume Protocol step 1 in [resume.md](resume.md); a match in a linked worktree makes that worktree the work item's.

## After the Run

Leave the worktree in place at completion (the report names it and `git worktree remove <path>`, per Output in [SKILL.md](../SKILL.md)): removing it is the user's step, since another tool may track or lock it.
