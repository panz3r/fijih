# Phase Contract Protocol

Every phase invocation must include:

- Work-item path and source identity.
- Current lifecycle state and accepted `from` states.
- Expected success and blocked transitions.
- Applicable project, workflow, and provider policy.
- Required inputs and prior evidence.
- The verified provider capability map produced by Preflight.
- Exact mutation systems and work-item sections owned by the phase.
- Required validations and retry budget.
- Required `fiji/phase-result/v1` output.

Every phase result must contain:

- `schema`, `phase`, `outcome`, `transition`, and concise `summary`.
- Changed files and commit SHAs.
- Validation names, outcomes, and useful failure details.
- Residual risks.
- A JSON-compatible `evidence` object for phase-specific gates, findings, provider IDs, dispositions, or adopted differences.
- One next recommended phase or `null`.
- Phase-specific durable IDs such as pull request or Jira comment ID under `evidence` when applicable.

## Orchestrator Verification

The orchestrator delegates provider-backed and durable claim checks to FIJI Evidence Verifier, then checks:

1. The owning FIJI agent performed the phase.
2. The starting state allowed the claimed transition.
3. Mutations stayed within the phase allowlist.
4. Required files, commits, provider IDs, comments, checks, and review state exist.
5. Required validation passed or is explicitly blocking.
6. Work-item evidence matches durable state.
7. Project checkpoint and risk-escalation policy are satisfied.
8. Every provider operation used by the phase was present in the Preflight capability map.

The verifier has named read-only provider operations only. If a configured provider does not expose an equivalent read capability, verification is unavailable and the transition blocks; FIJI never grants a generic mutating namespace to the verifier.

Invocation failure may be retried once with the error. A malformed result or failed verification is not automatically retried; it blocks or returns to the same owning phase for a targeted repair. Quality fix/re-review loops default to two rounds.
