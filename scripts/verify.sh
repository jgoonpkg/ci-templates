#!/usr/bin/env bash
# Needs: brew install actionlint shellcheck (actionlint runs shellcheck on run: steps).
set -euo pipefail
cd "$(dirname "$0")/.."
actionlint -oneline
actionlint -oneline starter/files/.github/workflows/*.yml
shellcheck -f gcc scripts/*.sh .githooks/* starter/apply.sh starter/files/ci/run.sh tests/starter.sh
