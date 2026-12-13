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
OLLM="${OLLM:-/home/drakestapleton/workspace/omega-helix/build/ollm-loom}"
EXP_OLLM_SHA="3bbd80e7f101ebcd77bc397aafa52acfad163cd365df96a601037dc61d571a85"
EV_KERNEL="${EV_KERNEL:-/home/drakestapleton/workspace/omega-evidentia/build/evidentia_kernel}"
EXP_EVK_SHA="0e664d3d3f6fd46e84827787ae446e7ca0c2f436aebf121c8f967574a6057cc8"
EV_CERT="${EV_CERT:-/home/drakestapleton/workspace/omega-evidentia/build/evidentia_cert}"
EXP_EVC_SHA="8c6b9a4f4d1cbcfc50d43217f2b771d53e9a4b2ddeb9db585552c3876b9fbc7e"
LINTER="${LINTER:-/home/drakestapleton/workspace/omega-harness/cli/dist/receipt-lint-cli.js}"

SD_CPU="/home/drakestapleton/.local/share/omega-loom/strands/cpu15m"
ARCH_DIR="/home/drakestapleton/.local/share/omega-loom/archive"

echo "=== omega-loom Milestone M10 Verification Gate ==="

# 1. Zero forbidden compute languages (.c/.h/.py) and zero committed weight binaries (.ck/.sp/.sp2)
FORBIDDEN="$(find . -path ./.git -prune -o \( -name '*.c' -o -name '*.h' -o -name '*.py' -o -name '*.ck' -o -name '*.sp' -o -name '*.sp2' \) -print)"
if [ -n "$FORBIDDEN" ]; then
  echo "FAIL: forbidden source or binary weight files detected in repository:" >&2
  echo "$FORBIDDEN" >&2
  exit 1
fi
echo "PASS: 0 .c/.h/.py compute files and 0 .ck/.sp/.sp2 weight files in repository"

# 2. Verify pinned toolchain & unforked Evidentia 2b4737d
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
check_pin "ollm-loom" "$OLLM" "$EXP_OLLM_SHA"
check_pin "evidentia_kernel" "$EV_KERNEL" "$EXP_EVK_SHA"
check_pin "evidentia_cert" "$EV_CERT" "$EXP_EVC_SHA"
echo "PASS: pinned toolchain and unforked Evidentia 2b4737d verified"

# 3. Verify external M10 candidate & archived strands (18,512 B each) by path + SHA-256
for pair in \
  "$SD_CPU/sci_comb.sp2|397d4db763baffb3718dc4290e23156f92b327bafcc407dc8180ebf13e767ef9" \
  "$SD_CPU/rank1_synth.sp2|d2e27b882039d8556c6357f93269bc2f1ed609b01245ee6ab096ca540a3c9e3e" \
  "$ARCH_DIR/cand_regressing.sp2|9d0b773ede30f6b3aa52f2c91f54b22d003e8448635583a022b750c4fbac534b"; do
  IFS='|' read -r fp exp <<< "$pair"
  sz="$(stat -c %s "$fp")"
  if [ "$sz" -ne 18512 ]; then
    echo "FAIL: strand $fp size=$sz (expected 18512)" >&2
    exit 1
  fi
  got="$(sha256sum "$fp" | awk '{print $1}')"
  if [ "$got" != "$exp" ]; then
    echo "FAIL: strand $fp sha256 mismatch ($got != $exp)" >&2
    exit 1
  fi
done
echo "PASS: all 3 external M10 strands (sci_comb, rank1_synth, archived cand_regressing) verified by path + SHA-256"

# 4. Static scan src/loom_crystallize.om via omega-inspector (strict, CLEAN, call_cycles=0)
INSP_OUT="$(timeout --kill-after=10s 120s "$INSPECTOR" scan --strict --json src/loom_crystallize.om)"
for chk in '"verdict":"CLEAN"' '"call_cycles":0' '"param_over6":0' '"decl_after_fn":0' '"unbounded_while":0' '"reg_over":0'; do
  echo "$INSP_OUT" | grep -q "$chk" || {
    echo "FAIL: src/loom_crystallize.om failed inspector check $chk: $INSP_OUT" >&2
    exit 1
  }
done
echo "PASS: omega-inspector strict scan CLEAN (call_cycles=0) on src/loom_crystallize.om"

# 5. Bit-exact rebuild of build/loom_crystallize & --selftest
mkdir -p build
timeout --kill-after=10s 120s "$OMC" < src/loom_crystallize.om > build/loom_crystallize.tmp
chmod +x build/loom_crystallize.tmp
if [ -f build/loom_crystallize ]; then
  cmp -s build/loom_crystallize build/loom_crystallize.tmp || {
    echo "FAIL: non-deterministic rebuild of build/loom_crystallize" >&2
    rm -f build/loom_crystallize.tmp
    exit 1
  }
fi
mv -f build/loom_crystallize.tmp build/loom_crystallize
ST_OUT="$(timeout --kill-after=10s 60s ./build/loom_crystallize --selftest)"
echo "$ST_OUT" | grep -q '^SELFTEST_PASS ' || {
  echo "FAIL: --selftest failed: $ST_OUT" >&2
  exit 1
}
echo "PASS: build/loom_crystallize deterministic rebuild + --selftest PASS"

# 6. Mandatory M10 CLI negative controls (rc=71/72/73) with ZERO receipt/registry mutation
PRE_HASH="$(sha256sum fixtures/m10_strand_registry.tsv receipts/M10_CRYSTALLIZATION.tsv receipts/M10_REJECTED_ARCHIVE.tsv receipts/m10_om4d_shards.tsv)"
run_neg() {
  local flag="$1" exp_rc="$2"
  set +e
  OUT="$(timeout --kill-after=10s 60s ./build/loom_crystallize "$flag" 2>&1)"
  RC=$?
  set -e
  if [ "$RC" -ne "$exp_rc" ]; then
    echo "FAIL: $flag exited $RC (expected $exp_rc): $OUT" >&2
    exit 1
  fi
}
run_neg "--neg-mutate-existing" 71
run_neg "--neg-admit-regressing" 72
run_neg "--neg-drop-rejected" 73
POST_HASH="$(sha256sum fixtures/m10_strand_registry.tsv receipts/M10_CRYSTALLIZATION.tsv receipts/M10_REJECTED_ARCHIVE.tsv receipts/m10_om4d_shards.tsv)"
if [ "$PRE_HASH" != "$POST_HASH" ]; then
  echo "FAIL: negative controls mutated receipts or registry!" >&2
  exit 1
fi
echo "PASS: all 3 M10 negative controls (--neg-mutate-existing rc=71, --neg-admit-regressing rc=72, --neg-drop-rejected rc=73) with 0 mutations"

# 7. Verify immutable registry excludes cand_regressing and includes sci_comb (ADMITTED) & rank1_synth (ADMITTED_LOCAL_SYNTH)
grep -q '^sci_comb	108	.*	ADMITTED	YES	' fixtures/m10_strand_registry.tsv || {
  echo "FAIL: sci_comb not ADMITTED in fixtures/m10_strand_registry.tsv" >&2
  exit 1
}
grep -q '^rank1_synth	110	.*	ADMITTED_LOCAL_SYNTH	LOCAL_PROBE_ONLY	' fixtures/m10_strand_registry.tsv || {
  echo "FAIL: rank1_synth not ADMITTED_LOCAL_SYNTH in fixtures/m10_strand_registry.tsv" >&2
  exit 1
}
if grep -q 'cand_regressing' fixtures/m10_strand_registry.tsv; then
  echo "FAIL: cand_regressing leaked into immutable registry!" >&2
  exit 1
fi
grep -q '^cand_regressing	109	.*	REJECTED_ARCHIVE	DENIED	' receipts/M10_REJECTED_ARCHIVE.tsv || {
  echo "FAIL: cand_regressing missing REJECTED_ARCHIVE/DENIED record in receipts/M10_REJECTED_ARCHIVE.tsv" >&2
  exit 1
}
grep -q 'REJECTED_ARCHIVE' receipts/m10_om4d_shards.tsv || {
  echo "FAIL: REJECTED_ARCHIVE disposition missing in receipts/m10_om4d_shards.tsv" >&2
  exit 1
}
echo "PASS: immutable registry, rejected archive TSV, and OM4D02 shard invariants verified"

# 8. Verify both unforked Evidentia OMEC01 certificates (SUPPORTED + CONTRADICTED)
C1_OUT="$(timeout --kill-after=10s 60s "$EV_CERT" verify receipts/certs/m10_admitted_capability.omec receipts/certs/m10_admitted_capability.emanifest.tsv)"
echo "$C1_OUT" | grep -q '^EVIDENTIA_CERT_VERIFY_PASS$' || { echo "FAIL: cert1 verify: $C1_OUT" >&2; exit 1; }
echo "$C1_OUT" | grep -q '^outcome=1$' || { echo "FAIL: cert1 outcome!=1: $C1_OUT" >&2; exit 1; }
C2_OUT="$(timeout --kill-after=10s 60s "$EV_CERT" verify receipts/certs/m10_rejected_archive.omec receipts/certs/m10_rejected_archive.emanifest.tsv)"
echo "$C2_OUT" | grep -q '^EVIDENTIA_CERT_VERIFY_PASS$' || { echo "FAIL: cert2 verify: $C2_OUT" >&2; exit 1; }
echo "$C2_OUT" | grep -q '^outcome=2$' || { echo "FAIL: cert2 outcome!=2: $C2_OUT" >&2; exit 1; }
echo "PASS: both Evidentia OMEC01 certificates verified (m10_admitted_capability SUPPORTED=1, m10_rejected_archive CONTRADICTED=2)"

# 9. Verify 08_final_sealed.tok commitment untouched & zero em/en dashes + receipt-lint-cli.js (0 errors)
sha256sum -c benchmarks/FINAL_SEALED_COMMITMENT.sha256 >/dev/null
if LC_ALL=C grep -nE $'\xe2\x80\x94|\xe2\x80\x93' receipts/M10_CRYSTALLIZATION_RECEIPT.md fixtures/m10_strand_registry.tsv receipts/M10_CRYSTALLIZATION.tsv receipts/M10_REJECTED_ARCHIVE.tsv receipts/m10_om4d_shards.tsv; then
  echo "FAIL: em/en dash found in M10 markdown or TSV" >&2
  exit 1
fi
timeout --kill-after=10s 60s node "$LINTER" check receipts/M10_CRYSTALLIZATION_RECEIPT.md README.md >/dev/null
echo "PASS: 08_final_sealed.tok intact, 0 em/en dashes, receipt-lint-cli.js 0 errors"

# 10. Optional SHA256SUMS.txt verification
if [ "$SKIP_SUMS" -eq 0 ]; then
  sha256sum -c SHA256SUMS.txt >/dev/null
  echo "PASS: SHA256SUMS.txt 100% verified"
else
  echo "SKIP: SHA256SUMS.txt check skipped (--skip-sums)"
fi

echo "=== M10 GATE PASS ==="
