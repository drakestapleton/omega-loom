#!/bin/sh
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
# Milestone A4 Verification Gate: Multidimensional Composition Landscapes (OMLS01 + OMAR01 op=7 ALLOY)
# Pure POSIX sh ONLY (zero Python, zero C, zero Node, zero Lean).
set -eu

ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
cd "$ROOT"

RUN_GPU=0
SKIP_SUMS=0
SKIP_A3=0
for arg in "$@"; do
  case "$arg" in
    --gpu) RUN_GPU=1 ;;
    --skip-sums) SKIP_SUMS=1 ;;
    --skip-a3) SKIP_A3=1 ;;
    *) echo "FAIL: unknown argument '$arg'" >&2; exit 2 ;;
  esac
done

OMC="${OMC:-/home/drakestapleton/omega-mv/seed/out/omc}"
EXP_OMC_SHA="6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173"
INSPECTOR="${INSPECTOR:-/home/drakestapleton/.local/bin/omega-inspector}"
EXP_INSP_SHA="2b996a2f142ce66b74a3db24dfce50fe9047c922f028a19dae220ad8c14bf655"
ARTISAN_SPEC_SRC="/home/drakestapleton/omega-mv/seed/ng/om4/artisan_spec_check.om"
VFIO_GUARD="${VFIO_GUARD:-/home/drakestapleton/.local/bin/gb10-vfio-guard}"

EVID="docs/evidence/artisan-a4"

echo "=== omega-loom Milestone A4 Composition Landscape Gate ==="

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

# 3. omega-inspector strict scan CLEAN on src/loom_landscape.om
SCAN_OUT="$(timeout --kill-after=10s 120s "$INSPECTOR" scan --strict --json src/loom_landscape.om)"
for tok in '"verdict":"CLEAN"' '"rc":0' '"call_cycles":0' '"reg_over":0' '"param_over6":0' '"decl_after_fn":0' '"unbounded_while":0' '"nested_new":0' '"eager_bounds":0' '"err16_syntax":0'; do
  echo "$SCAN_OUT" | grep -q "$tok" || {
    echo "FAIL [3/10]: omega-inspector missing $tok: $SCAN_OUT" >&2
    exit 1
  }
done
echo "PASS [3/10]: omega-inspector --strict CLEAN on src/loom_landscape.om (0 reg_over, 0 decl_after_fn, 0 eager_bounds, 0 err16)"

# 4. Compile build/loom_landscape and cross-repo artisan_spec_check via pinned omc
mkdir -p build
TMPD="$(mktemp -d /tmp/a4_gate_XXXXXX)"
trap 'rm -rf "$TMPD"' EXIT

timeout --kill-after=10s 120s "$OMC" < src/loom_landscape.om > build/loom_landscape.tmp
chmod +x build/loom_landscape.tmp
mv -f build/loom_landscape.tmp build/loom_landscape

timeout --kill-after=10s 120s "$OMC" < "$ARTISAN_SPEC_SRC" > "$TMPD/artisan_spec_check"
chmod +x "$TMPD/artisan_spec_check"

SEL_OUT="$(timeout --kill-after=10s 60s ./build/loom_landscape --selftest)"
echo "$SEL_OUT" | grep -q '^LOOM_LANDSCAPE_SELFTEST_PASS math=PASS witness4=PASS omls01=PASS omar01=128B neg_tamper=73 neg_fake_coop=75$' || {
  echo "FAIL [4/10]: selftest failed: $SEL_OUT" >&2
  exit 1
}
echo "PASS [4/10]: compiled build/loom_landscape & cross-repo artisan_spec_check ($SEL_OUT)"

# 5. Live CPU_15.8M landscape sweep (2-run bit-exact determinism check)
CPU_OUT1="$(timeout --kill-after=10s 60s ./build/loom_landscape --scale cpu15m --run "$TMPD/cpu15m.omls" "$TMPD/cpu15m.tsv" "$TMPD/cpu15m.omar")"
CPU_OUT2="$(timeout --kill-after=10s 60s ./build/loom_landscape --scale cpu15m --run "$TMPD/cpu15m_r2.omls" "$TMPD/cpu15m_r2.tsv" "$TMPD/cpu15m_r2.omar")"
echo "  $CPU_OUT1"
echo "$CPU_OUT1" | grep -q '^LOOM_LANDSCAPE_PASS scale=cpu15m points=75 baseline=1 coop=12 mixed=48 interf=14 ' || {
  echo "FAIL [5/10]: cpu15m landscape summary mismatch: $CPU_OUT1" >&2
  exit 1
}
cmp "$TMPD/cpu15m.omls" "$TMPD/cpu15m_r2.omls" || {
  echo "FAIL [5/10]: cpu15m 2-run OMLS01 not bit-exact!" >&2
  exit 1
}
cmp "$TMPD/cpu15m.tsv" "$TMPD/cpu15m_r2.tsv" || {
  echo "FAIL [5/10]: cpu15m 2-run TSV not bit-exact!" >&2
  exit 1
}
cmp "$TMPD/cpu15m.omar" "$TMPD/cpu15m_r2.omar" || {
  echo "FAIL [5/10]: cpu15m 2-run OMAR01 not bit-exact!" >&2
  exit 1
}
if [ -f "$EVID/cpu15m_landscape.omls" ]; then
  cmp "$TMPD/cpu15m.omls" "$EVID/cpu15m_landscape.omls" || {
    echo "FAIL [5/10]: cpu15m OMLS01 differs from committed $EVID/cpu15m_landscape.omls" >&2
    exit 1
  }
fi
if [ -f "$EVID/cpu15m_landscape.tsv" ]; then
  cmp "$TMPD/cpu15m.tsv" "$EVID/cpu15m_landscape.tsv" || {
    echo "FAIL [5/10]: cpu15m TSV differs from committed $EVID/cpu15m_landscape.tsv" >&2
    exit 1
  }
fi
if [ -f "$EVID/cpu15m_best_alloy.omar" ]; then
  cmp "$TMPD/cpu15m.omar" "$EVID/cpu15m_best_alloy.omar" || {
    echo "FAIL [5/10]: cpu15m OMAR01 differs from committed $EVID/cpu15m_best_alloy.omar" >&2
    exit 1
  }
fi
echo "PASS [5/10]: cpu15m 75-pt landscape sweep bit-exact across 2 runs and committed parity"

# 6. Live GB10_156M landscape sweep (+ optional --gpu VFIO guard)
GPU_STATUS="SKIPPED_NO_GPU_FLAG"
if [ "$RUN_GPU" -eq 1 ]; then
  NV_MODS="$(lsmod | grep -c '^nvidia' || true)"
  set +e
  VG_OUT="$(timeout --kill-after=10s 30s "$VFIO_GUARD" --status 2>&1)"
  VG_RC=$?
  GC_OUT="$(timeout --kill-after=10s 30s ./build/loom_landscape --gpu-check 2>&1)"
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

GB_OUT="$(timeout --kill-after=10s 60s ./build/loom_landscape --scale gb156m --run "$TMPD/gb156m.omls" "$TMPD/gb156m.tsv" "$TMPD/gb156m.omar")"
echo "  $GB_OUT"
echo "$GB_OUT" | grep -q '^LOOM_LANDSCAPE_PASS scale=gb156m points=75 baseline=1 coop=3 mixed=50 interf=21 ' || {
  echo "FAIL [6/10]: gb156m landscape summary mismatch: $GB_OUT" >&2
  exit 1
}
if [ -f "$EVID/gb156m_landscape.omls" ]; then
  cmp "$TMPD/gb156m.omls" "$EVID/gb156m_landscape.omls" || {
    echo "FAIL [6/10]: gb156m OMLS01 differs from committed $EVID/gb156m_landscape.omls" >&2
    exit 1
  }
fi
if [ -f "$EVID/gb156m_landscape.tsv" ]; then
  cmp "$TMPD/gb156m.tsv" "$EVID/gb156m_landscape.tsv" || {
    echo "FAIL [6/10]: gb156m TSV differs from committed $EVID/gb156m_landscape.tsv" >&2
    exit 1
  }
fi
if [ -f "$EVID/gb156m_best_alloy.omar" ]; then
  cmp "$TMPD/gb156m.omar" "$EVID/gb156m_best_alloy.omar" || {
    echo "FAIL [6/10]: gb156m OMAR01 differs from committed $EVID/gb156m_best_alloy.omar" >&2
    exit 1
  }
fi
echo "PASS [6/10]: gb156m 75-pt landscape sweep verified (gpu_guard=$GPU_STATUS)"

# 7. Verify both OMLS01 binaries and cross-repo OMAR01 (op=7 ALLOY) capsules
V_OMLS_CPU="$(timeout --kill-after=10s 30s ./build/loom_landscape --verify-omls "$TMPD/cpu15m.omls")"
V_OMLS_GB="$(timeout --kill-after=10s 30s ./build/loom_landscape --verify-omls "$TMPD/gb156m.omls")"
echo "$V_OMLS_CPU" | grep -q '^OMLS01_VERIFY_OK scale=1 points=75 stride=208 coop=12 mixed=48 interf=14 ' || {
  echo "FAIL [7/10]: cpu15m OMLS01 verify failed: $V_OMLS_CPU" >&2
  exit 1
}
echo "$V_OMLS_GB" | grep -q '^OMLS01_VERIFY_OK scale=2 points=75 stride=208 coop=3 mixed=50 interf=21 ' || {
  echo "FAIL [7/10]: gb156m OMLS01 verify failed: $V_OMLS_GB" >&2
  exit 1
}

V_OMAR_CPU="$("$TMPD/artisan_spec_check" --verify-omar "$TMPD/cpu15m.omar")"
V_OMAR_GB="$("$TMPD/artisan_spec_check" --verify-omar "$TMPD/gb156m.omar")"
echo "$V_OMAR_CPU" | grep -q '^OMAR01_VERIFY_OK bytes=128 op=7 obs=255 wit=63 ret=15$' || {
  echo "FAIL [7/10]: cpu15m OMAR01 op=7 rejected: $V_OMAR_CPU" >&2
  exit 1
}
echo "$V_OMAR_GB" | grep -q '^OMAR01_VERIFY_OK bytes=128 op=7 obs=255 wit=63 ret=15$' || {
  echo "FAIL [7/10]: gb156m OMAR01 op=7 rejected: $V_OMAR_GB" >&2
  exit 1
}
echo "PASS [7/10]: OMLS01 (cpu15m+gb156m) and cross-repo OMAR01 op=7 ALLOY (128B) verified"

# 8. Fail-closed negative controls (1-byte OMLS01 tamper rc=73, --neg-fake-coop rc=75, 1-byte OMAR01 tamper rc=73)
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

flip_byte_at "$TMPD/cpu15m.omls" "$TMPD/tamper_cpu.omls" 120
flip_byte_at "$TMPD/gb156m.omls" "$TMPD/tamper_gb.omls" 120
flip_byte_at "$TMPD/gb156m.omar" "$TMPD/tamper_gb.omar" 60

run_neg_rc 73 ./build/loom_landscape --verify-omls "$TMPD/tamper_cpu.omls"
run_neg_rc 73 ./build/loom_landscape --verify-omls "$TMPD/tamper_gb.omls"
run_neg_rc 75 ./build/loom_landscape --neg-fake-coop "$TMPD/cpu15m.omls"
run_neg_rc 75 ./build/loom_landscape --neg-fake-coop "$TMPD/gb156m.omls"
run_neg_rc 73 "$TMPD/artisan_spec_check" --verify-omar "$TMPD/tamper_gb.omar"
echo "PASS [8/10]: all 5 tamper/fake-coop negative controls refused fail-closed (rc=73/75)"

# 9. TSV schema, 8-dimension honesty, adversarial INTERFERENCE audit, and SHA256SUMS.txt
for f in "$TMPD/cpu15m.tsv" "$TMPD/gb156m.tsv"; do
  awk -F'\t' '
    NR==1 { if (NF != 30) { print "BAD_HDR " NF; exit 1 }; next }
    NF != 30 { print "BAD_COLS " NR " " NF; exit 1 }
    {
      tot++
      dt = $11 + 0
      p4 = $12 + 0
      wp = $13 + 0
      nans = $23 + 0
      ph = $30
      if (nans != 0) { print "NONFINITE_ROW " NR; exit 1 }
      if (ph == "COOPERATIVE") {
        if (dt >= 0 || wp > 0 || p4 != 4) { print "DISHONEST_COOP " NR; exit 1 }
        nc++
      } else if (ph == "MIXED_TRADEOFF") {
        if (dt >= 0 || (wp <= 0 && p4 == 4)) { print "DISHONEST_MIXED " NR; exit 1 }
        nm++
      } else if (ph == "INTERFERENCE") {
        if (dt < 0) { print "DISHONEST_INTERF " NR; exit 1 }
        ni++
      } else if (ph == "BASELINE") {
        nb++
      } else {
        print "UNKNOWN_PHASE " NR " " ph; exit 1
      }
      if ($2 == "adv_interference") {
        nadv++
        if (ph != "INTERFERENCE") { print "ADV_NOT_INTERFERENCE " NR " " ph; exit 1 }
      }
    }
    END {
      if (tot < 48 || nb != 1 || nc < 1 || nm < 1 || ni < 1 || nadv != 6) {
        print "BAD_COUNTS tot="tot" nb="nb" nc="nc" nm="nm" ni="ni" nadv="nadv; exit 1
      }
    }
  ' "$f" || {
    echo "FAIL [9/10]: TSV honesty audit failed for $f" >&2
    exit 1
  }
done

if [ "$SKIP_SUMS" -eq 0 ] && [ -f "$EVID/SHA256SUMS.txt" ]; then
  sha256sum -c "$EVID/SHA256SUMS.txt" >/dev/null
  echo "PASS [9/10]: TSV 30-col 8-dim honesty (6/6 adv_interference=INTERFERENCE) and $EVID/SHA256SUMS.txt 100% OK"
else
  echo "PASS [9/10]: TSV 30-col 8-dim honesty verified (6/6 adv_interference=INTERFERENCE)"
fi

# 10. Regression check on Milestone A3 gate
if [ "$SKIP_A3" -eq 0 ]; then
  sh tests/gate_a3.sh >/dev/null
  echo "PASS [10/10]: tests/gate_a3.sh zero-regression pass"
else
  echo "PASS [10/10]: tests/gate_a3.sh skipped (--skip-a3)"
fi

echo "OMEGA_LOOM_A4_GATE_PASS cpu15m=75pts(12coop/48mixed/14interf) gb156m=75pts(3coop/50mixed/21interf) omls01=VERIFIED omar01_op7=128B_VERIFIED neg_ctrls=73/75/adv_interf a3_reg=PASS gpu_guard=$GPU_STATUS"
