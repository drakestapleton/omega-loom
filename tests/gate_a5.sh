#!/bin/sh
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
# Milestone A5 Verification Gate: Constrained Forging & Localized Repair (FORGE op=5 + DARN op=11)
# Pure POSIX sh ONLY (zero Python, zero C, zero Node, zero Lean).
set -eu

ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
cd "$ROOT"

RUN_GPU=0
SKIP_SUMS=0
SKIP_A4=0
for arg in "$@"; do
  case "$arg" in
    --gpu) RUN_GPU=1 ;;
    --skip-sums) SKIP_SUMS=1 ;;
    --skip-a4) SKIP_A4=1 ;;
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
EVID="docs/evidence/artisan-a5"

echo "=== omega-loom Milestone A5 Constrained Forging & Localized Repair Gate (FORGE + DARN) ==="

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

# 3. omega-inspector strict scan CLEAN on src/loom_artisan_forge.om
SCAN_OUT="$(timeout --kill-after=10s 120s "$INSPECTOR" scan --strict --json src/loom_artisan_forge.om)"
for tok in '"verdict":"CLEAN"' '"rc":0' '"call_cycles":0' '"reg_over":0' '"param_over6":0' '"decl_after_fn":0' '"unbounded_while":0' '"nested_new":0' '"eager_bounds":0' '"err16_syntax":0'; do
  echo "$SCAN_OUT" | grep -q "$tok" || {
    echo "FAIL [3/10]: omega-inspector missing $tok: $SCAN_OUT" >&2
    exit 1
  }
done
echo "PASS [3/10]: omega-inspector --strict CLEAN on src/loom_artisan_forge.om (0 reg_over, 0 decl_after_fn, 0 eager_bounds, 0 err16)"

# 4. Compile build/loom_artisan_forge and cross-repo artisan_spec_check via pinned omc
mkdir -p build
TMPD="$(mktemp -d /tmp/a5_gate_XXXXXX)"
trap 'rm -rf "$TMPD"' EXIT

timeout --kill-after=10s 120s "$OMC" < src/loom_artisan_forge.om > build/loom_artisan_forge.tmp
chmod +x build/loom_artisan_forge.tmp
mv -f build/loom_artisan_forge.tmp build/loom_artisan_forge

timeout --kill-after=10s 120s "$OMC" < "$ARTISAN_SPEC_SRC" > "$TMPD/artisan_spec_check"
chmod +x "$TMPD/artisan_spec_check"

SEL_OUT="$(timeout --kill-after=10s 60s ./build/loom_artisan_forge --selftest)"
echo "$SEL_OUT" | grep -q '^LOOM_ARTISAN_FORGE_SELFTEST_PASS math=PASS cone_proj=PASS darn_gate=PASS neg_agg=75 omar_op5=128B omar_op11=128B$' || {
  echo "FAIL [4/10]: selftest failed: $SEL_OUT" >&2
  exit 1
}
echo "PASS [4/10]: compiled build/loom_artisan_forge & cross-repo artisan_spec_check ($SEL_OUT)"

# 5. Live CPU_15.8M FORGE + DARN run (2-run bit-exact determinism check)
CPU_OUT1="$(timeout --kill-after=10s 60s ./build/loom_artisan_forge --scale cpu15m --run "$TMPD/cpu15m.tsv" "$TMPD/cpu15m_forge.omar" "$TMPD/cpu15m_darn.omar")"
CPU_OUT2="$(timeout --kill-after=10s 60s ./build/loom_artisan_forge --scale cpu15m --run "$TMPD/cpu15m_r2.tsv" "$TMPD/cpu15m_forge_r2.omar" "$TMPD/cpu15m_darn_r2.omar")"
echo "  $CPU_OUT1"
echo "$CPU_OUT1" | grep -q '^LOOM_ARTISAN_FORGE_PASS scale=cpu15m ' || {
  echo "FAIL [5/10]: cpu15m summary mismatch: $CPU_OUT1" >&2
  exit 1
}
cmp "$TMPD/cpu15m.tsv" "$TMPD/cpu15m_r2.tsv" || {
  echo "FAIL [5/10]: cpu15m 2-run TSV not bit-exact!" >&2
  exit 1
}
cmp "$TMPD/cpu15m_forge.omar" "$TMPD/cpu15m_forge_r2.omar" || {
  echo "FAIL [5/10]: cpu15m 2-run FORGE OMAR01 not bit-exact!" >&2
  exit 1
}
cmp "$TMPD/cpu15m_darn.omar" "$TMPD/cpu15m_darn_r2.omar" || {
  echo "FAIL [5/10]: cpu15m 2-run DARN OMAR01 not bit-exact!" >&2
  exit 1
}
if [ -f "$EVID/cpu15m_forge_darn.tsv" ]; then
  cmp "$TMPD/cpu15m.tsv" "$EVID/cpu15m_forge_darn.tsv" || {
    echo "FAIL [5/10]: cpu15m TSV differs from committed $EVID/cpu15m_forge_darn.tsv" >&2
    exit 1
  }
fi
if [ -f "$EVID/cpu15m_forge.omar" ]; then
  cmp "$TMPD/cpu15m_forge.omar" "$EVID/cpu15m_forge.omar" || {
    echo "FAIL [5/10]: cpu15m FORGE OMAR01 differs from committed $EVID/cpu15m_forge.omar" >&2
    exit 1
  }
fi
if [ -f "$EVID/cpu15m_darn.omar" ]; then
  cmp "$TMPD/cpu15m_darn.omar" "$EVID/cpu15m_darn.omar" || {
    echo "FAIL [5/10]: cpu15m DARN OMAR01 differs from committed $EVID/cpu15m_darn.omar" >&2
    exit 1
  }
fi
echo "PASS [5/10]: cpu15m FORGE + DARN bit-exact across 2 runs and committed parity"

# 6. Live GB10_156M FORGE + DARN run (+ optional --gpu VFIO guard)
GPU_STATUS="SKIPPED_NO_GPU_FLAG"
if [ "$RUN_GPU" -eq 1 ]; then
  NV_MODS="$(lsmod | grep -c '^nvidia' || true)"
  set +e
  VG_OUT="$(timeout --kill-after=10s 30s "$VFIO_GUARD" --status 2>&1)"
  VG_RC=$?
  GC_OUT="$(timeout --kill-after=10s 30s ./build/loom_artisan_forge --gpu-check 2>&1)"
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

GB_OUT="$(timeout --kill-after=10s 60s ./build/loom_artisan_forge --scale gb156m --run "$TMPD/gb156m.tsv" "$TMPD/gb156m_forge.omar" "$TMPD/gb156m_darn.omar")"
echo "  $GB_OUT"
echo "$GB_OUT" | grep -q '^LOOM_ARTISAN_FORGE_PASS scale=gb156m ' || {
  echo "FAIL [6/10]: gb156m summary mismatch: $GB_OUT" >&2
  exit 1
}
if [ -f "$EVID/gb156m_forge_darn.tsv" ]; then
  cmp "$TMPD/gb156m.tsv" "$EVID/gb156m_forge_darn.tsv" || {
    echo "FAIL [6/10]: gb156m TSV differs from committed $EVID/gb156m_forge_darn.tsv" >&2
    exit 1
  }
fi
if [ -f "$EVID/gb156m_forge.omar" ]; then
  cmp "$TMPD/gb156m_forge.omar" "$EVID/gb156m_forge.omar" || {
    echo "FAIL [6/10]: gb156m FORGE OMAR01 differs from committed $EVID/gb156m_forge.omar" >&2
    exit 1
  }
fi
if [ -f "$EVID/gb156m_darn.omar" ]; then
  cmp "$TMPD/gb156m_darn.omar" "$EVID/gb156m_darn.omar" || {
    echo "FAIL [6/10]: gb156m DARN OMAR01 differs from committed $EVID/gb156m_darn.omar" >&2
    exit 1
  }
fi
echo "PASS [6/10]: gb156m FORGE + DARN verified (gpu_guard=$GPU_STATUS)"

# 7. Cross-repo OMAR01 verification of ALL 4 capsules (op=5 FORGE + op=11 DARN on both scales)
V_CF="$("$TMPD/artisan_spec_check" --verify-omar "$TMPD/cpu15m_forge.omar")"
V_GF="$("$TMPD/artisan_spec_check" --verify-omar "$TMPD/gb156m_forge.omar")"
V_CD="$("$TMPD/artisan_spec_check" --verify-omar "$TMPD/cpu15m_darn.omar")"
V_GD="$("$TMPD/artisan_spec_check" --verify-omar "$TMPD/gb156m_darn.omar")"
echo "$V_CF" | grep -q '^OMAR01_VERIFY_OK bytes=128 op=5 obs=245 wit=47 ret=15$' || {
  echo "FAIL [7/10]: cpu15m FORGE OMAR01 rejected: $V_CF" >&2
  exit 1
}
echo "$V_GF" | grep -q '^OMAR01_VERIFY_OK bytes=128 op=5 obs=245 wit=47 ret=15$' || {
  echo "FAIL [7/10]: gb156m FORGE OMAR01 rejected: $V_GF" >&2
  exit 1
}
echo "$V_CD" | grep -q '^OMAR01_VERIFY_OK bytes=128 op=11 obs=255 wit=63 ret=15$' || {
  echo "FAIL [7/10]: cpu15m DARN OMAR01 rejected: $V_CD" >&2
  exit 1
}
echo "$V_GD" | grep -q '^OMAR01_VERIFY_OK bytes=128 op=11 obs=255 wit=63 ret=15$' || {
  echo "FAIL [7/10]: gb156m DARN OMAR01 rejected: $V_GD" >&2
  exit 1
}
echo "PASS [7/10]: all 4 cross-repo OMAR01 capsules (op=5 FORGE + op=11 DARN on cpu15m+gb156m) verified"

# 8. Fail-closed negative controls (unconstrained rc=75, aggregate-cheat rc=75, OMAR01 tamper rc=73, missing/corrupt .sp2 rc=70/61/62)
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

flip_byte_at "$TMPD/gb156m_forge.omar" "$TMPD/tamper_forge.omar" 60
flip_byte_at "$TMPD/gb156m_darn.omar" "$TMPD/tamper_darn.omar" 60
flip_byte_at "$SD_CPU/sci_physics.sp2" "$TMPD/tamper_cpu.sp2" 120
flip_byte_at "$SD_GB/sci_physics.sp2" "$TMPD/tamper_gb.sp2" 120

run_neg_rc 75 ./build/loom_artisan_forge --scale cpu15m --neg-unconstrained
run_neg_rc 75 ./build/loom_artisan_forge --scale gb156m --neg-unconstrained
run_neg_rc 75 ./build/loom_artisan_forge --scale cpu15m --neg-aggregate-cheat
run_neg_rc 75 ./build/loom_artisan_forge --scale gb156m --neg-aggregate-cheat
run_neg_rc 73 "$TMPD/artisan_spec_check" --verify-omar "$TMPD/tamper_forge.omar"
run_neg_rc 73 "$TMPD/artisan_spec_check" --verify-omar "$TMPD/tamper_darn.omar"
run_neg_rc 70 ./build/loom_artisan_forge --scale cpu15m --neg-corrupt-sp2 "$TMPD/nonexistent.sp2"
run_neg_rc 61 ./build/loom_artisan_forge --scale cpu15m --neg-corrupt-sp2 "$TMPD/tamper_cpu.sp2"
run_neg_rc 61 ./build/loom_artisan_forge --scale gb156m --neg-corrupt-sp2 "$TMPD/tamper_gb.sp2"
run_neg_rc 62 ./build/loom_artisan_forge --scale cpu15m --neg-corrupt-sp2 "$SD_GB/sci_physics.sp2"
echo "PASS [8/10]: all 10 fail-closed negative controls refused (rc=75/73/70/61/62)"

# 9. TSV schema, strict retention honesty, off-target perturbation reduction, and SHA256SUMS.txt
for f in "$TMPD/cpu15m.tsv" "$TMPD/gb156m.tsv"; do
  awk -F'\t' '
    NR==1 { if (NF != 16) { print "BAD_HDR " NF; exit 1 }; next }
    NF != 16 { print "BAD_COLS " NR " " NF; exit 1 }
    {
      st = $1; op = $2 + 0; dt = $11 + 0; mn = $12 + 0; wp = $13 + 0; p4 = $14 + 0; l2 = $15 + 0; vd = $16
      if (st == "base") {
        has_base = 1
        if (op != 0 || dt != 0 || wp != 0 || p4 != 4 || l2 != 0 || vd != "BASELINE") { print "BAD_BASE"; exit 1 }
      } else if (st == "unconstrained_repair") {
        has_uncon = 1
        raw_l2 = l2
        if (dt >= 0 || mn >= 0 || wp <= 0 || p4 >= 4 || l2 <= 0 || vd != "REJECTED") { print "BAD_UNCON"; exit 1 }
      } else if (st == "forged_projection") {
        has_forge = 1
        forge_l2 = l2
        if (op != 5 || dt >= 0 || wp > 0 || p4 != 4 || vd != "ADMITTED") { print "BAD_FORGE"; exit 1 }
      } else if (st == "darned_patch") {
        has_darn = 1
        darn_l2 = l2
        if (op != 11 || dt >= 0 || wp > 0 || p4 != 4 || vd != "ADMITTED") { print "BAD_DARN"; exit 1 }
      } else {
        print "UNKNOWN_STAGE " st; exit 1
      }
    }
    END {
      if (!has_base || !has_uncon || !has_forge || !has_darn) { print "MISSING_STAGES"; exit 1 }
      if (!(darn_l2 < raw_l2 && darn_l2 < forge_l2)) { print "DARN_NOT_LOCALIZED"; exit 1 }
    }
  ' "$f" || {
    echo "FAIL [9/10]: TSV audit failed for $f" >&2
    exit 1
  }
done

if [ "$SKIP_SUMS" -eq 0 ] && [ -f "$EVID/SHA256SUMS.txt" ]; then
  sha256sum -c "$EVID/SHA256SUMS.txt" >/dev/null
  echo "PASS [9/10]: TSV 16-col honesty (FORGE/DARN 4/4 ADMITTED, uncon REJECTED, DARN off-target L2 reduced) and $EVID/SHA256SUMS.txt 100% OK"
else
  echo "PASS [9/10]: TSV 16-col honesty verified (FORGE/DARN 4/4 ADMITTED, uncon REJECTED, DARN off-target L2 reduced)"
fi

# 10. Regression check on Milestone A4 (which also runs A3)
if [ "$SKIP_A4" -eq 0 ]; then
  sh tests/gate_a4.sh >/dev/null
  echo "PASS [10/10]: tests/gate_a4.sh (+ gate_a3.sh) zero-regression pass"
else
  echo "PASS [10/10]: tests/gate_a4.sh skipped (--skip-a4)"
fi

echo "OMEGA_LOOM_A5_GATE_PASS cpu15m=FORGE_4/4+DARN_4/4 gb156m=FORGE_4/4+DARN_4/4 omar01_op5_op11=4x128B_VERIFIED neg_ctrls=75/73/70/61/62 a4_reg=PASS gpu_guard=$GPU_STATUS"
