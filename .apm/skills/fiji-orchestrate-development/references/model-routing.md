# Model Routing

Model routing runs each phase subagent on the cheapest model expected to meet that phase's quality bar. FIJIₕ reasons in three tiers and never names a model; the project maps the tiers to the models each runtime offers in `AI-MODELS.md` at the project root. Without that file, routing is `off` and every phase subagent runs on the session's model, as it always has.

## AI-MODELS.md

Read the `AI-MODELS.md` that `find-ai-models` printed in Capability Preflight ([lifecycle.md](lifecycle.md)) directly, whether or not git tracks it and whether or not any instructions file links to it: a team may keep it untracked while it tries routing. Its format is shared with other tools, so read only the sections below and ignore any other:

```markdown
# AI models

## Tiers

| Tier | claude | copilot | codex | default |
|---|---|---|---|---|
| light | <model>/<effort> | - | <agent> | - |
| standard | <model>/<effort> | - | <agent> | - |
| deep | <model>/<effort> | - | <agent> | - |
| critic | - | - | - | - |

## Skills

FIJIₕ routing: shadow

| Skill | Tier |
|---|---|
| fiji-deliver-change | standard |
```

- **Tiers** has one row per tier and one column per runtime, named by its APM target (`claude`, `copilot`, `codex`, and so on), plus an optional `default` column. Rows and columns may be left out.
- A cell is `<model>/<effort>`, `<model>` alone, or the name of a project-owned agent that pins a model: whatever the runtime's subagent mechanism accepts to choose one. `-` or an empty cell means the session's model.
- The `critic` row is optional and sets the model for `fiji-quality-review`.
- **Skills** is optional. `FIJIₕ routing:` is `shadow` or `active`; this version binds only the fixed tiers below in either mode, and a file without the line reads as `shadow`. Each table row raises that FIJIₕ skill to at least its tier and never lowers one.

Tiers order as `light` < `standard` < `deep`. `light` is procedural work: follow steps, call tools, write a result. `standard` is ordinary engineering judgment in a known codebase. `deep` is planning, ambiguous scope, and cross-cutting change.

## Tier per Skill

| Owning skill | Fixed tier |
|---|---|
| `fiji-draft-work-item` (Plan, its targeted repairs, and Plan amendments) | `deep` |
| `fiji-reconcile-source` | `standard` |
| `fiji-implement-work-item` | none |
| `fiji-quality-review` | `critic` when Tiers has a `critic` row; otherwise none |
| `fiji-finalize-work-item` | `light` |
| `fiji-deliver-change`: the Jira context handoff Draft, a Record whose `Jira handoff draft` is marked stale, and Post-cleanup reverification | `standard` |
| `fiji-deliver-change`: every other subphase (Delivery, Ready-for-review, posting an approved Jira handoff, Cleanup, Base Sync, Description refresh) | `light` |
| `fiji-address-pr-review` (Copilot pass and Review remediation) | none |

A skill's tier is the higher of its fixed tier and its row in Skills. A skill with neither runs on the session's model (`inherit`). The `critic` tier stands apart from the order: a Skills row for `fiji-quality-review` does not replace a `critic` row.

## Binding

Before each phase spawn, unless Preflight recorded `model_routing` as `unavailable`, run the bundled, read-only `{project-root}/.agents/skills/fiji-orchestrate-development/scripts/model-binding --target {project-root} --runtime <this runtime's APM target> --skill <owning skill>`, adding `--subphase handoff-draft` for a Jira handoff Draft or a Record that rewrites a stale draft, `--subphase post-cleanup-reverification` for that subphase, and `--retry` for the one retry of a failed invocation. It applies this section and Tier per Skill to `AI-MODELS.md` and prints the `tier`, the `binding`, its `model` and `effort` split out, and its `source`. Pass the `model` and `effort` lines to the spawning tool exactly as printed, both of them (`-` means none; `inherit` means no model choice; on a runtime whose cells name agents, `model` is the agent to spawn), and name the `binding` in the dispatch report; never work it out from the file by hand. The rules below say what the script computes.

Use the Tiers column of the runtime this session runs in; when that column is missing, or its cell for the tier is `-` or empty, use the `default` column. Spawn the phase subagent with that cell's model and effort through the runtime's own mechanism: the model and effort choices of the subagent-spawning tool, or the project-owned agent the cell names. The binding is the cell's value, or `inherit` when:

- the skill has no tier;
- neither column has a model for its tier;
- Preflight recorded `model_routing` as `unavailable`.

When the runtime rejects a binding at spawn, spawn the same invocation again with `inherit`. That is not the failed-invocation retry. Report the rejected binding at the next checkpoint, per Routing Status below.

The one retry of a failed invocation runs one tier higher than the failed one, up to `deep`. A retry of an `inherit` invocation stays `inherit`. A format-only re-emit goes back to the same agent, so its model does not change.

## Preflight

Capability Preflight in [lifecycle.md](lifecycle.md) records `evidence.tool_availability.model_routing` as one of:

- `off`: the project has no `AI-MODELS.md`, or its Tiers section names no model for this runtime or `default`.
- `available`: the subagent-spawning tool's schema accepts a model choice, or the runtime defines every agent this runtime's cells name.
- `unavailable`, with the reason: the file names models for this runtime, but neither is true.

`unavailable` never blocks. Every invocation then runs with `inherit`.

## Routing Status

The first checkpoint or blocked report states the routing status in its Preflight line, per Capability Preflight in [lifecycle.md](lifecycle.md). While routing is `available`, every report of a phase dispatch names that spawn's binding, for example `Running <phase> on <model>/<effort> (<tier>)` or `on the session's model (inherit)`, so a spawn without its binding is visible. Later checkpoints mention routing only for a binding the runtime rejected or a retry that ran one tier higher.
