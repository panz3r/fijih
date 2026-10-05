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

The version lives in [VERSION](VERSION) and in `version` in [apm.yml](apm.yml); `scripts/validate` fails when they differ, and when a release version (one without `-dev`) has no changelog entry. [scripts/release](scripts/release) holds the mechanical steps, and two workflows run them:

1. Run **Prepare release** ([release-prepare.yml](.github/workflows/release-prepare.yml)) from the Actions tab with the version `X.Y.Z`. It opens the `chore: release X.Y.Z` pull request from `release/vX.Y.Z`: both version files set to `X.Y.Z`, and `## [Unreleased]` renamed to `## [X.Y.Z] - YYYY-MM-DD` (today, UTC) with its link reference.
2. Review the date and the notes, wait for Validate, then squash-merge the pull request as `chore: release X.Y.Z`.
3. **Release** ([release.yml](.github/workflows/release.yml)) runs once Validate passes on that `main` commit. It tags it `vX.Y.Z`, publishes the GitHub release with the changelog entry as notes, and opens the `chore: open X.Y+1.0-dev` pull request. Re-running a failed run finishes only the steps still missing.
4. Merge the `chore: open …-dev` pull request to open the next cycle. For a different next version, close it and run `bash scripts/release next-dev <version>` on a branch instead.

Pull requests these workflows open use `GITHUB_TOKEN`, so GitHub does not start checks for them; each workflow dispatches Validate on its branch instead. When a push to such a branch is needed, close and reopen the pull request to start Validate again. To run a step by hand, use `bash scripts/release prepare X.Y.Z [YYYY-MM-DD]`, `notes X.Y.Z`, or `next-dev X.Y.Z`.
