---
name: fiji-diagnostic
description: Diagnoses a FIJIₕ APM install against its lockfile, deployed skills, project MCP servers, and work-item storage. Use when FIJIₕ seems broken after install or upgrade, audit reports drift, or MCP servers are missing.
---
# FIJIₕ Diagnostic

Diagnose the FIJIₕ install in the current project. Stay read-only and leave every install or repair command for the user to run. For lifecycle position and the next workflow action, use `fiji-help`.

FIJIₕ takes repository conventions from the project's `AGENTS.md` and applicable instructions and needs no separate policy file. Commands and the MCP location below assume `--target vscode` (`.vscode/mcp.json`); for another target, substitute its target flag and its project MCP configuration file, and mark the MCP check inferred when you cannot identify that file.

## Checks

Read `apm.lock.yaml` first. When it is absent, report FIJIₕ as not installed (`apm install panz3r/fijih#<version> --target vscode`) and stop.

| Check | Location | Pass condition |
|---|---|---|
| Package identity | `apm.lock.yaml`, `apm.yml` | The lock records the FIJIₕ package (`panz3r/fijih`, or a local path for a checkout install) and `apm.yml` declares the same dependency and version. |
| Managed artifacts | `.agents/skills/fiji-*/` | Each FIJIₕ skill path the lock lists exists and contains `SKILL.md`; when the lock lists no deployed paths, the result is `unknown`. Only `apm audit --ci` output proves the contents match the lock. |
| MCP ownership | The target's project MCP configuration file (`.vscode/mcp.json` for vscode), `apm.lock.yaml` | Every MCP server the lock records for FIJIₕ (current releases: `io.github.github/github-mcp-server`, `com.atlassian/atlassian-mcp-server`, `com.figma.mcp/mcp`) appears in that file. FIJIₕ writes no user-level MCP configuration, so servers configured only at user level are outside its ownership. |
| Work items | `_plans/fiji-work-items/` | Each work-item file's frontmatter has `schema: fiji/work-item/v1`. An absent directory means no work items yet. |

Classify the evidence behind each status as observed (read directly from a file or from audit output the user supplied), inferred (derived from indirect evidence), or unknown. Without audit output, managed-artifact integrity is unknown: ask the user to run `apm audit --ci` and share the output.

## Blocking Mismatches

| Mismatch | Narrowest command |
|---|---|
| Lock and `apm.yml` disagree on FIJIₕ | `apm install --target vscode` (re-resolves the lock from `apm.yml`) |
| A locked FIJIₕ skill or MCP entry is missing from its location | `apm install --frozen --target vscode` |
| Supplied audit output reports drift | `apm install --frozen --target vscode`, then `apm audit --ci` |
| A work item's `schema` is not `fiji/work-item/v1` | `/fiji-help <work-item ID>` |

## Output

For each check: status (`pass`, `mismatch`, or `unknown`), evidence class, and the file or output it rests on. Then list each blocking mismatch with its command, and any evidence you need from the user.
