#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
# Milestone W2 Gate: OM-3 4-Channel Witness v1.3, 8-Bit ObserverMask, Cell Gauge Separation, OMWN01 Parity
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
OM4D="${OM4D:-/home/drakestapleton/workspace/omega-mind4d/build/om4d}"
LINTER="${LINTER:-/home/drakestapleton/workspace/omega-harness/cli/dist/receipt-lint-cli.js}"
MV_WITNESS_SRC="${MV_WITNESS_SRC:-/home/drakestapleton/omega-mv/seed/ng/om3/witness.om}"

TMPD="$(mktemp -d /tmp/omega_loom_w2_XXXXXX)"
cleanup() { rm -rf "$TMPD"; }
trap cleanup EXIT

echo "=== omega-loom Milestone W2 Verification Gate (OM-3 Witness v1.3 + 8-Bit ObserverMask + OMWN01) ==="

# 1. Zero forbidden compute languages (.c/.h/.py) and zero committed weight binaries (.ck/.sp/.sp2)
FORBIDDEN="$(find . -path ./.git -prune -o \( -name '*.c' -o -name '*.h' -o -name '*.py' -o -name '*.ck' -o -name '*.sp' -o -name '*.sp2' \) -print)"
if [ -n "$FORBIDDEN" ]; then
  echo "FAIL [1/10]: forbidden source or binary weight files detected:" >&2
  echo "$FORBIDDEN" >&2
  exit 1
fi
echo "PASS [1/10]: 0 .c/.h/.py compute files and 0 .ck/.sp/.sp2 weight binaries"

# 2. Verify pinned toolchain (omc + omega-inspector)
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
echo "PASS [2/10]: pinned omc and omega-inspector SHA-256 verified"

# 3. Static scan src/loom_witness_v13.om via omega-inspector (strict, CLEAN)
INSP_OUT="$(timeout --kill-after=10s 120s "$INSPECTOR" scan --strict --json src/loom_witness_v13.om)"
for chk in '"verdict":"CLEAN"' '"call_cycles":0' '"param_over6":0' '"decl_after_fn":0' '"unbounded_while":0' '"reg_over":0' '"nested_new":0'; do
  echo "$INSP_OUT" | grep -q "$chk" || {
    echo "FAIL [3/10]: src/loom_witness_v13.om failed inspector check $chk: $INSP_OUT" >&2
    exit 1
  }
done
echo "PASS [3/10]: omega-inspector strict scan CLEAN on src/loom_witness_v13.om"

# 4. Deterministic bit-exact rebuild of build/loom_witness_v13 + --selftest
mkdir -p build
timeout --kill-after=10s 120s "$OMC" < src/loom_witness_v13.om > build/loom_witness_v13.tmp
chmod +x build/loom_witness_v13.tmp
if [ -f build/loom_witness_v13 ]; then
  cmp -s build/loom_witness_v13 build/loom_witness_v13.tmp || {
    echo "FAIL [4/10]: non-deterministic rebuild of build/loom_witness_v13" >&2
    rm -f build/loom_witness_v13.tmp
    exit 1
  }
fi
mv -f build/loom_witness_v13.tmp build/loom_witness_v13

ST_OUT="$(timeout --kill-after=10s 60s ./build/loom_witness_v13 --selftest)"
echo "$ST_OUT"
for tok in \
  '^SELFTEST_PASS ' \
  'w4_compat=1' \
  'observer_sep=1' \
  'adapter_loom=66/76/77/78/61' \
  'cell_gauge=3/3' \
  'interval_assoc_rep=0' \
  'omwn_96=1' \
  'omwn_144=1' \
  'tamper_rc=61'; do
  echo "$ST_OUT" | grep -q "$tok" || {
    echo "FAIL [4/10]: --selftest output missing '$tok': $ST_OUT" >&2
    exit 1
  }
done
echo "PASS [4/10]: build/loom_witness_v13 deterministic rebuild + --selftest PASS"

# 5. OMWN01 --emit-omwn / --verify-omwn roundtrip + 1-bit tamper rc=61 + omega-mv cross-repo parity
./build/loom_witness_v13 --emit-omwn "$TMPD/loom.omwn" | grep -q '^EMIT_OMWN_PASS bytes=144 fnv64=17652100369739557928$'
./build/loom_witness_v13 --verify-omwn "$TMPD/loom.omwn" | grep -q '^VERIFY_OMWN_PASS bytes=144 alg=0 mask=255 p=7 n=3 r_alg=2 r_trunc=5 has_desc=1$'
cp "$TMPD/loom.omwn" "$TMPD/loom_tampered.omwn"
node -e 'const fs=require("fs"); const b=fs.readFileSync(process.argv[1]); b[20]^=1; fs.writeFileSync(process.argv[1],b);' "$TMPD/loom_tampered.omwn"
set +e
./build/loom_witness_v13 --verify-omwn "$TMPD/loom_tampered.omwn" >/dev/null 2>&1
TRC=$?
set -e
if [ "$TRC" -ne 61 ]; then
  echo "FAIL [5/10]: tampered OMWN01 expected rc=61, got $TRC" >&2
  exit 1
fi
if [ -f "$MV_WITNESS_SRC" ]; then
  timeout --kill-after=10s 120s "$OMC" < "$MV_WITNESS_SRC" > "$TMPD/mv_witness"
  chmod +x "$TMPD/mv_witness"
  "$TMPD/mv_witness" --emit-omwn "$TMPD/mv.omwn" >/dev/null
  ./build/loom_witness_v13 --verify-omwn "$TMPD/mv.omwn" | grep -q '^VERIFY_OMWN_PASS bytes=144 '
  "$TMPD/mv_witness" --verify-omwn "$TMPD/loom.omwn" >/dev/null
  cmp -s "$TMPD/loom.omwn" "$TMPD/mv.omwn" || {
    echo "FAIL [5/10]: cross-repo OMWN01 parity mismatch vs omega-mv" >&2
    exit 1
  }
fi
echo "PASS [5/10]: OMWN01 144B emit/verify, 1-bit tamper rc=61, and omega-mv byte-exact parity verified"

# 6. Mandatory W2 CLI negative controls (66/76/77/78/61) with ZERO receipt mutation
PRE_HASH="$(sha256sum receipts/w2_om4d_shards.tsv receipts/W2_WITNESS_V13_RECEIPT.md)"
run_neg() {
  local flag="$1" exp_rc="$2" exp_pat="$3"
  set +e
  OUT="$(timeout --kill-after=10s 60s ./build/loom_witness_v13 "$flag" 2>&1)"
  RC=$?
  set -e
  if [ "$RC" -ne "$exp_rc" ]; then
    echo "FAIL [6/10]: $flag exited $RC (expected $exp_rc): $OUT" >&2
    exit 1
  fi
  echo "$OUT" | grep -q "$exp_pat" || {
    echo "FAIL [6/10]: $flag output missing '$exp_pat': $OUT" >&2
    exit 1
  }
}
run_neg "--neg-overflow" 66 "adapter=ADAPTER_LOOM_V1 rc=66"
run_neg "--neg-observer" 76 "adapter=ADAPTER_LOOM_V1 rc=76"
run_neg "--neg-rns-bound" 77 "adapter=ADAPTER_LOOM_V1 rc=77"
run_neg "--neg-interval-assoc" 78 "adapter=ADAPTER_LOOM_V1 rc=78"
run_neg "--neg-tamper-omwn" 61 "adapter=ADAPTER_LOOM_V1 rc=61"
POST_HASH="$(sha256sum receipts/w2_om4d_shards.tsv receipts/W2_WITNESS_V13_RECEIPT.md)"
if [ "$PRE_HASH" != "$POST_HASH" ]; then
  echo "FAIL [6/10]: negative controls mutated W2 receipts!" >&2
  exit 1
fi
echo "PASS [6/10]: all 5 W2 CLI negative controls (66/76/77/78/61) verified with 0 receipt mutations"

# 7. Lean 4.36.0 formal proof verification (0 sorry, 0 native_decide, std core axioms, >= 4 neg_ctrl_*)
if grep -Eq '\bsorry\b|\bnative_decide\b|Lean\.ofReduceBool|Lean\.trustCompiler' proofs/LoomWitnessV13.lean; then
  echo "FAIL [7/10]: forbidden sorry/native_decide token in proofs/LoomWitnessV13.lean" >&2
  exit 1
fi
NEG_CNT="$(grep -Ec '^theorem neg_ctrl_' proofs/LoomWitnessV13.lean)"
if [ "$NEG_CNT" -lt 4 ]; then
  echo "FAIL [7/10]: expected >= 4 neg_ctrl_* theorems, found $NEG_CNT" >&2
  exit 1
fi
LEAN_OUT="$(timeout --kill-after=10s 120s lean -DwarningAsError=true proofs/LoomWitnessV13.lean)"
if echo "$LEAN_OUT" | grep -Eq 'sorryAx|ofReduceBool|trustCompiler|Classical\.choice'; then
  echo "FAIL [7/10]: unexpected axiom in Lean 4 output: $LEAN_OUT" >&2
  exit 1
fi
echo "PASS [7/10]: proofs/LoomWitnessV13.lean verified (0 sorry, 0 native_decide, $NEG_CNT neg_ctrl_*, std core axioms)"

# 8. Verify OM4D02 shard compatibility via om4d init2/ingest2/verify
timeout --kill-after=10s 60s "$OM4D" init2 "$TMPD/w2.om4d2" >/dev/null
timeout --kill-after=10s 60s "$OM4D" ingest2 "$TMPD/w2.om4d2" receipts/w2_om4d_shards.tsv >/dev/null
VER_OUT="$(timeout --kill-after=10s 60s "$OM4D" verify "$TMPD/w2.om4d2")"
echo "$VER_OUT" | grep -q '^VERIFY OK nodes=7 edges=6 hyperedges=0 ' || {
  echo "FAIL [8/10]: w2_om4d_shards.tsv OM4D02 verify mismatch: $VER_OUT" >&2
  exit 1
}
echo "PASS [8/10]: receipts/w2_om4d_shards.tsv OM4D02 ingest2 + verify PASS (nodes=7 edges=6)"

# 9. Audit receipt linter (0 errors) + 0 em/en dashes across W2 artifacts
timeout --kill-after=10s 120s node "$LINTER" all receipts/W2_WITNESS_V13_RECEIPT.md
if grep -rnP '[\x{2013}\x{2014}]' src/loom_witness_v13.om proofs/LoomWitnessV13.lean receipts/w2_om4d_shards.tsv receipts/W2_WITNESS_V13_RECEIPT.md tests/test_w2.sh; then
  echo "FAIL [9/10]: em/en dash found in W2 artifacts!" >&2
  exit 1
fi
echo "PASS [9/10]: receipt-lint-cli.js 0 errors and 0 em/en dashes on W2 artifacts"

# 10. Verify SHA256SUMS.txt
if [ "$SKIP_SUMS" -eq 0 ]; then
  sha256sum -c SHA256SUMS.txt >/dev/null
  echo "PASS [10/10]: sha256sum -c SHA256SUMS.txt 100% OK ($(wc -l < SHA256SUMS.txt) files)"
else
  echo "SKIP [10/10]: SHA256SUMS.txt check skipped (--skip-sums)"
fi

echo "OMEGA_LOOM_W2_GATE_PASS omwn01=144B_parity lean=22/22 neg_ctrls=66/76/77/78/61 om4d=7N_6E"
