#!/usr/bin/env bash
# Usage: tests/starter.sh [rust] [python]. Default: both.
# Applies the starter kit to a copy of each fixture and runs its lint, test and build stages.
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
[[ $# -gt 0 ]] || set -- rust python
for name in "$@"; do
    project="$tmp/$name"
    mkdir -p "$project/.github"
    (cd "$root/tests/$name-fixture" && git ls-files -z | xargs -0 tar cf -) | tar xf - -C "$project"
    echo "keep me" > "$project/.github/dependabot.yml"
    bash "$root/starter/apply.sh" "$project"
    [[ $(cat "$project/.github/dependabot.yml") == "keep me" ]] || { echo "apply.sh overwrote a file" >&2; exit 1; }
    [[ -f $project/.github/workflows/ci-cd.yml ]] || { echo "apply.sh did not copy the pipeline" >&2; exit 1; }
    bash "$project/ci/run.sh" all
    [[ -n $(ls -A "$project/ci-dist") ]] || { echo "the $name build released nothing" >&2; exit 1; }
done
if bash "$root/starter/apply.sh" "$tmp/missing" 2>/dev/null; then echo "apply.sh accepted a missing folder" >&2; exit 1; fi
echo "Starter kit passed."
