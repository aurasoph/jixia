#!/usr/bin/env bash
# Regression test: Jixia must not change what a module-system file elaborates to.
#
#   Repro/A.lean      must dump with no errors. It fails if the declaration hook's exceptions
#                     reach the command (`macro` in a module file: "invalid syntax node kind",
#                     "Unknown constant ...«termSort⋆»"), or if Elab.async is forced off
#                     (`@[csimp] private` under backward.privateInPublic: "must be public").
#   Repro/Broken.lean must report exactly one error: with Elab.async on, proof errors arrive in
#                     snapshot tasks and must still be printed.
#
# usage: tests/module-system/check.sh [path/to/jixia]   (run `lake build jixia` first)
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
jixia=$(realpath "${1:-$here/../../.lake/build/bin/jixia}")
out=$(mktemp -d)
trap 'rm -rf -- "$out"' EXIT
cd "$here"
lake build Repro.Star >/dev/null
status=0
for spec in A:0 Broken:1; do
  module=${spec%:*} want=${spec#*:}
  lake env "$jixia" -i -d "$out/$module.decl.json" -a "$out/$module.ast.json" \
    "Repro/$module.lean" >"$out/$module.log" 2>&1 || true
  got=$(grep -cE '(^|: )error' "$out/$module.log" || true)
  if [[ $got == "$want" && -s $out/$module.decl.json && -s $out/$module.ast.json ]]; then
    echo "ok   $module: $got error(s)"
  else
    echo "FAIL $module: $got error(s), expected $want"
    cat "$out/$module.log"
    status=1
  fi
done
exit $status
