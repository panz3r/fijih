# FIJIₕ Skill Review

The current quality status of every skill in the bundle, as reviewed at commit `7769931`; later commits only add `--name-status` to the retrospective's `git log` and add `validate` pins (version 0.2.0-dev). `fiji-setup-project` was added later and reviewed at commit `92f93db` (version 0.3.0-dev). Each skill was graded by a separate `rashomon:skill-reviewer` agent against the editing principles and the project rules in [AGENTS.md](AGENTS.md).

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

## Scores

| Skill | Grade | Principles | Open findings |
|---|:---:|:---:|:---:|
| `fiji-orchestrate-development` | **A** | 10/10 | 0 |
| `fiji-draft-work-item` | **A** | 10/10 | 0 |
| `fiji-reconcile-source` | **A** | 10/10 | 0 |
| `fiji-implement-work-item` | **A** | 10/10 | 0 |
| `fiji-quality-review` | **A** | 10/10 | 0 |
| `fiji-finalize-work-item` | **A** | 10/10 | 0 |
| `fiji-deliver-change` | **A** | 10/10 | 0 |
| `fiji-address-pr-review` | **A** | 10/10 | 0 |
| `fiji-retrospective` | **A** | 10/10 | 0 |
| `fiji-help` | **A** | 10/10 | 0 |
| `fiji-diagnostic` | **A** | 10/10 | 0 |
| `fiji-setup-project` | **A** | 10/10 | 0 |

The key rules behind each grade, including every rule a review fix added or restored, are pinned by `grep -F` assertions in [scripts/validate](scripts/validate), so removing one fails CI.

## Per-skill results

### fiji-orchestrate-development: A

- **Observable verification.** Checkpoint Verification checks only what the orchestrator can observe:
  - the result's changed files and commits against the sections and systems the phase owns;
  - its reported IDs and writes against Jira Mutations by Phase and the Preflight tool availability;
  - the validation status;
  - the checkpoint policy.
- **Resumes after lost context.** When no phase result from this session backs a pending checkpoint, the claims checked are the work item's recorded state.
- **Read-only terminal access.** The allowlist rules out `--output` and any other file-writing option on every listed git command.
- **Each rule stated once.** The scope-change definition lives in `lifecycle.md`, the checkpoint exceptions in `resume.md`, and the routing definitions under `lifecycle.md` Definitions. The Result Transitions table matches the phase skills' behavior, and Ready-for-review verification only requires the title to match a change-intent summary when the project has one.
- *Optional notes:*
  - After a lost-context resume, the claimed head is the commit that last set `lifecycle.checkpoint`. A later commit that leaves the checkpoint alone therefore fails `--expect-head`. That is safe, but it may cost an extra repair round.
  - Step 7 repeats the file-or-stdin validation detail from `phase-contract.md`.
  - When a project has no change-intent convention, Ready-for-review checks only that the title carries the Jira key, not its release text.

### fiji-draft-work-item: A

- **Defined repairs.** A checkpoint-verification repair fixes what the contradicted evidence names, and blocks when no fix reaches it. Its CI-only criteria are gated like those of a new plan, and it updates Operational Requirements when it changes whether delivery needs configuration outside the repository.
- **Entry rule.** The skill commits only on `artifacts.branch`, starts from a clean worktree, and reuses the branch of an earlier blocked run.
- **No half-finished plans.** A block discards the partial draft, so a resumed run can never present an incomplete plan for approval.
- **Gate order and fallbacks.** The CI-only gate runs before criteria are drafted, and an unread Figma design is recorded as a risk.
- *Optional note:* step 1 and the Inputs bullet are long, multi-clause sentences.

### fiji-reconcile-source: A

- **Defined difference classes.** Editorial, additive, scope-removing and conflicting are each defined, and an ambiguous difference counts as conflicting. A Jira change to what a criterion requires therefore always reaches the user.
- **Accepted risks.** The risks the user accepts are the `Reconciliation risk:` entries the user saw. A new risk found during an approved adoption escalates again.
- **No loop.** The approval check runs right after the Jira fetch, so a moved revision is handled as an unapproved run instead of looping.

### fiji-implement-work-item: A

- **Rework becomes tasks.** Every invocation records its work as tasks: blocking quality findings, unmet criteria and `ci-unmet` criteria all become tasks, while minor findings stay optional. A resumed run therefore picks up exactly what is left.
- **Explicit classification.** Each invocation is first classified as a re-entry, a targeted repair or a first run. A verification repair quotes the contradicted evidence.
- **Jira fallback.** A missing or failed Jira work-started transition is recorded as a risk.

### fiji-quality-review: A

- **Named sources for `fail`.** A `fail` gate comes from an unmet criterion, a validation that the Testing Strategy or the project's instructions require, or a blocking finding.
- **`unverified` entries.** An `unverified` Operational Requirements entry is residual risk and gives the gate `concerns`.
- **Suspected issues.** An issue that cannot be reproduced is recorded under `risks` together with what would confirm it.
- **Residual risks persist.** Residual risks are written to the Quality Gate section, so Finalize still has them after a resume with lost context.

### fiji-finalize-work-item: A

- **Defined evidence.** A task's evidence is its Implementation Record entry plus a commit, or, for a manual check, the user's reported passing result quoted in that entry, where Implementation records it. A criterion's evidence is its Validation Evidence line.
- **Read-only risk gathering.** Risks and follow-ups are gathered for the result from named sources, and nothing is written to the work item.

### fiji-deliver-change: A

- **Exact write list.** The skill lists exactly what it writes, including the stacked-PR base fast-forward, and names the owner of everything else.
- **One CI decision table.** Delivery's CI outcome is decided by a first-match table, so a `ci-unmet` result takes precedence.
- **No unrequested artifacts.** The skill creates no change-intent file when the project names no such convention.
- *Optional notes:*
  - The stale-draft rewrite in Record could say "with no `Approved:` entry".
  - The pointer line in Phase Result adds no decision.

### fiji-address-pr-review: A

- **Out-of-scope findings.** A valid finding whose fix needs out-of-scope work is `clarification-required`, so the user decides whether to widen scope.
- **CI rules in one place.** The CI evidence rules live in their own section, and the result for CI-verified criteria is returned only after its work-item write is committed.
- **Bounded wait.** The wait for a Copilot re-review has a stop condition, and a resumed pass still waits for a re-review an earlier pass left pending.

### fiji-retrospective: A

- **Explicit gates.** Consent, write scope, redaction and deduplication are each gated, and filing in public requires the user's approval.
- **Finds past runs.** Started in a new session, the skill can find a run whose work item cleanup deleted.
- **Duplicate check.** When the session cannot search existing issues, the skill asks the user to check for duplicates.

### fiji-help: A

- **Read-only scope.** The skill uses only the orchestrator's read-only command allowlist, which it links to rather than copies.
- **Missing prerequisites.** A missing tool or missing push access counts as a missing prerequisite, as defined by Capability Preflight.
- **Restorable work items.** A work item that cleanup did not remove is reported as one the orchestrator will restore, not as a fresh start.

### fiji-diagnostic: A

- **Status and evidence kept apart.** The status (`pass`, `mismatch` or `unknown`) is reported separately from the evidence class.
- **Per-runtime MCP ownership.** MCP ownership is reported per runtime and comes from the lock's `mcp_config_provenance`. When a server is shared, the value can be a list.
- **Fallback for unidentified files.** When a runtime's configuration file cannot be identified, the skill uses that runtime's documented default file, or reports `unknown` if there is none.
- **When to pass `--target`.** The skill states an observable condition for adding `--target`.

### fiji-setup-project: A

- **The request decides the mode.** The repository state only picks the path within it. A readiness question or upgrade preview in a repository without FIJIₕ reports `not installed`, runs no APM command, and offers the install.
- **Prerequisite before change.** `apm --version` is checked in every mode before the first APM command; when APM is missing or too old, no APM command runs and the environment and convention checks continue.
- **Minimal user effort.** Each convention is stated, inferred (sampled from 20 branches and commits and 10 merged pull requests, more than half agreeing), default, or gap. Only blocking gaps and conflicting sources become questions, and an answer that changes the proposal is shown again before anything is written.
- **Tight write boundary.** APM-managed files change only through APM commands, nothing is committed, and GitHub and Jira settings are only read.
- **Reliable changelog and attribution.** The installed changelog is matched to the lock through `.apm-pin`, with fallbacks that end in an explicit "unavailable". Status and content hashes taken before and after each APM command separate its changes from the user's.
- *Optional notes:*
  - Upgrade Review adds items to the environment and convention checks that run before it.
  - Change attribution does not see gitignored deploy directories or user-level MCP files such as Hermes's `~/.hermes/config.yaml`.
  - The description is about 430 characters, against a 200-character target.
  - Step 2 is one long sentence; the not-installed fallback could be split out.
