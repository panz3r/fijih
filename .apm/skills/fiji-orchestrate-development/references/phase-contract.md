# Phase Contract Protocol

Every phase invocation must include:

- The phase's owning skill, given to the spawned subagent as its complete instructions.
- Work-item path and source identity.
- Current lifecycle state and accepted `from` states.
- Expected success and blocked transitions.
- Applicable `AGENTS.md`/project instructions and the phase's default checkpoint.
- Required inputs and prior evidence.
- The verified Jira/GitHub/Figma tool availability produced by Preflight.
- Exact mutation systems and work-item sections owned by the phase.
- Required validations and retry budget.
- Required `fiji/phase-result/v1` output.

Every phase result must contain:

- `schema`, `phase`, `outcome`, `transition`, and concise `summary`.
- Changed files and commit SHAs.
- Validation names, outcomes, and useful failure details.
- Residual risks.
- A JSON-compatible `evidence` object for phase-specific gates, findings, Jira/GitHub IDs, dispositions, or adopted differences.
- One next recommended phase or `null`.
- Phase-specific durable IDs such as pull request or Jira comment ID under `evidence` when applicable.

## Orchestrator Verification

The orchestrator delegates Jira- and GitHub-backed claim checks to a subagent running `fiji-verify-evidence` at most once per stage, immediately before that stage's checkpoint is presented to the user — never after every phase or subphase within a stage, and never before an `automatic` transition. The one explicit exception is the Local QA review checkpoint: `fiji-quality-review` already performs an independent adversarial review, so no verify call precedes it. An `on-risk` interrupt (Source reconciliation, Review remediation) only gets a verify pass if risk escalation converts its checkpoint to `required`; it never gets one for a checkpoint that resolves without escalating. When verify does run, the orchestrator checks:

1. A subagent running the phase's owning skill performed the phase.
2. The starting state allowed the claimed transition.
3. Mutations stayed within the phase's described scope.
4. Required files, commits, Jira/GitHub IDs, comments, checks, and review state exist.
5. Required validation passed or is explicitly blocking.
6. Work-item evidence matches durable state.
7. Project checkpoint and risk-escalation policy are satisfied.
8. Every Jira/GitHub/Figma tool used by the phase was present in the Preflight tool-availability evidence.

The verifier only performs read-only Jira and GitHub operations. If a required read capability is unavailable, verification is unavailable and the transition blocks; FIJI never grants a generic mutating namespace to the verifier.

Invocation failure may be retried once with the error. A malformed result or failed verification is not automatically retried; it blocks or returns to the same owning phase for a targeted repair. Quality fix/re-review loops default to two rounds.
