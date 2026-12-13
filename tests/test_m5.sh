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
EV_KERNEL="${EV_KERNEL:-/home/drakestapleton/workspace/omega-evidentia/build/evidentia_kernel}"
EXP_EVK_SHA="0e664d3d3f6fd46e84827787ae446e7ca0c2f436aebf121c8f967574a6057cc8"
EV_CERT="${EV_CERT:-/home/drakestapleton/workspace/omega-evidentia/build/evidentia_cert}"
EXP_EVC_SHA="8c6b9a4f4d1cbcfc50d43217f2b771d53e9a4b2ddeb9db585552c3876b9fbc7e"
LINTER="${LINTER:-/home/drakestapleton/workspace/omega-harness/cli/dist/receipt-lint-cli.js}"

SD="/home/drakestapleton/.local/share/omega-loom/strands/cpu15m"
PRB="fixtures/m1_cpu15m_probes.bin"

echo "=== omega-loom Milestone M5 Verification Gate ==="

# 1. Zero forbidden compute languages (.c/.h/.py) and zero committed weight binaries (.ck/.sp/.sp2)
FORBIDDEN="$(find . -path ./.git -prune -o \( -name '*.c' -o -name '*.h' -o -name '*.py' -o -name '*.ck' -o -name '*.sp' -o -name '*.sp2' \) -print)"
if [ -n "$FORBIDDEN" ]; then
  echo "FAIL: forbidden source or binary weight files detected in repository:" >&2
  echo "$FORBIDDEN" >&2
  exit 1
fi
echo "PASS: 0 .c/.h/.py compute files and 0 .ck/.sp/.sp2 weight files in repository"

# 2. Verify pinned toolchain, unforked Evidentia 2b4737d, Lean isolation proof, and sci_adversary.sp2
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
check_pin "evidentia_cert" "$EV_CERT" "$EXP_EVC_SHA"
check_pin "proofs/LoomIsolation.lean" "proofs/LoomIsolation.lean" "8b486aaf662c9c191bd73317f8b165ca8431df5124d8c3e712434a7737218679"
check_pin "sci_adversary.sp2" "$SD/sci_adversary.sp2" "3bbc4d454746a4da9d4d43efee2efdfc02f8c5020415f5169948a972fcc6f5ba"
echo "PASS: pinned omc, omega-inspector, unforked Evidentia 2b4737d, LoomIsolation.lean, and sci_adversary.sp2 verified"

# 3. Static scan BOTH src/loom_adversary.om and src/loom_council.om via omega-inspector (strict, CLEAN, call_cycles=0)
for srcf in src/loom_adversary.om src/loom_council.om; do
  INSP_OUT="$(timeout --kill-after=10s 120s "$INSPECTOR" scan --strict --json "$srcf")"
  echo "$INSP_OUT" | grep -q '"verdict":"CLEAN"' || { echo "FAIL: $srcf not CLEAN: $INSP_OUT" >&2; exit 1; }
  echo "$INSP_OUT" | grep -q '"call_cycles":0' || { echo "FAIL: $srcf call_cycles!=0: $INSP_OUT" >&2; exit 1; }
  echo "$INSP_OUT" | grep -q '"param_over6":0' || { echo "FAIL: $srcf param_over6!=0: $INSP_OUT" >&2; exit 1; }
  echo "$INSP_OUT" | grep -q '"decl_after_fn":0' || { echo "FAIL: $srcf decl_after_fn!=0: $INSP_OUT" >&2; exit 1; }
  echo "$INSP_OUT" | grep -q '"unbounded_while":0' || { echo "FAIL: $srcf unbounded_while!=0: $INSP_OUT" >&2; exit 1; }
  echo "$INSP_OUT" | grep -q '"reg_over":0' || { echo "FAIL: $srcf reg_over!=0: $INSP_OUT" >&2; exit 1; }
done
echo "PASS: omega-inspector strict scan CLEAN (call_cycles=0) on src/loom_adversary.om & src/loom_council.om"

# 4. Compile BOTH Pure Seeded OM-2 binaries via pinned omc & run selftests
mkdir -p build
timeout --kill-after=10s 120s "$OMC" < src/loom_adversary.om > build/loom_adversary.tmp
chmod +x build/loom_adversary.tmp && mv -f build/loom_adversary.tmp build/loom_adversary
timeout --kill-after=10s 120s "$OMC" < src/loom_council.om > build/loom_council.tmp
chmod +x build/loom_council.tmp && mv -f build/loom_council.tmp build/loom_council
echo "PASS: compiled build/loom_adversary and build/loom_council via pinned omc"

ASEL="$(timeout --kill-after=10s 120s ./build/loom_adversary --selftest)"
echo "$ASEL" | grep -q '^LOOM_ADVERSARY_SELFTEST_PASS ' || { echo "FAIL: loom_adversary --selftest: $ASEL" >&2; exit 1; }
CSEL="$(timeout --kill-after=10s 120s ./build/loom_council --selftest)"
echo "$CSEL" | grep -q '^LOOM_COUNCIL_SELFTEST_PASS ' || { echo "FAIL: loom_council --selftest: $CSEL" >&2; exit 1; }
echo "PASS: $ASEL"
echo "PASS: $CSEL"

# 5. Live end-to-end council execution into temp dir: verify distinct OS PIDs, non-PID byte parity, OM4D02, & OMEC01
TMPD="$(mktemp -d /tmp/m5_gate_XXXXXX)"
trap 'chmod -R u+w "$TMPD" 2>/dev/null || true; rm -rf "$TMPD"' EXIT
mkdir -p "$TMPD/certs"

CRUN="$(timeout --kill-after=10s 120s ./build/loom_council run "$PRB" "$TMPD/council.tsv" "$TMPD/om4d.tsv" "$TMPD/certs")"
echo "$CRUN"
echo "$CRUN" | grep -q '^LOOM_COUNCIL_PASS cases=10 released=4 blocked=6 disagreements=3 inconclusives=2 ' || {
  echo "FAIL: loom_council run summary mismatch: $CRUN" >&2
  exit 1
}
echo "$CRUN" | grep -q 'fresh_adv_procs=26 distinct_adv_pids=26 ' || {
  echo "FAIL: distinct fresh child OS PID count mismatch: $CRUN" >&2
  exit 1
}
echo "$CRUN" | grep -q 'omec01_certs=3/3$' || {
  echo "FAIL: OMEC01 cert sealing/verification failed: $CRUN" >&2
  exit 1
}

# Verify live distinct child OS PIDs on fresh run AND prove fresh council_pid != committed council_pid
LIVE_PID_AUDIT="$(awk -F'\t' '
  NR==1 { if (NF != 16) { print "BAD_HDR"; exit 1 }; next }
  NF != 16 { print "BAD_COL "NR; exit 1 }
  $1 == "KERNEL_CHECK" { cpid = $4 + 0 }
  $1 == "COUNCIL_TRACE" || $1 == "LOC6_SUBSET" {
    n++
    p = $4 + 0
    a = $5 + 0
    pp = $6 + 0
    if (p <= 0 || a <= 0 || a == p || pp != p) {
      print "BAD_PID_BOUNDARY row="NR" c="p" a="a" pp="pp
      exit 1
    }
    if (a in seen) {
      print "DUP_ADV_PID "a
      exit 1
    }
    seen[a] = 1
    if ($7 != 1 || $8 != 0) {
      print "BAD_ATTEMPTS_RETRIES row="NR" att="$7" ret="$8
      exit 1
    }
  }
  END {
    if (n != 26 || cpid <= 0) { print "BAD_COUNT n="n" cpid="cpid; exit 1 }
    print "fresh_cpid="cpid" distinct_child_pids="n"/26 retries=0"
  }
' "$TMPD/council.tsv")"
echo "PASS: live OS fresh-process isolation audit ($LIVE_PID_AUDIT)"

COMMIT_CPID="$(awk -F'\t' '$1=="KERNEL_CHECK"{print $4; exit}' receipts/M5_COUNCIL_RECEIPT.tsv)"
FRESH_CPID="$(awk -F'\t' '$1=="KERNEL_CHECK"{print $4; exit}' "$TMPD/council.tsv")"
if [ "$COMMIT_CPID" = "$FRESH_CPID" ]; then
  echo "FAIL: fresh run council_pid ($FRESH_CPID) identical to committed council_pid ($COMMIT_CPID)" >&2
  exit 1
fi

# Verify byte-identical reproduction of ALL non-PID columns of M5_COUNCIL_RECEIPT.tsv
awk -F'\t' 'BEGIN{OFS="\t"} {if (NR>1) {$4="PID"; $5="APID"; $6="PPID"} print}' "$TMPD/council.tsv" > "$TMPD/fresh_nopid.tsv"
awk -F'\t' 'BEGIN{OFS="\t"} {if (NR>1) {$4="PID"; $5="APID"; $6="PPID"} print}' receipts/M5_COUNCIL_RECEIPT.tsv > "$TMPD/commit_nopid.tsv"
cmp "$TMPD/fresh_nopid.tsv" "$TMPD/commit_nopid.tsv" || {
  echo "FAIL: regenerated M5_COUNCIL_RECEIPT.tsv non-PID fields differ from committed receipt" >&2
  exit 1
}

# Verify 100% byte-identical OM4D02 shard reproduction
cmp "$TMPD/om4d.tsv" receipts/m5_om4d_shards.tsv || {
  echo "FAIL: regenerated m5_om4d_shards.tsv differs from committed shard" >&2
  exit 1
}
echo "PASS: deterministic non-PID byte parity (M5_COUNCIL_RECEIPT.tsv) and 100% byte-exact OM4D02 shard (m5_om4d_shards.tsv)"

# 6. Verify all 3 freshly sealed OMEC01 certs AND all 3 committed OMEC01 certs via unforked evidentia_cert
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
  verify_cert "$cdir" "m5_council_release_supported" 1
  verify_cert "$cdir" "m5_council_adversary_contradicted" 2
  verify_cert "$cdir" "m5_council_boundary_inconclusive" 0
done
echo "PASS: 3/3 fresh + 3/3 committed Evidentia OMEC01 disposition certs verified via unforked evidentia_cert"

# 7. Run all 5 mandatory M5 CLI negative controls (rc=71/72/73/74/75) with 0 receipt mutations
PRE_SUMS="$(sha256sum receipts/M5_COUNCIL_RECEIPT.tsv receipts/m5_om4d_shards.tsv receipts/M5_COUNCIL_RECEIPT.md receipts/certs/m5_council_*.omec)"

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

run_neg 71 ./build/loom_council --neg-missing-adversary
run_neg 72 ./build/loom_council --neg-adversary-disagree
run_neg 73 ./build/loom_council --neg-reused-h
run_neg 74 ./build/loom_council --neg-unresolvable-hash
run_neg 75 ./build/loom_council --neg-scratchpad-leak

POST_SUMS="$(sha256sum receipts/M5_COUNCIL_RECEIPT.tsv receipts/m5_om4d_shards.tsv receipts/M5_COUNCIL_RECEIPT.md receipts/certs/m5_council_*.omec)"
if [ "$PRE_SUMS" != "$POST_SUMS" ]; then
  echo "FAIL: M5 negative controls mutated committed receipts or certificates!" >&2
  exit 1
fi
echo "PASS: all 5 M5 CLI negative controls rejected cleanly (rc=71/72/73/74/75) with 0 mutations"

# 8. Audit committed receipts/M5_COUNCIL_RECEIPT.tsv (cases, disagreements, inconclusives, rho_spine, 6-level ladder)
M5_AUDIT="$(awk -F'\t' '
  NR==1 { if (NF != 16) { print "BAD_HDR"; exit 1 }; next }
  NF != 16 { print "BAD_COL "NR; exit 1 }
  $1 == "COUNCIL_TRACE" {
    nc++
    if ($14 == "RELEASED") nrel++
    else if ($14 == "BLOCKED") nblk++
    if ($11 == "ADVERSARIAL_INCONCLUSIVE") ninc++
    if ($16 ~ /disagree=1/) ndis++
    if ($8 != 0 || $7 != 1) { print "BAD_RETRY "NR; exit 1 }
    if ($16 !~ /resolved_evid=6;clean_env=1;ro_store=1/) { print "BAD_ISO "NR; exit 1 }
  }
  $1 == "SPINE_CORR" {
    nsc++
    if ($16 !~ /q28_blindspot=0\.000000;isolation_label=ISOLATED_PROCESS_SAME_SPINE/) { print "BAD_SC "NR; exit 1 }
  }
  $1 == "LOC6_SUBSET" {
    nl6++
    if ($16 ~ /L5_I_rel=-1\.000000/) l5nz++
  }
  $1 == "SUMMARY" { nsum++ }
  END {
    if (nc != 10 || nrel != 4 || nblk != 6 || ndis != 3 || ninc != 2 || nsc != 2 || nl6 != 16 || l5nz < 1 || nsum != 1) {
      print "BAD_M5_STATS nc="nc" nrel="nrel" nblk="nblk" ndis="ndis" ninc="ninc" nsc="nsc" nl6="nl6" l5nz="l5nz
      exit 1
    }
    print "cases="nc" released="nrel" blocked="nblk" disagreements="ndis" inconclusives="ninc" spine_corr="nsc" loc6="nl6
  }
' receipts/M5_COUNCIL_RECEIPT.tsv)"
echo "PASS: M5_COUNCIL_RECEIPT.tsv audited ($M5_AUDIT)"

# 9. Audit receipts/m5_om4d_shards.tsv (OM4D02 12-col schema, 4 epistemic states, LoomIsolation FORMALLY_PROVED, hyperedges)
OM4D_M5="$(awk -F'\t' '
  NR==1 {
    if ($0 != "record_type\tslug_or_src\tkind_or_dst\trel_or_title\tx_or_weight\ty_or_gauge\tz_evid\tt_causal\tepistemic_state\tdisposition\tsha256_or_metric\tprovenance") {
      print "BAD_HEADER"; exit 1
    }
    next
  }
  NF != 12 { print "BAD_COLS "NR; exit 1 }
  { st[$9]++ }
  $1 == "NODE" { nodes[$2] = 1; nn++; if ($2 == "proof:LoomIsolation" && $9 == "FORMALLY_PROVED") has_liso = 1 }
  $1 == "EDGE" { if (!($2 in nodes) || !($3 in nodes) || $2 == $3) { print "BAD_EDGE "NR; exit 1 }; ne++ }
  $1 == "HYPEREDGE" {
    k = split($3, a, ",")
    if (k < 3) { print "BAD_HE_ARITY "NR; exit 1 }
    for (i = 1; i <= k; i++) if (!(a[i] in nodes)) { print "BAD_HE_NODE "NR" "a[i]; exit 1 }
    nh++
  }
  END {
    if (has_liso != 1 || st["FORMALLY_PROVED"] < 1 || st["MEASURED"] < 1 || st["CONTRADICTED"] < 1 || st["HYPOTHESIZED"] < 1 || nh < 10) {
      print "BAD_OM4D_M5 has_liso="has_liso" nh="nh
      exit 1
    }
    print "nodes="nn" edges="ne" hyperedges="nh" proved="st["FORMALLY_PROVED"]" measured="st["MEASURED"]" contradicted="st["CONTRADICTED"]" hyp="st["HYPOTHESIZED"]
  }
' receipts/m5_om4d_shards.tsv)"
echo "PASS: OM4D02 M5 shard verified ($OM4D_M5)"

# 10. Verify 4 separate receipt categories, 3-layer isolation boundary, and required labels in M5 receipt
for label in \
  "IDEAL_ALGEBRA" \
  "DETERMINISTIC_EXECUTABLE" \
  "CROSS_TARGET_PARITY" \
  "CPU_ONLY_GB10_PENDING_M9" \
  "BEHAVIORAL_AGREEMENT" \
  "ISOLATED_PROCESS_SAME_SPINE" \
  "ADVERSARIAL_PASS" \
  "ADVERSARIAL_REJECT" \
  "ADVERSARIAL_INCONCLUSIVE" \
  "Abstract Lean 4 State-Machine" \
  "OS-Level Process Enforcement" \
  "Empirical Isolation" \
  "--neg-missing-adversary" \
  "--neg-adversary-disagree" \
  "--neg-reused-h" \
  "--neg-unresolvable-hash" \
  "--neg-scratchpad-leak"; do
  grep -q -- "$label" receipts/M5_COUNCIL_RECEIPT.md || {
    echo "FAIL: M5_COUNCIL_RECEIPT.md missing required label $label" >&2
    exit 1
  }
done

# 11. Verify receipt-lint-cli.js (0 errors) and 0 em/en dashes across all M0-M5 docs, specs, sources, and TSVs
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
  receipts/M4_CONDUCTOR_RECEIPT.md
  receipts/M5_COUNCIL_RECEIPT.md
)
timeout --kill-after=10s 120s node "$LINTER" check "${LINT_FILES[@]}"

if grep -rnP '[\x{2013}\x{2014}]' "${LINT_FILES[@]}" receipts/*.tsv receipts/certs/*.tsv src/loom_adversary.om src/loom_council.om; then
  echo "FAIL: em/en dash found in M5 repository artifacts!" >&2
  exit 1
fi
echo "PASS: receipt-lint-cli.js (0 errors) and 0 em/en dashes across all M0-M5 artifacts"

# 12. Verify SHA256SUMS.txt unless skipped
if [ "$SKIP_SUMS" -eq 0 ] && [ -f SHA256SUMS.txt ]; then
  sha256sum -c SHA256SUMS.txt
  echo "PASS: SHA256SUMS.txt verified 100% OK"
fi

echo "OMEGA_LOOM_M5_GATE_PASS council=($M5_AUDIT) pid_audit=($LIVE_PID_AUDIT) neg_ctrls=71/72/73/74/75 omec01_certs=3/3 om4d_m5=($OM4D_M5)"
