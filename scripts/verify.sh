#!/usr/bin/env bash
# Needs: brew install actionlint shellcheck (actionlint runs shellcheck on run: steps).
set -euo pipefail
cd "$(dirname "$0")/.."
actionlint -oneline
shellcheck -f gcc scripts/*.sh .githooks/*
