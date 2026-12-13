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
TOK_SHA="889fe7f7a44c737ef2b475ac08abb9a7e735c3534d48eb54ef8a7f712c85e7a5"
BASE_H="0xa8c063795f3c9004"
SD="/home/drakestapleton/.local/share/omega-loom/strands/cpu15m"
PRB="fixtures/m1_cpu15m_probes.bin"
OML="fixtures/m4_projected_chord.oml"

echo "=== omega-loom Milestone M4 Verification Gate ==="

# 1. Zero forbidden compute languages (.c/.h/.py) and zero committed weight binaries (.ck/.sp/.sp2)
FORBIDDEN="$(find . -path ./.git -prune -o \( -name '*.c' -o -name '*.h' -o -name '*.py' -o -name '*.ck' -o -name '*.sp' -o -name '*.sp2' \) -print)"
if [ -n "$FORBIDDEN" ]; then
  echo "FAIL: forbidden source or binary weight files detected in repository:" >&2
  echo "$FORBIDDEN" >&2
  exit 1
fi
echo "PASS: 0 .c/.h/.py compute files and 0 .ck/.sp/.sp2 weight files in repository"

# 2. Verify pinned omc, omega-inspector, and all 8 external CPU_15.8M strands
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
  check_pin "$fn" "$SD/$fn" "$exp"
done
echo "PASS: pinned omc, omega-inspector, and all 8 CPU_15.8M strands verified"

# 3. Static scan src/loom_conductor.om via omega-inspector (strict, CLEAN, call_cycles=0)
INSP_OUT="$(timeout --kill-after=10s 120s "$INSPECTOR" scan --strict --json src/loom_conductor.om)"
echo "$INSP_OUT" | grep -q '"verdict":"CLEAN"' || { echo "FAIL: src/loom_conductor.om not CLEAN: $INSP_OUT" >&2; exit 1; }
echo "$INSP_OUT" | grep -q '"call_cycles":0' || { echo "FAIL: src/loom_conductor.om call_cycles!=0: $INSP_OUT" >&2; exit 1; }
echo "$INSP_OUT" | grep -q '"param_over6":0' || { echo "FAIL: src/loom_conductor.om param_over6!=0: $INSP_OUT" >&2; exit 1; }
echo "$INSP_OUT" | grep -q '"decl_after_fn":0' || { echo "FAIL: src/loom_conductor.om decl_after_fn!=0: $INSP_OUT" >&2; exit 1; }
echo "$INSP_OUT" | grep -q '"unbounded_while":0' || { echo "FAIL: src/loom_conductor.om unbounded_while!=0: $INSP_OUT" >&2; exit 1; }
echo "$INSP_OUT" | grep -q '"reg_over":0' || { echo "FAIL: src/loom_conductor.om reg_over!=0: $INSP_OUT" >&2; exit 1; }
echo "PASS: omega-inspector strict scan CLEAN (call_cycles=0) on src/loom_conductor.om"

# 4. Compile src/loom_conductor.om via pinned omc, run selftest & full deterministic run
mkdir -p build
timeout --kill-after=10s 120s "$OMC" < src/loom_conductor.om > build/loom_conductor.tmp
chmod +x build/loom_conductor.tmp && mv -f build/loom_conductor.tmp build/loom_conductor
echo "PASS: compiled build/loom_conductor via pinned omc"

CSEL="$(timeout --kill-after=10s 120s ./build/loom_conductor --selftest)"
echo "$CSEL" | grep -q '^LOOM_CONDUCTOR_SELFTEST_PASS ' || { echo "FAIL: loom_conductor --selftest: $CSEL" >&2; exit 1; }
echo "PASS: $CSEL"

TMPD="$(mktemp -d /tmp/m4_gate_XXXXXX)"
trap 'rm -rf "$TMPD"' EXIT

CRUN="$(timeout --kill-after=10s 120s ./build/loom_conductor run "$PRB" "$TMPD/cond.tsv" "$TMPD/om4d.tsv" "$TMPD/proj.oml")"
echo "$CRUN"
echo "$CRUN" | grep -q '^LOOM_CONDUCTOR_PASS reqs=12 exec_req=3 exec_proj=3 fail_closed_fb=3 pmax_fb=1 farkas_fb=1 abstained=1 ' || {
  echo "FAIL: loom_conductor run summary mismatch: $CRUN" >&2
  exit 1
}
echo "$CRUN" | grep -q 'prot_flips=0 ' || { echo "FAIL: non-zero protected flips: $CRUN" >&2; exit 1; }

cmp "$TMPD/cond.tsv" receipts/M4_CONDUCTOR_RECEIPT.tsv || {
  echo "FAIL: regenerated M4_CONDUCTOR_RECEIPT.tsv differs from committed receipt" >&2
  exit 1
}
cmp "$TMPD/om4d.tsv" receipts/m4_om4d_shards.tsv || {
  echo "FAIL: regenerated m4_om4d_shards.tsv differs from committed shard" >&2
  exit 1
}
cmp "$TMPD/proj.oml" "$OML" || {
  echo "FAIL: regenerated m4_projected_chord.oml differs from committed fixture" >&2
  exit 1
}
echo "PASS: loom_conductor byte-identical reproduction (M4_CONDUCTOR_RECEIPT.tsv, m4_om4d_shards.tsv, m4_projected_chord.oml)"

# 5. Independently verify fixtures/m4_projected_chord.oml via build/loom_manifest + build/loom_core on ALL 4 probes
if [ ! -x ./build/loom_manifest ]; then
  timeout --kill-after=10s 120s "$OMC" < src/loom_manifest.om > build/loom_manifest.tmp
  chmod +x build/loom_manifest.tmp && mv -f build/loom_manifest.tmp build/loom_manifest
fi
if [ ! -x ./build/loom_core ]; then
  timeout --kill-after=10s 120s "$OMC" < src/loom_core.om > build/loom_core.tmp
  chmod +x build/loom_core.tmp && mv -f build/loom_core.tmp build/loom_core
fi

MVER="$(timeout --kill-after=10s 120s ./build/loom_manifest verify "$OML" "$BASE_H" "$TOK_SHA" \
  "$SD/zero_id.sp2" "$SD/sci_math_alt.sp2" "$SD/sci_physics.sp2" "$SD/sci_math.sp2" \
  "$SD/sci_verify.sp2" "$SD/sci_bio.sp2" "$SD/sci_evidentia.sp2" "$SD/sci_adversary.sp2")"
echo "$MVER" | grep -q '^LOOM_MANIFEST_VERIFY_PASS k=8 accum_mode=3 shared_sid_ties=1 .*sp2_checked=8$' || {
  echo "FAIL: loom_manifest verify failed on $OML: $MVER" >&2
  exit 1
}
GOT_MSHA="$(echo "$MVER" | sed -n 's/.*manifest_sha256=\([0-9a-f]*\).*/\1/p')"
SYS_MSHA="$(head -c 672 "$OML" | sha256sum | awk '{print $1}')"
if [ "$GOT_MSHA" != "$SYS_MSHA" ]; then
  echo "FAIL: OMLOOM01 manifest_sha256 mismatch ($GOT_MSHA != $SYS_MSHA)" >&2
  exit 1
fi

for spec_p in "0|464|695" "1|323040|32" "2|645616|41" "3|968192|305"; do
  IFS='|' read -r pid off exp_top1 <<< "$spec_p"
  COUT="$(timeout --kill-after=10s 120s ./build/loom_core eval-manifest "$OML" "$CK" "$PRB" "$off" 0.100000001 NONE \
    "$SD/sci_adversary.sp2" "$SD/zero_id.sp2" "$SD/sci_math_alt.sp2" "$SD/sci_evidentia.sp2" \
    "$SD/sci_bio.sp2" "$SD/sci_verify.sp2" "$SD/sci_math.sp2" "$SD/sci_physics.sp2")"
  echo "$COUT" | grep -q "manifest_sha256=$GOT_MSHA k=8 active=7 ties=1 .*argmax_sup=$exp_top1 argmax_hid=$exp_top1 .*q28_encl_sup=4096/4096 q28_encl_hid=4096/4096 .*cert_state=CERTIFIED_SAFE" || {
    echo "FAIL: loom_core eval-manifest check failed on probe $pid: $COUT" >&2
    exit 1
  }
done
echo "PASS: m4_projected_chord.oml verified by loom_manifest + loom_core on 4/4 probes (manifest_sha256=$GOT_MSHA, active=7, flips=0, 4096/4096 Q28 enclosure)"

# 6. Run all 4 mandatory M4 CLI negative controls (rc=71/72/73/74) with 0 receipt/fixture mutations
PRE_SUMS="$(sha256sum "$OML" receipts/M4_CONDUCTOR_RECEIPT.tsv receipts/m4_om4d_shards.tsv receipts/M4_CONDUCTOR_RECEIPT.md)"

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

run_neg 71 ./build/loom_conductor --neg-silent-norm
run_neg 72 ./build/loom_conductor --neg-unauth-proj
run_neg 73 ./build/loom_conductor --neg-unrecert-proj
run_neg 74 ./build/loom_conductor --neg-unsafe-fallback

POST_SUMS="$(sha256sum "$OML" receipts/M4_CONDUCTOR_RECEIPT.tsv receipts/m4_om4d_shards.tsv receipts/M4_CONDUCTOR_RECEIPT.md)"
if [ "$PRE_SUMS" != "$POST_SUMS" ]; then
  echo "FAIL: M4 negative controls mutated committed receipts or fixtures!" >&2
  exit 1
fi
echo "PASS: all 4 loom_conductor CLI negative controls rejected cleanly (rc=71/72/73/74) with 0 mutations"

# 7. Audit receipts/M4_CONDUCTOR_RECEIPT.tsv (16-col rectangular, all 5 paths, 0 flips, Farkas, KKT/radial)
COND_AUDIT="$(awk -F'\t' '
  NR==1 {
    if (NF != 16) { print "BAD_HDR_COLS "NF; exit 1 }
    next
  }
  NF != 16 { print "BAD_COLS "NR" "NF; exit 1 }
  $1 == "REQUEST_TRACE" {
    nreq++
    flips += $15
    paths[$8]++
  }
  $1 == "PROJECTION_STEP" {
    nproj++
    if ($13 + 0 <= 0) { print "BAD_PPROJ "NR; exit 1 }
  }
  $1 == "FARKAS_WITNESS" {
    nfk++
    if ($16 !~ /max_yA_up_q28=0;/ || $16 !~ /zero_solver_trust=1/) { print "BAD_FARKAS "NR; exit 1 }
  }
  $1 == "SUMMARY" { nsum++ }
  END {
    if (nreq != 12 || nproj != 4 || nfk != 1 || nsum != 1 || flips != 0) {
      print "BAD_COUNTS nreq="nreq" nproj="nproj" nfk="nfk" nsum="nsum" flips="flips
      exit 1
    }
    if (paths["EXEC_REQUESTED"] != 3 ||
        paths["FAIL_CLOSED_REJECT->FALLBACK_EXECUTED"] != 3 ||
        paths["LOGGED_PROJECTION->RECERT_PASS->EXEC_PROJECTED"] != 3 ||
        paths["LOGGED_PROJECTION->PMAX_EXCEEDED->FALLBACK_EXECUTED"] != 1 ||
        paths["EMPTY_SAFE_REGION->FARKAS_WITNESS->FALLBACK_EXECUTED"] != 1 ||
        paths["NO_ELIGIBLE_FALLBACK->RECORDED_ABSTENTION"] != 1) {
      print "BAD_PATHS"
      exit 1
    }
    print "reqs="nreq" proj_steps="nproj" farkas="nfk" flips="flips" paths=5/5"
  }
' receipts/M4_CONDUCTOR_RECEIPT.tsv)"
echo "PASS: M4_CONDUCTOR_RECEIPT.tsv audited ($COND_AUDIT)"

# 8. Audit receipts/m4_om4d_shards.tsv (OM4D02 12-col schema, MEASURED + CONTRADICTED)
OM4D_M4="$(awk -F'\t' '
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
    nh++
  }
  END {
    if (st["MEASURED"] < 1 || st["CONTRADICTED"] < 1 || nh < 3) {
      print "BAD_OM4D_STATS"
      exit 1
    }
    print "nodes="nn" edges="ne" hyperedges="nh" measured="st["MEASURED"]" contradicted="st["CONTRADICTED"]
  }
' receipts/m4_om4d_shards.tsv)"
echo "PASS: OM4D02 M4 shard verified ($OM4D_M4)"

# 9. Verify 4 separate receipt categories and required labels in M4 receipt
for label in \
  "IDEAL_ALGEBRA" \
  "DETERMINISTIC_EXECUTABLE" \
  "CROSS_TARGET_PARITY" \
  "CPU_ONLY_GB10_PENDING_M9" \
  "BEHAVIORAL_AGREEMENT" \
  "EXEC_REQUESTED" \
  "FAIL_CLOSED_REJECT->FALLBACK_EXECUTED" \
  "LOGGED_PROJECTION->RECERT_PASS->EXEC_PROJECTED" \
  "EMPTY_SAFE_REGION->FARKAS_WITNESS->FALLBACK_EXECUTED" \
  "NO_ELIGIBLE_FALLBACK->RECORDED_ABSTENTION" \
  "--neg-silent-norm" \
  "--neg-unauth-proj" \
  "--neg-unrecert-proj" \
  "--neg-unsafe-fallback"; do
  grep -q -- "$label" receipts/M4_CONDUCTOR_RECEIPT.md || {
    echo "FAIL: M4_CONDUCTOR_RECEIPT.md missing required label $label" >&2
    exit 1
  }
done

# 10. Verify receipt-lint-cli.js (0 errors) and 0 em/en dashes across all M0-M4 docs, specs, sources, and TSVs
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
)
timeout --kill-after=10s 120s node "$LINTER" check "${LINT_FILES[@]}"

if grep -rnP '[\x{2013}\x{2014}]' "${LINT_FILES[@]}" receipts/*.tsv src/loom_conductor.om; then
  echo "FAIL: em/en dash found in M4 repository artifacts!" >&2
  exit 1
fi
echo "PASS: receipt-lint-cli.js (0 errors) and 0 em/en dashes across all M0-M4 artifacts"

# 11. Verify SHA256SUMS.txt unless skipped
if [ "$SKIP_SUMS" -eq 0 ] && [ -f SHA256SUMS.txt ]; then
  sha256sum -c SHA256SUMS.txt
  echo "PASS: SHA256SUMS.txt verified 100% OK"
fi

echo "OMEGA_LOOM_M4_GATE_PASS cond=($COND_AUDIT) oml_sha256=$GOT_MSHA neg_ctrls=71/72/73/74 om4d_m4=($OM4D_M4)"
