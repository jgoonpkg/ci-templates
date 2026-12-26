# ci-templates

Two ways to use this repository:

- **Link to the shared checks** (security, Rust, Python): each project points at the workflows here.
- **Copy the [starter kit](#starter-kit-checks-deploy-and-rollback)**: for a project that also needs deploys and rollback.

Use one or the other in a project, or the checks run twice.

## Shared checks
Put these under `jobs:` in a caller that has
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

## Starter kit: checks, deploy and rollback
Copies a full pipeline into a project. It never overwrites a file that is already there.
```sh
bash starter/apply.sh /path/to/project
```

| Event | What runs |
|---|---|
| Pull request | lint, test, security scan, build |
| Merge to `main` | the same, then deploy to staging |
| Tag `vX.Y.Z` on `main` | the same, then GitHub release, then deploy to production |
| Actions > Rollback | redeploys an earlier release to production |

It detects Rust, Node, Python, Go and Swift. In each project:
- `scripts/deploy.sh <staging|production>` ships the files in `ci-dist/`. Without it nothing is deployed.
  Credentials come from the `DEPLOY_TOKEN` secret; set it on each environment.
- `scripts/{lint,test,build}.sh` optionally replace the detected defaults.
- Add `ci-dist/` and `.ci-venv/` to `.gitignore`.

Once per GitHub repository:
1. Settings > Environments: create `staging` and `production`; add a required reviewer to `production`.
2. Settings > Rules: protect `main` and require the test, security and build checks.
3. For Apple projects set variables `CI_OS` to `["macos-latest"]` and `BUILD_OS` to `macos-latest`.

Required reviewers on private repositories depend on your GitHub plan.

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
