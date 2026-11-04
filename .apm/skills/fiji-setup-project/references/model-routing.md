# Model Routing Setup

Model routing is configured in `AI-MODELS.md` at the project root, not in `AGENTS.md`. Its format, its tiers, and which phase runs at which tier are in AI-MODELS.md and Tier per Skill of `{project-root}/.agents/skills/fiji-orchestrate-development/references/model-routing.md`. Read it before proposing anything. In an upgrade preview, read the target version's copy instead, and while FIJIₕ is not installed, the copy an install would take: `.apm/skills/fiji-orchestrate-development/references/model-routing.md` at that ref, through a remote route Changelog Delta in upgrade.md lists (GitHub MCP, `gh api … contents/<path>?ref=<ref>`, or raw.githubusercontent.com). Propose the file only when that version has it; when no route reads it, report model routing as `using default: off` with the reason and propose nothing.

## Finding What Each Runtime Offers

The runtimes are the APM targets the project deploys to (`targets:` in `apm.yml`, or the ones APM detects) that run agents; a skills-only target such as `agent-skills` is not one. For the runtime this session runs in, check read-only:

1. **Per-call choice**: the tool you spawn subagents with accepts a model choice in its schema. Routing is available. Its cells take the model names or aliases that tool accepts, with `/<effort>` when the tool takes an effort.
2. **Agent files**: the tool accepts no model choice, but the runtime pins a model per named agent that a project-owned file defines (for example under a directory such as `.codex/agents/`). Routing is available only once one such agent exists per tier.
3. **Neither**: routing is unavailable in this runtime. Report it under Environment with that reason.

You can observe only this session's runtime. Give every other runtime column `-` and say under the proposal that the team fills it in from a session in that runtime, or by running this skill there.

## Proposing the File

When `AI-MODELS.md` exists, it is stated: report it, and propose changes only when this runtime's column names a model the runtime does not accept, or a Tiers or Skills table does not parse. Keep every section and column FIJIₕ does not read as it is.

Otherwise, when this session's runtime offers a per-call choice, propose the whole file as an inferred convention in step 5's single proposal: the `# AI models` title, Tiers with one column per runtime and one model per tier for this runtime (cheapest for `light`, most capable for `deep`, from the models the tool accepts), and Skills with `FIJIₕ routing: shadow` and no table. Leave out the `critic` row and the Skills table; mention both in one line under the proposal. Say in one more line what `shadow` does: each phase still runs on its tier, and each run also records the work item's effort class at `plan-approval`, which changes no model in this version; `/fiji-retrospective` reports whether that class held up against the run's quality gates and re-entries. Mention also that the team may keep the file untracked (for example in `.git/info/exclude`) while it tries routing, since FIJIₕ reads it either way, and finds it in the main checkout when a run starts in a linked worktree; whether to commit or ignore it is the team's call, so propose no ignore entry.

For an agent-file runtime, report model routing under Environment as `unavailable` with the reason: the runtime pins models only through agent files, and the project has none for FIJIₕ's tiers. Then, as a separate question in step 5's message, offer to create one project-owned agent file per tier, each pinning the model and reasoning effort for that tier and holding no instructions of its own, plus `AI-MODELS.md` naming those agents in this runtime's column. Say that these files are owned by the project, are not managed by APM, and are left uncommitted like every other change. Create them only when the user explicitly accepts that offer; approving the rest of the proposal does not accept it. Without that acceptance, write neither the agent files nor this runtime's column.

## Report

Under Conventions, report model routing as stated when `AI-MODELS.md` exists, with the value `off` and the reason when its Tiers name no model for this runtime or `default` (Capability Preflight in `{project-root}/.agents/skills/fiji-orchestrate-development/references/lifecycle.md`); inferred when you propose it; and `using default: off` only when the runtime cannot route or you propose nothing. Under Environment, report what this runtime offers per Finding What Each Runtime Offers: `available`, or `unavailable` with the reason. Routing is on only when both are, and the Conventions value is not `off`. Under Changes, list `AI-MODELS.md` and any agent files created, marked as project-owned.
