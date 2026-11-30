#!/usr/bin/env bash
# Run every quality gate of DESIGN.md and the test suite. Prints one line per gate and exits
# non-zero if any gate fails.
#
#   scripts/check.sh              # all local gates
#   scripts/check.sh --leanpool   # also check CGMS/Basic against a fresh LeanPool clone
#   scripts/check.sh --replay     # also replay the library through the kernel (leanchecker)
#   scripts/check.sh --text-only  # only the fast text gates (headers, commands, lengths)
set -uo pipefail
cd "$(dirname "$0")/.."

LEANPOOL=0; REPLAY=0; TEXT_ONLY=0
for a in "$@"; do
  case "$a" in
    --leanpool) LEANPOOL=1 ;;
    --replay) REPLAY=1 ;;
    --text-only) TEXT_ONLY=1 ;;
    *) echo "unknown option $a"; exit 2 ;;
  esac
done

FAILED=()
LOG="$(mktemp -d)"
gate() { # gate NAME COMMAND...
  local name="$1"; shift
  printf '%-34s' "$name"
  if "$@" >"$LOG/$name.log" 2>&1; then echo "PASS"; else echo "FAIL (log: $LOG/$name.log)"; FAILED+=("$name"); fi
}

LIB_FILES=$( (echo CGMS.lean; git ls-files 'CGMS/*.lean') )
MODULES=$(echo "$LIB_FILES" | sed 's/\.lean$//; s#/#.#g')

# 1. Builds and tests.
if [[ $TEXT_ONLY -eq 0 ]]; then
  gate "build (strict linters)"   bash -c 'lake build 2>&1 | tee /dev/stderr | grep -q "Build completed successfully"'
  gate "tests (lake test)"        lake test
  gate "declaration linter"       lake lint
  gate "text-style linter"        lake exe lint-style $MODULES
  gate "bibliography"             bash .lake/packages/mathlib/scripts/lint-bib.sh
  rm -f docs/references.bib.old
fi

# 2. Text gates on the library sources.
header_ok() {
  local expected
  expected=$'/-\nCopyright (c) 2026 Brian Sanders. All rights reserved.\nReleased under Apache 2.0 license as described in the file LICENSE.\nAuthors: Brian Sanders\n-/'
  local f bad=0
  for f in $LIB_FILES; do
    [[ "$(head -n 5 "$f")" == "$expected" ]] || { echo "bad header: $f"; bad=1; }
  done
  return $bad
}
forbidden_absent() {
  ! grep -nE '\bsorry\b|\badmit\b|native_decide|set_option|nolint|^#(eval|check|print|exit)|^axiom |^import Mathlib$|^public import Mathlib$' $LIB_FILES
}
lengths_ok() {
  local bad=0 f n
  for f in $LIB_FILES; do
    n=$(wc -l < "$f"); [[ $n -le 1500 ]] || { echo "file over 1500 lines: $f ($n)"; bad=1; }
  done
  # Declarations (from one declaration keyword to the next) of at most 200 lines.
  for f in $LIB_FILES; do
    awk -v F="$f" '
      /^(private |protected |noncomputable |@\[[^]]*\] )*(theorem|lemma|def|instance|abbrev) /{
        if (n != "" && NR - s > 200) print F ": " n " (" NR - s " lines)"; s = NR; n = $2 " " $3 }
      END { if (n != "" && NR - s + 1 > 200) print F ": " n " (" NR - s + 1 " lines)" }' "$f"
  done | grep . && bad=1
  return $bad
}
root_imports_all() {
  # Every library module must be publicly imported by the root `CGMS.lean`, so that
  # `import CGMS` gives downstream users the whole library.
  local m bad=0
  for m in $(git ls-files 'CGMS/*.lean' | sed 's/\.lean$//; s#/#.#g'); do
    grep -qx "public import $m" CGMS.lean || { echo "not imported by CGMS.lean: $m"; bad=1; }
  done
  return $bad
}
gate "copyright headers"        header_ok
gate "root imports every module" root_imports_all
gate "no forbidden commands"    forbidden_absent
gate "file and proof lengths"   lengths_ok

# 3. Optional gates.
if [[ $REPLAY -eq 1 ]]; then
  # `leanchecker M` checks every module whose name has `M` as a prefix, in one process, and
  # crashes when given a prefix of many modules; so replay each module whose name is not a prefix
  # of another one separately, and replay `CGMS.Main` (a prefix of `CGMS.Main.*`) with `--fresh`,
  # which re-checks it together with everything it imports, Mathlib included.
  replay_each() {
    local m bad=0
    for m in $MODULES; do
      if echo "$MODULES" | grep -q "^$m\."; then continue; fi
      lake env leanchecker "$m" >/dev/null 2>&1 || { echo "replay failed: $m"; bad=1; }
    done
    return $bad
  }
  gate "kernel replay (each module)" replay_each
  gate "kernel replay (fresh, Main)" bash -c 'ulimit -s unlimited; lake env leanchecker --fresh CGMS.Main'
fi
if [[ $LEANPOOL -eq 1 ]]; then
  gate "CGMS/Basic = LeanPool FiniteRamsey" scripts/check-leanpool-sync.sh
fi

echo
if [[ ${#FAILED[@]} -eq 0 ]]; then echo "all gates passed"; else echo "FAILED: ${FAILED[*]}"; exit 1; fi
