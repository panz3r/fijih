# Install and Upgrade

Read for an install, upgrade, upgrade preview, or post-bump (SKILL.md step 1). An upgrade preview uses Versions and Changelog Delta only.

## Versions

FIJIₕ's entry in `apm.yml` is `panz3r/fijih#<ref>` under `dependencies:` → `apm:` or `devDependencies:` → `apm:`; edit whichever holds it. The lock's entry with `repo_url: panz3r/fijih` records `resolved_ref`, `version`, and `resolved_commit`. Released versions are `vX.Y.Z` tags on github.com/panz3r/fijih; `main` is the unreleased dev tip, with version `X.Y.Z-dev`.

| Situation | Installed version | Target |
|---|---|---|
| Install: FIJIₕ in neither `apm.yml` nor the lock | None | The user's version, else the latest tag |
| Upgrade or upgrade preview | The lock's | The user's version; `main` when they ask for the dev tip or the latest unreleased; else the latest tag |
| Post-bump, not installed: `apm.yml`'s ref differs from the lock's | The lock's | `apm.yml`'s ref |
| Post-bump, installed: the lock already records the new ref | The lock's version before the bump: `git diff HEAD -- apm.lock.yaml` while uncommitted, else `git log -p -- apm.lock.yaml` | The lock's |

The latest tag is the highest `vX.Y.Z` that `git ls-remote --tags --refs https://github.com/panz3r/fijih` lists. FIJIₕ is current when the target equals the installed version, or, for `main`, when the lock's `resolved_commit` equals the commit `git ls-remote https://github.com/panz3r/fijih main` shows: report that and go to the environment check. Install an older target only when the user named it.

## Changelog Delta

For an upgrade, upgrade preview, or post-bump (an install has no installed version, so it has no delta): read the installed changelog from `apm_modules/panz3r/fijih/CHANGELOG.md` before installing anything, because the install replaces it; when that cache is missing, or already holds the target (post-bump, installed), read it from the remote at the installed `resolved_commit`. Read the target's changelog from the remote at the target ref: a GitHub MCP file read, or `https://raw.githubusercontent.com/panz3r/fijih/<ref>/CHANGELOG.md`.

The delta is every entry under a version heading after the installed version, up to and including the target, plus the target's `## [Unreleased]` entries when the target is `main`, minus the entries the installed changelog already lists (an installed dev tip already has some `[Unreleased]` entries).

## Install

1. Install: `apm install panz3r/fijih#<ref>`. Upgrade: set the ref in `apm.yml`, then `apm install`. Post-bump, not installed: `apm install`. Post-bump, installed: run nothing before the audit. When `apm.yml` lists no `targets:` and APM's detection misses the team's runtime, add `--target <runtime>`.
2. Run `apm audit --ci`. On drift, run `apm install --frozen`, then `apm audit --ci` again. When it still fails, stop installing, report the output, recommend `/fiji-diagnostic`, and continue with the environment and convention steps.

## Upgrade Review

Decide each delta entry's project-side impact:

| The entry changes | Project-side result |
|---|---|
| A convention FIJIₕ reads from the project (new, renamed, or with a new fallback) | Re-check it per Project Conventions in SKILL.md; a new gap or proposed text joins the proposal |
| A requirement: a tool, MCP server, APM version, or runtime capability | Add it to the environment check |
| A new user-invoked skill | One line: what it is for and its command |
| Behaviour the team sees in a run (checkpoints, what FIJIₕ writes to Jira or GitHub, when it blocks) | A 'review this' note naming what changes for the team |
| The work-item schema or run state | A note to check active work items under `_plans/fiji-work-items/` with `/fiji-help` |
| Internal only (size, wording, a fix with no visible change) | Counted in one summary line |
