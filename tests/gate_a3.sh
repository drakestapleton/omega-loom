#!/bin/sh
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
# Milestone A3 Verification Gate: Neural Weaving on Real OLLMSP02 (.sp2) Specialists
# Pure POSIX sh ONLY (zero Python, zero C, zero Node, zero Lean).
set -eu

ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
cd "$ROOT"

RUN_GPU=0
SKIP_SUMS=0
for arg in "$@"; do
  case "$arg" in
    --gpu) RUN_GPU=1 ;;
    --skip-sums) SKIP_SUMS=1 ;;
    *) echo "FAIL: unknown argument '$arg'" >&2; exit 2 ;;
  esac
done

OMC="${OMC:-/home/drakestapleton/omega-mv/seed/out/omc}"
EXP_OMC_SHA="6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173"
INSPECTOR="${INSPECTOR:-/home/drakestapleton/.local/bin/omega-inspector}"
EXP_INSP_SHA="2b996a2f142ce66b74a3db24dfce50fe9047c922f028a19dae220ad8c14bf655"
ARTISAN_SPEC_SRC="/home/drakestapleton/omega-mv/seed/ng/om4/artisan_spec_check.om"
VFIO_GUARD="${VFIO_GUARD:-/home/drakestapleton/.local/bin/gb10-vfio-guard}"

SD_CPU="/home/drakestapleton/.local/share/omega-loom/strands/cpu15m"
SD_GB="/home/drakestapleton/.local/share/omega-loom/strands/gb156m"
EVID="docs/evidence/artisan-a3"

echo "=== omega-loom Milestone A3 Neural Weaving Gate ==="

# 1. Zero forbidden compute or binary weight files in repo
FORBIDDEN="$(find . -path ./.git -prune -o \( -name '*.c' -o -name '*.h' -o -name '*.py' -o -name '*.ck' -o -name '*.sp' -o -name '*.sp2' \) -print)"
if [ -n "$FORBIDDEN" ]; then
  echo "FAIL [1/9]: forbidden files detected: $FORBIDDEN" >&2
  exit 1
fi
echo "PASS [1/9]: 0 .c/.h/.py/.ck/.sp/.sp2 files in repository"

# 2. Verify pinned omc and omega-inspector SHA-256
GOT_OMC="$(sha256sum "$OMC" | awk '{print $1}')"
GOT_INSP="$(sha256sum "$INSPECTOR" | awk '{print $1}')"
if [ "$GOT_OMC" != "$EXP_OMC_SHA" ]; then
  echo "FAIL [2/9]: omc sha256 mismatch ($GOT_OMC != $EXP_OMC_SHA)" >&2
  exit 1
fi
if [ "$GOT_INSP" != "$EXP_INSP_SHA" ]; then
  echo "FAIL [2/9]: omega-inspector sha256 mismatch ($GOT_INSP != $EXP_INSP_SHA)" >&2
  exit 1
fi
echo "PASS [2/9]: pinned omc and omega-inspector verified"

# 3. omega-inspector strict scan CLEAN on src/loom_artisan_weave.om
SCAN_OUT="$(timeout --kill-after=10s 120s "$INSPECTOR" scan --strict --json src/loom_artisan_weave.om)"
for tok in '"verdict":"CLEAN"' '"rc":0' '"call_cycles":0' '"reg_over":0' '"param_over6":0' '"decl_after_fn":0' '"unbounded_while":0' '"nested_new":0'; do
  echo "$SCAN_OUT" | grep -q "$tok" || {
    echo "FAIL [3/9]: omega-inspector missing $tok: $SCAN_OUT" >&2
    exit 1
  }
done
echo "PASS [3/9]: omega-inspector --strict CLEAN on src/loom_artisan_weave.om"

# 4. Compile build/loom_artisan_weave and cross-repo artisan_spec_check via pinned omc
mkdir -p build
TMPD="$(mktemp -d /tmp/a3_gate_XXXXXX)"
trap 'rm -rf "$TMPD"' EXIT

timeout --kill-after=10s 120s "$OMC" < src/loom_artisan_weave.om > build/loom_artisan_weave.tmp
chmod +x build/loom_artisan_weave.tmp
mv -f build/loom_artisan_weave.tmp build/loom_artisan_weave

timeout --kill-after=10s 120s "$OMC" < "$ARTISAN_SPEC_SRC" > "$TMPD/artisan_spec_check"
chmod +x "$TMPD/artisan_spec_check"

SEL_OUT="$(timeout --kill-after=10s 60s ./build/loom_artisan_weave --selftest)"
echo "$SEL_OUT" | grep -q '^LOOM_ARTISAN_WEAVE_SELFTEST_PASS math=PASS omar01=128B crossing=PASS neg_zero_id=0.0 neg_self=0.0$' || {
  echo "FAIL [4/9]: selftest failed: $SEL_OUT" >&2
  exit 1
}
echo "PASS [4/9]: compiled build/loom_artisan_weave & cross-repo artisan_spec_check ($SEL_OUT)"

# 5. Live CPU_15.8M neural weaving + embedded zero_id/self_sym exact 0.0 controls
CPU_OUT="$(timeout --kill-after=10s 60s ./build/loom_artisan_weave --scale cpu15m --run "$TMPD/cpu15m.tsv" "$TMPD/cpu15m.omar")"
echo "  $CPU_OUT"
echo "$CPU_OUT" | grep -q '^LOOM_ARTISAN_WEAVE_PASS scale=cpu15m real_cells=16 ctrl_cells=8 nz_k_cells=16 .* zero_id_k=0.000000000 self_sym_k=0.000000000 ' || {
  echo "FAIL [5/9]: cpu15m weaving summary mismatch: $CPU_OUT" >&2
  exit 1
}
if [ -f "$EVID/cpu15m_weave_results.tsv" ]; then
  cmp "$TMPD/cpu15m.tsv" "$EVID/cpu15m_weave_results.tsv" || {
    echo "FAIL [5/9]: cpu15m TSV differs from committed $EVID/cpu15m_weave_results.tsv" >&2
    exit 1
  }
fi
if [ -f "$EVID/cpu15m_best_weave.omar" ]; then
  cmp "$TMPD/cpu15m.omar" "$EVID/cpu15m_best_weave.omar" || {
    echo "FAIL [5/9]: cpu15m OMAR01 differs from committed $EVID/cpu15m_best_weave.omar" >&2
    exit 1
  }
fi
echo "PASS [5/9]: cpu15m neural weaving (16/16 nz_k, zero_id=0.0, self_sym=0.0, deterministic parity)"

# 6. Live GB10_156M neural weaving (AArch64 Grace CPU execution + optional --gpu VFIO guard)
GPU_STATUS="SKIPPED_NO_GPU_FLAG"
if [ "$RUN_GPU" -eq 1 ]; then
  NV_MODS="$(lsmod | grep -c '^nvidia' || true)"
  set +e
  VG_OUT="$(timeout --kill-after=10s 30s "$VFIO_GUARD" --status 2>&1)"
  VG_RC=$?
  GC_OUT="$(timeout --kill-after=10s 30s ./build/loom_artisan_weave --gpu-check 2>&1)"
  GC_RC=$?
  set -e
  if [ "$VG_RC" -eq 77 ]; then
    GPU_STATUS="BLOCKED_EXTERNAL_VFIO_RING(rc=77,nvidia_mods=$NV_MODS)"
  elif [ "$VG_RC" -eq 0 ] && [ "$GC_RC" -eq 0 ]; then
    GPU_STATUS="VFIO_HEALTHY(rc=0,nvidia_mods=$NV_MODS)"
  else
    echo "FAIL [6/9]: unexpected VFIO guard state vg_rc=$VG_RC gc_rc=$GC_RC: $VG_OUT | $GC_OUT" >&2
    exit 1
  fi
  echo "  [gpu-guard] $VG_OUT (status=$GPU_STATUS)"
fi

GB_OUT="$(timeout --kill-after=10s 60s ./build/loom_artisan_weave --scale gb156m --run "$TMPD/gb156m.tsv" "$TMPD/gb156m.omar")"
echo "  $GB_OUT"
echo "$GB_OUT" | grep -q '^LOOM_ARTISAN_WEAVE_PASS scale=gb156m real_cells=16 ctrl_cells=8 nz_k_cells=16 .* zero_id_k=0.000000000 self_sym_k=0.000000000 ' || {
  echo "FAIL [6/9]: gb156m weaving summary mismatch: $GB_OUT" >&2
  exit 1
}
if [ -f "$EVID/gb156m_weave_results.tsv" ]; then
  cmp "$TMPD/gb156m.tsv" "$EVID/gb156m_weave_results.tsv" || {
    echo "FAIL [6/9]: gb156m TSV differs from committed $EVID/gb156m_weave_results.tsv" >&2
    exit 1
  }
fi
if [ -f "$EVID/gb156m_best_weave.omar" ]; then
  cmp "$TMPD/gb156m.omar" "$EVID/gb156m_best_weave.omar" || {
    echo "FAIL [6/9]: gb156m OMAR01 differs from committed $EVID/gb156m_best_weave.omar" >&2
    exit 1
  }
fi
echo "PASS [6/9]: gb156m neural weaving (16/16 nz_k, zero_id=0.0, self_sym=0.0, gpu_guard=$GPU_STATUS)"

# 7. Cross-repo OMAR01 128-byte capsule verification via omega-mv artisan_spec_check + 1-byte tamper rc=73
V_CPU="$("$TMPD/artisan_spec_check" --verify-omar "$TMPD/cpu15m.omar")"
V_GB="$("$TMPD/artisan_spec_check" --verify-omar "$TMPD/gb156m.omar")"
echo "$V_CPU" | grep -q '^OMAR01_VERIFY_OK bytes=128 op=1 obs=183 wit=63 ret=7$' || {
  echo "FAIL [7/9]: cpu15m OMAR01 rejected: $V_CPU" >&2
  exit 1
}
echo "$V_GB" | grep -q '^OMAR01_VERIFY_OK bytes=128 op=1 obs=183 wit=63 ret=7$' || {
  echo "FAIL [7/9]: gb156m OMAR01 rejected: $V_GB" >&2
  exit 1
}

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

flip_byte_at "$TMPD/gb156m.omar" "$TMPD/tamper_gb.omar" 60
set +e
T_OUT="$("$TMPD/artisan_spec_check" --verify-omar "$TMPD/tamper_gb.omar" 2>&1)"
T_RC=$?
set -e
if [ "$T_RC" -ne 73 ]; then
  echo "FAIL [7/9]: tampered OMAR01 expected rc=73 got rc=$T_RC ($T_OUT)" >&2
  exit 1
fi
echo "PASS [7/9]: cross-repo OMAR01 128B parity verified (cpu15m+gb156m) and 1-byte tamper refused (rc=73)"

# 8. Fail-closed corrupt / missing / cross-spine .sp2 negative controls
run_neg_rc() {
  exp="$1"
  shift
  set +e
  out="$(timeout --kill-after=10s 60s "$@" 2>&1)"
  got=$?
  set -e
  if [ "$got" -ne "$exp" ]; then
    echo "FAIL [8/9]: negative control ($*) expected rc=$exp got rc=$got ($out)" >&2
    exit 1
  fi
  echo "  [neg rc=$got] $out"
}

flip_byte_at "$SD_CPU/sci_physics.sp2" "$TMPD/tamper_cpu.sp2" 120
flip_byte_at "$SD_GB/sci_physics.sp2" "$TMPD/tamper_gb.sp2" 120

run_neg_rc 70 ./build/loom_artisan_weave --scale cpu15m --neg-corrupt-sp2 "$TMPD/missing_nonexistent.sp2"
run_neg_rc 61 ./build/loom_artisan_weave --scale cpu15m --neg-corrupt-sp2 "$TMPD/tamper_cpu.sp2"
run_neg_rc 62 ./build/loom_artisan_weave --scale cpu15m --neg-corrupt-sp2 "$SD_GB/sci_physics.sp2"
run_neg_rc 61 ./build/loom_artisan_weave --scale gb156m --neg-corrupt-sp2 "$TMPD/tamper_gb.sp2"
run_neg_rc 62 ./build/loom_artisan_weave --scale gb156m --neg-corrupt-sp2 "$SD_CPU/sci_physics.sp2"
echo "PASS [8/9]: all 5 corrupt/missing/cross-spine .sp2 negative controls refused fail-closed (rc=70/61/62)"

# 9. Verify exact TSV control invariants and SHA256SUMS.txt
for f in "$TMPD/cpu15m.tsv" "$TMPD/gb156m.tsv"; do
  awk -F'\t' '
    NR==1 { if (NF != 11) { print "BAD_HDR"; exit 1 }; next }
    NF != 11 { print "BAD_COLS " NR; exit 1 }
    $1 ~ /^ctrl_zero_id/ {
      nz++;
      if ($4 != $5 || $5 != $6 || $8 != "0.000000000" || $9 != "0.000000000" || $10 != "0.000000000") {
        print "BAD_ZERO_CTRL " NR; exit 1
      }
    }
    $1 ~ /^ctrl_self_sym/ {
      ns++;
      if ($5 != $6 || $8 != "0.000000000" || $9 != "0.000000000" || $10 != "0.000000000") {
        print "BAD_SELF_CTRL " NR; exit 1
      }
    }
    $1 !~ /^ctrl_/ {
      nr++;
      if ($8 + 0 <= 0) { print "ZERO_REAL_K " NR; exit 1 }
    }
    END {
      if (nr != 16 || nz != 4 || ns != 4) { print "BAD_COUNTS nr="nr" nz="nz" ns="ns; exit 1 }
    }
  ' "$f" || {
    echo "FAIL [9/9]: TSV audit failed for $f" >&2
    exit 1
  }
done

if [ "$SKIP_SUMS" -eq 0 ] && [ -f "$EVID/SHA256SUMS.txt" ]; then
  sha256sum -c "$EVID/SHA256SUMS.txt" >/dev/null
  echo "PASS [9/9]: TSV invariants (16 real + 4 zero_id + 4 self_sym) and $EVID/SHA256SUMS.txt 100% OK"
else
  echo "PASS [9/9]: TSV invariants verified (16 real + 4 zero_id + 4 self_sym)"
fi

echo "OMEGA_LOOM_A3_GATE_PASS cpu15m=16/16_nz gb156m=16/16_nz zero_id=0.0 self_sym=0.0 omar01=128B_VERIFIED neg_ctrls=70/61/62/73 gpu_guard=$GPU_STATUS"
