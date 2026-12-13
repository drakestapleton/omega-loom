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
OLLM_LOOM="${OLLM_LOOM:-/home/drakestapleton/workspace/omega-helix/build/ollm-loom}"
EXP_OLLM_SHA="3bbd80e7f101ebcd77bc397aafa52acfad163cd365df96a601037dc61d571a85"
LINTER="${LINTER:-/home/drakestapleton/workspace/omega-harness/cli/dist/receipt-lint-cli.js}"

CK="/home/drakestapleton/.local/opt/ollm/omega-llm-15.8m-om2.ck"
TOK="/home/drakestapleton/.local/opt/ollm/omega4096.bin"
TOK_SHA="889fe7f7a44c737ef2b475ac08abb9a7e735c3534d48eb54ef8a7f712c85e7a5"
BASE_H="0xa8c063795f3c9004"
SD="/home/drakestapleton/.local/share/omega-loom/strands/cpu15m"
PRB="fixtures/m1_cpu15m_probes.bin"
EVTOK="fixtures/m1_eval_probe.tok"
MAN="fixtures/m1_cpu15m_8strand.oml"
POL="1111111111111111111111111111111111111111111111111111111111111111"

echo "=== omega-loom Milestone M1 Verification Gate ==="

# 1. Zero forbidden compute languages (.c/.h/.py) and zero committed weight binaries (.ck/.sp/.sp2)
FORBIDDEN="$(find . -path ./.git -prune -o \( -name '*.c' -o -name '*.h' -o -name '*.py' -o -name '*.ck' -o -name '*.sp' -o -name '*.sp2' \) -print)"
if [ -n "$FORBIDDEN" ]; then
  echo "FAIL: forbidden source or binary weight files detected in repository:" >&2
  echo "$FORBIDDEN" >&2
  exit 1
fi
echo "PASS: 0 .c/.h/.py compute files and 0 .ck/.sp/.sp2 weight files in repository"

# 2. Verify pinned omc and omega-helix/build/ollm-loom SHA-256
GOT_OMC_SHA="$(sha256sum "$OMC" | awk '{print $1}')"
if [ "$GOT_OMC_SHA" != "$EXP_OMC_SHA" ]; then
  echo "FAIL: pinned omc sha256 mismatch ($GOT_OMC_SHA != $EXP_OMC_SHA)" >&2
  exit 1
fi
GOT_OLLM_SHA="$(sha256sum "$OLLM_LOOM" | awk '{print $1}')"
if [ "$GOT_OLLM_SHA" != "$EXP_OLLM_SHA" ]; then
  echo "FAIL: ollm-loom sha256 mismatch ($GOT_OLLM_SHA != $EXP_OLLM_SHA)" >&2
  exit 1
fi
echo "PASS: pinned omc ($GOT_OMC_SHA) and ollm-loom ($GOT_OLLM_SHA) verified"

# 3. Verify all 8 external CPU_15.8M strands by path + SHA-256
for pair in \
  "sci_physics.sp2|574a4996f1e0f0b2e92a38371490783770063ab361199f526bf1d48acd2b4d46" \
  "sci_math.sp2|18012bb404f76d4087e566a40082ad15e4426bd41693352e235bd005983c101a" \
  "sci_math_alt.sp2|e066a7d7cf91be059108c7a18ad5a3ffa3abbbfd54a0029187fe04e70bd713ba" \
  "sci_verify.sp2|b0be7633bdbb52b3a556af352dead6502cb280e2ddd04b470d6ea4ef8a8f9878" \
  "sci_bio.sp2|4c0db5bd1827b9015e133d0079b7d2467ea1187ef7da8317e6381d78419023c8" \
  "sci_evidentia.sp2|2cc9bf79103d738973ffb0f6197cb26d0fa71243b6e99e23bd27635641accf33" \
  "sci_adversary.sp2|3bbc4d454746a4da9d4d43efee2efdfc02f8c5020415f5169948a972fcc6f5ba" \
  "zero_id.sp2|421f1af79f78b7ddcdd5c384b28b19c1031e5cca150c647a3dfe01118ecaf8a0"; do
  IFS='|' read -r fn exp <<< "$pair"
  got="$(sha256sum "$SD/$fn" | awk '{print $1}')"
  if [ "$got" != "$exp" ]; then
    echo "FAIL: strand $fn sha256 mismatch ($got != $exp)" >&2
    exit 1
  fi
done
echo "PASS: all 8 external CPU_15.8M strands verified by path + SHA-256"

# 4. Static scan src/loom_manifest.om and src/loom_core.om via omega-inspector (strict, CLEAN, call_cycles=0)
for srcf in src/loom_manifest.om src/loom_core.om; do
  INSP_OUT="$(timeout --kill-after=10s 120s "$INSPECTOR" scan --strict --json "$srcf")"
  echo "$INSP_OUT" | grep -q '"verdict":"CLEAN"' || { echo "FAIL: $srcf not CLEAN: $INSP_OUT" >&2; exit 1; }
  echo "$INSP_OUT" | grep -q '"call_cycles":0' || { echo "FAIL: $srcf call_cycles!=0: $INSP_OUT" >&2; exit 1; }
  echo "$INSP_OUT" | grep -q '"param_over6":0' || { echo "FAIL: $srcf param_over6!=0: $INSP_OUT" >&2; exit 1; }
  echo "$INSP_OUT" | grep -q '"unbounded_while":0' || { echo "FAIL: $srcf unbounded_while!=0: $INSP_OUT" >&2; exit 1; }
done
echo "PASS: omega-inspector strict scan CLEAN (call_cycles=0) on src/loom_manifest.om & src/loom_core.om"

# 5. Compile both OM-2 binaries via pinned omc
mkdir -p build
timeout --kill-after=10s 120s "$OMC" < src/loom_manifest.om > build/loom_manifest.tmp
chmod +x build/loom_manifest.tmp && mv -f build/loom_manifest.tmp build/loom_manifest
timeout --kill-after=10s 120s "$OMC" < src/loom_core.om > build/loom_core.tmp
chmod +x build/loom_core.tmp && mv -f build/loom_core.tmp build/loom_core
echo "PASS: compiled build/loom_manifest and build/loom_core via pinned omc"

# 6. Run self-tests
MSEL="$(timeout --kill-after=10s 120s ./build/loom_manifest --selftest)"
CSEL="$(timeout --kill-after=10s 120s ./build/loom_core --selftest)"
echo "$MSEL" | grep -q '^LOOM_MANIFEST_SELFTEST_PASS ' || { echo "FAIL: loom_manifest --selftest: $MSEL" >&2; exit 1; }
echo "$CSEL" | grep -q '^LOOM_CORE_SELFTEST_PASS ' || { echo "FAIL: loom_core --selftest: $CSEL" >&2; exit 1; }
echo "PASS: selftests passed"
echo "  $MSEL"
echo "  $CSEL"

# 7. Immutable OMLOOM01 manifest build permutation invariance + verify + independent sha256 check
EVD="$(sha256sum "$PRB" | awk '{print $1}')"
TMP_FWD="/tmp/m1_gate_fwd_$$.oml"
TMP_REV="/tmp/m1_gate_rev_$$.oml"
trap 'rm -f "$TMP_FWD" "$TMP_REV"' EXIT

timeout --kill-after=10s 120s ./build/loom_manifest build "$TMP_FWD" "$BASE_H" "$TOK" "$TOK_SHA" DUAL_F64_AND_Q28_CERT "$POL" "$EVD" NONE \
  "$SD/sci_physics.sp2" 0.5 "$SD/sci_math.sp2" 0.4 "$SD/sci_math_alt.sp2" 0.3 \
  "$SD/sci_verify.sp2" 0.35 "$SD/sci_bio.sp2" 0.25 "$SD/sci_evidentia.sp2" 0.2 \
  "$SD/sci_adversary.sp2" 0.15 "$SD/zero_id.sp2" 1.0 >/dev/null

timeout --kill-after=10s 120s ./build/loom_manifest build "$TMP_REV" "$BASE_H" "$TOK" "$TOK_SHA" DUAL_F64_AND_Q28_CERT "$POL" "$EVD" NONE \
  "$SD/zero_id.sp2" 1.0 "$SD/sci_adversary.sp2" 0.15 "$SD/sci_evidentia.sp2" 0.2 \
  "$SD/sci_bio.sp2" 0.25 "$SD/sci_verify.sp2" 0.35 "$SD/sci_math_alt.sp2" 0.3 \
  "$SD/sci_math.sp2" 0.4 "$SD/sci_physics.sp2" 0.5 >/dev/null

cmp "$TMP_FWD" "$TMP_REV" || { echo "FAIL: manifest build not permutation-invariant" >&2; exit 1; }
cmp "$TMP_FWD" "$MAN" || { echo "FAIL: rebuilt manifest differs from committed $MAN" >&2; exit 1; }

VER_OUT="$(timeout --kill-after=10s 120s ./build/loom_manifest verify "$MAN" "$BASE_H" "$TOK_SHA" \
  "$SD/zero_id.sp2" "$SD/sci_math_alt.sp2" "$SD/sci_physics.sp2" "$SD/sci_math.sp2" \
  "$SD/sci_verify.sp2" "$SD/sci_bio.sp2" "$SD/sci_evidentia.sp2" "$SD/sci_adversary.sp2")"
echo "$VER_OUT" | grep -q '^LOOM_MANIFEST_VERIFY_PASS k=8 accum_mode=3 shared_sid_ties=1 ' || {
  echo "FAIL: manifest verify mismatch: $VER_OUT" >&2; exit 1;
}
GOT_MSHA="$(echo "$VER_OUT" | sed -n 's/.*manifest_sha256=\([0-9a-f]*\).*/\1/p')"
SYS_MSHA="$(head -c 672 "$MAN" | sha256sum | awk '{print $1}')"
if [ "$GOT_MSHA" != "$SYS_MSHA" ]; then
  echo "FAIL: manifest_sha256 mismatch (om2=$GOT_MSHA sys=$SYS_MSHA)" >&2
  exit 1
fi
echo "PASS: OMLOOM01 manifest build/verify byte-identical across permutations (manifest_sha256=$GOT_MSHA, sp2_checked=8, shared_sid_ties=1)"

# 8. Full 4-probe x 8-strand bit-exact parity against omega-helix spdumpz reference dump
PAR_OUT="$(timeout --kill-after=10s 120s ./build/loom_core verify-helix-probes "$PRB" "$CK" \
  "$SD/sci_physics.sp2" "$SD/sci_math.sp2" "$SD/sci_verify.sp2" "$SD/sci_bio.sp2" \
  "$SD/sci_evidentia.sp2" "$SD/sci_adversary.sp2" "$SD/zero_id.sp2" "$SD/sci_math_alt.sp2")"
echo "$PAR_OUT"
echo "$PAR_OUT" | grep -q '^LOOM_CORE_HELIX_PARITY_PASS probes=4 strands=8 ell0_diff_bits=0 ri_diff_bits=0 di_diff_bits=0 q28_encl_di=131072/131072 ' || {
  echo "FAIL: verify-helix-probes failed: $PAR_OUT" >&2; exit 1;
}

# 9. Full algebraic law & 5-state Q28 certification suite on Probe 0
ALG_OUT="$(timeout --kill-after=10s 120s ./build/loom_core algebra-suite "$CK" "$PRB" 464 \
  "$SD/sci_physics.sp2" "$SD/sci_math.sp2" "$SD/sci_verify.sp2" "$SD/sci_bio.sp2" \
  "$SD/sci_evidentia.sp2" "$SD/sci_adversary.sp2" "$SD/zero_id.sp2" "$SD/sci_math_alt.sp2")"
echo "$ALG_OUT"
echo "$ALG_OUT" | grep -q '^LOOM_CORE_ALGEBRA_PASS perm_0bit=1 tie_0bit=1 id_w0_0bit=1 id_zero_sp2_0bit=1 rev_0bit=1 ' || {
  echo "FAIL: algebra-suite invariants failed: $ALG_OUT" >&2; exit 1;
}
echo "$ALG_OUT" | grep -q 'encl_ab=4096/4096 encl_6s=4096/4096 encl_tie=4096/4096 .*states5=1,2,3,4,5' || {
  echo "FAIL: algebra-suite enclosure/states5 failed: $ALG_OUT" >&2; exit 1;
}

# 10. Direct 4-probe live bit-for-bit cross-check: ollm-loom spchord vs loom_core eval-manifest (scrambled order)
SPCHORD_OUT="$(timeout --kill-after=10s 120s "$OLLM_LOOM" spchord "$CK" "$EVTOK" 1 \
  "$SD/sci_physics.sp2" 0.5 "$SD/sci_math.sp2" 0.4 "$SD/sci_math_alt.sp2" 0.3 \
  "$SD/sci_verify.sp2" 0.35 "$SD/sci_bio.sp2" 0.25 "$SD/sci_evidentia.sp2" 0.2 \
  "$SD/sci_adversary.sp2" 0.15 "$SD/zero_id.sp2" 1.0)"

for spec_p in "15|464" "63|323040" "127|645616" "255|968192"; do
  IFS='|' read -r pos off <<< "$spec_p"
  pline="$(echo "$SPCHORD_OUT" | awk -v p="$pos" '$1=="PROBE" && $2==p {print; exit}')"
  h_zh="$(echo "$pline" | awk '{print $4}')"
  h_lh="$(echo "$pline" | awk '{print $5}')"
  h_t1="$(echo "$pline" | awk '{print $6}')"
  h_ml="$(echo "$pline" | awk '{print $7}')"
  h_rb="$(echo "$pline" | awk '{print $8}')"

  cout="$(timeout --kill-after=10s 120s ./build/loom_core eval-manifest "$MAN" "$CK" "$PRB" "$off" 4.0 NONE \
    "$SD/sci_adversary.sp2" "$SD/zero_id.sp2" "$SD/sci_math_alt.sp2" "$SD/sci_evidentia.sp2" \
    "$SD/sci_bio.sp2" "$SD/sci_verify.sp2" "$SD/sci_math.sp2" "$SD/sci_physics.sp2")"

  echo "$cout" | grep -q "argmax_hid=$h_t1 .*q28_encl_sup=4096/4096 q28_encl_hid=4096/4096 zh_fnv64=$h_zh lh_fnv64=$h_lh max_logit_bits=$h_ml ratio_bits=$h_rb cert_state=CERTIFIED_SAFE" || {
    echo "FAIL: spchord vs loom_core mismatch at pos=$pos" >&2
    echo "  spchord:   $pline" >&2
    echo "  loom_core: $cout" >&2
    exit 1
  }
done
echo "PASS: 4/4 live spchord probes (pos=15,63,127,255) match loom_core eval-manifest with 0-bit diff + 4096/4096 Q28 enclosure"

# 11. Run all 8 mandatory M1 negative controls and assert zero receipt/fixture mutation
PRE_SUMS="$(sha256sum "$MAN" "$PRB" receipts/M1_COMPOSITION_RECEIPT.md receipts/m1_om4d_shards.tsv)"

run_neg() {
  local exp_rc="$1"; shift
  set +e
  local out
  out="$(timeout --kill-after=10s 120s "$@")"
  local got_rc=$?
  set -e
  if [ "$got_rc" -ne "$exp_rc" ]; then
    echo "FAIL: negative control ($*) got rc=$got_rc (expected $exp_rc): $out" >&2
    exit 1
  fi
  echo "  $out"
}

run_neg 71 ./build/loom_manifest --neg-tamper-manifest
run_neg 71 ./build/loom_manifest --neg-unsorted-manifest
run_neg 72 ./build/loom_manifest --neg-tok-mismatch
run_neg 62 ./build/loom_manifest --neg-base-mismatch
run_neg 67 ./build/loom_manifest --neg-bad-weight
run_neg 66 ./build/loom_core --neg-overflow
run_neg 67 ./build/loom_core --neg-nan-inf
run_neg 61 ./build/loom_core --neg-sp2-tamper

POST_SUMS="$(sha256sum "$MAN" "$PRB" receipts/M1_COMPOSITION_RECEIPT.md receipts/m1_om4d_shards.tsv)"
if [ "$PRE_SUMS" != "$POST_SUMS" ]; then
  echo "FAIL: negative controls mutated receipts or fixtures!" >&2
  exit 1
fi
echo "PASS: all 8 M1 negative controls rejected cleanly (rc=71/71/72/62/67/66/67/61) with 0 mutations"

# 12. Verify M1 receipt 4 separate categories, OM4D02 shard schema, receipt-lint-cli.js, and 0 em/en dashes
for cat in "IDEAL_ALGEBRA" "DETERMINISTIC_EXECUTABLE" "CROSS_TARGET_PARITY" "CPU_ONLY_GB10_PENDING_M9" "BEHAVIORAL_AGREEMENT"; do
  grep -q "$cat" receipts/M1_COMPOSITION_RECEIPT.md || {
    echo "FAIL: receipts/M1_COMPOSITION_RECEIPT.md missing required label $cat" >&2; exit 1;
  }
done

head -n 1 receipts/m1_om4d_shards.tsv | grep -q '^record_type	slug_or_src	kind_or_dst	rel_or_title	x_or_weight	y_or_gauge	z_evid	t_causal	epistemic_state	disposition	sha256_or_metric	provenance$' || {
  echo "FAIL: receipts/m1_om4d_shards.tsv OM4D02 header mismatch" >&2; exit 1;
}
M1_SH_ROWS="$(tail -n +2 receipts/m1_om4d_shards.tsv | wc -l | tr -d ' ')"
M1_SH_MEAS="$(tail -n +2 receipts/m1_om4d_shards.tsv | grep -c '	MEASURED	' || true)"
if [ "$M1_SH_ROWS" -lt 30 ] || [ "$M1_SH_MEAS" -ne "$M1_SH_ROWS" ]; then
  echo "FAIL: m1_om4d_shards.tsv rows=$M1_SH_ROWS measured=$M1_SH_MEAS" >&2; exit 1
fi

LINT_FILES=(
  README.md
  AGENTS.md
  spec/OMLOOM01.md
  spec/composition.md
  spec/compatibility.md
  spec/independence.md
  spec/epistemic-contract.md
  receipts/M0_INVENTORY_RECEIPT.md
  receipts/M1_COMPOSITION_RECEIPT.md
)
timeout --kill-after=10s 120s node "$LINTER" check "${LINT_FILES[@]}"

if grep -rnP '[\x{2013}\x{2014}]' "${LINT_FILES[@]}" receipts/*.tsv; then
  echo "FAIL: em/en dash found in markdown or TSV files!" >&2
  exit 1
fi
echo "PASS: receipt-lint-cli.js (0 errors), 4 receipt categories separated, OM4D02 shard ($M1_SH_ROWS MEASURED rows), and 0 em/en dashes"

# 13. Verify SHA256SUMS.txt unless skipped
if [ "$SKIP_SUMS" -eq 0 ] && [ -f SHA256SUMS.txt ]; then
  sha256sum -c SHA256SUMS.txt
  echo "PASS: SHA256SUMS.txt verified 100% OK"
fi

echo "OMEGA_LOOM_M1_GATE_PASS manifest_k=8 probes_parity_0bit=131072/131072 spchord_probes_0bit=4/4 q28_encl=4096/4096 neg_ctrls=71/71/72/62/67/66/67/61 m1_shard_rows=$M1_SH_ROWS"
