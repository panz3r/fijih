# FIJIₕ

FIJIₕ is an agent-native, contract-driven harness that orchestrates AI-assisted story delivery from a Jira work item through implementation, quality review, and PR delivery, as checkpoint-gated stages run by a read-only orchestrator.

APM 0.28.0 or later is the sole installer. FIJIₕ ships no custom installation scripts, so any APM-supported target (not just VS Code/Copilot) can install it directly.

## Validate The Source

```sh
bash scripts/validate
```

## Install Into A Project

```sh
cd /path/to/project
apm install /path/to/fijih --target vscode
```

Shared consumers pass a pinned Git package reference instead of a local path:

```sh
apm install panz3r/fijih#v0.1.0 --target vscode
```

Frozen replay uses the consumer's committed `apm.lock.yaml`:

```sh
apm install --frozen --target vscode
```

Installation deploys FIJIₕ's complete skill bundles and configures official GitHub, Atlassian, and Figma MCP servers in project-local `.vscode/mcp.json`. FIJIₕ ships no prompt or custom agent files: the built-in general-purpose agent mode runs the `fiji-orchestrate-development` skill and spawns subagents per phase as needed. FIJIₕ reads the consuming project's own `AGENTS.md` and applicable instructions for repository conventions instead of requiring a separate policy file.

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

## Run The Foundation Test

```sh
bash test/test-apm-install.sh
```

`test/test-apm-install.sh` covers the primary APM install, frozen replay, drift repair, project-file preservation, MCP scope, audit, and uninstall.

## License

FIJIₕ is licensed under the [MIT License](LICENSE).
