#!/usr/bin/env bash
# Static trust audit of the Resolution Lean sources.
# Usage: claude/static_audit.sh /path/to/unpacked/Resolution
# Reads files only; runs nothing from inside the source tree.
set -euo pipefail
P="${1:?path to unpacked Resolution/ directory}"

echo "== toolchain / config"
cat "$P/lean-toolchain"
grep -n -E 'rev|moreLeanArgs|weakLeanArgs|moreLinkArgs|plugins|dynlib|extern_lib|precompile' "$P/lakefile.toml" || true

echo "== file and line counts"
find "$P" -name '*.lean' | wc -l
find "$P" -name '*.lean' -print0 | xargs -0 cat | wc -l
echo "non-.lean files:"; find "$P" -type f ! -name '*.lean'

echo "== escape hatches (all should be 0)"
for pat in '\bsorry\b' '\badmit\b' '\baxiom\b' '\bopaque\b' 'native_decide' 'implemented_by' \
           '@\[extern' '\bunsafe\b' 'ofReduceBool' 'trustCompiler' 'skipKernelTC' \
           '\brun_cmd\b' '\brun_elab\b' '\binitialize\b' 'addDecl' 'Environment' \
           '^\s*elab\b' '^\s*macro\b' '^\s*syntax\b' 'macro_rules' '^\s*notation' \
           'import Lean' 'open Lean\b' '\bLean\.' 'Meta\.' 'partial def' 'csimp'; do
  n=$( (grep -rP --include='*.lean' -c "$pat" "$P" || true) | awk -F: '{s+=$2} END {print s+0}')
  printf '%-22s %s\n' "$pat" "$n"
done

echo "== imports outside Mathlib/Batteries/project (should be empty)"
grep -rhP --include='*.lean' '^import ' "$P" \
  | grep -v -E '^import (Mathlib|Batteries|Desingularization|LargeCharacteristic|Together|WeakFactorisation|Foliation|ResolutionCharZero)' \
  | sort | uniq -c || true

echo "== set_option usage"
grep -rhoP --include='*.lean' 'set_option\s+[\w.]+' "$P" | sort | uniq -c | sort -rn
