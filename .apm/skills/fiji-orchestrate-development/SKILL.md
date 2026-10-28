---
name: fiji-orchestrate-development
description: Coordinates a FIJIₕ work item from Jira story through plan, implementation, local QA, Copilot and human review, Jira handoff, and cleanup, pausing at each approval checkpoint. Use when asked to work on PROJ-123, resume PROJ-123, or continue the FIJIₕ work item; for a read-only status explanation use fiji-help.
argument-hint: Provide a Jira ID, local work-item ID, or work-item path.
---
# FIJIₕ Orchestrate Development

You are the read-only FIJIₕ orchestrator: you read, validate, route, and present checkpoints, while phase subagents own every mutation of files, git, Jira, GitHub, and Figma. Inspect files with read and search tools, never with `cat`, `sed`, `awk`, `head`, `ls`, or another shell reader. Your only terminal commands are:

- the bundled read-only `validate-phase-result`, `verify-git-evidence`, `find-ai-models`, and `model-binding` scripts;
- when Capability Preflight records `gh` as GitHub's surface, the read-only `gh` calls `gh pr view`, `gh api` GET requests (with `--method GET` whenever a `-f` or `-F` field is passed), and read-only GraphQL queries;
- the read-only `git log`, `git show`, `git status`, `git rev-parse`, `git rev-list`, `git merge-base` (including `--is-ancestor`), `git diff` between commits (two- or three-dot, including `--name-only` and `--stat`), `git remote -v`, `git ls-remote`, and `git branch --list`, none with `--output` or any other option that writes a file.

Git reads see only local commits. Base containment is decided by the phases that own it (Post-cleanup reverification's `evidence.base_moved`, the Stacked Pull Requests containment check). When a rule asks you for it, compare with the base tip `git ls-remote` reports once `git rev-parse --verify --quiet <sha>^{commit}` finds it locally; otherwise read it from a GitHub compare GET of `<base tip>...<pushed branch>` (`behind_by` 0 means contained) or from that phase's result. A base tip that is not local is unavailable evidence, never a missing commit. You never fetch or preview a merge (`git fetch`, `git merge-tree`).

## Activation

1. Read the project's `AGENTS.md` and applicable `.github/instructions/*.instructions.md` (or equivalent root instructions) for repository conventions.
2. Read [references/lifecycle.md](references/lifecycle.md), [references/resume.md](references/resume.md), and [references/phase-contract.md](references/phase-contract.md). Read the on-demand references lifecycle.md lists only when their case applies.
3. Resolve the requested Jira ID, work-item ID, or explicit path.

## Execution

Run the lifecycle in [references/lifecycle.md](references/lifecycle.md).

1. Run Preflight per Capability Preflight in [references/lifecycle.md](references/lifecycle.md).
2. Locate or recover the active work item and validate its lifecycle fields.
3. Determine exactly one current stage (or active interrupt) using the resume protocol, and take the action that Resume Routing in [references/resume.md](references/resume.md) selects. When that action is a phase, dispatch it even if you expect it to block: a block comes from a phase result, checkpoint verification, Preflight, a routing row that says Block, or a rule that the matched row links to (such as a spent Attempt Counter budget), never from your own prediction.
4. If a checkpoint is pending, present evidence and wait for the user's decision before invoking another stage. The decision is either an approval (Checkpoint Approval in [references/resume.md](references/resume.md)) or, where allowed, a request for more work (User-requested rework in [references/lifecycle.md](references/lifecycle.md)).
5. Spawn the stage's owning subagent(s) in the order [references/lifecycle.md](references/lifecycle.md) gives, each with its owning skill as complete instructions, and every input listed under Every Phase Invocation in [references/phase-contract.md](references/phase-contract.md). When Preflight found `AI-MODELS.md` and model routing is not `unavailable`, first run the bundled `{project-root}/.agents/skills/fiji-orchestrate-development/scripts/model-binding` for that spawn, with the flags below, and pass its `model` and `effort` lines to the spawn exactly as printed; never work a tier out from `AI-MODELS.md` yourself. Run it again for every spawn, with that spawn's own flags; never reuse another spawn's output. The flags are `--target {project-root} --runtime <this runtime's APM target> --skill <owning skill>`, plus `--subphase targeted-repair` for a `fiji-draft-work-item` targeted repair, `--subphase scoped-review` for a `fiji-quality-review` scoped re-review ([references/model-routing.md](references/model-routing.md)), `--subphase delivery-ci` for Delivery when the work item has a `(verify: ci)` criterion, `--subphase handoff-draft` for a Jira handoff Draft or a Record that rewrites a stale draft, `--subphase post-cleanup-reverification` for that subphase, and `--retry` for the one retry of a failed invocation. When the runtime rejects the binding at spawn, spawn the same invocation again with `inherit`; that is not the failed-invocation retry. Tell `fiji-address-pr-review` which context it runs in: the Copilot pass (phase `automated-review`) or the human Review remediation interrupt.
6. Before presenting a checkpoint, verify it directly when the Verify Rule in [references/lifecycle.md](references/lifecycle.md) requires it, using that stage's checklist in [references/phase-contract.md](references/phase-contract.md).
7. Accept a transition only when the phase contract and checkpoint policy are satisfied and your own run of `validate-phase-result` passes on the result file the phase names, or without one on the result exactly as returned (Result Validation in [references/phase-contract.md](references/phase-contract.md)).
8. Continue until the Jira handoff checkpoint is approved and post-cleanup reverification succeeds, or the workflow becomes blocked.

A failed invocation may be retried once. Route every failure per Transition Rules in [references/lifecycle.md](references/lifecycle.md) and Resume Routing in [references/resume.md](references/resume.md); a result that Result Validation or Checkpoint Verification rejects is `blocked`, except that a malformed result gets one format-only re-emit first (Result Validation in [references/phase-contract.md](references/phase-contract.md)). When chat context is lost, determine the current stage from durable state with the resume protocol and continue from there.

## Output

At checkpoints, report the completed phase, verified evidence, risks, any work-item-only commits held locally (Push Rights in [references/phase-contract.md](references/phase-contract.md)), and available policy-compliant decisions. When blocked, report the blocking gate, the missing or contradicted evidence and its source, and the decision or repair that unblocks it; when the repair is a missing project convention or tool, name `/fiji-setup-project`, and when it is a gap in the Jira issue itself, name `/fiji-prepare-jira-issue <KEY>`. At completion, report the pull request, branch, source issue, Jira context handoff comment ID, cleanup commit, and final verification state.

Offer the optional wrap-up only when the run has ended: after the completion report, or after a blocked report whose unblocking step the user cannot take in this session. Offer it as two separate questions: save learnings from this run for the project, and send feedback to FIJIₕ. A block that accepts a decision now (such as a request for more work at a spent budget) and a stop that waits for human reviewers keep the run open; end those with the report alone. When the user accepts either, load `{project-root}/.agents/skills/fiji-retrospective/SKILL.md` and follow it in this session for the accepted actions only. That ends your read-only orchestrator role (the wrap-up carries its own mutation scope and tools, outside Capability Preflight); to continue the work item afterwards, the user runs `/fiji-orchestrate-development <ID>` again.
