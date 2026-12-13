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
LINTER="${LINTER:-/home/drakestapleton/workspace/omega-harness/cli/dist/receipt-lint-cli.js}"

CK="/home/drakestapleton/.local/opt/ollm/omega-llm-15.8m-om2.ck"
PRB="fixtures/m1_cpu15m_probes.bin"

echo "=== omega-loom Milestone M2 Verification Gate ==="

# 1. Zero forbidden compute languages (.c/.h/.py) and zero committed weight binaries (.ck/.sp/.sp2)
FORBIDDEN="$(find . -path ./.git -prune -o \( -name '*.c' -o -name '*.h' -o -name '*.py' -o -name '*.ck' -o -name '*.sp' -o -name '*.sp2' \) -print)"
if [ -n "$FORBIDDEN" ]; then
  echo "FAIL: forbidden source or binary weight files detected in repository:" >&2
  echo "$FORBIDDEN" >&2
  exit 1
fi
echo "PASS: 0 .c/.h/.py compute files and 0 .ck/.sp/.sp2 weight files in repository"

# 2. Verify pinned omc and omega-inspector SHA-256
GOT_OMC_SHA="$(sha256sum "$OMC" | awk '{print $1}')"
if [ "$GOT_OMC_SHA" != "$EXP_OMC_SHA" ]; then
  echo "FAIL: pinned omc sha256 mismatch ($GOT_OMC_SHA != $EXP_OMC_SHA)" >&2
  exit 1
fi
GOT_INSP_SHA="$(sha256sum "$INSPECTOR" | awk '{print $1}')"
if [ "$GOT_INSP_SHA" != "$EXP_INSP_SHA" ]; then
  echo "FAIL: pinned omega-inspector sha256 mismatch ($GOT_INSP_SHA != $EXP_INSP_SHA)" >&2
  exit 1
fi
echo "PASS: pinned omc ($GOT_OMC_SHA) and omega-inspector ($GOT_INSP_SHA) verified"

# 3. Static scan src/loom_geometry.om and src/loom_interference.om via omega-inspector (strict, CLEAN, call_cycles=0)
for srcf in src/loom_geometry.om src/loom_interference.om; do
  INSP_OUT="$(timeout --kill-after=10s 120s "$INSPECTOR" scan --strict --json "$srcf")"
  echo "$INSP_OUT" | grep -q '"verdict":"CLEAN"' || { echo "FAIL: $srcf not CLEAN: $INSP_OUT" >&2; exit 1; }
  echo "$INSP_OUT" | grep -q '"call_cycles":0' || { echo "FAIL: $srcf call_cycles!=0: $INSP_OUT" >&2; exit 1; }
  echo "$INSP_OUT" | grep -q '"param_over6":0' || { echo "FAIL: $srcf param_over6!=0: $INSP_OUT" >&2; exit 1; }
  echo "$INSP_OUT" | grep -q '"unbounded_while":0' || { echo "FAIL: $srcf unbounded_while!=0: $INSP_OUT" >&2; exit 1; }
  echo "$INSP_OUT" | grep -q '"reg_over":0' || { echo "FAIL: $srcf reg_over!=0: $INSP_OUT" >&2; exit 1; }
done
echo "PASS: omega-inspector strict scan CLEAN (call_cycles=0) on src/loom_geometry.om & src/loom_interference.om"

# 4. Compile both OM-2 binaries via pinned omc
mkdir -p build
timeout --kill-after=10s 120s "$OMC" < src/loom_geometry.om > build/loom_geometry.tmp
chmod +x build/loom_geometry.tmp && mv -f build/loom_geometry.tmp build/loom_geometry
timeout --kill-after=10s 120s "$OMC" < src/loom_interference.om > build/loom_interference.tmp
chmod +x build/loom_interference.tmp && mv -f build/loom_interference.tmp build/loom_interference
echo "PASS: compiled build/loom_geometry and build/loom_interference via pinned omc"

# 5. Run self-tests on both M2 binaries
GSEL="$(timeout --kill-after=10s 120s ./build/loom_geometry --selftest)"
ISEL="$(timeout --kill-after=10s 120s ./build/loom_interference --selftest)"
echo "$GSEL" | grep -q '^LOOM_GEOMETRY_SELFTEST_PASS ' || { echo "FAIL: loom_geometry --selftest: $GSEL" >&2; exit 1; }
echo "$ISEL" | grep -q '^LOOM_INTERFERENCE_SELFTEST_PASS ' || { echo "FAIL: loom_interference --selftest: $ISEL" >&2; exit 1; }
echo "PASS: selftests passed"
echo "  $GSEL"
echo "  $ISEL"

# 6. Run live M2 Part A (loom_geometry) & Part B (loom_interference) to temp files and verify deterministic parity
TMP_GEOM="/tmp/m2_gate_geom_$$.tsv"
TMP_MOB="/tmp/m2_gate_mob_$$.tsv"
TMP_O4D="/tmp/m2_gate_o4d_$$.tsv"
trap 'rm -f "$TMP_GEOM" "$TMP_MOB" "$TMP_O4D"' EXIT

GEOM_OUT="$(timeout --kill-after=10s 120s ./build/loom_geometry run "$PRB" "$CK" "$TMP_GEOM")"
echo "$GEOM_OUT"
echo "$GEOM_OUT" | grep -q '^LOOM_GEOMETRY_PASS ' || { echo "FAIL: loom_geometry failed: $GEOM_OUT" >&2; exit 1; }
echo "$GEOM_OUT" | grep -q 'all_psd_ok=1' || { echo "FAIL: loom_geometry all_psd_ok!=1: $GEOM_OUT" >&2; exit 1; }

diff -u <(grep -v '^BENCH_PATH_AB' receipts/M2_GRAM_GEOMETRY.tsv) <(grep -v '^BENCH_PATH_AB' "$TMP_GEOM") || {
  echo "FAIL: loom_geometry non-timing rows differ from committed receipts/M2_GRAM_GEOMETRY.tsv" >&2
  exit 1
}
awk -F'\t' '
  $1=="BENCH_PATH_AB" && $3=="all_4_probes" {
    if ($6+0 > 1e-9 || $7+0 <= 1.0) { print "FAIL: BENCH_PATH_AB diff="$6" speedup="$7; exit 1 }
    ok_b=1
  }
  $1=="SHIFT_INVARIANCE" && $3=="all_4_probes" {
    if ($6+0 > 1e-12 || $7+0 <= 1e5 || $9 != "1") { print "FAIL: SHIFT_INVARIANCE"; exit 1 }
    ok_s=1
  }
  $1=="FISHER_KL_CHECK" && $3=="all_4_probes" {
    if ($6+0 >= 1e-3 || $8 != "1" || $9 != "8") { print "FAIL: FISHER_KL_CHECK"; exit 1 }
    ok_f=1
  }
  END { if (!ok_b || !ok_s || !ok_f) { print "FAIL: missing M2_GRAM_GEOMETRY diagnostic summary rows"; exit 1 } }
' "$TMP_GEOM"
echo "PASS: loom_geometry deterministic parity (0-byte non-timing diff), Path A/B <=1e-9, Shift <=1e-12, Fisher-KL <1e-3"

INTERF_OUT="$(timeout --kill-after=10s 120s ./build/loom_interference run "$PRB" "$TMP_MOB" "$TMP_O4D")"
echo "$INTERF_OUT"
echo "$INTERF_OUT" | grep -q '^LOOM_INTERFERENCE_PASS RAW_LOGIT_MOBIUS_ZERO_PASS ' || {
  echo "FAIL: loom_interference did not pass hard logit control: $INTERF_OUT" >&2
  exit 1
}
echo "$INTERF_OUT" | grep -q 'vocab_checks=933888 .*q28_encl=64/64 ' || {
  echo "FAIL: loom_interference vocab_checks or q28_encl mismatch: $INTERF_OUT" >&2
  exit 1
}
cmp "$TMP_MOB" receipts/M2_INTERFERENCE_MOBIUS.tsv || {
  echo "FAIL: regenerated M2_INTERFERENCE_MOBIUS.tsv differs from committed receipt" >&2
  exit 1
}
cmp "$TMP_O4D" receipts/m2_om4d_shards.tsv || {
  echo "FAIL: regenerated m2_om4d_shards.tsv differs from committed receipt" >&2
  exit 1
}
echo "PASS: loom_interference byte-identical reproduction (M2_INTERFERENCE_MOBIUS.tsv & m2_om4d_shards.tsv) + RAW_LOGIT_MOBIUS_ZERO_PASS"

# 7. Run all 3 mandatory M2 negative controls (rc=64, rc=65, rc=68) and assert ZERO receipt mutation
PRE_SUMS="$(sha256sum receipts/M2_GRAM_GEOMETRY.tsv receipts/M2_INTERFERENCE_MOBIUS.tsv receipts/m2_om4d_shards.tsv receipts/M2_GEOMETRY_INTERFERENCE_RECEIPT.md)"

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

run_neg 64 ./build/loom_geometry --neg-nonpsd
run_neg 65 ./build/loom_geometry --neg-shift-leak
run_neg 68 ./build/loom_interference --neg-logit-coupling

POST_SUMS="$(sha256sum receipts/M2_GRAM_GEOMETRY.tsv receipts/M2_INTERFERENCE_MOBIUS.tsv receipts/m2_om4d_shards.tsv receipts/M2_GEOMETRY_INTERFERENCE_RECEIPT.md)"
if [ "$PRE_SUMS" != "$POST_SUMS" ]; then
  echo "FAIL: M2 negative controls mutated committed receipts!" >&2
  exit 1
fi
echo "PASS: all 3 M2 negative controls rejected cleanly (rc=64/65/68) with 0 receipt mutations"

# 8. Audit M2_INTERFERENCE_MOBIUS.tsv, m2_om4d_shards.tsv (OM4D02), and M2_GEOMETRY_INTERFERENCE_RECEIPT.md
MOB_CTRL="$(awk -F'\t' 'NR==1{c=NF; next} NF!=c{exit 1} $2>=2 && $26=="RAW_LOGIT_MOBIUS_ZERO_PASS"{n++} END{print n+0}' receipts/M2_INTERFERENCE_MOBIUS.tsv)"
if [ "$MOB_CTRL" -ne 57 ]; then
  echo "FAIL: M2_INTERFERENCE_MOBIUS.tsv expected 57 RAW_LOGIT_MOBIUS_ZERO_PASS rows, got $MOB_CTRL" >&2
  exit 1
fi

OM4D_STATS="$(awk -F'\t' '
  NR==1 {
    if ($0 != "record_type\tslug_or_src\tkind_or_dst\trel_or_title\tx_or_weight\ty_or_gauge\tz_evid\tt_causal\tepistemic_state\tdisposition\tsha256_or_metric\tprovenance") {
      print "BAD_HEADER"; exit 1
    }
    next
  }
  NF!=12 { print "BAD_COLS "NR; exit 1 }
  $9!="MEASURED" { print "NOT_MEASURED "NR; exit 1 }
  $1=="NODE" { nodes[$2]=1; nn++; if ($2 ~ /^comp:m2_triple_/) nc++ }
  $1=="EDGE" { if (!($2 in nodes) || !($3 in nodes) || $2==$3) { print "BAD_EDGE "NR; exit 1 }; ne++; if ($4=="interferes-with") np++ }
  $1=="HYPEREDGE" {
    k=split($3, a, ",")
    if (k < 3) { print "BAD_HE_ARITY "NR; exit 1 }
    for (i=1; i<=k; i++) if (!(a[i] in nodes)) { print "BAD_HE_NODE "NR" "a[i]; exit 1 }
    nh++
    if ($2 ~ /^he:m2_triple_/) nce++
  }
  END {
    if (nc != 20 || np != 15 || nce != 20) { print "BAD_COUNTS nc="nc" np="np" nce="nce; exit 1 }
    print "nodes="nn" edges="ne" pairs="np" comp_nodes="nc" hyperedges="nh" ce_triples="nce" total="NR-1
  }
' receipts/m2_om4d_shards.tsv)"
echo "PASS: OM4D02 M2 shard verified ($OM4D_STATS, 100% MEASURED)"

for label in "IDEAL_ALGEBRA" "DETERMINISTIC_EXECUTABLE" "CROSS_TARGET_PARITY" "CPU_ONLY_GB10_PENDING_M9" "BEHAVIORAL_AGREEMENT" "RAW_LOGIT_MOBIUS_ZERO_PASS"; do
  grep -q "$label" receipts/M2_GEOMETRY_INTERFERENCE_RECEIPT.md || {
    echo "FAIL: receipts/M2_GEOMETRY_INTERFERENCE_RECEIPT.md missing required label $label" >&2
    exit 1
  }
done

# 9. Verify receipt-lint-cli.js (0 errors) and 0 em/en dashes across all markdown and TSV files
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
)
timeout --kill-after=10s 120s node "$LINTER" check "${LINT_FILES[@]}"

if grep -rnP '[\x{2013}\x{2014}]' "${LINT_FILES[@]}" receipts/*.tsv; then
  echo "FAIL: em/en dash found in markdown or TSV files!" >&2
  exit 1
fi
echo "PASS: receipt-lint-cli.js (0 errors) and 0 em/en dashes across all M0-M2 docs and TSVs"

# 10. Verify SHA256SUMS.txt unless skipped
if [ "$SKIP_SUMS" -eq 0 ] && [ -f SHA256SUMS.txt ]; then
  sha256sum -c SHA256SUMS.txt
  echo "PASS: SHA256SUMS.txt verified 100% OK"
fi

echo "OMEGA_LOOM_M2_GATE_PASS geometries=3 psd_15of15=1 mobius_subsets=64 ctrl_57of57=RAW_LOGIT_MOBIUS_ZERO_PASS neg_ctrls=64/65/68 om4d_m2=($OM4D_STATS)"
