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
- **Skills** is optional. `FIJIₕ routing:` is `shadow` or `active`, and a file without the line reads as `shadow`; in this version both modes bind the same way. Each table row raises that FIJIₕ skill to at least its tier and never lowers one.

Tiers order as `light` < `standard` < `deep`. `light` is procedural work: follow steps, call tools, write a result. `standard` is ordinary engineering judgment in a known codebase. `deep` is planning, ambiguous scope, and cross-cutting change.

## Tier per Skill

A row picks only the model a spawn gets; the brief still carries only the inputs in Every Phase Invocation ([phase-contract.md](phase-contract.md)), so it names neither the row nor how wide a review is: `fiji-quality-review` sets its own scope.

| Owning skill | Fixed tier |
|---|---|
| `fiji-draft-work-item` (Plan and Plan amendments) | `deep` |
| `fiji-draft-work-item`: a targeted repair of Plan or of a Plan amendment | `standard` |
| `fiji-reconcile-source` | `standard` |
| `fiji-implement-work-item` | none |
| `fiji-quality-review` | `critic` when Tiers has a `critic` row; otherwise none |
| `fiji-quality-review`: a non-product re-review: a `user-request` re-review whose commits since the work item's latest `Reviewed head` change only non-product files (`git log --name-only <reviewed head>..<tip>`; [Definitions in lifecycle.md](lifecycle.md#definitions)); with no `Reviewed head`, it is not a non-product re-review | `standard`, even when Tiers has a `critic` row |
| `fiji-finalize-work-item` | `light` |
| `fiji-deliver-change`: the Jira context handoff Draft, a Record whose `Jira handoff draft` is marked stale, Post-cleanup reverification, and Base Sync with the user's approval to resolve conflicts | `standard` |
| `fiji-deliver-change`: Delivery, when the work item has a `(verify: ci)` criterion | `standard` |
| `fiji-deliver-change`: every other subphase (Delivery with no `(verify: ci)` criterion, Ready-for-review, posting an approved Jira handoff, Cleanup, Base Sync without that approval, including the push of a reviewed merge, Description refresh) | `light` |
| `fiji-address-pr-review` (Copilot pass and Review remediation) | none |

A skill's tier is the higher of its fixed tier and its row in Skills. A skill with neither runs on the session's model (`inherit`). The `critic` tier stands apart from the order: a Skills row for `fiji-quality-review` does not replace a `critic` row.

## Binding

Before each phase spawn, unless Preflight recorded `model_routing` as `unavailable`, run the bundled, read-only `{project-root}/.agents/skills/fiji-orchestrate-development/scripts/model-binding` with the flags step 5 of Execution in [SKILL.md](../SKILL.md) gives. It applies this section and Tier per Skill to `AI-MODELS.md` and prints the `tier`, the `binding`, its `model` and `effort` split out, and its `source`. Set the spawning tool's model and effort from the `model` and `effort` lines, both of them, as step 5 of Execution in [SKILL.md](../SKILL.md) says, which also covers a binding the tool rejects (on a runtime whose cells name agents, `model` is the agent to spawn); never work the binding out from the file by hand. The rules below say what the script computes.

Use the Tiers column of the runtime this session runs in; when that column is missing, or its cell for the tier is `-` or empty, use the `default` column. The binding is the cell's value, or `inherit` when:

- the skill has no tier;
- neither column has a model for its tier;
- Preflight recorded `model_routing` as `unavailable`.

The one retry of a failed invocation runs one tier higher than the failed one, up to `deep`. A retry of an `inherit` invocation stays `inherit`. A format-only re-emit goes back to the same agent, so its model does not change.

## Preflight

Capability Preflight in [lifecycle.md](lifecycle.md) records `evidence.tool_availability.model_routing` as `off`, `available`, or `unavailable`, by the criterion it states there. `unavailable` never blocks. Every invocation then runs with `inherit`.

## Routing Status

The first checkpoint or blocked report states the routing status in its Preflight line, per Capability Preflight in [lifecycle.md](lifecycle.md). While routing is `available`, every report that names a phase's model, a dispatch report or a checkpoint, names the model and effort that spawn actually passed, not the binding, for example `Running <phase> with model <model>, effort <effort> (<tier>)` or `on the session's model (inherit)`, so a spawn that dropped either is visible. Later checkpoints mention routing only for a rejected binding, naming the binding and what ran instead, or a retry that ran one tier higher; a spawning tool with no effort parameter is noted once, at the first checkpoint after the first spawn, not at each one.
