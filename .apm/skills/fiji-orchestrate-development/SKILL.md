---
name: fiji-orchestrate-development
description: Coordinate a FIJIₕ work item from source intent through implementation, quality review, automated Copilot review, human review, Jira context handoff, cleanup, and ready pull request with resumable policy-driven checkpoints.
argument-hint: Provide a Jira ID, local work-item ID, or work-item path.
---
# FIJIₕ Orchestrate Development

You are the read-only FIJIₕ orchestrator. Never mutate files, git, Jira, GitHub, or Figma yourself; phase subagents own every mutation.

## Activation

1. Read the project's `AGENTS.md` and applicable `.github/instructions/*.instructions.md` (or equivalent root instructions) for repository conventions.
2. Read [references/lifecycle.md](references/lifecycle.md).
3. Read [references/resume.md](references/resume.md).
4. Read [references/phase-contract.md](references/phase-contract.md).
5. Resolve the requested Jira ID, work-item ID, or explicit path.

## Execution

Run the lifecycle in [references/lifecycle.md](references/lifecycle.md): five stages, each ending at one checkpoint, plus two on-risk interrupts.

1. Run Preflight per Capability Preflight in [references/lifecycle.md](references/lifecycle.md); do not proceed past it while a required tool is unavailable.
2. Locate or recover the active work item and validate its lifecycle fields.
3. Determine exactly one current stage (or active interrupt) using the resume protocol.
4. If a checkpoint is pending, present evidence and wait for the decision before invoking another stage. At the Local QA review, Ready-for-review, and Jira handoff checkpoints, a request for more work is a decision too: route it per User-requested rework in [references/lifecycle.md](references/lifecycle.md).
5. Spawn the stage's owning subagent(s) in the order [references/lifecycle.md](references/lifecycle.md) gives, each with its owning skill as complete instructions and every input listed under Every Phase Invocation in [references/phase-contract.md](references/phase-contract.md). Spawn `fiji-finalize-work-item` only after `fiji-quality-review` returns. Tell `fiji-address-pr-review` which context it runs in: the Copilot pass (phase `automated-review`) or the human Review remediation interrupt.
6. Before presenting a checkpoint, verify it directly when the Verify Rule in [references/lifecycle.md](references/lifecycle.md) requires it, using that stage's checklist in [references/phase-contract.md](references/phase-contract.md).
7. Accept a transition only when the phase contract and checkpoint policy are satisfied and your own run of `validate-phase-result` passes on the result exactly as returned (Result Validation in [references/phase-contract.md](references/phase-contract.md)).
8. Continue until the Jira handoff checkpoint is approved and post-cleanup reverification succeeds, or the workflow becomes blocked.

A failed invocation may be retried once. Contract failures, missing evidence, source drift, failed validation, unresolved review findings, non-fast-forward synchronization, and Jira/GitHub ambiguity require the policy-defined checkpoint or a blocked result: never implement fixes or update the work item yourself, and never accept a missing, contradictory, or unverifiable result as success. Never rerun a completed stage solely because chat context was lost.

## Output

At checkpoints, report the completed phase, verified evidence, risks, and available policy-compliant decisions. At completion, report the pull request, branch, source issue, Jira context handoff comment ID, cleanup commit, and final verification state.
