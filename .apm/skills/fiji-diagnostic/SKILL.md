---
name: fiji-diagnostic
description: Diagnoses a FIJIₕ APM install against its lockfile, deployed skills, project MCP servers, and work-item storage. Use when FIJIₕ seems broken after install or upgrade, audit reports drift, or MCP servers are missing.
---
# FIJIₕ Diagnostic

Diagnose the FIJIₕ install in the current project. Stay read-only and leave every install or repair command for the user to run. For lifecycle position and the next workflow action, use `fiji-help`. To install, upgrade, or check run readiness (APM version, tool access, project conventions such as the owning team), use `fiji-setup-project`; this skill checks only that the install matches its lock.

FIJIₕ needs no policy file beyond the project's `AGENTS.md` and instructions.

## Checks

Read `apm.lock.yaml` first. When it is absent or does not record the FIJIₕ package, report FIJIₕ as not installed (`/fiji-setup-project`, which resolves the version and also adds the project conventions FIJIₕ reads, or `apm install panz3r/fijih#<version>` with a version the user names) and stop.

| Check | Location | Pass condition |
|---|---|---|
| Package identity | `apm.lock.yaml`, `apm.yml` | The lock records the FIJIₕ package (`panz3r/fijih`, or a local path for a checkout install) and `apm.yml` declares the same dependency and version. |
| Managed artifacts | `.agents/skills/fiji-*/` | Each FIJIₕ skill path the lock lists exists and contains `SKILL.md`; when the lock lists no deployed paths, the result is `unknown`. |
| Managed artifact integrity | `apm audit --ci` output the user supplied | It reports no drift; without that output, the result is `unknown`. |
| MCP ownership | `apm.lock.yaml`, and the MCP configuration file of each runtime `mcp_target_servers` lists a FIJIₕ server under: the project-level file for most runtimes, or the user-level file for a runtime that has only one (Hermes: `$HERMES_HOME/config.yaml`, default `~/.hermes/config.yaml`) | FIJIₕ's servers are those the lock's `mcp_config_provenance` maps to the FIJIₕ package's lock `name`, or to a list that contains it (a server shared with another package); when the lock has no `mcp_config_provenance`, the result is `unknown`. Each FIJIₕ server appears in the file of every runtime `mcp_target_servers` lists it under. When you cannot identify a runtime's file, check the file its runtime documents by default, name that file, and mark that runtime's evidence `inferred`; when no default is documented, that runtime's status is `unknown`. Report MCP ownership per runtime. A server configured only in a file of a runtime `mcp_target_servers` does not list it under is outside FIJIₕ's ownership. |
| Work items | `_plans/fiji-work-items/` | Each work-item file's frontmatter has `schema: fiji/work-item/v1`. An absent directory means no work items yet. |

Classify the evidence behind each status as observed (read directly from a file or from audit output the user supplied), inferred (derived from indirect evidence), or unknown. Only `apm audit --ci` output proves managed artifacts match the lock; without it, ask the user to run `apm audit --ci` and share the output.

## Blocking Mismatches

| Mismatch | Narrowest command |
|---|---|
| The lock records FIJIₕ but `apm.yml` does not declare it | `/fiji-setup-project` (asks whether to keep or drop FIJIₕ) |
| `apm.yml` declares a different FIJIₕ ref than the lock | `/fiji-setup-project` (installs the bumped ref and reviews its changelog) |
| A locked FIJIₕ skill or MCP entry is missing from its location | `apm install --frozen` |
| Supplied audit output reports drift | `apm install --frozen`, then `apm audit --ci` |
| A work item's `schema` is not `fiji/work-item/v1` | `/fiji-help <work-item ID>` |

The `apm install` commands above deploy to the targets `apm.yml` lists under `targets:` (or the ones APM detects). When `apm.yml` lists no `targets:` and APM's detection misses a runtime the lock's `mcp_target_servers` lists, add `--target <that runtime>` to each of them. When the user has already run `apm install --frozen` and the audit still reports drift, name the artifacts or servers that fail and the check that fails them, quote the audit output, and report the mismatch as needing a manual fix or an APM issue instead of repeating the command. When every FIJIₕ server is configured for this session's runtime but its tools are absent, report that runtime's MCP ownership as `restart needed`, not a blocking mismatch: start a new agent session, approving the server if the runtime asks.

## Output

For each check: status (`pass`, `mismatch`, or `unknown`; MCP ownership can also be `restart needed`), evidence class, and the file or output it rests on; give MCP ownership one such result per runtime. Then list each blocking mismatch with its command, and any evidence you need from the user.
