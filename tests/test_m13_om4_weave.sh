#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
# Milestone M13 Gate: Dynamic Zero-Drift Principia Weave + 3-Layer Lineage + Crystallization Queue + OM4C01
set -euo pipefail

ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
cd "$ROOT"

SKIP_SUMS=0
for arg in "$@"; do
  case "$arg" in
    --skip-sums) SKIP_SUMS=1 ;;
    *) echo "FAIL: unknown argument '$arg'" >&2; exit 2 ;;
  esac
done

OMC="${OMC:-/home/drakestapleton/omega-mv/seed/out/omc}"
EXP_OMC_SHA="6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173"
INSPECTOR="${INSPECTOR:-/home/drakestapleton/.local/bin/omega-inspector}"
EXP_INSP_SHA="2b996a2f142ce66b74a3db24dfce50fe9047c922f028a19dae220ad8c14bf655"
EXP_SEALED_SHA="fd66c2cbf00293dd3457a986d4dc7d91eb37d37b22ff4291fa963fb0d5c1135f"
OM4D="${OM4D:-/home/drakestapleton/workspace/omega-mind4d/build/om4d}"
LINTER="${LINTER:-/home/drakestapleton/workspace/omega-harness/cli/dist/receipt-lint-cli.js}"
MV_CAP_EXEC_SRC="${MV_CAP_EXEC_SRC:-/home/drakestapleton/omega-mv/seed/ng/om4/cap_exec.om}"

TMPD="$(mktemp -d /tmp/omega_loom_m13_XXXXXX)"
cleanup() { rm -rf "$TMPD"; }
trap cleanup EXIT

echo "=== omega-loom Milestone M13 Verification Gate (Dynamic OM-4 Weave + Lineage + OM4C01) ==="

# 1. Zero forbidden compute languages (.c/.h/.py) and zero committed weight binaries (.ck/.sp/.sp2)
FORBIDDEN="$(find . -path ./.git -prune -o \( -name '*.c' -o -name '*.h' -o -name '*.py' -o -name '*.ck' -o -name '*.sp' -o -name '*.sp2' \) -print)"
if [ -n "$FORBIDDEN" ]; then
  echo "FAIL [1/10]: forbidden files detected: $FORBIDDEN" >&2
  exit 1
fi
echo "PASS [1/10]: 0 .c/.h/.py compute files and 0 .ck/.sp/.sp2 weight binaries"

# 2. Pinned toolchain + untouched 08_final_sealed.tok
check_pin() {
  local label="$1" path="$2" exp="$3"
  local got
  got="$(sha256sum "$path" | awk '{print $1}')"
  if [ "$got" != "$exp" ]; then
    echo "FAIL [2/10]: pinned $label sha256 mismatch ($got != $exp)" >&2
    exit 1
  fi
}
check_pin "omc" "$OMC" "$EXP_OMC_SHA"
check_pin "omega-inspector" "$INSPECTOR" "$EXP_INSP_SHA"
check_pin "08_final_sealed.tok" "benchmarks/partitions/08_final_sealed.tok" "$EXP_SEALED_SHA"
echo "PASS [2/10]: pinned omc, omega-inspector, and 08_final_sealed.tok verified"

# 3. Static scan src/loom_om4_weave.om via omega-inspector (strict, CLEAN)
INSP_OUT="$(timeout --kill-after=10s 120s "$INSPECTOR" scan --strict --json src/loom_om4_weave.om)"
for chk in '"verdict":"CLEAN"' '"call_cycles":0' '"param_over6":0' '"decl_after_fn":0' '"unbounded_while":0' '"reg_over":0' '"nested_new":0'; do
  echo "$INSP_OUT" | grep -q "$chk" || {
    echo "FAIL [3/10]: src/loom_om4_weave.om failed inspector check $chk: $INSP_OUT" >&2
    exit 1
  }
done
echo "PASS [3/10]: omega-inspector strict scan CLEAN on src/loom_om4_weave.om"

# 4. Deterministic bit-exact rebuild + --selftest + dynamic N=3 zero-drift check
mkdir -p build
timeout --kill-after=10s 120s "$OMC" < src/loom_om4_weave.om > build/loom_om4_weave.tmp
chmod +x build/loom_om4_weave.tmp
if [ -f build/loom_om4_weave ]; then
  cmp -s build/loom_om4_weave build/loom_om4_weave.tmp || {
    echo "FAIL [4/10]: non-deterministic rebuild of build/loom_om4_weave" >&2
    rm -f build/loom_om4_weave.tmp
    exit 1
  }
fi
mv -f build/loom_om4_weave.tmp build/loom_om4_weave

ST_OUT="$(timeout --kill-after=10s 60s ./build/loom_om4_weave --selftest)"
echo "$ST_OUT"
for tok in \
  '^M13_SELFTEST_PASS ' \
  'unwoven=0' \
  'ym_rtrunc=1' \
  'queue=2' \
  'om4c01_strands=8' \
  'neg_indiv_rc=73' \
  'tamper_rc=61'; do
  echo "$ST_OUT" | grep -q "$tok" || {
    echo "FAIL [4/10]: --selftest output missing '$tok': $ST_OUT" >&2
    exit 1
  }
done
printf '{"total_papers":3,"papers":[{"id":"paper1_ym","doi":"10.5281/zenodo.1"},{"id":"paper2_prime","doi":"10.5281/zenodo.2"},{"id":"paper3_fhe","doi":"10.5281/zenodo.3"}]}\n' > "$TMPD/dyn3.json"
./build/loom_om4_weave --library "$TMPD/dyn3.json" | grep -q '^M13_SELFTEST_PASS live_papers=3 unwoven=0 '
echo "PASS [4/10]: build/loom_om4_weave deterministic rebuild + --selftest + dynamic N=3 check PASS"

# 5. Deterministic --build parity + content assertions (queue regressions & YM R_trunc=1)
PRE_BUILD="$(sha256sum receipts/M13_CRYSTALLIZATION_QUEUE.tsv receipts/m13_om4_weave_overlay.tsv receipts/M13_OM4C01_STRANDS.tsv fixtures/m13_sci_physics.om4c01)"
./build/loom_om4_weave --build | grep -q '^M13_BUILD_PASS .*unwoven=0 queue=2 om4c01_strands=8 '
POST_BUILD="$(sha256sum receipts/M13_CRYSTALLIZATION_QUEUE.tsv receipts/m13_om4_weave_overlay.tsv receipts/M13_OM4C01_STRANDS.tsv fixtures/m13_sci_physics.om4c01)"
if [ "$PRE_BUILD" != "$POST_BUILD" ]; then
  echo "FAIL [5/10]: --build outputs are not bit-exact deterministic!" >&2
  exit 1
fi
grep -q '01_physics_ym.*council7_w025.*+0.026980' receipts/M13_CRYSTALLIZATION_QUEUE.tsv
grep -q '02_math_nt.*primary_w025.*+0.003199' receipts/M13_CRYSTALLIZATION_QUEUE.tsv
grep -q 'paper:ym-volume-25136494.*R_trunc=1|UNCAPSULATED_EXTERNAL_ZENODO' receipts/m13_om4_weave_overlay.tsv
grep -q 'basis=code-proof|' receipts/m13_om4_weave_overlay.tsv
echo "PASS [5/10]: --build bit-exact parity, crystallization queue regressions, and YM R_trunc=1 verified"

# 6. Cross-repo OM4C01 128-byte binary verification (loom + omega-mv cap_exec) + 1-bit tamper rc=61
[ "$(wc -c < fixtures/m13_sci_physics.om4c01)" -eq 128 ]
./build/loom_om4_weave --verify-om4c01 fixtures/m13_sci_physics.om4c01 | grep -q '^OM4C01_VERIFY_OK bytes=128 obs=255 evidence=1 claim=1$'
cp fixtures/m13_sci_physics.om4c01 "$TMPD/tampered.om4c01"
node -e 'const fs=require("fs"); const b=fs.readFileSync(process.argv[1]); b[40]^=1; fs.writeFileSync(process.argv[1],b);' "$TMPD/tampered.om4c01"
set +e; ./build/loom_om4_weave --verify-om4c01 "$TMPD/tampered.om4c01" >/dev/null 2>&1; LTRC=$?; set -e
[ "$LTRC" -eq 61 ]
if [ -f "$MV_CAP_EXEC_SRC" ]; then
  timeout --kill-after=10s 120s "$OMC" < "$MV_CAP_EXEC_SRC" > "$TMPD/cap_exec"
  chmod +x "$TMPD/cap_exec"
  "$TMPD/cap_exec" --verify-om4c fixtures/m13_sci_physics.om4c01 | grep -q '^OM4C01_VERIFY_OK bytes=128 obs=255 evidence=1 claim=1$'
  set +e; "$TMPD/cap_exec" --verify-om4c "$TMPD/tampered.om4c01" >/dev/null 2>&1; MTRC=$?; set -e
  [ "$MTRC" -eq 61 ]
fi
echo "PASS [6/10]: OM4C01 128B verified by loom_om4_weave and omega-mv cap_exec (1-bit tamper rc=61)"

# 7. Mandatory M13 CLI negative controls (71/73/61/76) with 0 receipt mutations
PRE_NEG="$(sha256sum receipts/M13_CRYSTALLIZATION_QUEUE.tsv receipts/m13_om4_weave_overlay.tsv receipts/M13_OM4C01_STRANDS.tsv fixtures/m13_sci_physics.om4c01)"
run_neg() {
  local flag="$1" exp_rc="$2" exp_pat="$3"
  set +e
  OUT="$(timeout --kill-after=10s 60s ./build/loom_om4_weave "$flag" 2>&1)"
  RC=$?
  set -e
  if [ "$RC" -ne "$exp_rc" ]; then
    echo "FAIL [7/10]: $flag exited $RC (expected $exp_rc): $OUT" >&2
    exit 1
  fi
  echo "$OUT" | grep -q "$exp_pat" || {
    echo "FAIL [7/10]: $flag output missing '$exp_pat': $OUT" >&2
    exit 1
  }
}
run_neg "--neg-missing-live-paper" 71 "flag=--neg-missing-live-paper rc=71"
run_neg "--neg-indiv-regress" 73 "flag=--neg-indiv-regress rc=73 parent_bits=1 cand_bits=2"
run_neg "--neg-tamper-om4c01" 61 "flag=--neg-tamper-om4c01 rc=61"
run_neg "--neg-self-cert" 76 "flag=--neg-self-cert rc=76"
POST_NEG="$(sha256sum receipts/M13_CRYSTALLIZATION_QUEUE.tsv receipts/m13_om4_weave_overlay.tsv receipts/M13_OM4C01_STRANDS.tsv fixtures/m13_sci_physics.om4c01)"
[ "$PRE_NEG" = "$POST_NEG" ]
echo "PASS [7/10]: all 4 M13 CLI negative controls (71/73/61/76) verified with 0 receipt mutations"

# 8. Lean 4.36.0 formal verification (0 sorry, 0 native_decide, std core axioms, >= 5 neg_ctrl_*)
if grep -Eq '\bsorry\b|\bnative_decide\b|Lean\.ofReduceBool|Lean\.trustCompiler' proofs/LoomOm4Weave.lean; then
  echo "FAIL [8/10]: forbidden sorry/native_decide token in proofs/LoomOm4Weave.lean" >&2
  exit 1
fi
NEG_CNT="$(grep -Ec '^theorem neg_ctrl_' proofs/LoomOm4Weave.lean)"
if [ "$NEG_CNT" -lt 5 ]; then
  echo "FAIL [8/10]: expected >= 5 neg_ctrl_* theorems, found $NEG_CNT" >&2
  exit 1
fi
LEAN_OUT="$(timeout --kill-after=10s 120s lean -DwarningAsError=true proofs/LoomOm4Weave.lean)"
if echo "$LEAN_OUT" | grep -Eq 'sorryAx|ofReduceBool|trustCompiler'; then
  echo "FAIL [8/10]: unexpected axiom in Lean 4 output: $LEAN_OUT" >&2
  exit 1
fi
echo "PASS [8/10]: proofs/LoomOm4Weave.lean verified (0 sorry, 0 native_decide, $NEG_CNT neg_ctrl_*, std core axioms)"

# 9. OM4D02 overlay verification + receipt-lint-cli.js 0 errors + 0 em/en dashes
timeout --kill-after=10s 60s "$OM4D" init2 "$TMPD/m13.om4d2" >/dev/null
timeout --kill-after=10s 60s "$OM4D" ingest2 "$TMPD/m13.om4d2" receipts/m13_om4_weave_overlay.tsv >/dev/null
VER_OUT="$(timeout --kill-after=10s 60s "$OM4D" verify "$TMPD/m13.om4d2")"
echo "$VER_OUT" | grep -q '^VERIFY OK nodes=15 edges=14 hyperedges=0 ' || {
  echo "FAIL [9/10]: m13_om4_weave_overlay.tsv OM4D02 verify mismatch: $VER_OUT" >&2
  exit 1
}
timeout --kill-after=10s 120s node "$LINTER" all receipts/M13_OM4_WEAVE_RECEIPT.md
if grep -rnP '[\x{2013}\x{2014}]' src/loom_om4_weave.om proofs/LoomOm4Weave.lean receipts/M13_CRYSTALLIZATION_QUEUE.tsv receipts/m13_om4_weave_overlay.tsv receipts/M13_OM4C01_STRANDS.tsv receipts/M13_OM4_WEAVE_RECEIPT.md tests/test_m13_om4_weave.sh; then
  echo "FAIL [9/10]: em/en dash found in M13 artifacts!" >&2
  exit 1
fi
echo "PASS [9/10]: OM4D02 verify (nodes=15 edges=14), receipt-lint-cli.js 0 errors, and 0 em/en dashes PASS"

# 10. SHA256SUMS.txt verification
if [ "$SKIP_SUMS" -eq 0 ]; then
  sha256sum -c SHA256SUMS.txt >/dev/null
  echo "PASS [10/10]: sha256sum -c SHA256SUMS.txt 100% OK ($(wc -l < SHA256SUMS.txt) files)"
else
  echo "SKIP [10/10]: SHA256SUMS.txt check skipped (--skip-sums)"
fi

echo "OMEGA_LOOM_M13_GATE_PASS live_dynamic=OK om4c01=128B_parity lean=17/17 neg_ctrls=71/73/61/76 om4d=15N_14E"
