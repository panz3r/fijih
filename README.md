# 🇫🇯🤖 FIJIₕ

> FIJIₕ is an agent-native, contract-driven harness that orchestrates AI-assisted story delivery from a Jira work item through implementation, quality review, and PR delivery, as checkpoint-gated stages run by a read-only orchestrator.

> [!NOTE]
> [APM](https://microsoft.github.io/apm/) 0.28.0 or later is the sole installer.
> FIJIₕ ships no custom installation scripts, so any APM-supported target can install it directly.

## Quick Start

1. Install [APM](https://microsoft.github.io/apm/) 0.28.0 or later and [`jq`](https://jqlang.org/).
2. In your project, run `apm install panz3r/fijih#v0.9.0` (add `--target <target>` to pick a runtime; see [Install Into A Project](#install-into-a-project)).
3. In your agent, run `/fiji-setup-project`: it checks Jira, GitHub, and the other things a run needs, and writes the project conventions FIJIₕ reads into `AGENTS.md` once you approve them.
4. If setup reports `restart needed` for an MCP server it configured, restart your agent so its tools load.
5. Run `/fiji-orchestrate-development PROJ-123` with a Jira issue key, and answer each checkpoint.

## How It Works

FIJIₕ runs the story lifecycle as five sequential stages, each ending at one checkpoint, plus two on-risk interrupts that can suspend the current stage without becoming stages of their own:

```mermaid
flowchart LR
    Preflight -->|automatic| Plan
    Plan -->|approval| Implementation
    Implementation -->|approval on risk| QA[Local QA review]
    QA -->|approval, automatic with Publish| Auto[Automated review]
    Auto -->|approval, automatic with Notify| Remote[Remote reviews & handoff]
    Remote --> Done([Ready])
    Done -. optional .-> Retro[Wrap-up: learnings & feedback]

    Plan -. on risk .-> Reconcile[Source reconciliation]
    Implementation -. on risk .-> Reconcile
    Reconcile -. resumes the suspended stage .-> Plan
    Reconcile -.-> Implementation

    Remote -. on risk .-> Remediate[Review remediation]
    Remediate -. resumes .-> Remote
```

The orchestrator itself verifies claimed evidence directly before presenting a checkpoint, rather than delegating verification to a separate subagent. Local QA review is the one checkpoint it does not verify, because the quality review is already an independent check. Verification runs again whenever the branch tip or the presented result has changed. When Implementation finishes with every validation passed, no question for you (a planned check it could not run counts as one), no scope change, and nothing failing verification, FIJIₕ approves the Implementation checkpoint itself and goes straight to Local QA review, whose checkpoint then also shows the implementation summary; set `implementation-approval` as required in `AGENTS.md` to keep the stop. At `plan-approval` you can also grant **Publish**: when Local QA then passes with a clean gate and no findings, review risks, or questions, FIJIₕ skips the `local-qa-review` stop, pushes the branch, opens the draft pull request, and requests the Copilot review, and the next stop shows what it would have. You can also grant **Notify**: when Copilot's review needed no change and every required check passes, FIJIₕ skips the `ready-for-review` stop, marks the pull request ready, and requests the reviewers shown at `plan-approval`. Each is a separate choice; a plain approval grants neither, and a consent ends with the session, a scope, base, or remote change, or when you withdraw it; Notify also stops when the reviewers differ from those shown at `plan-approval`; set either checkpoint as required in `AGENTS.md` to keep its stop always.

Every phase records its result in the work item under `_plans/fiji-work-items/`: the current phase, the last transition it completed, and the checkpoint waiting for you. You can stop at any point and run the same command again. The orchestrator resumes from that recorded state, not from the chat history. An approval answers the checkpoint you gave it at, so a later checkpoint asks again. The exception is a conditional approval that names exactly what to do first ("fix X, then approve"): once the rework does exactly that and nothing else, it also approves, in the same session, the checkpoints that rework reaches before returning to the one you approved. A new session always asks again.

A change to the Jira issue during Plan or Implementation suspends the run into source reconciliation. From Local QA review on, a Jira change stops nothing: the next checkpoint shows the changed fields and asks, for each, whether to adopt it now, keep it as a follow-up that the Jira handoff comment lists, or leave it out. Wording-only changes are adopted without asking.

See [`references/lifecycle.md`](.apm/skills/fiji-orchestrate-development/references/lifecycle.md) for the full stage-by-stage contract.

## Install Into A Project

FIJIₕ phase agents validate their results with [`jq`](https://jqlang.org/), so it must be on the `PATH` wherever the agent runs commands.

```sh
cd /path/to/project
apm install panz3r/fijih#v0.9.0
```

APM deploys to the targets your `apm.yml` lists under `targets:`, or to the ones it detects in the project. Pass `--target <target>` to choose one, for example `claude`, `copilot`, or `codex`. Pick a target that configures MCP servers: a skills-only target such as `agent-skills` deploys the skills but no MCP configuration, so you would set up the servers below in your runtime yourself.

Frozen replay uses the consumer's committed `apm.lock.yaml`:

```sh
apm install --frozen
```

Installation deploys FIJIₕ's complete skill bundles and configures the official GitHub, Atlassian, and Figma MCP servers in each target's MCP configuration: the project-level file for most runtimes, or the user-level file for a runtime that has only one, such as Hermes. FIJIₕ ships no prompt or custom agent files: your agent runs the `fiji-orchestrate-development` skill and starts a subagent for each phase, so the runtime must support skills and subagents. FIJIₕ reads the consuming project's own `AGENTS.md` and applicable instructions for repository conventions instead of requiring a separate policy file.

### What a run needs

Preflight checks these before anything changes, and blocks only the phases that depend on a missing one:

- Jira, through the Atlassian MCP server.
- GitHub, including the Copilot code review tool and a tool that resolves review threads, through the GitHub MCP server (or the `gh` CLI when your instructions allow it).
- Figma, only when the Jira issue links a design.
- A git remote the work-item branch can be pushed to.
- `jq` on the `PATH`.

### What FIJIₕ takes from your project

Put these in `AGENTS.md` or the instructions it points to:

- Branch naming, commit rules, and test, lint, and type-check commands.
- The change intent each branch needs, such as a changeset or release note.
- Who reviews pull requests: the owning team and its QA Engineer (for example in a `TEAMS.md`). `plan-approval` previews who will be asked to review and the approval rule, so a missing mapping shows before any local work; Ready-for-review blocks when these cannot be resolved.
- Optionally, the approvals a pull request needs, such as one from the QA Engineer and one from a developer. Without a rule, FIJIₕ waits for every requested reviewer before the Jira handoff.
- Optionally, the labels a pull request needs and how to choose them. Without a rule, FIJIₕ adds none.
- Optionally, the pull request title rule. Without one, FIJIₕ uses `[<KEY>] <Jira issue summary>`, and the change intent always uses the same text.
- Optionally, the Jira status to use when work starts. Without one, FIJIₕ picks the available status that best matches work starting.

`/fiji-setup-project` fills these in for you: it infers each one from the repository (branches, commits, CI workflows, CODEOWNERS, recent pull requests), lists the defaults FIJIₕ will use, asks only about what blocks a run, and writes the additions you approve.

## Usage

Before a run, `/fiji-prepare-jira-issue` can write a new Jira story, task, or bug, or refine, split, or readiness-check an existing one. It learns the format from the project's own issues, checks each one against what Plan needs, and writes to Jira only the text you approve:

```
/fiji-prepare-jira-issue refine PROJ-123 to match the project's recent stories
```

Once installed, invoke the orchestrator from your agent's chat with a Jira ID, local work-item ID, or work-item path:

```
/fiji-orchestrate-development PROJ-123
```

The orchestrator resolves the source, runs the current stage, and pauses at each checkpoint to present a decision card (what approving authorizes, what happens next, what changed, open questions, and options) and wait for your decision before continuing. At any point, ask `/fiji-help` to check the current lifecycle position and get a recommended next action without mutating anything. When a run completes or ends blocked, the orchestrator offers an optional wrap-up (`/fiji-retrospective`): save learnings for the project, to your agent's memory or the project's instructions, and file redacted feedback issues on this repository. Each item needs your approval first.

### Model routing

FIJIₕ can run each phase on the cheapest model expected to do it well. It reasons in three tiers, `light`, `standard`, and `deep`, and never names a model itself. An `AI-MODELS.md` file at your project root maps each tier to a model, with one column per runtime:

```markdown
# AI models

## Tiers

| Tier | claude | copilot | default |
|---|---|---|---|
| light | <model>/<effort> | - | - |
| standard | <model>/<effort> | - | - |
| deep | <model>/<effort> | - | - |

## Skills

FIJIₕ routing: shadow
```

Planning runs at `deep` and source reconciliation at `standard`. Finalize and the procedural delivery subphases (push and pull request, ready-for-review, posting the approved Jira comment, cleanup) run at `light`. Drafting the Jira handoff comment and the post-cleanup reverification weigh evidence, so they run at `standard`. The other phases run on your session's model. A `| Skill | Tier |` table under `## Skills` raises any FIJIₕ skill to a higher tier, and an optional `critic` row under `## Tiers` sets the model for the local quality review. A failed phase is retried once, one tier higher. The file uses a generic format, so other tools can read the same tables; FIJIₕ ignores sections it does not know.

FIJIₕ reads the file whether or not git tracks it, so you can keep it out of version control (for example in `.git/info/exclude`) while you try routing. A run started in a linked git worktree reads the main checkout's copy when the worktree has none. Without the file, every phase runs on your session's model. Routing also needs a runtime that lets a subagent run on a chosen model. When the runtime does not, Preflight reports routing as unavailable and every phase runs on the session's model; it never blocks a run. The first checkpoint of each run opens with a Preflight line that includes the routing status: the model each tier runs on, or why routing is off or unavailable. Each phase dispatch then names the model it runs on. `/fiji-setup-project` proposes the file from the models your runtime accepts. On a runtime that pins models only through agent files, it offers to create one project-owned agent file per tier and creates them only if you accept. The full rules are in [`references/model-routing.md`](.apm/skills/fiji-orchestrate-development/references/model-routing.md).

While model routing is on, `plan-approval` also shows the work item's effort class (`light`, `standard`, or `deep`), scored from its tasks, criteria, CI-measured criteria, operational requirements, testing work, Figma design, Plan's open risks (not the questions you answer at plan approval), and Plan's own estimate. Say `class light`, `class standard`, or `class deep` to correct it. Implementation records it in the work item's `routing` block and a `Routed: implementation` Change Log line. For now the class only collects calibration data and changes no model.

`FIJIₕ routing: shadow`, which `/fiji-setup-project` proposes and a file without the line reads as, records the class for calibration while each phase still runs on its tier as above; in this version the class changes no model, in `shadow` or `active`. After a run, `/fiji-retrospective` shows a routing review: the class, who set it (`rubric`, `plan`, or `user`, so a correction you made is visible), the score and its signals, each Local QA gate in order, and the re-entries with their reasons. One line says whether the class looks right in hindsight. A `light` item that failed a gate is a likely under-estimate, and a `deep` item that passed its first review and needed no fix round may be an over-estimate. For either, the retrospective offers a redacted comment with those numbers on the `Effort class calibration` issue in panz3r/fijih, which is how the rubric gets tuned. `/fiji-help` shows the recorded class and the Implementation binding for a work item in progress.

## Upgrade And Uninstall

`/fiji-setup-project` can run an upgrade for you: it moves `apm.yml` to the latest release (or the version you name), reinstalls and audits, and reviews the changelog since your installed version for anything to change on the project side. Ask it what a newer version changes to get that review without installing.

To upgrade, change FIJIₕ's version in `apm.yml` (for example `panz3r/fijih#vX.Y.Z`), then reinstall and audit:

```sh
apm install
apm audit --ci
```

If `apm audit --ci` reports drift after an upgrade, repair with a frozen reinstall:

```sh
apm install --frozen
```

Remove FIJIₕ:

```sh
apm uninstall panz3r/fijih
```

See [CHANGELOG.md](CHANGELOG.md) for what each release changes.

## Local Development

The repository pins its APM version in [`.tool-versions`](.tool-versions). With [asdf](https://asdf-vm.com/), install it the same way CI does:

```sh
asdf plugin add apm https://github.com/edwinhern/asdf-apm.git
asdf install
```

Validate the source before installing a local checkout (requires `jq`):

```sh
bash scripts/validate
```

Install a local checkout into a project — for testing changes before they're tagged and published:

```sh
cd /path/to/project
apm install /path/to/fijih
```

Run the foundation test:

```sh
bash test/test-apm-install.sh
```

`test/test-apm-install.sh` covers the primary APM install, frozen replay, drift repair, project-file preservation, MCP scope, audit, and uninstall.

Check that MCP server configuration converges across FIJIₕ upgrades:

```sh
bash test/test-apm-mcp-upgrade.sh
```

Test the bundled git-evidence script against temporary repositories and worktrees:

```sh
bash test/test-verify-git-evidence.sh
```

The [Validate workflow](.github/workflows/validate.yml) runs `shellcheck`, `scripts/validate`, and every test above on each pull request and on pushes to `main`.

## Contributing

The easiest way to help is to report what went wrong in a real run. When a run completes, or ends blocked in a way you cannot fix in the session, the orchestrator offers the wrap-up (`/fiji-retrospective`). Accept the FIJIₕ feedback question, and it drafts one issue per problem for this repository. Each draft names the FIJIₕ version, the skill, and the rule involved. It is redacted so nothing from your project leaves it: no code, paths, ticket or pull-request content, or names. It checks for an existing issue first, and it files only the drafts you approve. You can also open an issue by hand the same way.

To change FIJIₕ itself, read [AGENTS.md](AGENTS.md) first. It explains what ships through APM, why each phase skill must stand on its own, and which rules `scripts/validate` protects. Run the checks from [Local Development](#local-development) before each commit, and use [Conventional Commits](https://www.conventionalcommits.org/).

## License

FIJIₕ is licensed under the [MIT License](LICENSE).
