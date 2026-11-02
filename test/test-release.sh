#!/usr/bin/env bash
set -euo pipefail

ROOT=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
TEMPORARY_ROOT=$(mktemp -d "${TMPDIR:-/tmp}/fiji-release-test.XXXXXX")
trap 'rm -rf "$TEMPORARY_ROOT"' EXIT HUP INT TERM
COPY="$TEMPORARY_ROOT/repo"

fail() {
  printf 'FAIL: %s\n' "$*" >&2
  exit 1
}

release() {
  FIJI_RELEASE_ROOT="$COPY" bash "$ROOT/scripts/release" "$@"
}

expect_failure() {
  local message=$1
  shift
  if release "$@" >/dev/null 2>&1; then
    fail "$message"
  fi
}

# A fixture copy of the repository with a known development version and changelog.
mkdir -p "$COPY"
(cd "$ROOT" && tar --exclude=.git -cf - .) | (cd "$COPY" && tar -xf -)
printf '0.9.0-dev\n' > "$COPY/VERSION"
printf '0.9.0-dev\n' > "$COPY/.apm/skills/fiji-orchestrate-development/assets/VERSION"
awk '!done && /^version:/ { print "version: 0.9.0-dev"; done = 1; next } { print }' \
  "$ROOT/apm.yml" > "$COPY/apm.yml"
cat > "$COPY/CHANGELOG.md" <<'EOF'
# Changelog

Intro.

## [Unreleased]

### Added

- A new thing.

## [0.8.0] - 2026-01-02

First.

[0.8.0]: https://github.com/example/fiji/releases/tag/v0.8.0
EOF

[ "$(release next-minor 0.8.0)" = "0.9.0" ] || fail "next-minor 0.8.0 is not 0.9.0"
[ "$(release next-minor 1.12.3)" = "1.13.0" ] || fail "next-minor 1.12.3 is not 1.13.0"
expect_failure "next-minor accepted a non-version" next-minor 1.2
expect_failure "next-minor accepted a leading zero" next-minor 1.02.0
expect_failure "prepare accepted a leading zero" prepare 0.09.0 2026-10-06

expect_failure "prepare accepted a non-version" prepare v0.9.0
expect_failure "prepare accepted a bad date" prepare 0.9.0 06-10-2026
expect_failure "prepare accepted an existing release" prepare 0.8.0 2026-10-06

release prepare 0.9.0 2026-10-06
[ "$(cat "$COPY/VERSION")" = "0.9.0" ] || fail "prepare did not set VERSION"
[ "$(cat "$COPY/.apm/skills/fiji-orchestrate-development/assets/VERSION")" = "0.9.0" ] || fail "prepare did not set the shipped version marker"
grep -Fxq 'version: 0.9.0' "$COPY/apm.yml" || fail "prepare did not set the apm.yml version"
grep -Fq 'apm install panz3r/fijih#v0.9.0' "$COPY/README.md" || fail "prepare did not move the README install pin"
if grep -Eq 'apm install [^ #]+#v0\.[0-8]\.' "$COPY/README.md"; then
  fail "prepare left an older README install pin"
fi
grep -Fxq '## [0.9.0] - 2026-10-06' "$COPY/CHANGELOG.md" || fail "prepare did not rename the Unreleased heading"
if grep -Fxq '## [Unreleased]' "$COPY/CHANGELOG.md"; then
  fail "prepare left an Unreleased heading"
fi
[ "$(grep -n '^\[0.9.0\]: https://github.com/example/fiji/releases/tag/v0.9.0$' "$COPY/CHANGELOG.md" | cut -d: -f1)" -lt \
  "$(grep -n '^\[0.8.0\]: ' "$COPY/CHANGELOG.md" | cut -d: -f1)" ] || fail "prepare did not add the link reference above the older one"
bash "$COPY/scripts/validate" >/dev/null || fail "validate rejects the prepared release"

expect_failure "prepare ran on a release version" prepare 0.9.1 2026-10-06

NOTES=$(release notes 0.9.0)
EXPECTED=$(printf '### Added\n\n- A new thing.')
[ "$NOTES" = "$EXPECTED" ] || fail "notes printed: $NOTES"
[ "$(release notes 0.8.0)" = "First." ] || fail "notes for the last entry kept its link reference"
expect_failure "notes accepted a missing version" notes 0.7.0
LOOKALIKE="$TEMPORARY_ROOT/lookalike"
mkdir -p "$LOOKALIKE"
printf '# Changelog\n\n## [0x9x0] - 2026-10-06\n\n- Not this one.\n\n## [0.9.1] - 2026-10-07\n\n## [0.9.2]\n' > "$LOOKALIKE/CHANGELOG.md"
if FIJI_RELEASE_ROOT="$LOOKALIKE" bash "$ROOT/scripts/release" notes 0.9.0 >/dev/null 2>&1; then
  fail "notes matched a heading whose dots differ"
fi
if FIJI_RELEASE_ROOT="$LOOKALIKE" bash "$ROOT/scripts/release" notes 0.9.1 >/dev/null 2>&1; then
  fail "notes succeeded for an empty entry"
fi

release next-dev 0.10.0
[ "$(cat "$COPY/VERSION")" = "0.10.0-dev" ] || fail "next-dev did not set VERSION"
[ "$(cat "$COPY/.apm/skills/fiji-orchestrate-development/assets/VERSION")" = "0.10.0-dev" ] || fail "next-dev did not set the shipped version marker"
grep -Fxq 'version: 0.10.0-dev' "$COPY/apm.yml" || fail "next-dev did not set the apm.yml version"
[ "$(grep -n '^## \[Unreleased\]$' "$COPY/CHANGELOG.md" | cut -d: -f1)" -lt \
  "$(grep -n '^## \[0.9.0\]' "$COPY/CHANGELOG.md" | cut -d: -f1)" ] || fail "next-dev did not add Unreleased above the release"
bash "$COPY/scripts/validate" >/dev/null || fail "validate rejects the next development version"

expect_failure "next-dev ran on a development version" next-dev 0.11.0
expect_failure "prepare accepted an empty Unreleased section" prepare 0.10.0 2026-10-07

# bump reads the Conventional Commits since the latest vX.Y.Z tag.
HISTORY="$TEMPORARY_ROOT/history"
mkdir -p "$HISTORY"
cp "$COPY/CHANGELOG.md" "$COPY/VERSION" "$COPY/apm.yml" "$HISTORY/"
git -C "$HISTORY" init -q
git -C "$HISTORY" config user.name 'FIJI Test'
git -C "$HISTORY" config user.email 'fiji-test@example.com'
commit() {
  git -C "$HISTORY" commit -q --allow-empty -m "$1"
}
bump() {
  FIJI_RELEASE_ROOT="$HISTORY" bash "$ROOT/scripts/release" bump
}
commit 'chore: start'
if bump >/dev/null 2>&1; then
  fail "bump succeeded without a tag"
fi
git -C "$HISTORY" tag v0.8.0
if bump >/dev/null 2>&1; then
  fail "bump succeeded with no commits since the tag"
fi
commit 'docs: tidy'
[ "$(bump)" = "0.8.1" ] || fail "bump for a docs commit is not a patch"
commit "$(printf 'docs: show commit examples\n\nfeat: an example line\nfix!: another example')"
[ "$(bump)" = "0.8.1" ] || fail "bump read a commit type from a commit body"
commit 'fix(help): route correctly'
[ "$(bump)" = "0.8.1" ] || fail "bump for a fix is not a patch"
commit 'feat: add a thing (#12)'
[ "$(bump)" = "0.9.0" ] || fail "bump for a feat is not a minor"
commit 'feat(api)!: change a thing'
[ "$(bump)" = "1.0.0" ] || fail "bump for feat! is not a major"
git -C "$HISTORY" tag v1.0.0
commit "$(printf 'fix: rework\n\nBREAKING CHANGE: removes the old route')"
[ "$(bump)" = "2.0.0" ] || fail "bump for a BREAKING CHANGE footer is not a major"

# With no release link references, prepare takes the repository from GITHUB_REPOSITORY.
FRESH="$TEMPORARY_ROOT/fresh"
mkdir -p "$FRESH"
printf '0.1.0-dev\n' > "$FRESH/VERSION"
printf 'name: fiji\nversion: 0.1.0-dev\n' > "$FRESH/apm.yml"
printf '# Changelog\n\n## [Unreleased]\n\n- First.\n' > "$FRESH/CHANGELOG.md"
if FIJI_RELEASE_ROOT="$FRESH" GITHUB_REPOSITORY='' bash "$ROOT/scripts/release" prepare 0.1.0 2026-10-06 >/dev/null 2>&1; then
  fail "prepare succeeded without a repository to link"
fi
FIJI_RELEASE_ROOT="$FRESH" GITHUB_REPOSITORY=example/fresh bash "$ROOT/scripts/release" prepare 0.1.0 2026-10-06
grep -Fxq '[0.1.0]: https://github.com/example/fresh/releases/tag/v0.1.0' "$FRESH/CHANGELOG.md" || \
  fail "prepare did not fall back to GITHUB_REPOSITORY"

printf 'release tests passed\n'
