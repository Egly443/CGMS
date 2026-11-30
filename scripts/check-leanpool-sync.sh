#!/usr/bin/env bash
# Check that CGMS/Basic is still a verbatim copy of LeanPool's FiniteRamsey project, so that the
# LeanPool configuration (CGMS/Basic replaced by `import LeanPool.FiniteRamsey...`) is exact.
#
# Usage: scripts/check-leanpool-sync.sh [PATH-TO-lean-pool-CHECKOUT]
# Without an argument it makes a shallow sparse clone of https://github.com/LeanPool/lean-pool.
set -euo pipefail
cd "$(dirname "$0")/.."
POOL="${1:-}"
if [[ -z "$POOL" ]]; then
  POOL="$(mktemp -d)/lean-pool"
  echo "cloning LeanPool (sparse) into $POOL"
  git clone -q --depth 1 --filter=blob:none --sparse https://github.com/LeanPool/lean-pool "$POOL"
  git -C "$POOL" sparse-checkout set LeanPool/FiniteRamsey
fi
echo "LeanPool commit: $(git -C "$POOL" log -1 --format='%h %ci' 2>/dev/null || echo unknown)"
status=0
for f in CGMS/Basic/*.lean; do
  b="$(basename "$f")"
  theirs="$POOL/LeanPool/FiniteRamsey/$b"
  if [[ ! -f "$theirs" ]]; then
    echo "MISSING in LeanPool: $b"; status=1; continue
  fi
  if diff -q <(sed 's/CGMS\.Basic/LeanPool.FiniteRamsey/g' "$f") "$theirs" >/dev/null; then
    echo "identical: $b"
  else
    echo "DIFFERS:   $b"; status=1
  fi
done
exit $status
