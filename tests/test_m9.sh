#!/usr/bin/env bash
set -euo pipefail

ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
cd "$ROOT"

SKIP_SUMS=0
SKIP_GPU=0
for arg in "$@"; do
  case "$arg" in
    --skip-sums) SKIP_SUMS=1 ;;
    --skip-gpu)  SKIP_GPU=1 ;;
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

SD_GB="/home/drakestapleton/.local/share/omega-loom/strands/gb156m"
TOK_GB="/home/drakestapleton/work/omega_principia_1/rung1/gen3_156m/merges4096.bin"
TOK_GB_SHA="4fd61161e6903eb75b0c0ba427b010ab5de4977e1a920be788366f811446c996"
TOK_CPU_SHA="889fe7f7a44c737ef2b475ac08abb9a7e735c3534d48eb54ef8a7f712c85e7a5"
GB_BASE_H="0xa75f3d5e245dc449"
POL="1111111111111111111111111111111111111111111111111111111111111111"
EVD="2222222222222222222222222222222222222222222222222222222222222222"

echo "=== omega-loom Milestone M9 Verification Gate ==="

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

# 3. Verify all 7 external GB10_156M strands (49,232 B each) by path + SHA-256
for pair in \
  "sci_physics.sp2|964533489ef293c4cb0d4ab5c45acf445621c70ac3ced654555e8149d8d56367" \
  "sci_math.sp2|05ec9529ccf4cc518283e79ee804b027090e243a4b91193e7861f2bb44de881f" \
  "sci_verify.sp2|73dfd6aae01d60df563f46d3d22f33f91965ec53616f9b71f11c6bc9fef9385f" \
  "sci_bio.sp2|9c69ced90aeb285810b8182eeb3c9848fe23ef9ec6fd75c76d9ebbc9abe407a1" \
  "sci_evidentia.sp2|1d904138d5f29fd5669638a8e4153abb1d72c0019fac211b46de65981c08d956" \
  "sci_adversary.sp2|55b283c862fea59a1a4a2afb68094596ea52bbcd8be4beecf0d04e478365262a" \
  "zero_id.sp2|1b6e821715205770f9c73517e1aba02112275b1d2b6577a0914a4d71fb72626f"; do
  IFS='|' read -r fn exp <<< "$pair"
  sz="$(stat -c %s "$SD_GB/$fn")"
  if [ "$sz" -ne 49232 ]; then
    echo "FAIL: strand $fn size=$sz (expected 49232)" >&2
    exit 1
  fi
  got="$(sha256sum "$SD_GB/$fn" | awk '{print $1}')"
  if [ "$got" != "$exp" ]; then
    echo "FAIL: strand $fn sha256 mismatch ($got != $exp)" >&2
    exit 1
  fi
done
echo "PASS: all 7 external GB10_156M strands (49,232 B each) verified by path + SHA-256"

# 4. Static scan src/loom_gb10_qual.om via omega-inspector (strict, CLEAN, call_cycles=0)
INSP_OUT="$(timeout --kill-after=10s 120s "$INSPECTOR" scan --strict --json src/loom_gb10_qual.om)"
for chk in '"verdict":"CLEAN"' '"call_cycles":0' '"param_over6":0' '"decl_after_fn":0' '"unbounded_while":0' '"reg_over":0'; do
  echo "$INSP_OUT" | grep -q "$chk" || {
    echo "FAIL: src/loom_gb10_qual.om failed inspector check $chk: $INSP_OUT" >&2
    exit 1
  }
done
echo "PASS: omega-inspector strict scan CLEAN (call_cycles=0) on src/loom_gb10_qual.om"

# 5. Compile src/loom_gb10_qual.om via pinned omc & run --selftest
mkdir -p build
timeout --kill-after=10s 120s "$OMC" < src/loom_gb10_qual.om > build/loom_gb10_qual.tmp
chmod +x build/loom_gb10_qual.tmp && mv -f build/loom_gb10_qual.tmp build/loom_gb10_qual
M9_SEL="$(timeout --kill-after=10s 60s ./build/loom_gb10_qual --selftest)"
echo "$M9_SEL" | grep -q '^LOOM_GB10_QUAL_SELFTEST_PASS ' || {
  echo "FAIL: loom_gb10_qual --selftest: $M9_SEL" >&2
  exit 1
}
echo "PASS: compiled build/loom_gb10_qual and $M9_SEL"

# 6. Verify immutable fixtures/m9_gb156m_6strand.oml permutation invariance & TOK mismatch rc=72
TMPD="$(mktemp -d /tmp/m9_gate_XXXXXX)"
trap 'rm -rf "$TMPD"' EXIT

timeout --kill-after=10s 60s ./build/loom_manifest build "$TMPD/fwd.oml" "$GB_BASE_H" "$TOK_GB" "$TOK_GB_SHA" DUAL_F64_AND_Q28_CERT "$POL" "$EVD" NONE \
  "$SD_GB/sci_physics.sp2" 0.5 "$SD_GB/sci_math.sp2" 0.4 "$SD_GB/sci_verify.sp2" 0.35 \
  "$SD_GB/sci_bio.sp2" 0.25 "$SD_GB/sci_evidentia.sp2" 0.2 "$SD_GB/sci_adversary.sp2" 0.15 >/dev/null

timeout --kill-after=10s 60s ./build/loom_manifest build "$TMPD/rev.oml" "$GB_BASE_H" "$TOK_GB" "$TOK_GB_SHA" DUAL_F64_AND_Q28_CERT "$POL" "$EVD" NONE \
  "$SD_GB/sci_adversary.sp2" 0.15 "$SD_GB/sci_evidentia.sp2" 0.2 "$SD_GB/sci_bio.sp2" 0.25 \
  "$SD_GB/sci_verify.sp2" 0.35 "$SD_GB/sci_math.sp2" 0.4 "$SD_GB/sci_physics.sp2" 0.5 >/dev/null

cmp "$TMPD/fwd.oml" "$TMPD/rev.oml" || { echo "FAIL: M9 manifest not permutation-invariant" >&2; exit 1; }
cmp "$TMPD/fwd.oml" fixtures/m9_gb156m_6strand.oml || { echo "FAIL: rebuilt M9 manifest differs from committed fixture" >&2; exit 1; }

set +e
./build/loom_manifest verify fixtures/m9_gb156m_6strand.oml "$GB_BASE_H" "$TOK_CPU_SHA" \
  "$SD_GB/sci_physics.sp2" "$SD_GB/sci_math.sp2" "$SD_GB/sci_verify.sp2" "$SD_GB/sci_bio.sp2" "$SD_GB/sci_evidentia.sp2" "$SD_GB/sci_adversary.sp2" >/dev/null 2>&1
MAN_TOK_RC=$?
set -e
if [ "$MAN_TOK_RC" -ne 72 ]; then
  echo "FAIL: manifest TOK_CPU_15.8M mismatch expected rc=72, got $MAN_TOK_RC" >&2
  exit 1
fi
echo "PASS: fixtures/m9_gb156m_6strand.oml permutation-invariant & TOK_CPU_15.8M mismatch rejected (rc=72)"

# 7. Run all 3 mandatory M9 CLI negative controls (rc=62/72/73) with 0 receipt mutations
PRE_SUMS="$(sha256sum fixtures/m9_gb156m_6strand.oml receipts/M9_GB10_QUALIFICATION.tsv receipts/m9_om4d_shards.tsv receipts/M9_GB10_QUALIFICATION_RECEIPT.md receipts/certs/m9_cross_register.omec)"

run_neg() {
  local exp_rc="$1"; shift
  set +e
  local out
  out="$(timeout --kill-after=10s 60s "$@" 2>&1)"
  local got_rc=$?
  set -e
  if [ "$got_rc" -ne "$exp_rc" ]; then
    echo "FAIL: negative control ($*) got rc=$got_rc (expected $exp_rc): $out" >&2
    exit 1
  fi
  echo "  [rc=$got_rc] $(echo "$out" | head -n 1)"
}

run_neg 62 ./build/loom_gb10_qual --neg-cross-spine
run_neg 72 ./build/loom_gb10_qual --neg-bitflip
run_neg 73 ./build/loom_gb10_qual --neg-tok-mismatch

POST_SUMS="$(sha256sum fixtures/m9_gb156m_6strand.oml receipts/M9_GB10_QUALIFICATION.tsv receipts/m9_om4d_shards.tsv receipts/M9_GB10_QUALIFICATION_RECEIPT.md receipts/certs/m9_cross_register.omec)"
if [ "$PRE_SUMS" != "$POST_SUMS" ]; then
  echo "FAIL: M9 negative controls mutated committed artifacts!" >&2
  exit 1
fi
echo "PASS: all 3 M9 CLI negative controls rejected cleanly (rc=62/72/73) with 0 mutations"

# 8. Optional GPU parity guard check (skipped when --skip-gpu is passed)
if [ "$SKIP_GPU" -eq 0 ]; then
  set +e
  GPU_OUT="$(timeout --kill-after=10s 30s ./build/loom_gb10_qual gpu-parity 2>&1)"
  GPU_RC=$?
  set -e
  if [ "$GPU_RC" -ne 0 ] && [ "$GPU_RC" -ne 77 ]; then
    echo "FAIL: unexpected gpu-parity rc=$GPU_RC: $GPU_OUT" >&2
    exit 1
  fi
  echo "PASS: gpu-parity guard exited cleanly (rc=$GPU_RC): $GPU_OUT"
else
  echo "SKIP: gpu-parity check skipped (--skip-gpu)"
fi

# 9. Verify unforked Evidentia OMEC01 certificate (m9_cross_register) via evidentia_cert
CERT_OUT="$(timeout --kill-after=10s 60s "$EV_CERT" verify receipts/certs/m9_cross_register.omec receipts/certs/m9_cross_register.emanifest.tsv)"
echo "$CERT_OUT" | grep -q '^EVIDENTIA_CERT_VERIFY_PASS$' || { echo "FAIL: cert verify failed: $CERT_OUT" >&2; exit 1; }
echo "$CERT_OUT" | grep -q '^evidence_grade=2$' || { echo "FAIL: cert grade!=2: $CERT_OUT" >&2; exit 1; }
echo "$CERT_OUT" | grep -q '^proof_status=1$' || { echo "FAIL: cert proof_status!=1: $CERT_OUT" >&2; exit 1; }
echo "$CERT_OUT" | grep -q '^outcome=1$' || { echo "FAIL: cert outcome!=1: $CERT_OUT" >&2; exit 1; }
echo "PASS: Evidentia OMEC01 certificate verified via unforked evidentia_cert (outcome=1 SUPPORTED, grade=2, proof_status=1)"

# 10. Audit receipts/M9_GB10_QUALIFICATION.tsv & receipts/m9_om4d_shards.tsv
M9_TSV_AUDIT="$(awk -F'\t' '
  NR==1 { if (NF != 8) { print "BAD_HDR"; exit 1 }; next }
  NF != 8 { print "BAD_COL "NR; exit 1 }
  $1 == "STRAND_VERIFY" { ns++ }
  $1 == "CROSS_REGISTER_REFUSAL" { nc++ }
  $1 == "GB10_ALGEBRA_PARITY" { na++ }
  $1 == "MCENTERED_CONTRACTION" { nm++ }
  $1 == "ALTERNATING_SCHEDULE_BOUND" { nsc++ }
  $1 == "LATENCY_AND_SWITCH" { nl++ }
  $1 == "RSS_ENERGY_AND_GPU" { nsys++ }
  $1 == "BEHAVIORAL_CROSS_REGISTER" { nb++ }
  END {
    if (ns!=7 || nc!=1 || na!=1 || nm!=1 || nsc!=4 || nl!=3 || nsys!=1 || nb!=8) {
      print "BAD_COUNTS ns="ns" nc="nc" na="na" nm="nm" nsc="nsc" nl="nl" nsys="nsys" nb="nb
      exit 1
    }
    print "strands="ns" sched="nsc" lat="nl" behav="nb
  }
' receipts/M9_GB10_QUALIFICATION.tsv)"

OM4D_M9="$(awk -F'\t' '
  NR==1 {
    if ($0 != "record_type\tslug_or_src\tkind_or_dst\trel_or_title\tx_or_weight\ty_or_gauge\tz_evid\tt_causal\tepistemic_state\tdisposition\tsha256_or_metric\tprovenance") {
      print "BAD_HEADER"; exit 1
    }
    next
  }
  NF != 12 { print "BAD_COLS "NR; exit 1 }
  $1 == "NODE" { nodes[$2] = 1; nn++ }
  $1 == "EDGE" { if (!($2 in nodes) || !($3 in nodes) || $2 == $3) { print "BAD_EDGE "NR; exit 1 }; ne++ }
  END {
    if (nn != 10 || ne != 9) { print "BAD_OM4D nn="nn" ne="ne; exit 1 }
    print "nodes="nn" edges="ne
  }
' receipts/m9_om4d_shards.tsv)"
echo "PASS: M9 TSV & OM4D02 audited (tsv=($M9_TSV_AUDIT) om4d=($OM4D_M9))"

# 11. Verify all 4 separated receipt categories & required labels in M9 receipt
for label in \
  "IDEAL_ALGEBRA" \
  "DETERMINISTIC_EXECUTABLE" \
  "CROSS_TARGET_PARITY" \
  "BLOCKED_EXTERNAL_VFIO_RING" \
  "BEHAVIORAL_AGREEMENT" \
  "NOT_AVAILABLE_SENSOR" \
  "--neg-cross-spine" \
  "--neg-bitflip" \
  "--neg-tok-mismatch"; do
  grep -q -- "$label" receipts/M9_GB10_QUALIFICATION_RECEIPT.md || {
    echo "FAIL: M9_GB10_QUALIFICATION_RECEIPT.md missing required label $label" >&2
    exit 1
  }
done

# 12. Verify receipt-lint-cli.js (0 errors) and 0 em/en dashes across all M0-M9 artifacts
LINT_FILES=(
  README.md
  AGENTS.md
  spec/OMLOOM01.md
  spec/composition.md
  spec/compatibility.md
  spec/independence.md
  spec/epistemic-contract.md
  benchmarks/M6_PROTOCOL_A_TO_G.md
  receipts/M0_INVENTORY_RECEIPT.md
  receipts/M1_COMPOSITION_RECEIPT.md
  receipts/M2_GEOMETRY_INTERFERENCE_RECEIPT.md
  receipts/M3_DECISION_CERTIFICATES_RECEIPT.md
  receipts/M4_CONDUCTOR_RECEIPT.md
  receipts/M5_COUNCIL_RECEIPT.md
  receipts/M6_CPU_CAMPAIGN_RECEIPT.md
  receipts/M7_OBSERVATORY_RECEIPT.md
  receipts/M8_LEARNED_CONDUCTOR_RECEIPT.md
  receipts/M9_GB10_QUALIFICATION_RECEIPT.md
)
timeout --kill-after=10s 120s node "$LINTER" check "${LINT_FILES[@]}"

if grep -rnP '[\x{2013}\x{2014}]' "${LINT_FILES[@]}" receipts/*.tsv receipts/certs/*.tsv src/loom_gb10_qual.om tests/test_m9.sh; then
  echo "FAIL: em/en dash found in M9 repository artifacts!" >&2
  exit 1
fi
echo "PASS: receipt-lint-cli.js (0 errors) and 0 em/en dashes across all M0-M9 artifacts"

# 13. Verify SHA256SUMS.txt unless skipped
if [ "$SKIP_SUMS" -eq 0 ] && [ -f SHA256SUMS.txt ]; then
  sha256sum -c SHA256SUMS.txt >/dev/null
  echo "PASS: SHA256SUMS.txt verified 100% OK"
fi

echo "OMEGA_LOOM_M9_GATE_PASS tsv=($M9_TSV_AUDIT) om4d=($OM4D_M9) neg_ctrls=62/72/73 omec01=SUPPORTED(grade=2) gpu=BLOCKED_EXTERNAL_VFIO_RING"
