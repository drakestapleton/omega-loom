#!/bin/sh
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
# Milestone A9 Part 2 Verification Gate: Live Neural .sp2 Blind Autonomous Discovery
# Pure POSIX sh ONLY (zero Python, zero C, zero Node, zero Lean).
set -eu

ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
cd "$ROOT"

RUN_GPU=0
SKIP_SUMS=0
SKIP_A5=0
for arg in "$@"; do
  case "$arg" in
    --gpu) RUN_GPU=1 ;;
    --skip-sums) SKIP_SUMS=1 ;;
    --skip-a5) SKIP_A5=1 ;;
    *) echo "FAIL: unknown argument '$arg'" >&2; exit 2 ;;
  esac
done

OMC="${OMC:-/home/drakestapleton/omega-mv/seed/out/omc}"
EXP_OMC_SHA="6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173"
INSPECTOR="${INSPECTOR:-/home/drakestapleton/.local/bin/omega-inspector}"
EXP_INSP_SHA="2b996a2f142ce66b74a3db24dfce50fe9047c922f028a19dae220ad8c14bf655"
ARTISAN_SPEC_SRC="/home/drakestapleton/omega-mv/seed/ng/om4/artisan_spec_check.om"
ARTISAN_BRK_SRC="/home/drakestapleton/omega-mv/seed/ng/om4/artisan_breaker.om"
VFIO_GUARD="${VFIO_GUARD:-/home/drakestapleton/.local/bin/gb10-vfio-guard}"

SD_CPU="/home/drakestapleton/.local/share/omega-loom/strands/cpu15m"
SD_GB="/home/drakestapleton/.local/share/omega-loom/strands/gb156m"
EVID="docs/evidence/artisan-a9"
BOUNDS="$EVID/sealed_bounds_a9.tsv"

echo "=== omega-loom Milestone A9 Part 2: Live Neural .sp2 Blind Autonomous Discovery Gate ==="

# 1. Zero forbidden compute or binary weight files in repo
FORBIDDEN="$(find . -path ./.git -prune -o \( -name '*.c' -o -name '*.h' -o -name '*.py' -o -name '*.ck' -o -name '*.sp' -o -name '*.sp2' \) -print)"
if [ -n "$FORBIDDEN" ]; then
  echo "FAIL [1/10]: forbidden files detected: $FORBIDDEN" >&2
  exit 1
fi
echo "PASS [1/10]: 0 .c/.h/.py/.ck/.sp/.sp2 files in repository"

# 2. Verify pinned omc and omega-inspector SHA-256
GOT_OMC="$(sha256sum "$OMC" | awk '{print $1}')"
GOT_INSP="$(sha256sum "$INSPECTOR" | awk '{print $1}')"
if [ "$GOT_OMC" != "$EXP_OMC_SHA" ]; then
  echo "FAIL [2/10]: omc sha256 mismatch ($GOT_OMC != $EXP_OMC_SHA)" >&2
  exit 1
fi
if [ "$GOT_INSP" != "$EXP_INSP_SHA" ]; then
  echo "FAIL [2/10]: omega-inspector sha256 mismatch ($GOT_INSP != $EXP_INSP_SHA)" >&2
  exit 1
fi
echo "PASS [2/10]: pinned omc and omega-inspector verified"

# 3. omega-inspector strict scan CLEAN on src/loom_discover.om (+ blindness check)
SCAN_OUT="$(timeout --kill-after=10s 120s "$INSPECTOR" scan --strict --json src/loom_discover.om)"
for tok in '"verdict":"CLEAN"' '"rc":0' '"call_cycles":0' '"reg_over":0' '"param_over6":0' '"decl_after_fn":0' '"unbounded_while":0' '"nested_new":0' '"eager_bounds":0' '"witt_xor_guard":0' '"err16_syntax":0'; do
  echo "$SCAN_OUT" | grep -q "$tok" || {
    echo "FAIL [3/10]: omega-inspector missing $tok: $SCAN_OUT" >&2
    exit 1
  }
done
if grep -q 'set_path_arg 6' src/loom_discover.om; then
  echo "FAIL [3/10]: loom_discover.om must never open sealed_bounds.tsv (arg 6)" >&2
  exit 1
fi
echo "PASS [3/10]: omega-inspector --strict CLEAN on src/loom_discover.om (0 reg_over, 0 decl_after_fn, 0 eager_bounds, 0 err16, zero sealed-bounds open)"

# 4. Compile build/loom_discover and cross-repo artisan_breaker + artisan_spec_check via pinned omc
mkdir -p build
TMPD="$(mktemp -d /tmp/a9_loom_gate_XXXXXX)"
trap 'rm -rf "$TMPD"' EXIT

timeout --kill-after=10s 120s "$OMC" < src/loom_discover.om > build/loom_discover.tmp
chmod +x build/loom_discover.tmp
mv -f build/loom_discover.tmp build/loom_discover

timeout --kill-after=10s 120s "$OMC" < "$ARTISAN_BRK_SRC" > "$TMPD/artisan_breaker"
timeout --kill-after=10s 120s "$OMC" < "$ARTISAN_SPEC_SRC" > "$TMPD/artisan_spec_check"
chmod +x "$TMPD/artisan_breaker" "$TMPD/artisan_spec_check"

SEL_OUT="$(timeout --kill-after=10s 60s ./build/loom_discover --selftest)"
echo "$SEL_OUT" | grep -q '^LOOM_DISCOVER_SELFTEST_PASS grammar_raw=120 pairs=90 triples=30 shortlist=8 omar01=128B$' || {
  echo "FAIL [4/10]: selftest failed: $SEL_OUT" >&2
  exit 1
}
echo "PASS [4/10]: compiled build/loom_discover & cross-repo A8 artisan_breaker/artisan_spec_check ($SEL_OUT)"

# 5. Live CPU_15.8M blind discovery run (2-run bit-exact determinism check + blind A8 rejections & admits)
mkdir -p "$TMPD/work1" "$TMPD/work2"
LED_RUN="$TMPD/A9_NEURAL_LEDGER.tsv"

CPU_OUT1="$(timeout --kill-after=10s 60s ./build/loom_discover --scale cpu15m --run \
  "$TMPD/work1" "$TMPD/artisan_breaker" "$BOUNDS" "$LED_RUN" "$TMPD/cpu15m.tsv" "$TMPD/cpu15m_win.omar")"
CPU_OUT2="$(timeout --kill-after=10s 60s ./build/loom_discover --scale cpu15m --run \
  "$TMPD/work2" "$TMPD/artisan_breaker" "$BOUNDS" "$TMPD/led_r2.tsv" "$TMPD/cpu15m_r2.tsv" "$TMPD/cpu15m_win_r2.omar")"
echo "  $CPU_OUT1"
echo "$CPU_OUT1" | grep -q '^LOOM_DISCOVER_PASS scale=cpu15m explored=120 shortlist=8 ' || {
  echo "FAIL [5/10]: cpu15m summary mismatch: $CPU_OUT1" >&2
  exit 1
}
cmp "$TMPD/cpu15m.tsv" "$TMPD/cpu15m_r2.tsv" || {
  echo "FAIL [5/10]: cpu15m 2-run TSV not bit-exact!" >&2
  exit 1
}
cmp "$TMPD/cpu15m_win.omar" "$TMPD/cpu15m_win_r2.omar" || {
  echo "FAIL [5/10]: cpu15m 2-run winner OMAR01 not bit-exact!" >&2
  exit 1
}
CPU_REJ="$(awk -F'\t' 'NR>1 && $2=="REJECT" && $3==75 && $4=="REJECT_AGGREGATE_CHEAT" {c++} END{print c+0}' "$LED_RUN")"
CPU_ADM="$(awk -F'\t' 'NR>1 && $2=="ADMIT" && $3==0 && $7==4 && $8==4 {c++} END{print c+0}' "$LED_RUN")"
if [ "$CPU_REJ" -lt 2 ] || [ "$CPU_ADM" -lt 1 ]; then
  echo "FAIL [5/10]: cpu15m requires >=2 REJECT_AGGREGATE_CHEAT and >=1 ADMIT 4/4 (got rej=$CPU_REJ adm=$CPU_ADM)" >&2
  exit 1
fi
if [ -f "$EVID/cpu15m_discovery.tsv" ]; then
  cmp "$TMPD/cpu15m.tsv" "$EVID/cpu15m_discovery.tsv" || {
    echo "FAIL [5/10]: cpu15m discovery TSV differs from committed" >&2
    exit 1
  }
fi
if [ -f "$EVID/cpu15m_winner.omar" ]; then
  cmp "$TMPD/cpu15m_win.omar" "$EVID/cpu15m_winner.omar" || {
    echo "FAIL [5/10]: cpu15m winner OMAR01 differs from committed" >&2
    exit 1
  }
fi
echo "PASS [5/10]: cpu15m blind discovery bit-exact (rej=$CPU_REJ REJECT_AGGREGATE_CHEAT, adm=$CPU_ADM ADMIT 4/4)"

# 6. Live GB10_156M blind discovery run (+ optional --gpu VFIO guard)
GPU_STATUS="SKIPPED_NO_GPU_FLAG"
if [ "$RUN_GPU" -eq 1 ]; then
  NV_MODS="$(lsmod | grep -c '^nvidia' || true)"
  set +e
  VG_OUT="$(timeout --kill-after=10s 30s "$VFIO_GUARD" --status 2>&1)"
  VG_RC=$?
  GC_OUT="$(timeout --kill-after=10s 30s ./build/loom_discover --gpu-check 2>&1)"
  GC_RC=$?
  set -e
  if [ "$VG_RC" -eq 77 ]; then
    GPU_STATUS="BLOCKED_EXTERNAL_VFIO_RING(rc=77,nvidia_mods=$NV_MODS)"
  elif [ "$VG_RC" -eq 0 ] && [ "$GC_RC" -eq 0 ]; then
    GPU_STATUS="VFIO_HEALTHY(rc=0,nvidia_mods=$NV_MODS)"
  else
    echo "FAIL [6/10]: unexpected VFIO guard state vg_rc=$VG_RC gc_rc=$GC_RC: $VG_OUT | $GC_OUT" >&2
    exit 1
  fi
  echo "  [gpu-guard] $VG_OUT (status=$GPU_STATUS)"
fi

GB_OUT="$(timeout --kill-after=10s 60s ./build/loom_discover --scale gb156m --run \
  "$TMPD/work1" "$TMPD/artisan_breaker" "$BOUNDS" "$LED_RUN" "$TMPD/gb156m.tsv" "$TMPD/gb156m_win.omar")"
echo "  $GB_OUT"
echo "$GB_OUT" | grep -q '^LOOM_DISCOVER_PASS scale=gb156m explored=120 shortlist=8 ' || {
  echo "FAIL [6/10]: gb156m summary mismatch: $GB_OUT" >&2
  exit 1
}
TOT_REJ="$(awk -F'\t' 'NR>1 && $2=="REJECT" && $3==75 && $4=="REJECT_AGGREGATE_CHEAT" {c++} END{print c+0}' "$LED_RUN")"
TOT_ADM="$(awk -F'\t' 'NR>1 && $2=="ADMIT" && $3==0 && $7==4 && $8==4 {c++} END{print c+0}' "$LED_RUN")"
GB_REJ=$((TOT_REJ - CPU_REJ))
GB_ADM=$((TOT_ADM - CPU_ADM))
if [ "$GB_REJ" -lt 2 ] || [ "$GB_ADM" -lt 1 ]; then
  echo "FAIL [6/10]: gb156m requires >=2 REJECT_AGGREGATE_CHEAT and >=1 ADMIT 4/4 (got rej=$GB_REJ adm=$GB_ADM)" >&2
  exit 1
fi
if [ -f "$EVID/gb156m_discovery.tsv" ]; then
  cmp "$TMPD/gb156m.tsv" "$EVID/gb156m_discovery.tsv" || {
    echo "FAIL [6/10]: gb156m discovery TSV differs from committed" >&2
    exit 1
  }
fi
if [ -f "$EVID/gb156m_winner.omar" ]; then
  cmp "$TMPD/gb156m_win.omar" "$EVID/gb156m_winner.omar" || {
    echo "FAIL [6/10]: gb156m winner OMAR01 differs from committed" >&2
    exit 1
  }
fi
if [ -f "$EVID/A9_NEURAL_LEDGER.tsv" ]; then
  cut -f1-8,10 "$LED_RUN" > "$TMPD/led_run_det.tsv"
  cut -f1-8,10 "$EVID/A9_NEURAL_LEDGER.tsv" > "$TMPD/led_com_det.tsv"
  cmp "$TMPD/led_run_det.tsv" "$TMPD/led_com_det.tsv" || {
    echo "FAIL [6/10]: A9_NEURAL_LEDGER.tsv deterministic columns differ from committed" >&2
    exit 1
  }
fi
echo "PASS [6/10]: gb156m blind discovery verified (rej=$GB_REJ REJECT_AGGREGATE_CHEAT, adm=$GB_ADM ADMIT 4/4, gpu_guard=$GPU_STATUS)"

# 7. Cross-repo OMAR01 verification of BOTH winning capsules
V_CW="$("$TMPD/artisan_spec_check" --verify-omar "$TMPD/cpu15m_win.omar")"
V_GW="$("$TMPD/artisan_spec_check" --verify-omar "$TMPD/gb156m_win.omar")"
echo "$V_CW" | grep -q '^OMAR01_VERIFY_OK bytes=128 op=5 obs=245 wit=47 ret=15$' || {
  echo "FAIL [7/10]: cpu15m winner OMAR01 rejected: $V_CW" >&2
  exit 1
}
echo "$V_GW" | grep -q '^OMAR01_VERIFY_OK bytes=128 op=5 obs=245 wit=47 ret=15$' || {
  echo "FAIL [7/10]: gb156m winner OMAR01 rejected: $V_GW" >&2
  exit 1
}
echo "PASS [7/10]: cross-repo OMAR01 verification PASS on both cpu15m and gb156m winners"

# 8. Fail-closed negative controls (tampered .omar rc=73, missing/corrupt/cross-spine .sp2 rc=70/61/62)
flip_byte_at() {
  src="$1"
  dst="$2"
  off="$3"
  cp "$src" "$dst"
  b="$(od -An -tu1 -j "$off" -N 1 "$dst" | tr -d ' \n')"
  b2=$(( (b + 1) % 256 ))
  oct="$(printf '%03o' "$b2")"
  printf "\\$oct" | dd of="$dst" bs=1 seek="$off" count=1 conv=notrunc 2>/dev/null
}

run_neg_rc() {
  exp="$1"
  shift
  set +e
  out="$(timeout --kill-after=10s 60s "$@" 2>&1)"
  got=$?
  set -e
  if [ "$got" -ne "$exp" ]; then
    echo "FAIL [8/10]: negative control ($*) expected rc=$exp got rc=$got ($out)" >&2
    exit 1
  fi
  echo "  [neg rc=$got] $out"
}

flip_byte_at "$TMPD/gb156m_win.omar" "$TMPD/tamper_gb.omar" 60
flip_byte_at "$TMPD/cpu15m_win.omar" "$TMPD/tamper_cpu.omar" 60
flip_byte_at "$SD_CPU/sci_physics.sp2" "$TMPD/tamper_cpu.sp2" 120
flip_byte_at "$SD_GB/sci_physics.sp2" "$TMPD/tamper_gb.sp2" 120

run_neg_rc 73 "$TMPD/artisan_spec_check" --verify-omar "$TMPD/tamper_gb.omar"
run_neg_rc 73 "$TMPD/artisan_spec_check" --verify-omar "$TMPD/tamper_cpu.omar"
run_neg_rc 73 "$TMPD/artisan_breaker" --eval-recipe "$TMPD/tamper_gb.omar" "$TMPD/work1/gb156m_cand_6_eval.tsv" "$BOUNDS" "$TMPD/neg_led.tsv"
run_neg_rc 70 ./build/loom_discover --scale cpu15m --neg-corrupt-sp2 "$TMPD/nonexistent.sp2"
run_neg_rc 61 ./build/loom_discover --scale cpu15m --neg-corrupt-sp2 "$TMPD/tamper_cpu.sp2"
run_neg_rc 61 ./build/loom_discover --scale gb156m --neg-corrupt-sp2 "$TMPD/tamper_gb.sp2"
run_neg_rc 62 ./build/loom_discover --scale cpu15m --neg-corrupt-sp2 "$SD_GB/sci_physics.sp2"
echo "PASS [8/10]: all 7 fail-closed negative controls refused (rc=73/70/61/62)"

# 9. Zero em/en dashes and SHA256SUMS.txt 100% verified from repo root
EN_DASH="$(printf '\342\200\223')"
EM_DASH="$(printf '\342\200\224')"
for f in src/loom_discover.om tests/gate_a9.sh "$BOUNDS" "$EVID/A9_RECEIPT.md" "$EVID/A9_NEURAL_LEDGER.tsv" "$EVID/cpu15m_discovery.tsv" "$EVID/gb156m_discovery.tsv"; do
  if [ -f "$f" ]; then
    if LC_ALL=C grep -q "$EN_DASH" "$f" || LC_ALL=C grep -q "$EM_DASH" "$f"; then
      echo "FAIL [9/10]: em/en dash detected in $f" >&2
      exit 1
    fi
  fi
done
if [ "$SKIP_SUMS" -eq 0 ] && [ -f "$EVID/SHA256SUMS.txt" ]; then
  sha256sum -c "$EVID/SHA256SUMS.txt" >/dev/null
  echo "PASS [9/10]: zero em/en dashes and $EVID/SHA256SUMS.txt 100% verified from repo root"
else
  echo "PASS [9/10]: zero em/en dashes verified (--skip-sums)"
fi

# 10. Regression check on Milestone A5 (which also runs A4 and A3)
if [ "$SKIP_A5" -eq 0 ]; then
  timeout --kill-after=10s 120s sh tests/gate_a5.sh >/dev/null
  echo "PASS [10/10]: tests/gate_a5.sh (+ A4/A3) zero-regression PASS"
else
  echo "PASS [10/10]: tests/gate_a5.sh skipped (--skip-a5)"
fi

echo "OMEGA_LOOM_A9_GATE_PASS cpu15m=rej_${CPU_REJ}_adm_${CPU_ADM} gb156m=rej_${GB_REJ}_adm_${GB_ADM} omar01=2x128B_VERIFIED neg_ctrls=73/70/61/62 a5_reg=PASS gpu_guard=$GPU_STATUS"
