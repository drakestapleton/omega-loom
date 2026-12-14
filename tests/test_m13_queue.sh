#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
# Orchestration only. All numerical work and receipt parsing use seeded OM-2.
# No arguments audits the published transfer transcripts and reruns the
# local selection windows. --suffix regenerates all transfer measurements.
# --proposal DIR tests both successor routes against frozen and parent on
# every set. No installation or changes to evidence are permitted.
set -euo pipefail
umask 077
export LC_ALL=C
proposal=
suffix=0
if [[ $# == 1 && $1 == --suffix ]]; then
  suffix=1
elif [[ $# != 0 ]]; then
  [[ $# == 2 && $1 == --proposal && -n $2 && -d $2 ]] || exit 64
  proposal=$(cd "$2" && pwd -P)
  suffix=1
fi
cd "$(dirname "$0")/.."
root=$PWD
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
compiler=${OMC:-"$HOME/omega-mv/seed/out/omc"}
inspector=${INSPECTOR:-"$HOME/.local/bin/omega-inspector"}
external=${M9_BREAKER_SRC:-"$HOME/omega-mv/seed/ng/om4/external_breaker.om"}
oll=${OLL_LOOM:-"$HOME/workspace/omega-helix/build/ollm-loom"}
ck=${QUEUE_CK:-"$HOME/.local/opt/ollm/omega-llm-15.8m-om2.ck"}
registry=${QUEUE_REGISTRY:-"$HOME/.local/share/omega-loom/strands/cpu15m"}
base=(physics math verify bio evidentia adversary comb)
bounded() { timeout --kill-after=10s 120s "$@"; }
pin() { printf '%s  %s\n' "$1" "$2" | sha256sum --quiet -c -; }
refuse() {
  local code=$1 rc=0
  shift
  bounded "$@" >"$work/negative" 2>&1 || rc=$?
  if [[ $rc != "$code" ]]; then
    echo "Unexpected return $rc, expected $code for $1" >&2
    cat "$work/negative" >&2
    exit 1
  fi
}
build() {
  local name=$1
  shift
  cat "$@" >"$work/$name.om"
  bounded "$inspector" scan --strict --json "$work/$name.om" >"$work/$name.scan"
  grep -Fq '"verdict":"CLEAN"' "$work/$name.scan"
  grep -Fq '"call_cycles":0' "$work/$name.scan"
  bounded "$compiler" <"$work/$name.om" >"$work/$name"
  chmod 700 "$work/$name"
}
pin 6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173 "$compiler"
pin 2b996a2f142ce66b74a3db24dfce50fe9047c922f028a19dae220ad8c14bf655 "$inspector"
pin a4f75ed5b1d96755cb0f7c91c5cc10a4726309d78377d07766000825f39ecf69 "$external"
pin 3bbd80e7f101ebcd77bc397aafa52acfad163cd365df96a601037dc61d571a85 "$oll"
pin 4139c5fb673b936a8ace1d0a041e1de0bb9e398dba66a3f11b1a3d38583798cb "$ck"
sha256sum --quiet -c fixtures/m13_queue_panels.sha256
(cd "$registry" && sha256sum --quiet -c "$root/fixtures/m13_queue_source.sha256")
sha256sum receipts/M13_*.tsv receipts/M13_EXTERNAL_BREAKER.txt fixtures/m13_queue_*.sha256 fixtures/m13_queue_suffix.trace >"$work/before"

# The external OM-4 breaker stays separate. Neither the proposer nor this
# runner may substitute a self-reported aggregate or skip the dependency.
build m9 "$external"
bounded "$work/m9" --selftest | grep -F 'checks=8/8 protected_suite=6/6 adv_probes=5/5'
# Keep the six external decisions in the same order as the original
# M9 loop. Bind the evidence used by downstream graph consumers.
pin 0935f821de64703df3e8993c329b27abbec5dc2d1af7b5faaee680815d7f7da9 receipts/M13_EXTERNAL_BREAKER.txt
refuse 73 "$work/m9" --eval-attempt0
cat "$work/negative" >"$work/decisions"
bounded "$work/m9" --eval-cycle1 >>"$work/decisions"
refuse 76 "$work/m9" --eval-attempt1
cat "$work/negative" >>"$work/decisions"
bounded "$work/m9" --eval-cycle2 >>"$work/decisions"
refuse 76 "$work/m9" --eval-cycle2-nodep
cat "$work/negative" >>"$work/decisions"
refuse 76 "$work/m9" --neg-self-accept
cat "$work/negative" >>"$work/decisions"
grep -F 'digest=0x4d39c1a100000001 indiv=6/6' "$work/decisions"
grep -F 'digest=0x4d39c2b200000002 dep=0x4d39c1a100000001 indiv=6/6' "$work/decisions"
cmp receipts/M13_EXTERNAL_BREAKER.txt "$work/decisions"
echo 'PASS external dependency, individual retention and self-accept controls'

build scale src/queue_{header,wire,scale}.om
build replay src/queue_{header,text,buffers,wire,report,replay,trace}.om
build breaker src/queue_{header,text,buffers,checks,wire,report,replay,breaker}.om
build table src/queue_{header,text,table_fields,report,parse,table}.om
build window src/queue_window.om
build suffix_window src/queue_{header,text,suffix_fields,wire,report,suffix}.om
build transfer src/queue_{header,text,transfer_fields,report,parse,transfer}.om
build pair src/queue_{header,text,buffers,pair_fields,wire,report,replay,pair}.om
pin 801c4ffce33224330092cd831671c24c7a883de8330a5804481139705b1912ed receipts/M13_SCALAR_PAIR.tsv
mkdir "$work"/{parent,windows,cache,control,physics,math}
mkdir "$work/parent"/{physics,math}
parent=$work/parent
for s in "${base[@]}"; do
  bounded "$work/scale" "$registry/sci_$s.sp2" 7 64 >"$parent/physics/sci_$s.sp2"
done
(cd "$parent/physics" && sha256sum --quiet -c "$root/fixtures/m13_queue_physics.sha256")
bounded "$work/scale" "$registry/sci_math.sp2" 5 64 >"$work/uniform.sp2"
previous=$work/uniform.sp2
for row in 8 16 56 62 63; do
  bounded "$work/scale" "$previous" 3 "$row" >"$work/row$row.sp2"
  previous=$work/row$row.sp2
done
bounded "$work/scale" "$previous" 1 52 >"$parent/math/sci_math.sp2"
pin bc9e431d54e791f09e08f9b0a376f689c752fad4994e326978312337b9cf4c57 "$parent/math/sci_math.sp2"
if [[ -n $proposal ]]; then
  mkdir -p "$work/next"/{physics,math}
  for s in "${base[@]}"; do
    cp "$proposal/physics/sci_$s.sp2" "$work/next/physics/"
  done
  cp "$proposal/math/sci_math.sp2" "$work/next/math/"
  (cd "$work/next" && sha256sum physics/*.sp2 math/*.sp2)
fi

# w0 is the original M12 or partition window. w1 and w2 advance 256
# positions. No glob includes the sealed eighth partition.
for file in benchmarks/principia_weave_8pillar/0*.tok benchmarks/partitions/0[1-7]_*.tok; do
  name=$(basename "$file" .tok)
  bounded "$work/window" 0 <"$file" >"$work/windows/$name.tok"
  bounded "$work/window" 1 <"$file" >"$work/windows/$name.w1.tok"
  case "$name" in
    03_heldout_examples|06_retention)
      bounded "$work/window" 2 <"$file" >"$work/windows/$name.w2.tok" ;;
  esac
done

# Store a fresh frozen oracle for each window. The external process also
# recomputes every protected token from the checkpoint and fresh fcache.
route() {
  local folder=$1 task=$2
  files=()
  args=()
  if [[ $task == math ]]; then
    files=("$folder/sci_math.sp2")
  else
    for s in "${base[@]}"; do files+=("$folder/sci_$s.sp2"); done
  fi
  for w in "${files[@]}"; do args+=("$w" 0.25); done
}
# The same external executable checks every proposal. Failure on even one
# parent-only or frozen-only success stops the cycle. No aggregate override.
check_successor() {
  local task=$1 output=$2
  local old=("${files[@]}")
  route "$work/next/$task" "$task"
  bounded "$oll" spchord "$ck" "$f" 1 "${args[@]}" >"$output.next"
  bounded "$work/breaker" "$ck" "$hc" "$f" "$output.oracle" "$output.next" \
    "${old[@]}" "${files[@]}" >"$output.recheck" || { cat "$output.recheck" >&2; exit 1; }
}

check_route() {
  local task=$1 output=$work/$1/$key
  route "$parent/$task" "$task"
  bounded "$oll" spchord "$ck" "$f" 1 "${args[@]}" >"$output.oracle"
  bounded "$work/breaker" "$ck" "$hc" "$f" "$control" "$output.oracle" "${files[@]}" >"$output.checked"
  { printf 'PANEL\t%s\n' "$key"; cat "$output.checked"; } >>"$work/$task.history"
  if [[ -n $proposal ]]; then
    check_successor "$task" "$output"
    { printf 'PANEL\t%s\n' "$key"; cat "$output.recheck"; } >>"$work/$task.proposed"
  fi
}

# The measured suffix losses must stay visible on every run. A complete
# transcript is a record of the two rejected transfers, never a pass.
audit_suffix() {
  local trace=$1
  bounded "$work/transfer" 0 <"$trace" >"$work/groups"
  bounded "$work/transfer" 1 <"$trace" >"$work/blocks"
  bounded "$work/transfer" 2 <"$trace" >"$work/changes"
  cmp receipts/M13_TRANSFER.tsv "$work/groups"
  cmp receipts/M13_TRANSFER_BLOCKS.tsv "$work/blocks"
  cmp receipts/M13_TRANSFER_CHANGES.tsv "$work/changes"
  # These four decisions supply the two scalar counterexamples.
  grep -Fxq $'02_math_nt\tmath\t2\t195\t1224\tLOST\t34\t34\t32' "$work/changes"
  grep -Fxq $'02_math_nt\tphysics\t2\t195\t1224\tLOST\t34\t34\t32' "$work/changes"
  grep -Fxq $'02_math_nt\tmath\t11\t235\t3577\tGAIN\t112\t2568\t112' "$work/changes"
  grep -Fxq $'02_math_nt\tphysics\t13\t19\t3875\tGAIN\t290\t264\t290' "$work/changes"
  cat "$work/groups"
  refuse 60 "$work/transfer" 0 </dev/null
  sed '1d' "$trace" >"$work/no-header"
  refuse 61 "$work/transfer" 0 <"$work/no-header"
  sed '1s/514/515/' "$trace" >"$work/off-by-one"
  refuse 62 "$work/transfer" 0 <"$work/off-by-one"
  sed '/^LOST/d' "$trace" >"$work/omitted"
  refuse 73 "$work/transfer" 0 <"$work/omitted"
  sed 's/REJECT_INDIVIDUAL/PASS/g' "$trace" >"$work/forged"
  refuse 61 "$work/transfer" 0 <"$work/forged"
  echo 'PASS full transfer accounting. Both historical copies failed transfer.'
}

# Regenerate disjoint prompt plus 256-label blocks after M12's first
# 514 tokens. Require both exact byte decode and M12 prefix identity.
make_stream() {
  local source=$1 unit=$2 expected=$3 list=$4
  local path="$work/suffix/$source"
  bounded git -C "$principia" show "$paper:src/$unit.om" >"$path.source"
  bounded "$oll" bpeenc "$vocab" 4096 "$path.source" "$path.tok"
  bounded "$oll" bpedec "$vocab" "$path.tok" "$path.back"
  cmp "$path.source" "$path.back"
  pin "$expected" "$path.tok"
  cmp -n 1028 "$path.tok" "benchmarks/principia_weave_8pillar/$source.tok"
  bounded "$work/suffix_window" "$path.tok" >"$path.list"
  pin "$list" "$path.list"
}

suffix_route() {
  local task=$1 output="$work/suffix/$1" rc=0
  route "$parent/$task" "$task"
  bounded "$oll" spchord "$ck" "$f" 1 "${args[@]}" >"$output.oracle"
  bounded "$work/breaker" "$ck" "$hc" "$f" "$control" "$output.oracle" \
    "${files[@]}" >"$output.checked" || rc=$?
  case "$rc" in
    0) grep -q $'\tPASS$' "$output.checked" ;;
    73) grep -q $'\tREJECT_INDIVIDUAL$' "$output.checked" ;;
    74) grep -q $'\tREJECT_CE$' "$output.checked" ;;
    *) echo "Unscored suffix window $key ($task, rc=$rc)" >&2; exit 1 ;;
  esac
  cat "$output.checked" >>"$work/regenerated"
  case "$key.$task" in
    02_math_nt.2.*|02_math_nt.11.math|02_math_nt.13.physics)
      bounded "$work/pair" "$ck" "$hc" "$f" "${files[@]}" >>"$work/pairs" ;;
    02_math_nt.11.physics)
      refuse 62 "$work/pair" "$ck" "$hc" "$f" "${files[@]}" ;;
  esac
  if [[ -n $proposal ]]; then
    echo "Checking successor $task on $key"
    check_successor "$task" "$output"
  fi
}

regenerate_suffix() {
  local key source label idx start wire f hc control
  local paper=049c1a96eb7188500604d7dac7347e8e7f05ce4b
  local principia=${PRINCIPIA_REPO:-"$HOME/workspace/omega-principia"}
  local vocab=${QUEUE_VOCAB:-"$HOME/.local/opt/ollm/omega4096.bin"}
  pin 889fe7f7a44c737ef2b475ac08abb9a7e735c3534d48eb54ef8a7f712c85e7a5 "$vocab"
  mkdir "$work/suffix"
  make_stream 02_math_nt omsci_mertens_chebyshev_prime \
    85f61844ecb1bdb731a5591c06e954b905e4013be4757983ea1d56eab5d21295 \
    295b47965f675024ca39ee78bbc37425ca89f01879b29804a9fdf4db44ffbd58
  make_stream 01_physics_ym omsci_su3_mm_osrp_gap_m6 \
    3e35afae97030dd3ea0f1f4e5a4477644bf04bbe2847d98e51c5bfee9458cc75 \
    bc84da5ed3957a6cc52bcfab5f3d07a03c759ef88e652fd27691624a3583853f
  bounded "$work/pair" >"$work/pairs"
  f=$work/suffix/window.tok
  hc=$work/suffix/window.hc
  control=$work/suffix/base
  for source in 02_math_nt 01_physics_ym; do
    while read -r label idx start wire; do
      [[ $label == BLOCK ]] || continue
      key=$source.$idx
      bounded "$work/suffix_window" "$work/suffix/$source.tok" "$idx" >"$f"
      bounded "$oll" fcache "$ck" "$f" 1 "$hc" >"$work/suffix/cache"
      bounded "$oll" spchord "$ck" "$f" 1 "$registry/sci_math.sp2" 0 >"$control"
      printf 'PANEL\t%s\t%s\t%s\t%s\n' "$source" "$idx" "$start" "$wire" >>"$work/regenerated"
      suffix_route math
      suffix_route physics
      echo "Recorded $key"
    done <"$work/suffix/$source.list"
  done
  cmp fixtures/m13_queue_suffix.trace "$work/regenerated"
  cmp receipts/M13_SCALAR_PAIR.tsv "$work/pairs"
  echo "PASS fixed-rival gaps at zero, half and full gain"
  audit_suffix "$work/regenerated"
}

if [[ $suffix == 1 ]]; then
  regenerate_suffix
else
  audit_suffix fixtures/m13_queue_suffix.trace
fi

for f in "$work/windows/"*.tok; do
  key=$(basename "$f" .tok)
  hc=$work/cache/$key.hc
  control=$work/control/$key.oracle
  bounded "$oll" fcache "$ck" "$f" 1 "$hc" >"$work/cache/$key.log"
  bounded "$oll" spchord "$ck" "$f" 1 "$registry/sci_math.sp2" 0 >"$control"
  check_route physics
  check_route math
  echo "PASS independent replay $key"
done
bounded "$work/table" 7 0 <"$work/physics.history" >"$work/physics.tsv"
bounded "$work/table" 1 0 <"$work/math.history" >"$work/math.tsv"
cmp receipts/M13_PHYSICS_REPLAY.tsv "$work/physics.tsv"
cmp receipts/M13_MATH_REPLAY.tsv "$work/math.tsv"
tail -n 1 "$work/physics.tsv"
tail -n 1 "$work/math.tsv"

# The old math fallback has equal 81-hit totals while trading 12 successes
# for 12 different successes. This real counterexample must fail even with
# improved CE. Independently reject omission, a tie, wrong SID and wrong TOK.
key=02_math_nt
f=$work/windows/$key.tok
hc=$work/cache/$key.hc
control=$work/control/$key.oracle
route "$registry" physics
bounded "$oll" spchord "$ck" "$f" 1 "${args[@]}" >"$work/swap"
refuse 73 "$work/breaker" "$ck" "$hc" "$f" "$control" "$work/swap" "${files[@]}"
grep -F $'BREAK\t81\t12\t12\t81\t' "$work/negative"
# Treat a rejected intermediate as a hypothetical parent for this control.
# It had one extra success on w1. A frozen-only breaker would overlook it.
prior=01_physics_ym.w1
bounded "$oll" spchord "$ck" "$work/windows/$prior.tok" 1 "$work/uniform.sp2" 0.25 >"$work/prior.oracle"
refuse 73 "$work/breaker" "$ck" "$work/cache/$prior.hc" "$work/windows/$prior.tok" \
  "$work/prior.oracle" "$work/math/$prior.oracle" "$work/uniform.sp2" "$parent/math/sci_math.sp2"
grep -Fx $'LOST\t168\t10\t307\t10\t307' "$work/negative"
old=$work/math/$key.oracle
w=$parent/math/sci_math.sp2
refuse 74 "$work/breaker" "$ck" "$hc" "$f" "$old" "$old" "$w" "$w"
refuse 63 "$work/breaker" "$ck" "$hc" "$f" "$old" "$old" "$w" "$registry/sci_physics.sp2"
refuse 67 "$work/breaker" "$ck" "$hc" "$f" "$old" "$old" "$w"
refuse 68 "$work/breaker" "$ck" "$hc" "$f" "$control" "$old" "$work/uniform.sp2"
refuse 66 "$work/replay" "$ck" "$hc" "$work/windows/01_physics_ym.tok" "$w"
refuse 64 "$work/scale" "$w" 2 52 12
refuse 62 "$work/table" 1 1 <"$work/math.history"
refuse 60 "$work/table" 1 0 </dev/null
if [[ -n $proposal ]]; then
  bounded "$work/table" 7 1 <"$work/physics.proposed"
  bounded "$work/table" 1 1 <"$work/math.proposed"
fi
sha256sum --quiet -c "$work/before"
(cd "$registry" && sha256sum --quiet -c "$root/fixtures/m13_queue_source.sha256")
pin 4139c5fb673b936a8ace1d0a041e1de0bb9e398dba66a3f11b1a3d38583798cb "$ck"
echo 'PASS independent M13 gate. No receipt, model or routing writes.'
