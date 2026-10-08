# Install and Upgrade

Read for an install, lock only, upgrade, downgrade, upgrade preview, or post-bump (SKILL.md step 1); a readiness check uses Install step 2 only. An upgrade preview uses Versions, Changelog Delta, and Upgrade Review.

## Versions

FIJIₕ's entry in `apm.yml` is `panz3r/fijih#<ref>` under `dependencies:` → `apm:` or `devDependencies:` → `apm:`; edit whichever holds it. The lock's entry with `repo_url: panz3r/fijih` records `resolved_ref`, `version`, and `resolved_commit`. Released versions are `vX.Y.Z` tags on github.com/panz3r/fijih; `main` is the unreleased dev tip, with version `X.Y.Z-dev`.

| Situation | Installed version | Target |
|---|---|---|
| Install: FIJIₕ not in the lock | None | `apm.yml`'s ref when it declares FIJIₕ and the user named no other version (when they differ, ask once which to install, offering both); else the user's version, else the latest tag |
| Lock only: the lock records FIJIₕ but `apm.yml` does not declare it | The lock's | Ask once whether to keep FIJIₕ (add `panz3r/fijih#<the lock's resolved_ref>` back to `apm.yml`, then continue in the mode the user asked for: upgrade, downgrade, or upgrade preview, where a preview still runs no APM command; otherwise as a readiness check) or drop it (`apm install`, which re-resolves the lock from `apm.yml` and removes FIJIₕ's deployed skills and MCP entries, then `apm prune`, which removes its cached copy from `apm_modules/`, then stop) |
| Downgrade | The lock's | The older version the user names |
| Upgrade or upgrade preview | The lock's | The user's version; `main` when they ask for the dev tip or the latest unreleased; else the latest tag |
| Post-bump, not installed: `apm.yml`'s ref differs from the lock's | The lock's | `apm.yml`'s ref |
| Post-bump, installed: the lock already records the new ref | The lock's version before the bump: `git diff HEAD -- apm.lock.yaml` while uncommitted, else `git log -p -- apm.lock.yaml` | The lock's |

A version the user names, or `main`, needs no lookup: APM resolves it. Otherwise the latest tag is the highest `vX.Y.Z` on panz3r/fijih, listed through any route SKILL.md Inputs permits, tried in turn: the GitHub MCP, `gh api repos/panz3r/fijih/tags`, or `git ls-remote --tags --refs https://github.com/panz3r/fijih`. When no route lists tags, take the highest released version visible locally (the newest version heading in the cached `apm_modules/panz3r/fijih/CHANGELOG.md`, or the lock's `version`, skipping `-dev` versions and `[Unreleased]`), use its tag `v<version>` as the ref (`0.2.0` → `v0.2.0`), label it `latest visible, unconfirmed`, and continue with it.

FIJIₕ is current when the target equals the installed version, or, for `main`, when the lock's `resolved_commit` equals the commit `gh api repos/panz3r/fijih/commits/main` or `git ls-remote https://github.com/panz3r/fijih main` shows (when neither is reachable, an install, upgrade, or post-bump runs the install and compares the lock afterwards; an upgrade preview reports the `main` commit as unconfirmed and runs nothing): report that and skip the install; anything but an upgrade preview still runs the audit (Install step 2) before the environment check. Install an older target only when the user named it (a downgrade).

## Changelog Delta

For an upgrade, downgrade, upgrade preview, or post-bump (an install has no installed version, so it has no delta): read the installed changelog from `apm_modules/panz3r/fijih/CHANGELOG.md` before installing anything, because the install replaces it. The cache can differ from the lock: it holds the installed version only when `apm_modules/panz3r/fijih/.apm-pin` records the lock's `resolved_commit`. Without that file, a tag install's cache matches when its newest version heading is the lock's `version`, and a `main` install's cache never counts as matching, because every `main` changelog starts with `[Unreleased]`. When the cache is missing, does not match, or already holds the target (post-bump, installed: use the lock's `resolved_commit` before the bump), read the installed changelog from the remote at that commit. When that is unreachable and the installed version is a tag that a newer cached release changelog still lists, use the cached file cut at that version's heading, because the entries above it are not installed. Otherwise report the delta as unavailable, naming the source that could not be read, and continue.

Read the target's changelog from the cache when its newest version heading is the target and the target is a tag; otherwise from the remote at the target ref, through the GitHub MCP, `gh api -H 'Accept: application/vnd.github.raw' 'repos/panz3r/fijih/contents/CHANGELOG.md?ref=<ref>'`, or `https://raw.githubusercontent.com/panz3r/fijih/<ref>/CHANGELOG.md`. When none of these is reachable, read it from the refreshed cache after the install; an upgrade preview then reports the delta as unavailable and offers the upgrade.

The delta is every entry under a version heading after the installed version, up to and including the target, plus the target's `## [Unreleased]` entries when the target is `main`, minus the entries the installed changelog already lists (an installed dev tip already has some `[Unreleased]` entries). For a downgrade, the delta is every entry after the target up to and including the installed version, and each one is reviewed in reverse: what it added goes away and what it changed reverts. Determine that delta before anything is installed, except when the target's changelog is reachable only after the install (above): then report the APM minimum as `unchecked before install` under Environment and check it against the refreshed changelog afterwards. When the delta raises the minimum APM version above the installed `apm --version`, run no APM command, report the required version under Environment, and continue with SKILL.md steps 2–5.

## Install

1. Install: when `apm.yml` declares FIJIₕ, set its ref to the target if it differs, then `apm install`; otherwise `apm install panz3r/fijih#<ref>`. Upgrade or downgrade: set the ref in `apm.yml`, then `apm install`. Post-bump, not installed: `apm install`. Post-bump, installed: run nothing before the audit. When `apm.yml` lists no `targets:` and APM's detection misses the team's runtime, add `--target <runtime>`.
2. Run `apm audit --ci`. On drift, run `apm install --frozen`, then `apm audit --ci` again. When it still fails, stop installing, report the output, recommend `/fiji-diagnostic`, and continue with the environment and convention steps. When the audit cannot run or does not finish, report `apm audit --ci: not completed (<reason>)`, recommend `/fiji-diagnostic`, and continue the same way.

## Upgrade Review

Decide each delta entry's project-side impact:

| The entry changes | Project-side result |
|---|---|
| A convention FIJIₕ reads from the project (new, renamed, or with a new fallback) | Re-check it per Project Conventions in SKILL.md; a new gap or proposed text joins the proposal |
| A requirement: a tool, MCP server, APM version, or runtime capability | Add it to the environment check |
| A new user-invoked skill | One line: what it is for and its command |
| Behaviour the team sees in a run (checkpoints, what FIJIₕ writes to Jira or GitHub, when it blocks) | A 'review this' note naming what changes for the team |
| The work-item schema or run state | When `_plans/fiji-work-items/` holds work items, a note to check them with `/fiji-help` |
| Internal only (size, wording, a fix with no visible change) | Counted in one summary line |
