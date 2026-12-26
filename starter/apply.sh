#!/usr/bin/env bash
# Usage: apply.sh <project folder>. Copies the pipeline in; never overwrites.
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
target="${1:?usage: apply.sh <project folder>}"
[[ -d $target ]] || { echo "Not a folder: $target" >&2; exit 1; }
target="$(cd "$target" && pwd)"
cd "$here/files"
find . -type f ! -name .DS_Store | sed 's|^\./||' | while read -r f; do
    if [[ -e $target/$f ]]; then
        echo "Skipped, already there: $f"
    else
        mkdir -p "$target/$(dirname "$f")"
        cp "$f" "$target/$f"
        echo "Added: $f"
    fi
done
