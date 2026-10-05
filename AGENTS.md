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
bash test/test-apm-install.sh
bash test/test-apm-mcp-upgrade.sh
shellcheck scripts/validate scripts/release .apm/skills/fiji-orchestrate-development/scripts/* test/*.sh
```

APM comes from [.tool-versions](.tool-versions) (`asdf install`); `jq` must be on `PATH`.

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

The version lives in [VERSION](VERSION) and in `version` in [apm.yml](apm.yml); `scripts/validate` fails when they differ, and when a release version (one without `-dev`) has no changelog entry.

1. On a branch from `main`, set both to `X.Y.Z`, and rename `## [Unreleased]` in CHANGELOG.md to `## [X.Y.Z] - YYYY-MM-DD` with the release date and a link reference for it.
2. Run the checks in Build and Test, then squash-merge the pull request as `chore: release X.Y.Z`.
3. Tag the merge commit on `main` as `vX.Y.Z`, push the tag, and publish a GitHub release whose notes are that changelog entry.
4. Open the next cycle in a follow-up commit: set both version files to the next version with `-dev`, for example `0.2.0-dev`.
