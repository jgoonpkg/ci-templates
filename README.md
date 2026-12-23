# ci-templates

Reusable GitHub Actions workflows. Put these under `jobs:` in a caller that has
`on: [pull_request, push]` and `permissions: { contents: read }`.

## Security: secrets (gitleaks) and vulnerable dependencies (osv-scanner)
```yaml
jobs:
  security:
    uses: jgoonpkg/ci-templates/.github/workflows/security.yml@b61a31f8ebab2dc633c9399b3fdfa4d659898843 # main
```

## Rust: clippy, tests, optional binary and release
```yaml
  rust:
    needs: security
    uses: jgoonpkg/ci-templates/.github/workflows/rust.yml@b61a31f8ebab2dc633c9399b3fdfa4d659898843 # main
    with: { release-binary: true }
    permissions: { contents: write }  # only needed with release-binary
```
Inputs: `working-directory`, `runs-on`, `release-binary`, `artifact-name`.
The artifact and release include `sbom.spdx.json` and `SHA256SUMS.txt`.
A `v*` tag on the default branch publishes the binaries, if the caller triggers on tags.

## Python: ruff and tests
```yaml
  python:
    needs: security
    uses: jgoonpkg/ci-templates/.github/workflows/python.yml@b61a31f8ebab2dc633c9399b3fdfa4d659898843 # main
    with: { test-runner: unittest }
```
Inputs: `working-directory`, `runs-on`, `python-version`, `test-runner`, `test-directory`, `lint`, `extra-command`, `homebrew-python`.

## Pinning
Actions and scanner images here are pinned by commit SHA or digest. Pin callers the same way:
`uses: jgoonpkg/ci-templates/.github/workflows/rust.yml@<40-character commit SHA> # main`

## Git hooks
`.githooks/pre-commit` lints staged Python, Swift, shell and workflow files with `ruff`,
`swiftlint`, `shellcheck` and `actionlint`. A linter that is not installed is skipped.
`.githooks/commit-msg` rejects `Co-Authored-By:` lines.

Copy `.githooks/` into a repo, then run once per clone:
```sh
git config core.hooksPath .githooks
```
This replaces any hooks in `.git/hooks`.
