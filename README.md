# 🇫🇯🤖 FIJIₕ

> FIJIₕ is an agent-native, contract-driven harness that orchestrates AI-assisted story delivery from a Jira work item through implementation, quality review, and PR delivery, as checkpoint-gated stages run by a read-only orchestrator.

> [!NOTE]
> [APM](https://microsoft.github.io/apm/) 0.28.0 or later is the sole installer.
> FIJIₕ ships no custom installation scripts, so any APM-supported target can install it directly.

## How It Works

FIJIₕ runs the story lifecycle as five sequential stages, each ending at one checkpoint, plus two on-risk interrupts that can suspend the current stage without becoming stages of their own:

```mermaid
flowchart LR
    Preflight -->|automatic| Plan
    Plan -->|approval| Implementation
    Implementation -->|approval| QA[Local QA review]
    QA -->|approval| Auto[Automated review]
    Auto -->|approval| Remote[Remote reviews & handoff]
    Remote --> Done([Ready])

    Plan -. on risk .-> Reconcile[Source reconciliation]
    Implementation -. on risk .-> Reconcile
    Reconcile -. resumes .-> Plan

    Remote -. on risk .-> Remediate[Review remediation]
    Remediate -. resumes .-> Remote
```

The orchestrator itself verifies claimed evidence directly, immediately before each checkpoint, rather than delegating verification to a separate subagent. See [`references/lifecycle.md`](.apm/skills/fiji-orchestrate-development/references/lifecycle.md) for the full stage-by-stage contract.

## Install Into A Project

FIJIₕ phase agents validate their results with [`jq`](https://jqlang.org/), so it must be on the `PATH` wherever the agent runs commands.

```sh
cd /path/to/project
apm install panz3r/fijih#v0.1.0 --target vscode
```

Frozen replay uses the consumer's committed `apm.lock.yaml`:

```sh
apm install --frozen --target vscode
```

Installation deploys FIJIₕ's complete skill bundles and configures official GitHub, Atlassian, and Figma MCP servers in project-local `.vscode/mcp.json`. FIJIₕ ships no prompt or custom agent files: the built-in general-purpose agent mode runs the `fiji-orchestrate-development` skill and spawns subagents per phase as needed. FIJIₕ reads the consuming project's own `AGENTS.md` and applicable instructions for repository conventions instead of requiring a separate policy file.

## Usage

Once installed, invoke the orchestrator from your agent's chat with a Jira ID, local work-item ID, or work-item path:

```
/fiji-orchestrate-development PROJ-123
```

The orchestrator resolves the source, runs the current stage, and pauses at each checkpoint to present evidence and wait for your decision before continuing. At any point, ask `/fiji-help` to check the current lifecycle position and get a recommended next action without mutating anything. When a run completes or ends blocked, the orchestrator offers an optional wrap-up (`/fiji-retrospective`): save learnings for the project, to your agent's memory or the project's instructions, and file redacted feedback issues on this repository. Each item needs your approval first.

## Upgrade And Uninstall

```sh
apm install panz3r/fijih#v0.2.0 --target vscode
apm audit --ci
```

If `apm audit --ci` reports drift after an upgrade, repair with a frozen reinstall:

```sh
apm install --frozen --target vscode
```

Remove FIJIₕ:

```sh
apm uninstall panz3r/fijih#v0.2.0
```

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
apm install /path/to/fijih --target vscode
```

Run the foundation test:

```sh
bash test/test-apm-install.sh
```

`test/test-apm-install.sh` covers the primary APM install, frozen replay, drift repair, project-file preservation, MCP scope, audit, and uninstall.

Test the bundled git-evidence script against temporary repositories and worktrees:

```sh
bash test/test-verify-git-evidence.sh
```

The [Validate workflow](.github/workflows/validate.yml) runs `shellcheck`, `scripts/validate`, and every test above on each pull request and on pushes to `main`.

## License

FIJIₕ is licensed under the [MIT License](LICENSE).
