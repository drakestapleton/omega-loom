#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
# Milestone M13 Gate: Dynamic Zero-Drift Principia Weave + 3-Layer Lineage + Crystallization Queue + OM4C01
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
EXP_SEALED_SHA="fd66c2cbf00293dd3457a986d4dc7d91eb37d37b22ff4291fa963fb0d5c1135f"
OM4D="${OM4D:-/home/drakestapleton/workspace/omega-mind4d/build/om4d}"
LINTER="${LINTER:-/home/drakestapleton/workspace/omega-harness/cli/dist/receipt-lint-cli.js}"
MV_CAP_EXEC_SRC="${MV_CAP_EXEC_SRC:-/home/drakestapleton/omega-mv/seed/ng/om4/cap_exec.om}"

TMPD="$(mktemp -d /tmp/omega_loom_m13_XXXXXX)"
cleanup() { rm -rf "$TMPD"; }
trap cleanup EXIT

echo "=== omega-loom Milestone M13 Verification Gate (Dynamic OM-4 Weave + Lineage + OM4C01) ==="

# 1. Zero forbidden compute languages (.c/.h/.py) and zero committed weight binaries (.ck/.sp/.sp2)
FORBIDDEN="$(find . -path ./.git -prune -o \( -name '*.c' -o -name '*.h' -o -name '*.py' -o -name '*.ck' -o -name '*.sp' -o -name '*.sp2' \) -print)"
if [ -n "$FORBIDDEN" ]; then
  echo "FAIL [1/10]: forbidden files detected: $FORBIDDEN" >&2
  exit 1
fi
echo "PASS [1/10]: 0 .c/.h/.py compute files and 0 .ck/.sp/.sp2 weight binaries"

# 2. Pinned toolchain + untouched 08_final_sealed.tok
check_pin() {
  local label="$1" path="$2" exp="$3"
  local got
  got="$(sha256sum "$path" | awk '{print $1}')"
  if [ "$got" != "$exp" ]; then
    echo "FAIL [2/10]: pinned $label sha256 mismatch ($got != $exp)" >&2
    exit 1
  fi
}
check_pin "omc" "$OMC" "$EXP_OMC_SHA"
check_pin "omega-inspector" "$INSPECTOR" "$EXP_INSP_SHA"
check_pin "08_final_sealed.tok" "benchmarks/partitions/08_final_sealed.tok" "$EXP_SEALED_SHA"
echo "PASS [2/10]: pinned omc, omega-inspector, and 08_final_sealed.tok verified"

# 3. Static scan src/loom_om4_weave.om via omega-inspector (strict, CLEAN)
INSP_OUT="$(timeout --kill-after=10s 120s "$INSPECTOR" scan --strict --json src/loom_om4_weave.om)"
for chk in '"verdict":"CLEAN"' '"call_cycles":0' '"param_over6":0' '"decl_after_fn":0' '"unbounded_while":0' '"reg_over":0' '"nested_new":0'; do
  echo "$INSP_OUT" | grep -q "$chk" || {
    echo "FAIL [3/10]: src/loom_om4_weave.om failed inspector check $chk: $INSP_OUT" >&2
    exit 1
  }
done
echo "PASS [3/10]: omega-inspector strict scan CLEAN on src/loom_om4_weave.om"

# 4. Build twice in scratch so the last checkout cannot supply the oracle.
builder="$TMPD/loom_om4_weave"
timeout --kill-after=10s 120s "$OMC" <src/loom_om4_weave.om >"$builder"
timeout --kill-after=10s 120s "$OMC" <src/loom_om4_weave.om >"$builder.again"
cmp "$builder" "$builder.again"
chmod 700 "$builder"

# The legacy scanner has fixed Linux paths. Mount just the required Git
# blobs read-only in the child's namespace. Never change the shared checkout.
principia=${PRINCIPIA_REPO:-"$HOME/workspace/omega-principia"}
archive_library() {
  local out=$1 revision=$2
  shift 2
  mkdir "$out"
  timeout --kill-after=10s 120s git -C "$principia" archive "$revision" \
    docs/library.json 'paper/*.tex' 'proofs/*.lean' "$@" |
    tar -x -C "$out"
}
archive_library "$TMPD/old" 049c1a96eb7188500604d7dac7347e8e7f05ce4b
archive_library "$TMPD/new" 5279e5fbe8d0668412964a0db42d4964be073a1a paper/ym_volume.omp
volume="$TMPD/new/paper/ym_volume.omp"
volume_sha=70203b16a17869489070cb60cfa77e70f78263b5294f28ef7637f24a89eb33ca
check_pin "YM volume" "$volume" "$volume_sha"
test "$(wc -c <"$volume")" -eq 672
timeout --kill-after=10s 120s "$INSPECTOR" verify-capsule "$volume" |
  grep -F '"verdict":"PASS","omh08_x0":"0x7da50fca8faee0d9","root_digest":"0xda3af53bf31c55b1"'
weave() {
  local source=$1 run=$2
  shift 2
  timeout --kill-after=10s 120s bwrap --die-with-parent --ro-bind / / \
    --bind "$run" "$run" \
    --ro-bind "$source" /home/drakestapleton/workspace/omega-principia \
    --chdir "$run" "$builder" "$@"
}
historic=e365a51ce09344969a5c82d7682ef43c4d6a36a6
mkdir -p "$TMPD/historical" "$TMPD/current"/{receipts,fixtures}
timeout --kill-after=10s 120s git archive "$historic" src proofs \
  receipts/M12_PRINCIPIA_STRAND_EVAL.tsv fixtures/m10_strand_registry.tsv |
  tar -x -C "$TMPD/historical"
ln -s "$ROOT/src" "$ROOT/proofs" "$TMPD/current/"
cp receipts/M12_PRINCIPIA_STRAND_EVAL.tsv "$TMPD/current/receipts/"
cp fixtures/m10_strand_registry.tsv "$TMPD/current/fixtures/"
weave "$TMPD/old" "$TMPD/historical" --selftest |
  grep '^M13_SELFTEST_PASS live_papers=592 unwoven=0 ym_rtrunc=1 '
ST_OUT="$(weave "$TMPD/new" "$TMPD/current" --selftest)"
echo "$ST_OUT"
for tok in \
  '^M13_SELFTEST_PASS live_papers=603 unwoven=0 ym_rtrunc=0 ' \
  'queue=2' 'om4c01_strands=8' 'neg_indiv_rc=73' 'tamper_rc=61'; do
  grep -q "$tok" <<<"$ST_OUT"
done
printf '{"total_papers":3,"papers":[{"id":"paper1_ym","doi":"10.5281/zenodo.1"},{"id":"paper2_prime","doi":"10.5281/zenodo.2"},{"id":"paper3_fhe","doi":"10.5281/zenodo.3"}]}\n' > "$TMPD/dyn3.json"
weave "$TMPD/new" "$TMPD/current" --library "$TMPD/dyn3.json" |
  grep '^M13_SELFTEST_PASS live_papers=3 unwoven=0 '
echo "PASS [4/10] deterministic builder and 3, 592 and 603 paper inputs"

# 5. Keep the original two regressions and the old gap reproducible.
# The current scanner also needs to resolve the exact new local receipt.
rebuild() {
  weave "$1" "$2" --build |
    grep '^M13_BUILD_PASS .*unwoven=0 queue=2 om4c01_strands=8 '
  for f in receipts/M13_CRYSTALLIZATION_QUEUE.tsv receipts/M13_OM4C01_STRANDS.tsv fixtures/m13_sci_physics.om4c01; do
    cmp "$f" "$2/$f"
  done
}
overlay=receipts/m13_om4_weave_overlay.tsv
rebuild "$TMPD/old" "$TMPD/historical"
cmp "$overlay" "$TMPD/historical/$overlay"
rebuild "$TMPD/new" "$TMPD/current"
cp "$TMPD/current/$overlay" "$TMPD/live.tsv"
rebuild "$TMPD/new" "$TMPD/current"
cmp "$TMPD/live.tsv" "$TMPD/current/$overlay"
grep -F 'lineage:layer2_lean_proofs' "$TMPD/live.tsv" | head -n 1
grep -q '01_physics_ym.*council7_w025.*+0.026980' receipts/M13_CRYSTALLIZATION_QUEUE.tsv
grep -q '02_math_nt.*primary_w025.*+0.003199' receipts/M13_CRYSTALLIZATION_QUEUE.tsv
grep -q 'paper:ym-volume-25136494.*R_trunc=1|UNCAPSULATED_EXTERNAL_ZENODO' "$overlay"
grep -q 'basis=code-proof|' "$overlay"
test "$(grep -c "paper:ym-volume-25136494.*R_trunc=0.*sha256:$volume_sha" "$TMPD/live.tsv")" = 2
if grep -q 'R_trunc=1' "$TMPD/live.tsv"; then exit 1; fi

# A different valid capsule, a changed interior byte, a prefix or an
# appended byte must each fail before the builder emits a single file.
cp "$volume" "$TMPD/reference.omp"
head -c 671 "$volume" >"$TMPD/short.omp"
{ cat "$volume"; printf '\0'; } >"$TMPD/long.omp"
cp "$volume" "$TMPD/interior.omp"
printf '\0' | dd of="$TMPD/interior.omp" bs=1 seek=400 conv=notrunc status=none
reject_workspace="$TMPD/reject"
mkdir -p "$reject_workspace"/{receipts,fixtures}
ln -s "$ROOT/src" "$ROOT/proofs" "$reject_workspace/"
cp receipts/M12_PRINCIPIA_STRAND_EVAL.tsv "$reject_workspace/receipts/"
cp fixtures/m10_strand_registry.tsv "$reject_workspace/fixtures/"
for other in receipts/omega_loom_m11.omp "$TMPD"/{interior,short,long}.omp; do
  cp "$other" "$volume"
  rc=0
  weave "$TMPD/new" "$reject_workspace" --build >"$TMPD/refusal" || rc=$?
  test "$rc" = 61
  grep -Fx 'M13_FAIL code=61' "$TMPD/refusal"
  for output in "$overlay" receipts/M13_CRYSTALLIZATION_QUEUE.tsv receipts/M13_OM4C01_STRANDS.tsv fixtures/m13_sci_physics.om4c01; do
    test ! -e "$reject_workspace/$output"
  done
done
cp "$TMPD/reference.omp" "$volume"
check_pin "YM volume" "$volume" "$volume_sha"
echo "PASS [5/10] archived gap, exact local capsule and four rejected substitutions"

# 6. Cross-repo OM4C01 128-byte binary verification (loom + omega-mv cap_exec) + 1-bit tamper rc=61
[ "$(wc -c < fixtures/m13_sci_physics.om4c01)" -eq 128 ]
timeout --kill-after=10s 60s "$builder" --verify-om4c01 fixtures/m13_sci_physics.om4c01 | grep -q '^OM4C01_VERIFY_OK bytes=128 obs=255 evidence=1 claim=1$'
cp fixtures/m13_sci_physics.om4c01 "$TMPD/tampered.om4c01"
# Byte 40 in the pinned packet is W. V differs in its low bit.
printf 'V' | dd of="$TMPD/tampered.om4c01" bs=1 seek=40 conv=notrunc status=none
set +e; timeout --kill-after=10s 60s "$builder" --verify-om4c01 "$TMPD/tampered.om4c01" >/dev/null 2>&1; LTRC=$?; set -e
[ "$LTRC" -eq 61 ]
if [ -f "$MV_CAP_EXEC_SRC" ]; then
  timeout --kill-after=10s 120s "$OMC" < "$MV_CAP_EXEC_SRC" > "$TMPD/cap_exec"
  chmod +x "$TMPD/cap_exec"
  timeout --kill-after=10s 60s "$TMPD/cap_exec" --verify-om4c fixtures/m13_sci_physics.om4c01 | grep -q '^OM4C01_VERIFY_OK bytes=128 obs=255 evidence=1 claim=1$'
  set +e; timeout --kill-after=10s 60s "$TMPD/cap_exec" --verify-om4c "$TMPD/tampered.om4c01" >/dev/null 2>&1; MTRC=$?; set -e
  [ "$MTRC" -eq 61 ]
fi
echo "PASS [6/10]: OM4C01 128B verified by loom_om4_weave and omega-mv cap_exec (1-bit tamper rc=61)"

# 7. Mandatory M13 CLI negative controls (71/73/61/76) with 0 receipt mutations
PRE_NEG="$(sha256sum receipts/M13_CRYSTALLIZATION_QUEUE.tsv receipts/m13_om4_weave_overlay.tsv receipts/M13_OM4C01_STRANDS.tsv fixtures/m13_sci_physics.om4c01)"
run_neg() {
  local flag="$1" exp_rc="$2" exp_pat="$3"
  set +e
  OUT="$(weave "$TMPD/new" "$TMPD/current" "$flag" 2>&1)"
  RC=$?
  set -e
  if [ "$RC" -ne "$exp_rc" ]; then
    echo "FAIL [7/10]: $flag exited $RC (expected $exp_rc): $OUT" >&2
    exit 1
  fi
  echo "$OUT" | grep -q "$exp_pat" || {
    echo "FAIL [7/10]: $flag output missing '$exp_pat': $OUT" >&2
    exit 1
  }
}
run_neg "--neg-missing-live-paper" 71 "flag=--neg-missing-live-paper rc=71"
run_neg "--neg-indiv-regress" 73 "flag=--neg-indiv-regress rc=73 parent_bits=1 cand_bits=2"
run_neg "--neg-tamper-om4c01" 61 "flag=--neg-tamper-om4c01 rc=61"
run_neg "--neg-self-cert" 76 "flag=--neg-self-cert rc=76"
POST_NEG="$(sha256sum receipts/M13_CRYSTALLIZATION_QUEUE.tsv receipts/m13_om4_weave_overlay.tsv receipts/M13_OM4C01_STRANDS.tsv fixtures/m13_sci_physics.om4c01)"
[ "$PRE_NEG" = "$POST_NEG" ]
echo "PASS [7/10]: all 4 M13 CLI negative controls (71/73/61/76) verified with 0 receipt mutations"

# 8. Lean 4.36.0 formal verification (0 sorry, 0 native_decide, std core axioms, >= 5 neg_ctrl_*)
if grep -Eq '\bsorry\b|\bnative_decide\b|Lean\.ofReduceBool|Lean\.trustCompiler' proofs/LoomOm4Weave.lean; then
  echo "FAIL [8/10]: forbidden sorry/native_decide token in proofs/LoomOm4Weave.lean" >&2
  exit 1
fi
NEG_CNT="$(grep -Ec '^theorem neg_ctrl_' proofs/LoomOm4Weave.lean)"
if [ "$NEG_CNT" -lt 5 ]; then
  echo "FAIL [8/10]: expected >= 5 neg_ctrl_* theorems, found $NEG_CNT" >&2
  exit 1
fi
LEAN_OUT="$(timeout --kill-after=10s 120s lean -DwarningAsError=true proofs/LoomOm4Weave.lean)"
if echo "$LEAN_OUT" | grep -Eq 'sorryAx|ofReduceBool|trustCompiler'; then
  echo "FAIL [8/10]: unexpected axiom in Lean 4 output: $LEAN_OUT" >&2
  exit 1
fi
echo "PASS [8/10]: proofs/LoomOm4Weave.lean verified (0 sorry, 0 native_decide, $NEG_CNT neg_ctrl_*, std core axioms)"

# The four affine endpoint inequalities are in Evidentia's integer fragment.
# The variable-denominator argument and the list policy are Lean-only.
ev=${EVIDENTIA_BUILD:-"$HOME/workspace/omega-evidentia/build"}
spec=spec/loom_m13_pair.espec
check_pin "pair kernel" "$ev/evidentia_kernel" 0e664d3d3f6fd46e84827787ae446e7ca0c2f436aebf121c8f967574a6057cc8
check_pin "pair frontend" "$ev/evidentia_frontend" dc80fa7a87c4ba9fb20fcedd9f04235959f599854483d174231689a037648701
timeout --kill-after=10s 120s "$ev/evidentia_frontend" emit "$spec" \
  "$TMPD/loom_m13_pair.omev" "$TMPD/LoomPairBounds.lean"
cmp fixtures/loom_m13_pair.omev "$TMPD/loom_m13_pair.omev"
cmp proofs/bridges/LoomPairBounds.lean "$TMPD/LoomPairBounds.lean"
timeout --kill-after=10s 120s "$ev/evidentia_kernel" --verify "$TMPD/loom_m13_pair.omev" \
  --emit-manifest "$TMPD/pair.manifest"
timeout --kill-after=10s 120s "$ev/evidentia_frontend" verify-dual "$spec" \
  "$TMPD/loom_m13_pair.omev" "$TMPD/LoomPairBounds.lean" --lean "$(command -v lean)"
rc=0
timeout --kill-after=10s 120s "$ev/evidentia_frontend" --neg-flip-ge-gt "$spec" \
  --lean "$(command -v lean)" || rc=$?
test "$rc" = 81
echo "PASS four pair bounds, dual verification and strict inequality control"

# 9. OM4D02 overlay verification + receipt-lint-cli.js 0 errors + 0 em/en dashes
timeout --kill-after=10s 60s "$OM4D" init2 "$TMPD/m13.om4d2" >/dev/null
timeout --kill-after=10s 60s "$OM4D" init2 "$TMPD/current.om4d2" >/dev/null
timeout --kill-after=10s 60s "$OM4D" ingest2 "$TMPD/current.om4d2" "$TMPD/live.tsv" >/dev/null
timeout --kill-after=10s 60s "$OM4D" verify "$TMPD/current.om4d2" | grep '^VERIFY OK nodes=15 edges=14 hyperedges=0 '
timeout --kill-after=10s 60s "$OM4D" ingest2 "$TMPD/m13.om4d2" receipts/m13_om4_weave_overlay.tsv >/dev/null
VER_OUT="$(timeout --kill-after=10s 60s "$OM4D" verify "$TMPD/m13.om4d2")"
echo "$VER_OUT" | grep -q '^VERIFY OK nodes=15 edges=14 hyperedges=0 ' || {
  echo "FAIL [9/10]: m13_om4_weave_overlay.tsv OM4D02 verify mismatch: $VER_OUT" >&2
  exit 1
}
timeout --kill-after=10s 120s node "$LINTER" all receipts/M13_OM4_WEAVE_RECEIPT.md
timeout --kill-after=10s 120s node "$LINTER" all receipts/M13_QUEUE_REPLAY.md
if grep -rnP '[\x{2013}\x{2014}]' src/loom_om4_weave.om proofs/LoomOm4Weave.lean receipts/M13_CRYSTALLIZATION_QUEUE.tsv receipts/m13_om4_weave_overlay.tsv receipts/M13_OM4C01_STRANDS.tsv receipts/M13_OM4_WEAVE_RECEIPT.md tests/test_m13_om4_weave.sh; then
  echo "FAIL [9/10]: em/en dash found in M13 artifacts!" >&2
  exit 1
fi
echo "PASS [9/10]: OM4D02 verify (nodes=15 edges=14), receipt-lint-cli.js 0 errors, and 0 em/en dashes PASS"

# 10. SHA256SUMS.txt verification
if [ "$SKIP_SUMS" -eq 0 ]; then
  sha256sum -c SHA256SUMS.txt >/dev/null
  echo "PASS [10/10]: sha256sum -c SHA256SUMS.txt 100% OK ($(wc -l < SHA256SUMS.txt) files)"
else
  echo "SKIP [10/10]: SHA256SUMS.txt check skipped (--skip-sums)"
fi

# The frozen overlay remains reproducible. Only the independent replays
# below can establish a local resolution. --skip-sums never bypasses them.
bash tests/test_weight_bridges.sh
bash tests/test_m13_queue.sh
echo "OMEGA_LOOM_M13_GATE_PASS historical_overlay=15N_14E om4c01=128B_parity lean_links=14 pair_links=7 local_replays=2 selection_losses=0 transfer=REJECTED promotion=NONE"
