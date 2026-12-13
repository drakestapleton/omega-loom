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
LEAN_BIN="${LEAN_BIN:-/home/drakestapleton/.elan/bin/lean}"
EV_KERNEL="${EV_KERNEL:-/home/drakestapleton/workspace/omega-evidentia/build/evidentia_kernel}"
EXP_EVK_SHA="0e664d3d3f6fd46e84827787ae446e7ca0c2f436aebf121c8f967574a6057cc8"
EV_FRONTEND="${EV_FRONTEND:-/home/drakestapleton/workspace/omega-evidentia/build/evidentia_frontend}"
EXP_EVF_SHA="dc80fa7a87c4ba9fb20fcedd9f04235959f599854483d174231689a037648701"
EV_CERT="${EV_CERT:-/home/drakestapleton/workspace/omega-evidentia/build/evidentia_cert}"
EXP_EVC_SHA="8c6b9a4f4d1cbcfc50d43217f2b771d53e9a4b2ddeb9db585552c3876b9fbc7e"
LINTER="${LINTER:-/home/drakestapleton/workspace/omega-harness/cli/dist/receipt-lint-cli.js}"

PRB="fixtures/m1_cpu15m_probes.bin"

echo "=== omega-loom Milestone M3 Verification Gate ==="

# 1. Zero forbidden compute languages (.c/.h/.py) and zero committed weight binaries (.ck/.sp/.sp2)
FORBIDDEN="$(find . -path ./.git -prune -o \( -name '*.c' -o -name '*.h' -o -name '*.py' -o -name '*.ck' -o -name '*.sp' -o -name '*.sp2' \) -print)"
if [ -n "$FORBIDDEN" ]; then
  echo "FAIL: forbidden source or binary weight files detected in repository:" >&2
  echo "$FORBIDDEN" >&2
  exit 1
fi
echo "PASS: 0 .c/.h/.py compute files and 0 .ck/.sp/.sp2 weight files in repository"

# 2. Verify pinned omc, omega-inspector, and unforked omega-evidentia v1.0.0 binaries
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
check_pin "evidentia_kernel" "$EV_KERNEL" "$EXP_EVK_SHA"
check_pin "evidentia_frontend" "$EV_FRONTEND" "$EXP_EVF_SHA"
check_pin "evidentia_cert" "$EV_CERT" "$EXP_EVC_SHA"
echo "PASS: pinned omc, omega-inspector, and unforked omega-evidentia v1.0.0 binaries verified"

# 3. Static scan src/loom_witness.om via omega-inspector (strict, CLEAN, call_cycles=0)
INSP_OUT="$(timeout --kill-after=10s 120s "$INSPECTOR" scan --strict --json src/loom_witness.om)"
echo "$INSP_OUT" | grep -q '"verdict":"CLEAN"' || { echo "FAIL: src/loom_witness.om not CLEAN: $INSP_OUT" >&2; exit 1; }
echo "$INSP_OUT" | grep -q '"call_cycles":0' || { echo "FAIL: src/loom_witness.om call_cycles!=0: $INSP_OUT" >&2; exit 1; }
echo "$INSP_OUT" | grep -q '"param_over6":0' || { echo "FAIL: src/loom_witness.om param_over6!=0: $INSP_OUT" >&2; exit 1; }
echo "$INSP_OUT" | grep -q '"unbounded_while":0' || { echo "FAIL: src/loom_witness.om unbounded_while!=0: $INSP_OUT" >&2; exit 1; }
echo "$INSP_OUT" | grep -q '"reg_over":0' || { echo "FAIL: src/loom_witness.om reg_over!=0: $INSP_OUT" >&2; exit 1; }
echo "PASS: omega-inspector strict scan CLEAN (call_cycles=0) on src/loom_witness.om"

# 4. Compile src/loom_witness.om via pinned omc, run selftest & full deterministic run
mkdir -p build
timeout --kill-after=10s 120s "$OMC" < src/loom_witness.om > build/loom_witness.tmp
chmod +x build/loom_witness.tmp && mv -f build/loom_witness.tmp build/loom_witness
echo "PASS: compiled build/loom_witness via pinned omc"

WSEL="$(timeout --kill-after=10s 120s ./build/loom_witness --selftest)"
echo "$WSEL" | grep -q '^LOOM_WITNESS_SELFTEST_PASS ' || { echo "FAIL: loom_witness --selftest: $WSEL" >&2; exit 1; }
echo "PASS: $WSEL"

TMPD="$(mktemp -d /tmp/m3_gate_XXXXXX)"
trap 'rm -rf "$TMPD"' EXIT

WRUN="$(timeout --kill-after=10s 120s ./build/loom_witness run "$PRB" "$TMPD/certs.tsv" "$TMPD/farkas.tsv")"
echo "$WRUN"
echo "$WRUN" | grep -q '^LOOM_WITNESS_PASS ' || { echo "FAIL: loom_witness run failed: $WRUN" >&2; exit 1; }
echo "$WRUN" | grep -q 'grid_flips=0 ' || { echo "FAIL: unexpected non-zero grid flips: $WRUN" >&2; exit 1; }
echo "$WRUN" | grep -q 'o2_max_yA_up=0.000000000 ' || { echo "FAIL: Farkas yA_up not <= 0: $WRUN" >&2; exit 1; }
echo "$WRUN" | grep -q 'o3_state=INCONCLUSIVE_PRECISION ' || { echo "FAIL: Outcome 3 state mismatch: $WRUN" >&2; exit 1; }
cmp "$TMPD/certs.tsv" receipts/M3_DECISION_CERTIFICATES.tsv || {
  echo "FAIL: regenerated M3_DECISION_CERTIFICATES.tsv differs from committed receipt" >&2
  exit 1
}
cmp "$TMPD/farkas.tsv" receipts/M3_FARKAS_AND_WITNESSES.tsv || {
  echo "FAIL: regenerated M3_FARKAS_AND_WITNESSES.tsv differs from committed receipt" >&2
  exit 1
}
echo "PASS: loom_witness byte-identical reproduction (M3_DECISION_CERTIFICATES.tsv & M3_FARKAS_AND_WITNESSES.tsv)"

# 5. Run all 5 mandatory loom_witness CLI negative controls (rc=71/72/66/73/74) with 0 receipt mutations
PRE_SUMS="$(sha256sum receipts/M3_DECISION_CERTIFICATES.tsv receipts/M3_FARKAS_AND_WITNESSES.tsv receipts/M3_PROOF_SEMANTIC_AUDIT.tsv receipts/m3_om4d_shards.tsv receipts/M3_DECISION_CERTIFICATES_RECEIPT.md)"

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

run_neg 71 ./build/loom_witness --neg-fake-safe
run_neg 72 ./build/loom_witness --neg-bad-farkas
run_neg 66 ./build/loom_witness --neg-overflow-cert
run_neg 73 ./build/loom_witness --neg-inconclusive-as-violation
run_neg 74 ./build/loom_witness --neg-reused-cert

POST_SUMS="$(sha256sum receipts/M3_DECISION_CERTIFICATES.tsv receipts/M3_FARKAS_AND_WITNESSES.tsv receipts/M3_PROOF_SEMANTIC_AUDIT.tsv receipts/m3_om4d_shards.tsv receipts/M3_DECISION_CERTIFICATES_RECEIPT.md)"
if [ "$PRE_SUMS" != "$POST_SUMS" ]; then
  echo "FAIL: M3 negative controls mutated committed receipts!" >&2
  exit 1
fi
echo "PASS: all 5 loom_witness CLI negative controls rejected cleanly (rc=71/72/66/73/74) with 0 receipt mutations"

# 6. Verify Evidentia dual-emit determinism, verify-dual, --no-lean, and --neg-flip-ge-gt (rc=81)
timeout --kill-after=10s 120s "$EV_FRONTEND" emit spec/loom_m3_dual.espec "$TMPD/dual.omev" "$TMPD/dual.lean" >/dev/null
cmp "$TMPD/dual.omev" fixtures/loom_m3_dual.omev || { echo "FAIL: loom_m3_dual.omev emit mismatch" >&2; exit 1; }
cmp "$TMPD/dual.lean" proofs/LoomEvidentiaDual.lean || { echo "FAIL: LoomEvidentiaDual.lean emit mismatch" >&2; exit 1; }
timeout --kill-after=10s 120s "$EV_KERNEL" --verify fixtures/loom_m3_dual.omev --emit-manifest "$TMPD/dual.manifest.tsv" >/dev/null
cmp "$TMPD/dual.manifest.tsv" fixtures/loom_m3_dual.manifest.tsv || { echo "FAIL: loom_m3_dual.manifest.tsv mismatch" >&2; exit 1; }

DUAL_OUT="$(timeout --kill-after=10s 120s "$EV_FRONTEND" verify-dual spec/loom_m3_dual.espec fixtures/loom_m3_dual.omev proofs/LoomEvidentiaDual.lean --lean "$LEAN_BIN")"
echo "$DUAL_OUT"
echo "$DUAL_OUT" | grep -q '^DUAL_VERIFIED .*kernel_rc=0 lean_checked=1$' || { echo "FAIL: verify-dual failed: $DUAL_OUT" >&2; exit 1; }

NOLEAN_OUT="$(timeout --kill-after=10s 120s "$EV_FRONTEND" verify-dual spec/loom_m3_dual.espec fixtures/loom_m3_dual.omev proofs/LoomEvidentiaDual.lean --no-lean)"
echo "$NOLEAN_OUT"
echo "$NOLEAN_OUT" | grep -q '^EVIDENTIA_VERIFIED_ONLY .*kernel_rc=0 lean_checked=0$' || { echo "FAIL: verify-dual --no-lean failed: $NOLEAN_OUT" >&2; exit 1; }

run_neg 81 "$EV_FRONTEND" --neg-flip-ge-gt spec/loom_m3_dual.espec --lean "$LEAN_BIN"
echo "PASS: Evidentia dual-check (DUAL_VERIFIED), --no-lean (EVIDENTIA_VERIFIED_ONLY), and --neg-flip-ge-gt (rc=81) verified"

# 7. Independently verify ALL 6 Lean 4.36.0 files (0 sorry, 0 native_decide, ax_cnt==thm_cnt, core axioms only)
TOTAL_THM=0
TOTAL_AX=0
for lf in \
  proofs/LoomEvidentiaDual.lean \
  proofs/LoomComposition.lean \
  proofs/LoomIdentity.lean \
  proofs/LoomIsolation.lean \
  proofs/LoomInterference.lean \
  proofs/LoomWitness.lean; do
  lean_out="$(timeout --kill-after=10s 120s "$LEAN_BIN" -DwarningAsError=true "$lf" 2>&1)"
  if echo "$lean_out" | grep -qE 'sorryAx|Lean\.ofReduceBool|Lean\.trustCompiler|native_decide'; then
    echo "FAIL: forbidden Lean axiom in $lf" >&2
    exit 1
  fi
  joined="$(echo "$lean_out" | awk '
    /^[[:space:]]+/ { buf = buf " " $0; next }
    { if (NR > 1) print buf; buf = $0 }
    END { if (NR > 0) print buf }
  ' | sed -E 's/[[:space:]]+/ /g')"
  bad_ax="$(echo "$joined" | awk '
    /depends on axioms:/ {
      sub(/^.*depends on axioms: \[/, "")
      sub(/\].*$/, "")
      n = split($0, arr, /, /)
      for (i=1; i<=n; i++) {
        gsub(/^[[:space:]]+|[[:space:]]+$/, "", arr[i])
        a = arr[i]
        if (a != "propext" && a != "Classical.choice" && a != "Quot.sound") {
          print a
        }
      }
    }
  ')"
  if [ -n "$bad_ax" ]; then
    echo "FAIL: non-core Lean axiom ($bad_ax) in $lf" >&2
    exit 1
  fi
  pub_thm="$(grep -cE '^[[:space:]]*(theorem|lemma) ' "$lf")"
  ax_cnt="$(echo "$joined" | grep -cE "does not depend on any axioms|depends on axioms:")"
  if [ "$ax_cnt" -ne "$pub_thm" ] || [ "$pub_thm" -le 0 ]; then
    echo "FAIL: axiom print count mismatch in $lf ($ax_cnt != $pub_thm)" >&2
    exit 1
  fi
  TOTAL_THM=$((TOTAL_THM + pub_thm))
  TOTAL_AX=$((TOTAL_AX + ax_cnt))
  echo "  PASS [lean4] $lf: thms=$pub_thm ax_printed=$ax_cnt/$pub_thm sorry=0 native_decide=0"
done
echo "PASS: all 6 Lean 4.36.0 files verified (total_thms=$TOTAL_THM ax_printed=$TOTAL_AX/$TOTAL_THM core_axioms_only)"

# 8. Verify all 3 Evidentia OMEC01 3-axis outcome certificates + --neg-emp-to-thm (rc=73) & --neg-interval-cross (rc=77)
verify_cert() {
  local stem="$1" exp_outcome="$2"
  local out
  out="$(timeout --kill-after=10s 60s "$EV_CERT" verify "receipts/certs/${stem}.omec" "receipts/certs/${stem}.emanifest.tsv")"
  echo "$out" | grep -q '^EVIDENTIA_CERT_VERIFY_PASS$' || { echo "FAIL: cert $stem verify failed: $out" >&2; exit 1; }
  echo "$out" | grep -q '^evidence_grade=2$' || { echo "FAIL: cert $stem grade mismatch: $out" >&2; exit 1; }
  echo "$out" | grep -q '^proof_status=1$' || { echo "FAIL: cert $stem proof_status mismatch: $out" >&2; exit 1; }
  echo "$out" | grep -q "^outcome=${exp_outcome}$" || { echo "FAIL: cert $stem outcome!=$exp_outcome: $out" >&2; exit 1; }
  echo "  PASS [OMEC01] $stem: grade=2 proof=EVIDENTIA_VERIFIED outcome=$exp_outcome"
}
verify_cert "m3_outcome1_compatible" 1
verify_cert "m3_outcome2_infeasible" 2
verify_cert "m3_outcome3_inconclusive" 0
run_neg 73 "$EV_CERT" --neg-emp-to-thm
run_neg 77 "$EV_CERT" seal receipts/certs/m3_outcome3_inconclusive.spec.tsv "$TMPD/neg77.omec" "$TMPD/neg77.tsv" --neg-interval-cross
echo "PASS: all 3 Evidentia OMEC01 3-axis outcome certificates + --neg-emp-to-thm (rc=73) + --neg-interval-cross (rc=77) verified"

# 9. Verify all 11 broken-variant negative controls and 31 M0 obligations in M3_PROOF_SEMANTIC_AUDIT.tsv
AUDIT_STATS="$(awk -F'\t' '
  /^#/ { next }
  $1=="record_kind" { next }
  NF!=10 { print "BAD_COLS "NR; exit 1 }
  $1=="FILE_AUDIT" && $10=="PASS" { fa++ }
  $1=="OBLIGATION" {
    ob++
    if ($4=="EVIDENTIA_SUPPORTED_DUAL" && $10=="DUAL_VERIFIED") dual++
    else if ($4=="LEAN_ONLY_EVIDENTIA_UNSUPPORTED" && $10=="FORMALLY_PROVED_LEAN_ONLY") lean_only++
    else { print "BAD_OBL "NR; exit 1 }
  }
  $1=="BROKEN_VARIANT" && $10=="REFUTED_AS_EXPECTED" { bv++ }
  END {
    if (fa != 6 || ob != 31 || dual != 11 || lean_only != 20 || bv != 11) {
      print "BAD_AUDIT_COUNTS fa="fa" ob="ob" dual="dual" lean_only="lean_only" bv="bv
      exit 1
    }
    print "files="fa" obligations="ob" dual="dual" lean_only="lean_only" bv="bv
  }
' receipts/M3_PROOF_SEMANTIC_AUDIT.tsv)"
echo "PASS: M3_PROOF_SEMANTIC_AUDIT.tsv verified ($AUDIT_STATS)"

# Confirm CLI negative controls paired with BV-07 and BV-08 still fail closed
run_neg 72 ./build/loom_manifest --neg-tok-mismatch
run_neg 62 ./build/loom_manifest --neg-base-mismatch
run_neg 66 ./build/loom_core --neg-overflow
echo "PASS: all 11 broken-variant negative controls verified (11/11)"

# 10. Audit receipts/m3_om4d_shards.tsv (OM4D02, 4 epistemic states) and 4 receipt categories in M3 receipt
OM4D_M3="$(awk -F'\t' '
  NR==1 {
    if ($0 != "record_type\tslug_or_src\tkind_or_dst\trel_or_title\tx_or_weight\ty_or_gauge\tz_evid\tt_causal\tepistemic_state\tdisposition\tsha256_or_metric\tprovenance") {
      print "BAD_HEADER"; exit 1
    }
    next
  }
  NF!=12 { print "BAD_COLS "NR; exit 1 }
  { st[$9]++ }
  $1=="NODE" { nodes[$2]=1; nn++ }
  $1=="EDGE" { if (!($2 in nodes) || !($3 in nodes) || $2==$3) { print "BAD_EDGE "NR; exit 1 }; ne++ }
  $1=="HYPEREDGE" {
    k=split($3, a, ",")
    if (k < 3) { print "BAD_HE_ARITY "NR; exit 1 }
    for (i=1; i<=k; i++) if (!(a[i] in nodes)) { print "BAD_HE_NODE "NR" "a[i]; exit 1 }
    nh++
  }
  END {
    if (st["FORMALLY_PROVED"] < 1 || st["MEASURED"] < 1 || st["CONTRADICTED"] < 1 || st["HYPOTHESIZED"] < 1) {
      print "MISSING_EPISTEMIC_STATE"; exit 1
    }
    print "nodes="nn" edges="ne" hyperedges="nh" proved="st["FORMALLY_PROVED"]" measured="st["MEASURED"]" contradicted="st["CONTRADICTED"]" hyp="st["HYPOTHESIZED"]
  }
' receipts/m3_om4d_shards.tsv)"
echo "PASS: OM4D02 M3 shard verified ($OM4D_M3)"

for label in \
  "IDEAL_ALGEBRA" \
  "DETERMINISTIC_EXECUTABLE" \
  "CROSS_TARGET_PARITY" \
  "CPU_ONLY_GB10_PENDING_M9" \
  "BEHAVIORAL_AGREEMENT" \
  "COMPATIBLE_COMPOSITION_EXISTS" \
  "NO_COMPATIBLE_COMPOSITION_INFEASIBLE" \
  "INCONCLUSIVE_ADDITIONAL_EVIDENCE_REQUIRED" \
  "DUAL_VERIFIED" \
  "LEAN_ONLY_EVIDENTIA_UNSUPPORTED"; do
  grep -q "$label" receipts/M3_DECISION_CERTIFICATES_RECEIPT.md || {
    echo "FAIL: M3_DECISION_CERTIFICATES_RECEIPT.md missing required label $label" >&2
    exit 1
  }
done

# 11. Verify receipt-lint-cli.js (0 errors) and 0 em/en dashes across all M0-M3 docs, specs, proofs, sources, and TSVs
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
  receipts/M2_GEOMETRY_INTERFERENCE_RECEIPT.md
  receipts/M3_DECISION_CERTIFICATES_RECEIPT.md
)
timeout --kill-after=10s 120s node "$LINTER" check "${LINT_FILES[@]}"

if grep -rnP '[\x{2013}\x{2014}]' "${LINT_FILES[@]}" receipts/*.tsv receipts/certs/*.tsv spec/loom_m3_dual.espec proofs/*.lean src/loom_witness.om; then
  echo "FAIL: em/en dash found in M3 repository artifacts!" >&2
  exit 1
fi
echo "PASS: receipt-lint-cli.js (0 errors) and 0 em/en dashes across all M0-M3 artifacts"

# 12. Verify SHA256SUMS.txt unless skipped
if [ "$SKIP_SUMS" -eq 0 ] && [ -f SHA256SUMS.txt ]; then
  sha256sum -c SHA256SUMS.txt
  echo "PASS: SHA256SUMS.txt verified 100% OK"
fi

echo "OMEGA_LOOM_M3_GATE_PASS lean_thms=${TOTAL_THM}/${TOTAL_AX} dual_thms=36 bv=11/11 witness_neg=71/72/66/73/74 omec01_certs=3/3 om4d_m3=($OM4D_M3)"
