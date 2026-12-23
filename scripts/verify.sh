#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
if command -v actionlint >/dev/null 2>&1; then
  actionlint
else
  echo "actionlint not installed; skipping workflow lint" >&2
fi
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
    print(f"OK {p}")
PY
