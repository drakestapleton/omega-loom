#!/usr/bin/env bash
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

TMPD="$(mktemp -d /tmp/omega_loom_w1_XXXXXX)"
cleanup() { rm -rf "$TMPD"; }
trap cleanup EXIT

echo "=== omega-loom Milestone W1 Verification Gate (Omega Witness Numbers W_6 + Sedenions) ==="

# 1. Zero forbidden compute languages (.c/.h/.py) and zero committed weight binaries (.ck/.sp/.sp2)
FORBIDDEN="$(find . -path ./.git -prune -o \( -name '*.c' -o -name '*.h' -o -name '*.py' -o -name '*.ck' -o -name '*.sp' -o -name '*.sp2' \) -print)"
if [ -n "$FORBIDDEN" ]; then
  echo "FAIL: forbidden source or binary weight files detected in repository:" >&2
  echo "$FORBIDDEN" >&2
  exit 1
fi
echo "PASS [1/8]: 0 .c/.h/.py compute files and 0 .ck/.sp/.sp2 weight binaries in repository"

# 2. Verify pinned toolchain (omc + omega-inspector)
check_pin() {
  local label="$1" path="$2" exp="$3"
  local got
  got="$(sha256sum "$path" | awk '{print $1}')"
  if [ "$got" != "$exp" ]; then
    echo "FAIL: pinned $label sha256 mismatch ($got != $exp)" >&2
    exit 1
  fi
}
check_pin "omc" "$OMC" "$EXP_OMC_SHA"
check_pin "omega-inspector" "$INSPECTOR" "$EXP_INSP_SHA"
echo "PASS [2/8]: pinned omc and omega-inspector SHA-256 verified"

# 3. Static scan src/loom_witness_num.om via omega-inspector (strict, CLEAN, call_cycles=0)
INSP_OUT="$(timeout --kill-after=10s 120s "$INSPECTOR" scan --strict --json src/loom_witness_num.om)"
for chk in '"verdict":"CLEAN"' '"call_cycles":0' '"param_over6":0' '"decl_after_fn":0' '"unbounded_while":0' '"reg_over":0' '"nested_new":0'; do
  echo "$INSP_OUT" | grep -q "$chk" || {
    echo "FAIL: src/loom_witness_num.om failed inspector check $chk: $INSP_OUT" >&2
    exit 1
  }
done
echo "PASS [3/8]: omega-inspector strict scan CLEAN (call_cycles=0) on src/loom_witness_num.om"

# 4. Deterministic bit-exact rebuild of build/loom_witness_num + --selftest
mkdir -p build
timeout --kill-after=10s 120s "$OMC" < src/loom_witness_num.om > build/loom_witness_num.tmp
chmod +x build/loom_witness_num.tmp
if [ -f build/loom_witness_num ]; then
  cmp -s build/loom_witness_num build/loom_witness_num.tmp || {
    echo "FAIL: non-deterministic rebuild of build/loom_witness_num" >&2
    rm -f build/loom_witness_num.tmp
    exit 1
  }
fi
mv -f build/loom_witness_num.tmp build/loom_witness_num

ST_OUT="$(timeout --kill-after=10s 60s ./build/loom_witness_num --selftest)"
echo "$ST_OUT"
for tok in \
  '^SELFTEST_PASS ' \
  'assoc_pass=7077888/7077888' \
  'id_pass=192/192' \
  'cons_pass=36864/36864' \
  'pow6_parity=64/64' \
  'pow6_P=360 pow6_N=360 pow6_R=45936' \
  'pow6_maxR=1800' \
  'pack32_ok=64/64' \
  'sed_e5_P=1 sed_e5_N=1' \
  'sed_c_e5_P=2' \
  'sed_nonassoc=1848/4096' \
  'contracts=5/5'; do
  echo "$ST_OUT" | grep -q "$tok" || {
    echo "FAIL: --selftest output missing '$tok': $ST_OUT" >&2
    exit 1
  }
done
echo "PASS [4/8]: build/loom_witness_num deterministic rebuild + --selftest PASS"

# 5. Mandatory W1 CLI negative controls (rc=66/67/68) with ZERO receipt mutation
PRE_HASH="$(sha256sum receipts/W1_WITNESS_ARITHMETIC.tsv receipts/w1_om4d_shards.tsv)"
run_neg() {
  local flag="$1" exp_rc="$2" exp_pat="$3"
  set +e
  OUT="$(timeout --kill-after=10s 60s ./build/loom_witness_num "$flag" 2>&1)"
  RC=$?
  set -e
  if [ "$RC" -ne "$exp_rc" ]; then
    echo "FAIL: $flag exited $RC (expected $exp_rc): $OUT" >&2
    exit 1
  fi
  echo "$OUT" | grep -q "$exp_pat" || {
    echo "FAIL: $flag output missing '$exp_pat': $OUT" >&2
    exit 1
  }
}
run_neg "--neg-pow7-overflow" 66 "overflow_coords=22 max_r=16800 trap_free=1"
run_neg "--neg-sedenion-reassoc" 67 "contract_associative=0 lhs_e7_p=1 rhs_e7_n=1"
run_neg "--neg-conservation-tamper" 68 "expected_t=46656 tampered_t=46657"
POST_HASH="$(sha256sum receipts/W1_WITNESS_ARITHMETIC.tsv receipts/w1_om4d_shards.tsv)"
if [ "$PRE_HASH" != "$POST_HASH" ]; then
  echo "FAIL: negative controls mutated W1 receipts!" >&2
  exit 1
fi
echo "PASS [5/8]: all 3 W1 negative controls (rc=66/67/68) verified with 0 receipt mutations"

# 6. Verify OM4D02 shard compatibility via om4d init2/ingest2/verify
timeout --kill-after=10s 60s "$OM4D" init2 "$TMPD/w1.om4d2" >/dev/null
timeout --kill-after=10s 60s "$OM4D" ingest2 "$TMPD/w1.om4d2" receipts/w1_om4d_shards.tsv >/dev/null
VER_OUT="$(timeout --kill-after=10s 60s "$OM4D" verify "$TMPD/w1.om4d2")"
echo "$VER_OUT" | grep -q '^VERIFY OK nodes=6 edges=5 hyperedges=0 ' || {
  echo "FAIL: w1_om4d_shards.tsv OM4D02 verify mismatch: $VER_OUT" >&2
  exit 1
}
echo "PASS [6/8]: receipts/w1_om4d_shards.tsv OM4D02 ingest2 + verify PASS (nodes=6 edges=5)"

# 7. Audit receipt linter (0 errors, 0 warnings) + 0 em/en dashes across W1 artifacts
timeout --kill-after=10s 120s node "$LINTER" all spec/WITNESS_ARITHMETIC.md receipts/W1_WITNESS_ARITHMETIC_RECEIPT.md
if grep -rnP '[\x{2013}\x{2014}]' spec/WITNESS_ARITHMETIC.md src/loom_witness_num.om receipts/W1_WITNESS_ARITHMETIC.tsv receipts/w1_om4d_shards.tsv receipts/W1_WITNESS_ARITHMETIC_RECEIPT.md tests/test_w1.sh; then
  echo "FAIL: em/en dash found in W1 artifacts!" >&2
  exit 1
fi
echo "PASS [7/8]: receipt-lint-cli.js 0 errors/warnings and 0 em/en dashes on W1 artifacts"

# 8. Verify SHA256SUMS.txt
if [ "$SKIP_SUMS" -eq 0 ]; then
  sha256sum -c SHA256SUMS.txt >/dev/null
  echo "PASS [8/8]: sha256sum -c SHA256SUMS.txt 100% OK ($(wc -l < SHA256SUMS.txt) files)"
else
  echo "SKIP [8/8]: SHA256SUMS.txt check skipped (--skip-sums)"
fi

echo "OMEGA_LOOM_W1_GATE_PASS assoc=7077888/7077888 pow6=64/64_46656 sed_zd=1_1_0 neg_ctrls=66,67,68"
