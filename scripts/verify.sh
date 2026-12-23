#!/usr/bin/env bash
# Needs: brew install actionlint shellcheck (actionlint runs shellcheck on run: steps).
set -euo pipefail
cd "$(dirname "$0")/.."
actionlint -oneline
shellcheck -f gcc scripts/*.sh
python3 - <<'PY'
import glob, sys
try:
    import yaml
except ImportError:
    print("PyYAML not installed; skipping YAML syntax check", file=sys.stderr)
    sys.exit(0)
for p in sorted(glob.glob(".github/workflows/*.yml") + glob.glob(".github/workflows/*.yaml")):
    with open(p) as f:
        yaml.safe_load(f)
PY
