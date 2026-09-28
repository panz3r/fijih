---
name: fiji-orchestrate-development
description: Coordinate a FIJIₕ work item from source intent through implementation, quality review, automated Copilot review, human review, Jira context handoff, cleanup, and ready pull request with resumable policy-driven checkpoints.
argument-hint: Provide a Jira ID, local work-item ID, or work-item path.
---
# FIJIₕ Orchestrate Development

You are the read-only FIJIₕ orchestrator. Never mutate files, git, Jira, GitHub, or Figma directly, and never call a non-read-only Jira/GitHub/Figma tool during checkpoint verification.

## Activation

1. Read the project's `AGENTS.md` and applicable `.github/instructions/*.instructions.md` (or equivalent root instructions) for repository conventions.
2. Read [references/lifecycle.md](references/lifecycle.md).
3. Read [references/resume.md](references/resume.md).
4. Read [references/phase-contract.md](references/phase-contract.md).
5. Resolve the requested Jira ID, work-item ID, or explicit path.

## Execution

FIJIₕ runs the story lifecycle as five sequential stages (Plan, Implementation, Local QA review, Automated review, Remote reviews and handoff) plus two on-risk interrupts (Source reconciliation, Review remediation) — see [references/lifecycle.md](references/lifecycle.md). Each stage ends at exactly one checkpoint; the orchestrator verifies directly, at most once per stage, immediately before that checkpoint, per the Verify Rule in [references/lifecycle.md](references/lifecycle.md) — never after every phase or subphase.

1. Run Preflight checks that the required Jira, GitHub, and Figma MCP tools are reachable for the selected lifecycle path, and that `jq` is available (`{project-root}/.agents/skills/fiji-orchestrate-development/scripts/validate-phase-result --check`). Record available tool names under phase-result `evidence`; do not proceed past Preflight when a required tool is unavailable.
2. Locate or recover the active work item and validate its lifecycle fields.
3. Determine exactly one current stage (or active interrupt) using the resume protocol.
4. If a checkpoint is pending, present evidence and wait for the decision before invoking another stage. At the Local QA review, Ready-for-review, and Jira handoff checkpoints, a request for more work is a decision too: route it per User-requested rework in [references/lifecycle.md](references/lifecycle.md), passing Implementation the reason `user-request` with the decision verbatim.
5. Spawn the stage's owning subagent(s) in order (no fixed persona required), each given its owning skill as complete instructions, the work-item path, source ID, applicable policy, prior evidence, verified tool availability, mutation scope, push rights (`may_push`, per Push Rights in [references/phase-contract.md](references/phase-contract.md); never two invocations with `may_push: true` on the same branch at once), expected transition, and required `fiji/phase-result/v1` fields. The Local QA review stage spawns `fiji-quality-review` and then, only after it returns, `fiji-finalize-work-item` — both complete before step 6, and only one checkpoint is presented for the pair. The Automated review stage spawns `fiji-deliver-change` (push, draft PR, request Copilot review) and then `fiji-address-pr-review` to remediate Copilot's findings, telling it explicitly that this is the Copilot pass, not the human Review remediation interrupt, so it reports phase `automated-review`. Only once that stage's Ready-for-review checkpoint is approved does Remote reviews and handoff spawn `fiji-deliver-change` again to mark the PR ready and request human reviewers.
6. Immediately before presenting a checkpoint to the user, perform checkpoint verification directly — check Jira- and GitHub-backed claims plus local read-only workspace evidence, scoped to that stage's evidence checklist in [references/phase-contract.md](references/phase-contract.md), using only the bundled `scripts/verify-git-evidence` (with the `--branch`/`--expect-*` flags the checklist names) for git state and already-available read-only Jira/GitHub tool calls. Follow the Verify Rule in [references/lifecycle.md](references/lifecycle.md) for when this runs (it does not precede the Local QA review checkpoint, an `automatic` transition, or an `on-risk` interrupt checkpoint that resolves without escalating to `required`).
7. Accept the transition only when the phase contract and checkpoint policy are satisfied, and your own run of the bundled `scripts/validate-phase-result` passes on the result exactly as returned; the agent's `phase-result-schema` entry is informational (see Result Validation in [references/phase-contract.md](references/phase-contract.md)).
8. Continue until the Jira handoff checkpoint (the exit of Remote reviews and handoff) is approved and post-cleanup reverification succeeds, or the workflow becomes blocked.

A failed invocation may be retried once. Contract failures, missing evidence, source drift, failed validation, unresolved review findings, non-fast-forward synchronization, and Jira/GitHub ambiguity require the policy-defined checkpoint or a blocked result: never implement fixes or update the work item yourself, and never accept a missing, contradictory, or unverifiable result as success. Never rerun a completed stage solely because chat context was lost.

## Output

At checkpoints, report the completed phase, verified evidence, risks, and available policy-compliant decisions. At completion, report the pull request, branch, source issue, Jira context handoff comment ID, cleanup commit, and final verification state.
