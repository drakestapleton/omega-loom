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
TURING="${TURING:-/home/drakestapleton/workspace/omega-bio/build/turing_score}"
LINTER="${LINTER:-/home/drakestapleton/workspace/omega-harness/cli/dist/receipt-lint-cli.js}"

echo "=== omega-loom Milestone M8 Verification Gate ==="

# 1. Zero forbidden compute languages (.c/.h/.py) and zero committed weight binaries (.ck/.sp/.sp2)
FORBIDDEN="$(find . -path ./.git -prune -o \( -name '*.c' -o -name '*.h' -o -name '*.py' -o -name '*.ck' -o -name '*.sp' -o -name '*.sp2' \) -print)"
if [ -n "$FORBIDDEN" ]; then
  echo "FAIL: forbidden source or binary weight files detected in repository:" >&2
  echo "$FORBIDDEN" >&2
  exit 1
fi
echo "PASS: 0 .c/.h/.py compute files and 0 .ck/.sp/.sp2 weight files in repository"

# 2. Verify pinned toolchain, unforked Evidentia 2b4737d, turing_score 8/8, & 8-partition commitment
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
sha256sum -c benchmarks/FINAL_SEALED_COMMITMENT.sha256 >/dev/null
timeout --kill-after=10s 60s "$TURING" self-test | grep -q '^SELF_TEST PASS 8/8$'
echo "PASS: pinned toolchain, unforked Evidentia 2b4737d, turing_score 8/8, and 8-partition SHA-256 commitment verified"

# 3. Static scan src/loom_learned_conductor.om via omega-inspector (strict, CLEAN, call_cycles=0)
INSP_OUT="$(timeout --kill-after=10s 120s "$INSPECTOR" scan --strict --json src/loom_learned_conductor.om)"
for chk in '"verdict":"CLEAN"' '"call_cycles":0' '"param_over6":0' '"decl_after_fn":0' '"unbounded_while":0' '"reg_over":0'; do
  echo "$INSP_OUT" | grep -q "$chk" || {
    echo "FAIL: src/loom_learned_conductor.om failed inspector check $chk: $INSP_OUT" >&2
    exit 1
  }
done
echo "PASS: omega-inspector strict scan CLEAN (call_cycles=0) on src/loom_learned_conductor.om"

# 4. Compile src/loom_learned_conductor.om via pinned omc & run --selftest
mkdir -p build
timeout --kill-after=10s 120s "$OMC" < src/loom_learned_conductor.om > build/loom_learned_conductor.tmp
chmod +x build/loom_learned_conductor.tmp && mv -f build/loom_learned_conductor.tmp build/loom_learned_conductor
M8_SEL="$(timeout --kill-after=10s 120s ./build/loom_learned_conductor --selftest)"
echo "$M8_SEL" | grep -q '^LOOM_LEARNED_CONDUCTOR_SELFTEST_PASS ' || {
  echo "FAIL: loom_learned_conductor --selftest: $M8_SEL" >&2
  exit 1
}
echo "PASS: compiled build/loom_learned_conductor and $M8_SEL"

# 5. Run all 3 mandatory M8 CLI negative controls (rc=71/72/73) with 0 receipt mutations
PRE_SUMS="$(sha256sum fixtures/m8_learned_router.omr receipts/M8_LEARNED_CONDUCTOR.tsv receipts/m8_om4d_shards.tsv receipts/M8_LEARNED_CONDUCTOR_RECEIPT.md receipts/certs/m8_baseline_g_vs_f.omec benchmarks/partitions/08_final_sealed.tok)"

run_neg() {
  local exp_rc="$1"; shift
  set +e
  local out
  out="$(timeout --kill-after=10s 120s "$@" 2>&1)"
  local got_rc=$?
  set -e
  if [ "$got_rc" -ne "$exp_rc" ]; then
    echo "FAIL: negative control ($*) got rc=$got_rc (expected $exp_rc): $out" >&2
    exit 1
  fi
  echo "  [rc=$got_rc] $(echo "$out" | head -n 1)"
}

run_neg 71 ./build/loom_learned_conductor --neg-bypass-verify
run_neg 72 ./build/loom_learned_conductor --neg-sealed-train
run_neg 73 ./build/loom_learned_conductor --neg-reopen-sealed

POST_SUMS="$(sha256sum fixtures/m8_learned_router.omr receipts/M8_LEARNED_CONDUCTOR.tsv receipts/m8_om4d_shards.tsv receipts/M8_LEARNED_CONDUCTOR_RECEIPT.md receipts/certs/m8_baseline_g_vs_f.omec benchmarks/partitions/08_final_sealed.tok)"
if [ "$PRE_SUMS" != "$POST_SUMS" ]; then
  echo "FAIL: M8 negative controls mutated committed artifacts!" >&2
  exit 1
fi
echo "PASS: all 3 M8 CLI negative controls rejected cleanly (rc=71/72/73) with 0 mutations"

# 6. Verify 100% byte-identical deterministic training strictly from 01_dev + 02_calibration (NEVER re-tuning sealed!)
TMPD="$(mktemp -d /tmp/m8_gate_XXXXXX)"
trap 'rm -rf "$TMPD"' EXIT
TR_OUT="$(timeout --kill-after=10s 120s ./build/loom_learned_conductor train "$TMPD/router.omr")"
echo "$TR_OUT"
echo "$TR_OUT" | grep -q '^LOOM_M8_TRAIN_PASS train_parts=01_dev,02_calibration sealed_train_accessed=0 selection_count=1 ' || {
  echo "FAIL: train summary mismatch: $TR_OUT" >&2
  exit 1
}
cmp "$TMPD/router.omr" fixtures/m8_learned_router.omr || {
  echo "FAIL: regenerated m8_learned_router.omr differs from fixtures/m8_learned_router.omr" >&2
  exit 1
}
echo "PASS: fixtures/m8_learned_router.omr reproduced 100% byte-identically strictly from 01_dev + 02_calibration"

# 7. Verify unforked Evidentia OMEC01 certificate (m8_baseline_g_vs_f) via evidentia_cert
CERT_OUT="$(timeout --kill-after=10s 60s "$EV_CERT" verify receipts/certs/m8_baseline_g_vs_f.omec receipts/certs/m8_baseline_g_vs_f.emanifest.tsv)"
echo "$CERT_OUT" | grep -q '^EVIDENTIA_CERT_VERIFY_PASS$' || { echo "FAIL: cert verify failed: $CERT_OUT" >&2; exit 1; }
echo "$CERT_OUT" | grep -q '^evidence_grade=2$' || { echo "FAIL: cert grade!=2: $CERT_OUT" >&2; exit 1; }
echo "$CERT_OUT" | grep -q '^proof_status=1$' || { echo "FAIL: cert proof_status!=1: $CERT_OUT" >&2; exit 1; }
echo "$CERT_OUT" | grep -q '^outcome=2$' || { echo "FAIL: cert honest outcome!=2 (CONTRADICTED): $CERT_OUT" >&2; exit 1; }
echo "PASS: Evidentia OMEC01 certificate verified via unforked evidentia_cert (outcome=2 CONTRADICTED, grade=2, proof_status=1)"

# 8. Audit receipts/M8_LEARNED_CONDUCTOR.tsv (single-shot lock, A..G sealed & heldout, 19 distinct PIDs, 4-way retention, INF_UNDEFINED)
M8_TSV_AUDIT="$(awk -F'\t' '
  NR==1 { if (NF != 16) { print "BAD_HDR"; exit 1 }; next }
  NF != 16 { print "BAD_COL "NR; exit 1 }
  $1 == "ROUTER_TRAIN" { ntr++ }
  $1 == "SEALED_WINDOW_EVAL" {
    nsw++
    if ($2 == "E_DISCRETE_COUNCIL" || $2 == "F_HYBRID_CONDUCTOR" || $2 == "G_LEARNED_CONDUCTOR") {
      p = $15 + 0
      if (p <= 0 || (p in seen)) { print "BAD_PID "p; exit 1 }
      seen[p] = 1; npid++
    }
  }
  $1 == "HELDOUT_EVAL" {
    nho++
    if ($2 == "F_HYBRID_CONDUCTOR" || $2 == "G_LEARNED_CONDUCTOR") {
      p = $15 + 0
      if (p <= 0 || (p in seen)) { print "BAD_PID "p; exit 1 }
      seen[p] = 1; npid++
    }
  }
  $1 == "SEALED_SUMMARY" {
    nss++
    if ($13 == 0 && $14 != "INF_UNDEFINED") { print "ZERO_DENOM_CHEAT "$2; exit 1 }
    if ($13 > 0 && $14 == "INF_UNDEFINED") { print "BAD_FINITE "$2; exit 1 }
    if ($16 !~ /selection_count=1/ || $16 !~ /gpu_wakes=0/) { print "BAD_META "$2; exit 1 }
  }
  $1 == "HELDOUT_SUMMARY" { nhs++ }
  $1 == "RETENTION_4WAY" { nret++ }
  $1 == "PROJECTION_PRESSURE_AUDIT" { npp++ }
  $1 == "SEALED_VERDICT" {
    nv++
    if ($14 != "CONTRADICTED" || $16 !~ /selection_count=1/ || $16 !~ /gpu_wakes=0/) { print "BAD_VERDICT"; exit 1 }
  }
  END {
    if (ntr!=1 || nsw!=21 || nss!=7 || nho!=35 || nhs!=7 || nret!=8 || npp!=2 || nv!=1 || npid!=19) {
      print "BAD_COUNTS ntr="ntr" nsw="nsw" nss="nss" nho="nho" nhs="nhs" nret="nret" npp="npp" nv="nv" npid="npid
      exit 1
    }
    print "sealed_win="nsw" sealed_sum="nss" heldout="nho" ret4="nret" pids="npid"/19 verdict=CONTRADICTED"
  }
' receipts/M8_LEARNED_CONDUCTOR.tsv)"

OM4D_M8="$(awk -F'\t' '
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
    if (nn != 15 || ne != 5) { print "BAD_OM4D nn="nn" ne="ne; exit 1 }
    print "nodes="nn" edges="ne
  }
' receipts/m8_om4d_shards.tsv)"
echo "PASS: M8 TSV & OM4D02 audited (tsv=($M8_TSV_AUDIT) om4d=($OM4D_M8))"

# 9. Verify all 4 separated receipt categories & required labels in M8 receipt
for label in \
  "IDEAL_ALGEBRA" \
  "DETERMINISTIC_EXECUTABLE" \
  "CROSS_TARGET_PARITY" \
  "CPU_ONLY_GB10_PENDING_M9" \
  "BEHAVIORAL_AGREEMENT" \
  "selection_count = 1" \
  "CONTRADICTED" \
  "INF_UNDEFINED" \
  "--neg-bypass-verify" \
  "--neg-sealed-train" \
  "--neg-reopen-sealed"; do
  grep -q -- "$label" receipts/M8_LEARNED_CONDUCTOR_RECEIPT.md || {
    echo "FAIL: M8_LEARNED_CONDUCTOR_RECEIPT.md missing required label $label" >&2
    exit 1
  }
done

# 10. Verify receipt-lint-cli.js (0 errors) and 0 em/en dashes across all M0-M8 artifacts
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
)
timeout --kill-after=10s 120s node "$LINTER" check "${LINT_FILES[@]}"

if grep -rnP '[\x{2013}\x{2014}]' "${LINT_FILES[@]}" receipts/*.tsv receipts/certs/*.tsv fixtures/m8_learned_router.omr src/loom_learned_conductor.om tests/test_m8.sh; then
  echo "FAIL: em/en dash found in M8 repository artifacts!" >&2
  exit 1
fi
echo "PASS: receipt-lint-cli.js (0 errors) and 0 em/en dashes across all M0-M8 artifacts"

# 11. Verify SHA256SUMS.txt unless skipped
if [ "$SKIP_SUMS" -eq 0 ] && [ -f SHA256SUMS.txt ]; then
  sha256sum -c SHA256SUMS.txt >/dev/null
  echo "PASS: SHA256SUMS.txt verified 100% OK"
fi

echo "OMEGA_LOOM_M8_GATE_PASS tsv=($M8_TSV_AUDIT) om4d=($OM4D_M8) neg_ctrls=71/72/73 omec01=CONTRADICTED(grade=2)"
