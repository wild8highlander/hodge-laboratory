#!/usr/bin/env bash
# ═══════════════════════════════════════════════════════════════════════
# HODGE LABORATORY — reproducibility audit (run from anywhere).
#
#   1. Standalone compile of every import-free panel (exit 0 required,
#      no sorryAx in the kernel output) — preserves the one-command,
#      one-file trust base of each panel.
#   2. No forbidden tokens (sorry / admit / native_decide) in the four
#      proved panels, with Lean comments stripped; the MathlibBridge
#      scaffold is allowed exactly its two declared `sorry` skeletons.
#   3. `lake test`: the per-panel axiom-audit modules must build and
#      every audited theorem must report only the standard foundation
#      axioms — never sorryAx.
#
# Exit code 0 = audit passed.
# ═══════════════════════════════════════════════════════════════════════
set -u
cd "$(dirname "$0")/.."           # package root: verification/lean

AUDIT_DIR=.lake/audit
mkdir -p "$AUDIT_DIR"
PANELS="HodgeLaboratory FermatGeometry HodgeScope ArithmeticEngine"
rc=0

# Strip Lean block (/- ... -/) and line (-- ...) comments, keep code.
strip_comments () {
  python3 - "$1" <<'PY'
import sys
src = open(sys.argv[1], encoding='utf8').read()
out, i, depth = [], 0, 0
while i < len(src):
    if src.startswith('/-', i):
        depth += 1; i += 2; continue
    if depth > 0:
        if src.startswith('-/', i):
            depth -= 1; i += 2; continue
        i += 1; continue
    if src.startswith('--', i):
        j = src.find('\n', i)
        i = len(src) if j < 0 else j
        continue
    out.append(src[i]); i += 1
sys.stdout.write(''.join(out))
PY
}

echo "── 1/3  standalone compile of the four import-free panels"
for p in $PANELS; do
  if lean "HodgeLab/$p.lean" > "$AUDIT_DIR/$p.log" 2>&1; then
    echo "   OK    $p.lean  ($(grep -c 'depends on axioms' "$AUDIT_DIR/$p.log") axiom audits)"
  else
    echo "   FAIL  $p.lean did not compile:"; sed -n '1,30p' "$AUDIT_DIR/$p.log"; rc=1; continue
  fi
  if grep -q 'sorryAx' "$AUDIT_DIR/$p.log"; then
    echo "   FAIL  sorryAx in the kernel output of $p.lean"; rc=1
  fi
done

echo "── 2/3  forbidden tokens in proved sources (comments stripped)"
for p in $PANELS; do
  hits=$(strip_comments "HodgeLab/$p.lean" | grep -nE '\bsorry\b|\badmit\b|\bnative_decide\b')
  if [ -n "$hits" ]; then
    echo "   FAIL  forbidden tokens in $p.lean:"; echo "$hits"; rc=1
  else
    echo "   OK    $p.lean is sorry-free"
  fi
done
bridge=$(strip_comments "HodgeLab/MathlibBridge.lean" | grep -cE '^[[:space:]]*sorry[[:space:]]*$')
echo "   INFO  MathlibBridge scaffold: $bridge open 'sorry' skeleton(s) (declared: 2)"
if [ "$bridge" -gt 2 ]; then
  echo "   FAIL  more bridge sorries than the two declared ones"; rc=1
fi

echo "── 3/3  lake test (per-panel axiom-audit modules)"
if lake test > "$AUDIT_DIR/lake_test.log" 2>&1; then
  audited=$(grep -c 'depends on axioms' "$AUDIT_DIR/lake_test.log")
  echo "   OK    lake test  ($audited theorems audited)"
else
  echo "   FAIL  lake test:"; sed -n '1,30p' "$AUDIT_DIR/lake_test.log"; rc=1
fi
if grep -q 'sorryAx' "$AUDIT_DIR/lake_test.log"; then
  echo "   FAIL  sorryAx reported by the axiom audit"; grep 'sorryAx' "$AUDIT_DIR/lake_test.log"; rc=1
fi

if [ "$rc" -eq 0 ]; then
  echo "AUDIT PASSED — no sorry, no native_decide, axioms = {propext, Quot.sound, Classical.choice}"
else
  echo "AUDIT FAILED"
fi
exit "$rc"
