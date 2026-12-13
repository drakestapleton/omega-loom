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
INSPECTOR="${INSPECTOR:-/home/drakestapleton/.local/bin/omega-inspector}"
OM4D="${OM4D:-/home/drakestapleton/workspace/omega-mind4d/build/om4d}"
LINTER="${LINTER:-/home/drakestapleton/workspace/omega-harness/cli/dist/receipt-lint-cli.js}"

TMPD="$(mktemp -d /tmp/omega_loom_gate_all_XXXXXX)"
cleanup() { rm -rf "$TMPD"; }
trap cleanup EXIT

echo "=================================================================="
echo "=== omega-loom Master Verification Gate (M0 through M11, v1.0.0) ==="
echo "=================================================================="

# 1. Zero forbidden compute languages (.c/.h/.py) and zero committed weight binaries (.ck/.sp/.sp2)
FORBIDDEN="$(find . -path ./.git -prune -o \( -name '*.c' -o -name '*.h' -o -name '*.py' -o -name '*.ck' -o -name '*.sp' -o -name '*.sp2' \) -print)"
if [ -n "$FORBIDDEN" ]; then
  echo "FAIL: forbidden source or binary weight files detected:" >&2
  echo "$FORBIDDEN" >&2
  exit 1
fi
echo "PASS [1/7]: 0 .c/.h/.py compute files and 0 .ck/.sp/.sp2 weight binaries in repo"

# 2. Static hazard scan via omega-inspector on EVERY .om source file
OM_COUNT=0
for f in src/*.om; do
  INSP_OUT="$(timeout --kill-after=10s 120s "$INSPECTOR" scan --strict --json "$f")"
  for chk in '"verdict":"CLEAN"' '"call_cycles":0' '"reg_over":0' '"unbounded_while":0' '"nested_new":0'; do
    echo "$INSP_OUT" | grep -q "$chk" || {
      echo "FAIL: $f failed omega-inspector check $chk: $INSP_OUT" >&2
      exit 1
    }
  done
  OM_COUNT=$((OM_COUNT + 1))
done
echo "PASS [2/7]: omega-inspector scan --strict --json CLEAN (call_cycles=0) on all ${OM_COUNT}/${OM_COUNT} src/*.om files"

# 3. Run all milestone gates M0 through M10 (CPU-only; M9 with --skip-gpu)
for m in 0 1 2 3 4 5 6 7 8; do
  echo "--- Running tests/test_m${m}.sh --skip-sums ---"
  timeout --kill-after=10s 120s bash "tests/test_m${m}.sh" --skip-sums | tail -n 3
done
echo "--- Running tests/test_m9.sh --skip-sums --skip-gpu ---"
timeout --kill-after=10s 120s bash tests/test_m9.sh --skip-sums --skip-gpu | tail -n 3
echo "--- Running tests/test_m10.sh --skip-sums ---"
timeout --kill-after=10s 120s bash tests/test_m10.sh --skip-sums | tail -n 3
echo "PASS [3/7]: All milestone gates M0..M10 passed (M9 GPU honestly skipped via --skip-gpu)"

# 4. M11 Final Unified OM4D02 Observatory Slab verification + CRC-32C 1-bit tamper rc=65
mkdir -p build
timeout --kill-after=10s 120s "$OMC" < src/loom_observatory.om > build/loom_observatory.tmp
chmod +x build/loom_observatory.tmp && mv -f build/loom_observatory.tmp build/loom_observatory
BLD_FIN="$(timeout --kill-after=10s 120s ./build/loom_observatory build-final "$TMPD/final_unified.tsv")"
echo "$BLD_FIN"
cmp "$TMPD/final_unified.tsv" receipts/loom_final_unified_shards.tsv || {
  echo "FAIL: rebuilt final unified shard differs from receipts/loom_final_unified_shards.tsv" >&2
  exit 1
}
timeout --kill-after=10s 120s "$OM4D" init2 "$TMPD/final.om4d2" >/dev/null
timeout --kill-after=10s 120s "$OM4D" ingest2 "$TMPD/final.om4d2" "$TMPD/final_unified.tsv" >/dev/null
cmp "$TMPD/final.om4d2" fixtures/loom_final_observatory.om4d2 || {
  echo "FAIL: rebuilt final OM4D02 slab differs from fixtures/loom_final_observatory.om4d2" >&2
  exit 1
}
VER_FIN="$(timeout --kill-after=10s 120s "$OM4D" verify fixtures/loom_final_observatory.om4d2)"
echo "$VER_FIN"
echo "$VER_FIN" | grep -q '^VERIFY OK nodes=192 edges=264 hyperedges=53 ' || {
  echo "FAIL: final OM4D02 verify mismatch: $VER_FIN" >&2
  exit 1
}
HOL_FIN="$(timeout --kill-after=10s 120s "$OM4D" holonomy fixtures/loom_final_observatory.om4d2 | head -n 1)"
echo "$HOL_FIN"
echo "$HOL_FIN" | grep -q 'holonomy_class=INVESTIGATION_CANDIDATE' || {
  echo "FAIL: final OM4D02 holonomy separation mismatch: $HOL_FIN" >&2
  exit 1
}
REJ_CNT="$(grep -c 'REJECTED_ARCHIVE' receipts/loom_final_unified_shards.tsv)"
if [ "$REJ_CNT" -lt 1 ]; then
  echo "FAIL: REJECTED_ARCHIVE rows missing from final unified shard" >&2
  exit 1
fi
cp fixtures/loom_final_observatory.om4d2 "$TMPD/tamper.om4d2"
orig_hex="$(od -An -tx1 -j80 -N1 "$TMPD/tamper.om4d2" | tr -d ' \n')"
flip_dec=$(( (16#$orig_hex) ^ 1 ))
printf "\\$(printf '%03o' "$flip_dec")" | dd of="$TMPD/tamper.om4d2" bs=1 seek=80 count=1 conv=notrunc status=none
set +e
timeout --kill-after=10s 60s "$OM4D" verify "$TMPD/tamper.om4d2" >/dev/null 2>&1
OM4D_TAMP_RC=$?
set -e
if [ "$OM4D_TAMP_RC" -ne 65 ]; then
  echo "FAIL: final OM4D02 1-bit tamper returned rc=$OM4D_TAMP_RC (expected 65)" >&2
  exit 1
fi
echo "PASS [4/7]: Final unified OM4D02 slab byte-exact (nodes=192 edges=264 hyperedges=53 rejected_rows=$REJ_CNT tamper_rc=65)"

# 5. M11 672-byte Goldilocks OMSC01 Proof Capsule verification + 1-bit tamper rc=61
timeout --kill-after=10s 120s "$OMC" < src/loom_capsule.om > build/loom_capsule.tmp
chmod +x build/loom_capsule.tmp && mv -f build/loom_capsule.tmp build/loom_capsule
CAP_OUT="$(timeout --kill-after=10s 120s ./build/loom_capsule --out "$TMPD/m11.omp")"
echo "$CAP_OUT"
cmp "$TMPD/m11.omp" receipts/omega_loom_m11.omp || {
  echo "FAIL: rebuilt OMSC01 capsule differs from receipts/omega_loom_m11.omp" >&2
  exit 1
}
CAP_VER="$(timeout --kill-after=10s 60s "$INSPECTOR" verify-capsule receipts/omega_loom_m11.omp)"
echo "$CAP_VER"
echo "$CAP_VER" | grep -q '"verdict":"PASS"' || {
  echo "FAIL: omega-inspector verify-capsule failed: $CAP_VER" >&2
  exit 1
}
set +e
./build/loom_capsule --neg-tamper >/dev/null 2>&1
NEG_TAMP_RC=$?
cp receipts/omega_loom_m11.omp "$TMPD/tamper.omp"
orig_c="$(od -An -tx1 -j192 -N1 "$TMPD/tamper.omp" | tr -d ' \n')"
flip_c=$(( (16#$orig_c) ^ 1 ))
printf "\\$(printf '%03o' "$flip_c")" | dd of="$TMPD/tamper.omp" bs=1 seek=192 count=1 conv=notrunc status=none
"$INSPECTOR" verify-capsule "$TMPD/tamper.omp" >/dev/null 2>&1
INSP_TAMP_RC=$?
set -e
if [ "$NEG_TAMP_RC" -ne 61 ] || [ "$INSP_TAMP_RC" -ne 61 ]; then
  echo "FAIL: OMSC01 1-bit tamper returned neg=$NEG_TAMP_RC inspector=$INSP_TAMP_RC (expected 61/61)" >&2
  exit 1
fi
echo "PASS [5/7]: 672-byte Goldilocks OMSC01 capsule byte-exact (verify-capsule rc=0 PASS, tamper rc=61/61)"

# 6. Audit receipt linter (0 errors, 0 warnings, HTTP 200 URLs) + 0 em/en dashes
timeout --kill-after=10s 120s node "$LINTER" all README.md RECEIPT.md receipts/*.md spec/*.md
if grep -rnP '[\x{2013}\x{2014}]' README.md RECEIPT.md AGENTS.md PIN receipts/*.md receipts/*.tsv spec/*.md src/*.om; then
  echo "FAIL: em/en dash found in repository artifacts!" >&2
  exit 1
fi
echo "PASS [6/7]: receipt-lint-cli.js all (0 errors, 0 warnings, HTTP 200) and 0 em/en dashes"

# 7. Verify SHA256SUMS.txt
if [ "$SKIP_SUMS" -eq 0 ]; then
  sha256sum -c SHA256SUMS.txt >/dev/null
  echo "PASS [7/7]: sha256sum -c SHA256SUMS.txt 100% OK ($(wc -l < SHA256SUMS.txt) files)"
else
  echo "SKIP [7/7]: SHA256SUMS.txt check skipped (--skip-sums)"
fi

echo "OMEGA_LOOM_MASTER_GATE_PASS milestones=12/12 om_files=${OM_COUNT}/${OM_COUNT} capsule=672B_rc0_tamper61 om4d2=192n_264e_53h_tamper65"
