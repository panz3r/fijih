# FIJIₕ Contributor Guidelines

FIJIₕ is a skill bundle distributed through APM. Install, usage, and test commands are in [README.md](README.md); this file covers what an agent changing FIJIₕ itself needs to know.

## Architecture

- `.apm/skills/` is the only thing APM ships (`includes` in [apm.yml](apm.yml)). Consumers get it under `.agents/skills/`, so paths inside skills are written as `{project-root}/.agents/skills/...`, never as repo-relative paths.
- A phase subagent receives only its own `SKILL.md`. Any rule a phase agent must follow lives in that skill, even if another skill repeats it.
- The orchestrator reads [SKILL.md](.apm/skills/fiji-orchestrate-development/SKILL.md) plus [lifecycle.md](.apm/skills/fiji-orchestrate-development/references/lifecycle.md), [phase-contract.md](.apm/skills/fiji-orchestrate-development/references/phase-contract.md), and [resume.md](.apm/skills/fiji-orchestrate-development/references/resume.md) on every run. State each orchestrator rule once across those files and its on-demand references, and link to it elsewhere.
- Keep always-read files lean: a rule needed only in a rare case goes in an on-demand file under the skill's `references/`, and the always-read file names the case and the file to read. lifecycle.md lists the orchestrator's on-demand references; a phase skill names its own, as `{project-root}/.agents/skills/<skill>/references/<file>.md`.

## Build and Test

Run before every commit; CI ([validate.yml](.github/workflows/validate.yml)) runs the same set:

```sh
bash scripts/validate
bash test/test-release.sh
bash test/test-verify-git-evidence.sh
bash test/test-find-ai-models.sh
bash test/test-model-binding.sh
bash test/test-estimate-effort.sh
bash test/test-apm-install.sh
bash test/test-apm-mcp-upgrade.sh
shellcheck scripts/validate scripts/release .apm/skills/fiji-orchestrate-development/scripts/* test/*.sh
```

APM comes from [.tool-versions](.tool-versions) (`asdf install`); `jq` must be on `PATH`.

End-to-end runs against a live Jira and GitHub use the sample consumer project [panz3r/fijih-sample](https://github.com/panz3r/fijih-sample): install the local checkout there with `apm install /path/to/fijih --target claude,agent-skills` and follow its `scenarios/README.md`. To take a fix through skill review, a draft pull request, and such a run before merging, follow the [fijih-iteration](.claude/skills/fijih-iteration/SKILL.md) skill.

## Conventions

- When you add a rule that must not silently disappear, add a `grep -F` assertion for it in [scripts/validate](scripts/validate).
- [validate-phase-result](.apm/skills/fiji-orchestrate-development/scripts/validate-phase-result) is a hand-written mirror of [phase-result.schema.json](.apm/skills/fiji-orchestrate-development/assets/schemas/phase-result.schema.json). Change both together, plus the fixtures in `test/fixtures/` and each phase skill's example result; `scripts/validate` checks every example.
- Each invalid phase-result fixture must fail for exactly one reason, so keep the rest of it valid.
- Shell scripts target bash 3.2 (macOS default) with `set -euo pipefail` and the `fiji_die` error style, and must stay shellcheck-clean. Scripts shipped under `.apm/skills/` run in consumer projects and may depend only on `git`, `grep`, and `jq`; the repo's own `scripts/validate` and APM tests also need `apm`, and contributors need `shellcheck`.
- Schemas are frozen at `v1` from the first release, v0.1.0. A breaking work-item schema change bumps the schema's major version, and resume must migrate or block with guidance.
- Write the product name as FIJIₕ in prose.
- Commits follow Conventional Commits (`feat:`, `fix:`, `docs:`, `ci:`, `chore:`), one logical change each, with `Closes #N` when they finish an issue.
- `docs/plans/` holds local planning notes and is gitignored; never commit it.
- Add a line under `## [Unreleased]` in [CHANGELOG.md](CHANGELOG.md) for each change a consumer would notice. Create that heading at the top when it is missing.

## Releasing

The version lives in [VERSION](VERSION), in `version` in [apm.yml](apm.yml), and in the shipped marker [assets/VERSION](.apm/skills/fiji-orchestrate-development/assets/VERSION), which lets an installed build, including a local one, report its own version; `scripts/release` sets all three, and `scripts/validate` fails when they differ, and when a release version (one without `-dev`) has no changelog entry. Release notes are the curated `## [Unreleased]` section of CHANGELOG.md, so keep it current with each change (see Conventions).

Run **Release** ([release.yml](.github/workflows/release.yml)) from the Actions tab on `main`. Leave `version` empty to compute it from the Conventional Commits since the latest `vX.Y.Z` tag (a breaking change bumps the major, `feat` the minor, anything else the patch), or enter it. Check `dry-run` first to see the version and notes in the run summary without changing anything. A real run:

1. Renames `## [Unreleased]` to `## [X.Y.Z] - YYYY-MM-DD` (today, UTC) with its link reference, sets the three version files to `X.Y.Z`, and runs `scripts/validate`.
2. Commits `chore: release X.Y.Z` and tags it `vX.Y.Z`.
3. Commits `chore: open X.Y+1.0-dev`, which sets the three version files to that `-dev` version and adds an empty `## [Unreleased]`.
4. Pushes both commits and the tag to `main` in one atomic push, then publishes the GitHub release with the changelog entry as its notes.

When a run fails after pushing but before publishing, re-run it with the same version: it finds the tag and only publishes. The steps are in [scripts/release](scripts/release) (`bump`, `prepare X.Y.Z [YYYY-MM-DD]`, `notes X.Y.Z`, `next-dev X.Y.Z`, `next-minor X.Y.Z`) and can be run by hand the same way.
