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
MIND4D_DIR="${MIND4D_DIR:-/home/drakestapleton/workspace/omega-mind4d}"
OM4D="${OM4D:-$MIND4D_DIR/build/om4d}"
EXP_OM4D_SHA="840ee208f3e3a51143b9033426dcaa290a1127817208f4c9924bf0d06555825a"
HTTPD="${HTTPD:-$MIND4D_DIR/build/om4d_httpd}"
EXP_HTTPD_SHA="26015b28a94fc2646afab8fedd23117be0d45bfd965d9f089252c893a7ccd62c"
UI_HTML="${UI_HTML:-$MIND4D_DIR/ui/index.html}"
EXP_UI_SHA="5d44e083d641b48ecca895f6ee721dc3194a82d40a7abff60015ca323c0603d8"
EV_KERNEL="${EV_KERNEL:-/home/drakestapleton/workspace/omega-evidentia/build/evidentia_kernel}"
EXP_EVK_SHA="0e664d3d3f6fd46e84827787ae446e7ca0c2f436aebf121c8f967574a6057cc8"
LINTER="${LINTER:-/home/drakestapleton/workspace/omega-harness/cli/dist/receipt-lint-cli.js}"
TEST_PORT="${M7_TEST_PORT:-18147}"

echo "=== omega-loom Milestone M7 Verification Gate ==="

# 1. Zero forbidden compute languages (.c/.h/.py) and zero committed weight binaries (.ck/.sp/.sp2)
FORBIDDEN="$(find . -path ./.git -prune -o \( -name '*.c' -o -name '*.h' -o -name '*.py' -o -name '*.ck' -o -name '*.sp' -o -name '*.sp2' \) -print)"
if [ -n "$FORBIDDEN" ]; then
  echo "FAIL: forbidden source or binary weight files detected in repository:" >&2
  echo "$FORBIDDEN" >&2
  exit 1
fi
echo "PASS: 0 .c/.h/.py compute files and 0 .ck/.sp/.sp2 weight files in repository"

# 2. Verify pinned toolchain, unforked Evidentia 2b4737d, and omega-mind4d OM4D02 binaries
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
check_pin "omega-mind4d/build/om4d" "$OM4D" "$EXP_OM4D_SHA"
check_pin "omega-mind4d/build/om4d_httpd" "$HTTPD" "$EXP_HTTPD_SHA"
check_pin "omega-mind4d/ui/index.html" "$UI_HTML" "$EXP_UI_SHA"
echo "PASS: pinned toolchain, unforked Evidentia 2b4737d, and omega-mind4d OM4D02 binaries verified"

# 3. Static scan src/loom_observatory.om via omega-inspector (strict, CLEAN, call_cycles=0)
INSP_OUT="$(timeout --kill-after=10s 120s "$INSPECTOR" scan --strict --json src/loom_observatory.om)"
for chk in '"verdict":"CLEAN"' '"call_cycles":0' '"param_over6":0' '"decl_after_fn":0' '"eager_bounds":0' '"unbounded_while":0' '"reg_over":0'; do
  echo "$INSP_OUT" | grep -q "$chk" || {
    echo "FAIL: src/loom_observatory.om failed inspector check $chk: $INSP_OUT" >&2
    exit 1
  }
done
echo "PASS: omega-inspector strict scan CLEAN (call_cycles=0) on src/loom_observatory.om"

# 4. Compile src/loom_observatory.om via pinned omc & run selftest
mkdir -p build
timeout --kill-after=10s 120s "$OMC" < src/loom_observatory.om > build/loom_observatory.tmp
chmod +x build/loom_observatory.tmp && mv -f build/loom_observatory.tmp build/loom_observatory
OSEL="$(timeout --kill-after=10s 120s ./build/loom_observatory --selftest)"
echo "$OSEL" | grep -q '^LOOM_OBSERVATORY_SELFTEST_PASS ' || {
  echo "FAIL: loom_observatory --selftest: $OSEL" >&2
  exit 1
}
echo "PASS: compiled build/loom_observatory and $OSEL"

# 5. Run all 3 mandatory M7 CLI negative controls (rc=71/72/73) with 0 receipt mutations
PRE_SUMS="$(sha256sum receipts/loom_m7_unified_shards.tsv fixtures/loom_m7_observatory.om4d2 receipts/M7_OBSERVATORY_RECEIPT.md benchmarks/partitions/08_final_sealed.tok)"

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

run_neg 71 ./build/loom_observatory --neg-epistemic-spoof
run_neg 72 ./build/loom_observatory --neg-hyperedge-flatten
run_neg 73 ./build/loom_observatory --neg-holonomy-as-contradiction

POST_SUMS="$(sha256sum receipts/loom_m7_unified_shards.tsv fixtures/loom_m7_observatory.om4d2 receipts/M7_OBSERVATORY_RECEIPT.md benchmarks/partitions/08_final_sealed.tok)"
if [ "$PRE_SUMS" != "$POST_SUMS" ]; then
  echo "FAIL: M7 negative controls mutated committed artifacts!" >&2
  exit 1
fi
echo "PASS: all 3 M7 CLI negative controls rejected cleanly (rc=71/72/73) with 0 mutations"

# 6. Live rebuild of unified OM4D02 shard & binary slab into temp dir + byte-exact parity + --trace-chain
TMPD="$(mktemp -d /tmp/m7_gate_XXXXXX)"
HTTP_PID=""
cleanup() {
  if [ -n "$HTTP_PID" ]; then
    kill "$HTTP_PID" 2>/dev/null || true
    wait "$HTTP_PID" 2>/dev/null || true
  fi
  rm -rf "$TMPD"
}
trap cleanup EXIT

BLD_OUT="$(timeout --kill-after=10s 120s ./build/loom_observatory build "$TMPD/unified.tsv")"
echo "$BLD_OUT"
echo "$BLD_OUT" | grep -q '^LOOM_OBSERVATORY_PASS nodes=170 edges=245 hyperedges=53 geom_edges=33 states6=24,376,13,12,36,7 ' || {
  echo "FAIL: loom_observatory build summary mismatch: $BLD_OUT" >&2
  exit 1
}
cmp "$TMPD/unified.tsv" receipts/loom_m7_unified_shards.tsv || {
  echo "FAIL: rebuilt unified OM4D02 shard differs from receipts/loom_m7_unified_shards.tsv" >&2
  exit 1
}

TRC_OUT="$(timeout --kill-after=10s 120s ./build/loom_observatory --trace-chain "$TMPD/unified.tsv")"
echo "$TRC_OUT"
echo "$TRC_OUT" | grep -q '^LOOM_OBSERVATORY_TRACE_PASS chains=2 hops_a=6 hops_b=6 stages=5/5$' || {
  echo "FAIL: loom_observatory --trace-chain failed: $TRC_OUT" >&2
  exit 1
}
echo "PASS: unified OM4D02 shard byte-exact reproduction & 5-stage --trace-chain verified"

# 7. Seal OM4D02 binary slab via omega-mind4d/build/om4d, verify CRC-32C + holonomy + 1-bit tamper + OM4D01 compat
timeout --kill-after=10s 120s "$OM4D" init2 "$TMPD/obs.om4d2" >/dev/null
timeout --kill-after=10s 120s "$OM4D" ingest2 "$TMPD/obs.om4d2" "$TMPD/unified.tsv" >/dev/null
VER_OUT="$(timeout --kill-after=10s 120s "$OM4D" verify "$TMPD/obs.om4d2")"
echo "$VER_OUT"
echo "$VER_OUT" | grep -q '^VERIFY OK nodes=170 edges=245 hyperedges=53 str_bytes=86989 version=2 ' || {
  echo "FAIL: om4d verify mismatch: $VER_OUT" >&2
  exit 1
}
cmp "$TMPD/obs.om4d2" fixtures/loom_m7_observatory.om4d2 || {
  echo "FAIL: rebuilt binary slab differs from fixtures/loom_m7_observatory.om4d2" >&2
  exit 1
}
HOL_OUT="$(timeout --kill-after=10s 120s "$OM4D" holonomy "$TMPD/obs.om4d2" | head -n 1)"
echo "$HOL_OUT"
echo "$HOL_OUT" | grep -q 'nz_c2=15 nz_c3=180 nz_c4=1280 holonomy_class=INVESTIGATION_CANDIDATE' || {
  echo "FAIL: om4d holonomy headline mismatch: $HOL_OUT" >&2
  exit 1
}

cp "$TMPD/obs.om4d2" "$TMPD/tamper.om4d2"
orig_hex="$(od -An -tx1 -j80 -N1 "$TMPD/tamper.om4d2" | tr -d ' \n')"
flip_dec=$(( (16#$orig_hex) ^ 1 ))
printf "\\$(printf '%03o' "$flip_dec")" | dd of="$TMPD/tamper.om4d2" bs=1 seek=80 count=1 conv=notrunc status=none
set +e
timeout --kill-after=10s 60s "$OM4D" verify "$TMPD/tamper.om4d2" >/dev/null 2>&1
TAMP_RC=$?
set -e
if [ "$TAMP_RC" -ne 65 ]; then
  echo "FAIL: OM4D02 1-bit tamper returned rc=$TAMP_RC (expected 65)" >&2
  exit 1
fi

timeout --kill-after=10s 60s "$OM4D" verify "$MIND4D_DIR/data/mindmap.om4d" | grep -q '^VERIFY OK ' || {
  echo "FAIL: OM4D01 backward compat verify failed on mindmap.om4d" >&2
  exit 1
}
timeout --kill-after=10s 60s "$OM4D" migrate "$MIND4D_DIR/data/mindmap.om4d" "$TMPD/mig.om4d2" | grep -q '^MIGRATE OK src_version=1 dst_version=2 ' || {
  echo "FAIL: OM4D01 -> OM4D02 migrate failed" >&2
  exit 1
}
timeout --kill-after=10s 60s "$OM4D" verify "$TMPD/mig.om4d2" | grep -q '^VERIFY OK .*version=2 ' || {
  echo "FAIL: migrated OM4D02 verify failed" >&2
  exit 1
}
echo "PASS: OM4D02 binary slab byte-exact, CRC-32C 1-bit tamper rc=65, holonomy separated, OM4D01 backward compat OK"

# 8. Isolated live HTTP smoke check against om4d_httpd on test port 18147
"$HTTPD" fixtures/loom_m7_observatory.om4d2 "$UI_HTML" "$TEST_PORT" >"$TMPD/httpd.log" 2>&1 &
HTTP_PID=$!
for _ in 1 2 3 4 5 6 7 8 9 10; do
  if curl --noproxy '*' -sf "http://127.0.0.1:${TEST_PORT}/health" >"$TMPD/health.json"; then
    break
  fi
  sleep 0.2
done
ROOT_CODE="$(curl --noproxy '*' -s -o "$TMPD/root.html" -w '%{http_code}' "http://127.0.0.1:${TEST_PORT}/")"
GRAPH_CODE="$(curl --noproxy '*' -s -o "$TMPD/graph.json" -w '%{http_code}' "http://127.0.0.1:${TEST_PORT}/api/graph")"
HOL_CODE="$(curl --noproxy '*' -s -o "$TMPD/hol.json" -w '%{http_code}' "http://127.0.0.1:${TEST_PORT}/api/holonomy")"
if [ "$ROOT_CODE" != "200" ] || [ "$GRAPH_CODE" != "200" ] || [ "$HOL_CODE" != "200" ]; then
  echo "FAIL: HTTP smoke codes root=$ROOT_CODE graph=$GRAPH_CODE holonomy=$HOL_CODE" >&2
  exit 1
fi
JSON_SUMMARY="$(node -e '
const fs = require("fs");
const g = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
const h = JSON.parse(fs.readFileSync(process.argv[2], "utf8"));
const eps = {};
for (const x of [...g.nodes, ...g.edges, ...g.hyperedges]) eps[x.epistemic_state] = (eps[x.epistemic_state]||0)+1;
const req6 = ["FORMALLY_PROVED","MEASURED","INFERRED","HYPOTHESIZED","CONTRADICTED","UNTESTED"];
if (!req6.every(k => eps[k] > 0)) { console.error("MISSING_EPISTEMIC_STATE", eps); process.exit(1); }
const geoms = g.nodes.filter(n => n.slug.startsWith("geom:m2_"));
if (geoms.length !== 3) { console.error("BAD_GEOMS", geoms.length); process.exit(1); }
const badHol = h.loops.filter(l => l.disposition !== "INVESTIGATION_CANDIDATE" || l.validated_contradiction !== false);
if (badHol.length !== 0 || h.loop_count !== 1475) { console.error("BAD_HOLONOMY", h.loop_count, badHol.length); process.exit(1); }
if (!g.crc_ok || g.version !== 2 || g.format !== "OM4D02" || g.nodes.length !== 170 || g.edges.length !== 245 || g.hyperedges.length !== 53) {
  console.error("BAD_GRAPH_META"); process.exit(1);
}
console.log("http=200/200/200 nodes=170 edges=245 hyperedges=53 states6=6/6 geoms=3/3 hol_loops=1475 bad_hol=0");
' "$TMPD/graph.json" "$TMPD/hol.json")"
kill "$HTTP_PID" 2>/dev/null || true
wait "$HTTP_PID" 2>/dev/null || true
HTTP_PID=""
echo "PASS: live HTTP :${TEST_PORT} smoke check ($JSON_SUMMARY) and clean PID shutdown"

# 9. Verify all 4 separated receipt categories in receipts/M7_OBSERVATORY_RECEIPT.md
for label in \
  "IDEAL_ALGEBRA" \
  "DETERMINISTIC_EXECUTABLE" \
  "CROSS_TARGET_PARITY" \
  "CPU_ONLY_GB10_PENDING_M9" \
  "BEHAVIORAL_AGREEMENT" \
  "445f6d1a65e07a063971b1402a192f55530a5ac7" \
  "INVESTIGATION_CANDIDATE" \
  "--neg-epistemic-spoof" \
  "--neg-hyperedge-flatten" \
  "--neg-holonomy-as-contradiction" \
  "LOOM_OBSERVATORY_TRACE_PASS"; do
  grep -q -- "$label" receipts/M7_OBSERVATORY_RECEIPT.md || {
    echo "FAIL: M7_OBSERVATORY_RECEIPT.md missing required label $label" >&2
    exit 1
  }
done

# 10. Verify receipt-lint-cli.js (0 errors) and 0 em/en dashes across all M0-M7 artifacts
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
)
timeout --kill-after=10s 120s node "$LINTER" check "${LINT_FILES[@]}"

if grep -rnP '[\x{2013}\x{2014}]' "${LINT_FILES[@]}" receipts/*.tsv receipts/certs/*.tsv src/loom_observatory.om PIN; then
  echo "FAIL: em/en dash found in M7 repository artifacts!" >&2
  exit 1
fi
echo "PASS: receipt-lint-cli.js (0 errors) and 0 em/en dashes across all M0-M7 artifacts"

# 11. Verify SHA256SUMS.txt unless skipped
if [ "$SKIP_SUMS" -eq 0 ] && [ -f SHA256SUMS.txt ]; then
  sha256sum -c SHA256SUMS.txt
  echo "PASS: SHA256SUMS.txt verified 100% OK"
fi

echo "OMEGA_LOOM_M7_GATE_PASS obs=(nodes=170 edges=245 hyperedges=53 geom_edges=33 states6=24/376/13/12/36/7) hol=(c2=15 c3=180 c4=1280 total=1475 bad_hol=0) trace=(chains=2 hops=6+6 stages=5/5) neg_ctrls=71/72/73+tamper65 http=200"
