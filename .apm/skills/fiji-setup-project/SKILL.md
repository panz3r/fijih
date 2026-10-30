---
name: fiji-setup-project
description: Installs or upgrades FIJIₕ through APM and adds the project-side conventions it reads, inferring each from the repository so the team only confirms. Use when asked to 'set up FIJIₕ in this repo', 'is this repo ready for FIJIₕ?', 'upgrade FIJIₕ to the latest version', 'what changed in FIJIₕ that affects our project', or 'FIJIₕ blocked on reviewers, fix our config'.
argument-hint: Optional FIJIₕ version to install or upgrade to (vX.Y.Z, or 'main' for the unreleased dev tip); without one, an upgrade targets the latest release.
---
# Set Up FIJIₕ Project

Install or upgrade FIJIₕ in the current project, check what a run needs, and put the conventions FIJIₕ reads into the project's own instructions. This skill is user-invoked and standalone, not a lifecycle phase: it returns no phase result and writes no work item. Keep the user's effort minimal: infer every convention the repository already shows and present it with its source for one confirmation; ask only about a gap that blocks a run and that nothing can be inferred for, or about sources that conflict.

This skill writes only FIJIₕ's version ref in `apm.yml`, what the APM commands it runs change, the approved edits to project-owned convention files (`AGENTS.md` and the files it points to, the applicable instructions, `TEAMS.md`, `AI-MODELS.md`), and the project-owned agent files for model routing, only when the user explicitly accepts them. Change APM-managed files (`apm.lock.yaml`, the deployed `.agents/skills/fiji-*` and other target directories, the MCP entries APM writes) only through APM commands. Leave every change uncommitted for the user to review; commit, push, or create branches only when the user asks. GitHub and Jira settings (branch protection, rulesets, Copilot code review, the Jira workflow) are only read and reported; the team changes them. For install integrity beyond `apm audit --ci`, use `fiji-diagnostic`; for where a work item stands, `fiji-help`; for Jira issue quality, `fiji-prepare-jira-issue`.

## Inputs

- An optional target version: `vX.Y.Z`, or `main` for the unreleased dev tip.
- `apm.yml`, `apm.lock.yaml`, the repository and its git history, and read-only GitHub access to the project (MCP tools, or `gh` when the project's instructions allow it) for merged pull requests, branch protection, and rulesets. Without it, a convention only GitHub shows takes its default, or becomes a question when it blocks a run, and the report says so. Reading FIJIₕ's own tags and changelog reads the FIJIₕ package, not the project: a missing `gh` allowance does not restrict it, so use any read-only route upgrade.md lists, except one the project's instructions forbid outright.

## Procedure

1. Classify the request by what the user asks; the repository state only picks the path within it:
   - **install** (the user asks to set up or install FIJIₕ and the lock does not record it, whether or not `apm.yml` declares it), **lock only** (the lock records FIJIₕ but `apm.yml` does not declare it: conflicting state, resolved per upgrade.md Versions before anything else), **upgrade** (the user asks to move to a newer release, the latest, or the dev tip), **downgrade** (the user names a version older than the installed one), **upgrade preview** (the user asks what a newer version changes, without asking to install it), **post-bump** (the user already changed FIJIₕ's version, installed or not), or **readiness check** (no version change, including fixing a convention a run blocked on; lead the report with that convention).
   - When the request names no mode (a bare invocation, or one that only asks to fix what another skill routed here), take it from the repository state: lock only when the lock records FIJIₕ and `apm.yml` does not declare it; post-bump when `apm.yml`'s FIJIₕ ref differs from the lock's; install when the lock does not record FIJIₕ; otherwise readiness check.
   - An upgrade or downgrade request while the lock does not record FIJIₕ is an install of the version asked for. A request that asks both what a newer version changes and whether the repository is ready is an upgrade preview that also runs Install step 2 (the audit, no version change). A readiness check or upgrade preview while the lock does not record FIJIₕ reports it as `not installed`, runs no APM command, still checks conventions (step 3), and offers the install under Next.
   - Before the first APM command, confirm `apm --version` is 0.28.0 or later; check it in every mode, because it only reads. An install checks only this minimum and lets `apm install` report a newer requirement the target has. When APM is missing or older, run no APM command, report it under Environment with the upgrade it needs, and continue with steps 2–5.
   - For install, lock only, upgrade, downgrade, and post-bump, follow `{project-root}/.agents/skills/fiji-setup-project/references/upgrade.md` through the audit, and for a readiness check run only its Install step 2 (audit and repair, no version change); upgrade.md reads the installed changelog before anything is installed. For an upgrade preview, determine the versions and the delta per Versions and Changelog Delta in upgrade.md and run no APM command.
   - State each APM command before you run it; before and after it, capture `git status --short --untracked-files=all` and the content hash (`git hash-object`) of every path it lists, and report as its changes the paths whose status or hash differs, marking those the user had already changed, so the report neither blames the command for the user's edits nor misses its edits to an already-changed file. `git status` does not see gitignored deploy directories or MCP configuration files outside the repository (such as `~/.hermes/config.yaml`): for each one a target writes, hash every file under it before and after (for example `find <dir> -type f -exec git hash-object {} +`) and report added, removed, and changed files, or list it as `not checked`.
2. Check the environment and report it; fixing it is the team's call. Check everything Capability Preflight in `{project-root}/.agents/skills/fiji-orchestrate-development/references/lifecycle.md` requires, with its read-only probes (in an upgrade preview, that is the installed version's file: add any requirement the delta introduces; while FIJIₕ is not installed, that file is absent: check Jira and GitHub access, a git remote the branch can be pushed to, and `jq` directly), reporting Figma as `conditional` (needed only for issues that link a design) unless the Figma MCP is reachable; the APM version from step 1; and that the MCP servers come from somewhere: a deploy target (`targets:` in `apm.yml`, or the ones APM detects) that configures them, or, when only a skills-only target such as `agent-skills` is deployed, servers the team configured in its runtime by hand that the Capability Preflight probes reach. When a server this run's install added, or one the project's runtime configuration already declares, exposes no tools in this session, report it as `restart needed` (start a new agent session, approving the server if the runtime asks), not `missing`.
3. Determine each convention per Project Conventions below and classify it: **stated** (cite file:line), **inferred** (value and source, proposed for addition), **default** (FIJIₕ's fallback, listed as `using default: …` for the user to override if they wish, not asked), or **gap** (blocks a run and nothing can be inferred).
4. For an upgrade, downgrade, upgrade preview, or post-bump, review the changelog delta per Upgrade Review in upgrade.md.
5. Send one message holding the proposal and every question: one diff per project-owned file covering each inferred convention and each change from step 4, placed per Placement below, with a placeholder for each answer still needed. Ask only about blocking gaps and conflicting sources, each with the candidates you found, plus the agent-file offer model routing may add on a runtime that needs one. When the answers arrive, present the completed proposal. Write only after the user approves it as presented; an answer that changes the text is a new proposal, presented again before writing. When nothing is proposed, say `no changes proposed` and skip the approval request.

## Project Conventions

FIJIₕ reads conventions only from the project's `AGENTS.md` and any file it links to, its applicable `.github/instructions/*.instructions.md` (or the runtime's equivalent root instructions), and `TEAMS.md`; model routing only from `AI-MODELS.md` at the project root. A value written in one of them is **stated** and wins over any inference; when recent practice disagrees with it, keep the stated value and name the disagreement in the Source column. An instructions file applies only where its `applyTo` glob matches, so a rule in a file scoped to some paths is not stated for the rest of the repository.

| Convention | Read by | Infer from | Default when missing |
|---|---|---|---|
| Branch naming | Plan, Implementation | Recent local and remote branch names | None; the agent picks a name |
| Commit rules | Plan, Implementation, Local QA review | Recent commit subjects on the default branch; a commitlint or similar config | None; the agent picks a style |
| Test, lint, and type-check commands, per package | Plan, Implementation, Local QA review | The commands CI workflow steps run; then `package.json` scripts and `Makefile` targets | None; the agent guesses |
| Change intent per branch | `fiji-deliver-change` (Delivery) | `.changeset/` with its config: a changeset; a `CHANGELOG.md` whose `Unreleased` section pull requests edit: an entry there; other release-note config | None created; release notes generated from commits need none |
| Owning team, its members' GitHub logins, and its QA Engineer | `fiji-deliver-change` (Ready-for-review) | Candidates only: CODEOWNERS teams and owners, frequent reviewers of recent merged pull requests | **Gap**: the pull request stays draft and no reviewers are requested |
| Approval rule for human review | Orchestrator, `fiji-deliver-change` (Jira handoff) | Branch protection or rulesets on the default branch (required approvals, code-owner review); an approvals-check workflow's logic | Waits for every requested reviewer |
| Pull request labels and how to choose them | `fiji-deliver-change` | Labels on recent merged pull requests; a labeler config or workflow | No labels |
| Pull request title rule | `fiji-deliver-change` | Titles of recent merged pull requests; without GitHub access, squash-merge subjects ending in `(#N)` on the default branch | `[<KEY>] <Jira issue summary>` |
| Copilot re-review wait | `fiji-address-pr-review` (Copilot pass) | Stated only | 15 minutes |
| Jira status for work started | Implementation | Stated only | The available status that best matches work starting |
| Work-item worktrees: a path pattern such as `../<repo>-<KEY>`, and an optional setup command for a new worktree | Orchestrator | Stated only | Off: work items run in the current checkout |
| `gh` CLI allowed | Plan, the delivery and review stages | Stated only: allowing a tool is the team's decision | GitHub MCP tools only |
| Model routing (`AI-MODELS.md`) | Orchestrator | The models this session's runtime lets a subagent run on, per `{project-root}/.agents/skills/fiji-setup-project/references/model-routing.md` | Off: every phase runs on the session's model |

Inference rules:

- Sample the 20 most recent branches and default-branch commits and the 10 most recently merged pull requests, skipping bot authors (Dependabot, Renovate, release automation). A pattern more than half of them share is the inferred value; otherwise use the default, or, for the owning team, ask.
- In a monorepo, name the package for each command, and prefer the command CI runs over a similar local script.
- A single team in `TEAMS.md` owns the whole repository unless a source scopes it to paths.
- The QA Engineer comes only from a stated source or the user; inferred team members are candidates for the user to confirm. When the owning team is a gap, ask once for the team name, its members' GitHub logins, and its QA Engineer, offering the candidates found.
- For model routing, follow `{project-root}/.agents/skills/fiji-setup-project/references/model-routing.md`; it also covers a runtime that needs agent files.
- Sources conflict when two of them give different values and no stated value decides (for example, two teams owning the repository root in CODEOWNERS); ask, offering both.

Placement:

- Put each addition in the file and section that already cover its topic (commit rules beside the existing git conventions, the team in `TEAMS.md` when it exists), matching its heading level, list style, and tone. Add only what is missing and keep existing text as it is.
- Put a topic no file covers in `AGENTS.md`, under the nearest existing heading or one new heading in the file's style. Put a repository-wide rule in a file that applies to the whole repository.
- Write a default only when the user overrides it. When the user resolves a conflict against a stated value, show the change as an edit of that line.

## Output

- **Install**: FIJIₕ version before and after (`unchanged` when current, `preview, nothing installed` for an upgrade preview, and `latest visible, unconfirmed` on a target upgrade.md could not confirm), the commands run, the files they changed, the `apm audit --ci` result, and a cache whose `apm_modules/panz3r/fijih/.apm-pin` differs from the lock's `resolved_commit`; a failure that `apm install --frozen` does not clear goes to `/fiji-diagnostic`.
- **Environment**: each check as `pass`, `missing`, `restart needed`, or `conditional` (with its condition), and model routing as `available` or `unavailable` (model-routing.md), with what closes it.
- **Conventions**: a table of convention, status (stated, inferred, default, or gap), value, and source.
- **Upgrade review** (upgrade, downgrade, upgrade preview, and post-bump only): each changelog entry with project-side impact and its proposal or note, then one line for the entries without impact.
- **Questions**: blocking gaps and conflicts only, or `none`.
- **Changes**: the files written, or the proposal awaiting approval.
- **Next**: for an upgrade preview, an offer to run the upgrade; what closes each remaining blocking gap; otherwise `/fiji-orchestrate-development <KEY>` for a ready issue, or `/fiji-prepare-jira-issue <KEY>` to check one first, and a reminder to commit the changes following the project's commit rule.
