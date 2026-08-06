# FIJI

FIJI is an IDE-native, contract-driven harness for AI-assisted story delivery.

APM 0.26.0 is the primary package installer. FIJI's bootstrap, validation, and read-only git helpers require only Bash 3.2-compatible shell, standard POSIX utilities, and git.

## Validate The Source

```sh
bash scripts/validate
```

## Install Into A Project

```sh
bash scripts/fiji-install --target /path/to/project
```

The source wrapper defaults to this local checkout. Shared consumers pass a pinned Git package reference:

```sh
bash scripts/fiji-install --target /path/to/project --package owner/fiji#v0.1.0
```

Frozen replay uses the consumer's committed `apm.lock.yaml` and always pins VS Code scope:

```sh
bash /path/to/project/.agents/skills/fiji-full-story-development/scripts/fiji-install \
	--target /path/to/project \
	--frozen
```

Installation deploys FIJI prompts and complete skills; configures official GitHub, Atlassian, and Figma MCP servers in project-local `.vscode/mcp.json`; prepares `_plans/fiji-work-items/`; validates ownership; and runs `apm audit --ci`. FIJI reads the consuming project's own `AGENTS.md` and applicable instructions for repository conventions instead of requiring a separate policy file. There are no FIJI-owned custom agent personas: the built-in general-purpose agent mode runs the orchestrator skill and spawns subagents per phase as needed.

The wrapper refuses to install while a legacy `_fiji/` fallback snapshot exists. Remove the fallback installation first so APM becomes the sole owner of deployed FIJI artifacts.

## Upgrade And Uninstall

When changing to a FIJI release with a different MCP set, use upgrade mode so the wrapper verifies actual `.vscode/mcp.json` convergence and repairs through uninstall/reinstall when APM's incremental reconciliation diverges:

```sh
bash scripts/fiji-install \
	--target /path/to/project \
	--package owner/fiji#v0.2.0 \
	--upgrade
```

Remove FIJI-managed package artifacts and ignore blocks while preserving project policy and work items:

```sh
bash scripts/fiji-uninstall --target /path/to/project --package owner/fiji#v0.2.0
```

## Run The Foundation Test

```sh
bash test/test-projection.sh
bash test/test-apm-install.sh
```

`test/test-projection.sh` covers the migration fallback. `test/test-apm-install.sh` covers the primary APM install, frozen replay, drift repair, project-policy preservation, MCP scope, audit, and uninstall.

FIJI skills are independently maintained. Conceptual or substantial BMAD influences are recorded per artifact in `_config/provenance.tsv`, with the applicable upstream notice retained under `LICENSES/`.

## License

FIJI is licensed under the [MIT License](LICENSE). Copied or substantially derived BMAD material also retains the upstream notice in [LICENSES/BMAD-METHOD-MIT.txt](LICENSES/BMAD-METHOD-MIT.txt).
