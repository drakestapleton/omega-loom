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

CK="/home/drakestapleton/.local/opt/ollm/omega-llm-15.8m-om2.ck"
SD="/home/drakestapleton/.local/share/omega-loom/strands/cpu15m"
MONO="$SD/monolith_combined.sp2"
EXP_MONO_SHA="de75ae548bbe90d86fa88832e4f213e769772f4aabc08cf333e106149108bed9"

echo "=== omega-loom Milestone M6 Verification Gate ==="

# 1. Zero forbidden compute languages (.c/.h/.py) and zero committed weight binaries (.ck/.sp/.sp2)
FORBIDDEN="$(find . -path ./.git -prune -o \( -name '*.c' -o -name '*.h' -o -name '*.py' -o -name '*.ck' -o -name '*.sp' -o -name '*.sp2' \) -print)"
if [ -n "$FORBIDDEN" ]; then
  echo "FAIL: forbidden source or binary weight files detected in repository:" >&2
  echo "$FORBIDDEN" >&2
  exit 1
fi
echo "PASS: 0 .c/.h/.py compute files and 0 .ck/.sp/.sp2 weight files in repository"

# 2. Verify pinned toolchain, unforked Evidentia 2b4737d, external monolith_combined.sp2, & 8-partition commitment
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
check_pin "monolith_combined.sp2" "$MONO" "$EXP_MONO_SHA"
sha256sum -c benchmarks/FINAL_SEALED_COMMITMENT.sha256 >/dev/null
timeout --kill-after=10s 60s "$TURING" self-test | grep -q '^SELF_TEST PASS 8/8$'
echo "PASS: pinned toolchain, unforked Evidentia 2b4737d, monolith_combined.sp2, turing_score 8/8, and 8-partition SHA-256 commitment verified"

# 3. Verify 1-bit tamper rejection (rc=61) on monolith_combined.sp2 without mutating the external strand
TMPD="$(mktemp -d /tmp/m6_gate_XXXXXX)"
trap 'chmod -R u+w "$TMPD" 2>/dev/null || true; rm -rf "$TMPD"' EXIT
mkdir -p "$TMPD/certs"

cp "$MONO" "$TMPD/tamper_mono.sp2"
orig_hex="$(od -An -tx1 -j120 -N1 "$TMPD/tamper_mono.sp2" | tr -d ' \n')"
flip_dec=$(( (16#$orig_hex) ^ 1 ))
printf "\\$(printf '%03o' "$flip_dec")" | dd of="$TMPD/tamper_mono.sp2" bs=1 seek=120 count=1 conv=notrunc status=none
set +e
timeout --kill-after=10s 60s "$OLLM" spchord "$CK" benchmarks/partitions/01_dev.tok 1 "$TMPD/tamper_mono.sp2" 1.0 >/dev/null 2>&1
MONO_TAMP_RC=$?
set -e
if [ "$MONO_TAMP_RC" -ne 61 ]; then
  echo "FAIL: monolith_combined.sp2 1-bit tamper returned rc=$MONO_TAMP_RC (expected 61)" >&2
  exit 1
fi
echo "PASS: monolith_combined.sp2 1-bit tamper rejected fail-closed (rc=61)"

# 4. Static scan src/loom_retention.om via omega-inspector (strict, CLEAN, call_cycles=0)
INSP_OUT="$(timeout --kill-after=10s 120s "$INSPECTOR" scan --strict --json src/loom_retention.om)"
echo "$INSP_OUT" | grep -q '"verdict":"CLEAN"' || { echo "FAIL: src/loom_retention.om not CLEAN: $INSP_OUT" >&2; exit 1; }
echo "$INSP_OUT" | grep -q '"call_cycles":0' || { echo "FAIL: src/loom_retention.om call_cycles!=0: $INSP_OUT" >&2; exit 1; }
echo "$INSP_OUT" | grep -q '"param_over6":0' || { echo "FAIL: src/loom_retention.om param_over6!=0: $INSP_OUT" >&2; exit 1; }
echo "$INSP_OUT" | grep -q '"decl_after_fn":0' || { echo "FAIL: src/loom_retention.om decl_after_fn!=0: $INSP_OUT" >&2; exit 1; }
echo "$INSP_OUT" | grep -q '"unbounded_while":0' || { echo "FAIL: src/loom_retention.om unbounded_while!=0: $INSP_OUT" >&2; exit 1; }
echo "$INSP_OUT" | grep -q '"reg_over":0' || { echo "FAIL: src/loom_retention.om reg_over!=0: $INSP_OUT" >&2; exit 1; }
echo "PASS: omega-inspector strict scan CLEAN (call_cycles=0) on src/loom_retention.om"

# 5. Compile src/loom_retention.om via pinned omc & run selftest
mkdir -p build
timeout --kill-after=10s 120s "$OMC" < src/loom_retention.om > build/loom_retention.tmp
chmod +x build/loom_retention.tmp && mv -f build/loom_retention.tmp build/loom_retention
RSEL="$(timeout --kill-after=10s 120s ./build/loom_retention --selftest)"
echo "$RSEL" | grep -q '^LOOM_RETENTION_SELFTEST_PASS ' || { echo "FAIL: loom_retention --selftest: $RSEL" >&2; exit 1; }
echo "PASS: compiled build/loom_retention and $RSEL"

# 6. Run all 3 mandatory M6 CLI negative controls (rc=71/72/73) with 0 receipt mutations
PRE_SUMS="$(sha256sum receipts/M6_BASELINES_A_TO_F.tsv receipts/M6_RETENTION_4WAY.tsv receipts/m6_om4d_shards.tsv receipts/M6_CPU_CAMPAIGN_RECEIPT.md receipts/certs/m6_*.omec benchmarks/partitions/08_final_sealed.tok)"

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

run_neg 71 ./build/loom_retention --neg-zero-denom
run_neg 72 ./build/loom_retention --neg-sealed-peek
run_neg 73 ./build/loom_retention --neg-forget-mask

POST_SUMS="$(sha256sum receipts/M6_BASELINES_A_TO_F.tsv receipts/M6_RETENTION_4WAY.tsv receipts/m6_om4d_shards.tsv receipts/M6_CPU_CAMPAIGN_RECEIPT.md receipts/certs/m6_*.omec benchmarks/partitions/08_final_sealed.tok)"
if [ "$PRE_SUMS" != "$POST_SUMS" ]; then
  echo "FAIL: M6 negative controls mutated committed receipts, certs, or FINAL_SEALED!" >&2
  exit 1
fi
echo "PASS: all 3 M6 CLI negative controls rejected cleanly (rc=71/72/73) with 0 mutations"

# 7. Live end-to-end M6 campaign execution into temp dir: verify distinct fresh PIDs, deterministic parity, & OMEC01 certs
RRUN="$(timeout --kill-after=10s 120s ./build/loom_retention run "$TMPD/base.tsv" "$TMPD/ret.tsv" "$TMPD/om4d.tsv" "$TMPD/certs")"
echo "$RRUN"
echo "$RRUN" | grep -q '^LOOM_RETENTION_PASS partitions=7/7 final_sealed_queries=0 baselines=A\.\.F reserved=G b_w=2 f_w=5 nve=6 nvf=6 pid=14 ' || {
  echo "FAIL: loom_retention run summary mismatch: $RRUN" >&2
  exit 1
}

# Verify 100% byte-identical reproduction of M6_RETENTION_4WAY.tsv & m6_om4d_shards.tsv
cmp "$TMPD/ret.tsv" receipts/M6_RETENTION_4WAY.tsv || {
  echo "FAIL: regenerated M6_RETENTION_4WAY.tsv differs from committed receipt" >&2
  exit 1
}
cmp "$TMPD/om4d.tsv" receipts/m6_om4d_shards.tsv || {
  echo "FAIL: regenerated m6_om4d_shards.tsv differs from committed shard" >&2
  exit 1
}

# Verify 100% deterministic parity on all non-timing/non-PID fields of M6_BASELINES_A_TO_F.tsv AND fresh distinct OS PIDs
awk -F'\t' 'BEGIN{OFS="\t"} NR==1{print;next} $1=="SILICON_PERF"{print $1,$2,$3,$4,$13;next} {if($1=="PARTITION_EVAL"||$1=="BASELINE_SUMMARY"||$1=="BUDGET_TRADEOFF"){$14=($13==0?"INF_UNDEFINED":"FINITE");$15="PID";$16="DET"} print}' "$TMPD/base.tsv" > "$TMPD/fresh_det.tsv"
awk -F'\t' 'BEGIN{OFS="\t"} NR==1{print;next} $1=="SILICON_PERF"{print $1,$2,$3,$4,$13;next} {if($1=="PARTITION_EVAL"||$1=="BASELINE_SUMMARY"||$1=="BUDGET_TRADEOFF"){$14=($13==0?"INF_UNDEFINED":"FINITE");$15="PID";$16="DET"} print}' receipts/M6_BASELINES_A_TO_F.tsv > "$TMPD/commit_det.tsv"
cmp "$TMPD/fresh_det.tsv" "$TMPD/commit_det.tsv" || {
  echo "FAIL: regenerated M6_BASELINES_A_TO_F.tsv deterministic fields differ from committed receipt" >&2
  exit 1
}

COMMIT_PID="$(awk -F'\t' '$1=="SILICON_PERF"{print $15; exit}' receipts/M6_BASELINES_A_TO_F.tsv)"
FRESH_PID="$(awk -F'\t' '$1=="SILICON_PERF"{print $15; exit}' "$TMPD/base.tsv")"
if [ "$COMMIT_PID" = "$FRESH_PID" ]; then
  echo "FAIL: fresh parent PID ($FRESH_PID) identical to committed parent PID ($COMMIT_PID)" >&2
  exit 1
fi

PID_AUDIT="$(awk -F'\t' '
  $1=="PARTITION_EVAL" && ($2=="E_DISCRETE_COUNCIL" || $2=="F_HYBRID_CONDUCTOR") {
    n++
    p = $15 + 0
    if (p <= 0 || (p in seen)) { print "BAD_PID "p; exit 1 }
    seen[p] = 1
  }
  END {
    if (n != 14) { print "BAD_CNT "n; exit 1 }
    print "distinct_adv_pids="n"/14"
  }
' "$TMPD/base.tsv")"
echo "PASS: live deterministic parity (M6_BASELINES_A_TO_F.tsv), byte-exact M6_RETENTION_4WAY.tsv & m6_om4d_shards.tsv, and $PID_AUDIT"

# 8. Verify all 4 freshly sealed + 4 committed Evidentia OMEC01 certs via unforked evidentia_cert
verify_cert() {
  local dir="$1" stem="$2" exp_outcome="$3"
  local out
  out="$(timeout --kill-after=10s 60s "$EV_CERT" verify "${dir}/${stem}.omec" "${dir}/${stem}.emanifest.tsv")"
  echo "$out" | grep -q '^EVIDENTIA_CERT_VERIFY_PASS$' || { echo "FAIL: cert $dir/$stem verify failed: $out" >&2; exit 1; }
  echo "$out" | grep -q '^evidence_grade=2$' || { echo "FAIL: cert $dir/$stem grade mismatch: $out" >&2; exit 1; }
  echo "$out" | grep -q '^proof_status=1$' || { echo "FAIL: cert $dir/$stem proof_status mismatch: $out" >&2; exit 1; }
  echo "$out" | grep -q "^outcome=${exp_outcome}$" || { echo "FAIL: cert $dir/$stem outcome!=$exp_outcome: $out" >&2; exit 1; }
}
for cdir in "$TMPD/certs" "receipts/certs"; do
  verify_cert "$cdir" "m6_hybrid_f_verified_advantage" 1
  verify_cert "$cdir" "m6_monolith_b_honest_win" 1
  verify_cert "$cdir" "m6_retention_4way_audit" 1
  verify_cert "$cdir" "m6_final_sealed_m8_reserve" 0
done
echo "PASS: 4/4 fresh + 4/4 committed Evidentia OMEC01 certificates verified via unforked evidentia_cert"

# 9. Audit M6_BASELINES_A_TO_F.tsv, M6_RETENTION_4WAY.tsv, and m6_om4d_shards.tsv schemas & invariants
M6_BASE_AUDIT="$(awk -F'\t' '
  NR==1 { if (NF != 16) { print "BAD_HDR"; exit 1 }; next }
  NF != 16 { print "BAD_COL "NR; exit 1 }
  $1 == "PARTITION_EVAL" { np++ }
  $1 == "BASELINE_SUMMARY" {
    nb++
    if ($13 == 0 && $14 != "INF_UNDEFINED") { print "ZERO_DENOM_CHEAT "$2; exit 1 }
    if ($13 > 0 && $14 == "INF_UNDEFINED") { print "BAD_FINITE "$2; exit 1 }
  }
  $1 == "SEALED_RESERVE" {
    if ($2 != "G_RESERVED_FOR_M8_UNTOUCHED" || $3 != "08_final_sealed" || $4 != 0 || $14 != "INF_UNDEFINED" || $16 !~ /final_sealed_queries=0/) {
      print "BAD_SEALED_ROW"; exit 1
    }
    nsr++
  }
  END {
    if (np != 42 || nb != 6 || nsr != 1) { print "BAD_COUNTS np="np" nb="nb" nsr="nsr; exit 1 }
    print "part_rows="np" base_rows="nb" sealed_reserve="nsr
  }
' receipts/M6_BASELINES_A_TO_F.tsv)"

M6_RET_AUDIT="$(awk -F'\t' '
  NR==1 { if (NF != 10) { print "BAD_HDR"; exit 1 }; next }
  NF != 10 { print "BAD_COL "NR; exit 1 }
  $1 == "ARTIFACT_RETENTION" || $1 == "ROUTING_RETENTION" || $1 == "BEHAVIORAL_RETENTION" || $1 == "COMPOSITIONAL_RETENTION" {
    axes++
    if ($9 != "PASS") { print "RET_FAIL "$1; exit 1 }
  }
  $1 == "MOBIUS_INTERFERENCE" {
    mob++
    if ($7 + 0 > 0.000001 || $9 != "PASS") { print "BAD_ILOGIT "$3" "$7; exit 1 }
  }
  $1 == "MARGINAL_UTILITY" { marg++ }
  END {
    if (axes != 4 || mob != 20 || marg != 2) { print "BAD_RET axes="axes" mob="mob" marg="marg; exit 1 }
    print "axes="axes" mobius_ctrl0="mob"/20 marginal="marg
  }
' receipts/M6_RETENTION_4WAY.tsv)"

OM4D_M6="$(awk -F'\t' '
  NR==1 {
    if ($0 != "record_type\tslug_or_src\tkind_or_dst\trel_or_title\tx_or_weight\ty_or_gauge\tz_evid\tt_causal\tepistemic_state\tdisposition\tsha256_or_metric\tprovenance") {
      print "BAD_HEADER"; exit 1
    }
    next
  }
  NF != 12 { print "BAD_COLS "NR; exit 1 }
  { st[$9]++ }
  $1 == "NODE" { nodes[$2] = 1; nn++ }
  $1 == "EDGE" { if (!($2 in nodes) || !($3 in nodes) || $2 == $3) { print "BAD_EDGE "NR; exit 1 }; ne++ }
  $1 == "HYPEREDGE" {
    k = split($3, a, ",")
    if (k < 3) { print "BAD_HE_ARITY "NR; exit 1 }
    for (i = 1; i <= k; i++) if (!(a[i] in nodes)) { print "BAD_HE_NODE "NR" "a[i]; exit 1 }
    if ($11 !~ /ctrl=0\.000000/) { print "BAD_HE_CTRL "NR; exit 1 }
    nh++
  }
  END {
    if (nn < 18 || ne < 8 || nh != 10 || st["MEASURED"] < 20 || st["UNTESTED"] < 4) {
      print "BAD_OM4D_M6 nn="nn" ne="ne" nh="nh" unt="st["UNTESTED"]
      exit 1
    }
    print "nodes="nn" edges="ne" hyperedges="nh" measured="st["MEASURED"]" untested="st["UNTESTED"]
  }
' receipts/m6_om4d_shards.tsv)"
echo "PASS: M6 TSVs & OM4D02 audited (base=($M6_BASE_AUDIT) ret=($M6_RET_AUDIT) om4d=($OM4D_M6))"

# 10. Verify all 4 separated receipt categories and required labels in M6 receipt
for label in \
  "IDEAL_ALGEBRA" \
  "DETERMINISTIC_EXECUTABLE" \
  "CROSS_TARGET_PARITY" \
  "CPU_ONLY_GB10_PENDING_M9" \
  "BEHAVIORAL_AGREEMENT" \
  "RESERVED_FOR_M8_UNTOUCHED" \
  "final_sealed_queries = 0" \
  "INF_UNDEFINED" \
  "Monolith \`B\` WINS" \
  "1. Artifact Retention" \
  "2. Routing Retention" \
  "3. Behavioral Retention" \
  "4. Compositional Retention" \
  "--neg-zero-denom" \
  "--neg-sealed-peek" \
  "--neg-forget-mask"; do
  grep -q -- "$label" receipts/M6_CPU_CAMPAIGN_RECEIPT.md || {
    echo "FAIL: M6_CPU_CAMPAIGN_RECEIPT.md missing required label $label" >&2
    exit 1
  }
done

# 11. Verify receipt-lint-cli.js (0 errors) and 0 em/en dashes across all M0-M6 artifacts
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
)
timeout --kill-after=10s 120s node "$LINTER" check "${LINT_FILES[@]}"

if grep -rnP '[\x{2013}\x{2014}]' "${LINT_FILES[@]}" receipts/*.tsv receipts/certs/*.tsv src/loom_retention.om benchmarks/FINAL_SEALED_COMMITMENT.sha256; then
  echo "FAIL: em/en dash found in M6 repository artifacts!" >&2
  exit 1
fi
echo "PASS: receipt-lint-cli.js (0 errors) and 0 em/en dashes across all M0-M6 artifacts"

# 12. Verify SHA256SUMS.txt unless skipped
if [ "$SKIP_SUMS" -eq 0 ] && [ -f SHA256SUMS.txt ]; then
  sha256sum -c SHA256SUMS.txt
  echo "PASS: SHA256SUMS.txt verified 100% OK"
fi

echo "OMEGA_LOOM_M6_GATE_PASS base=($M6_BASE_AUDIT) ret=($M6_RET_AUDIT) pid=($PID_AUDIT) neg_ctrls=71/72/73 omec01_certs=4/4 om4d_m6=($OM4D_M6)"
