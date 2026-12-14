#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
# Build exact Git blobs without touching either dependency's working tree.
set -euo pipefail
umask 077
cd "$(dirname "$0")/.."
root=$PWD
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
principia=${PRINCIPIA_REPO:-"$HOME/workspace/omega-principia"}
conductor=${CONDUCTOR_REPO:-"$HOME/workspace/omega-conductor"}
paper=049c1a96eb7188500604d7dac7347e8e7f05ce4b
shared=3d73e43e2443d7a644edde1d3d12c4c39ad3654c
lean=${LEAN:-lean}
# Keep Lean's allocator from waiting on host-wide huge-page compaction.
# These options affect this proof process only and leave kernel checking intact.
export MIMALLOC_ALLOW_THP=0 MIMALLOC_ALLOW_LARGE_OS_PAGES=0
bounded() { timeout --kill-after=10s 120s "$@"; }
bounded "$lean" --version | grep -F 'version 4.36.0,'
for name in IntegerWelchSuperpositionLaw OmegaRoleEdits OmegaRnsFp64OnBf16Hmma; do
  bounded git -C "$principia" show "$paper:proofs/$name.lean" >"$work/$name.lean"
done
for name in Rank1Locality Measurement bridges/Interference bridges/ProofLinks bridges/WeightMargins; do
  bounded git -C "$conductor" show "$shared:proofs/$name.lean" >"$work/${name##*/}.lean"
done
cp proofs/Loom{Interference,EvidentiaDual,Om4Weave}.lean proofs/bridges/*.lean "$work/"
cp tests/{CheckWeightBridges,WeightBridgesNegative,CheckQueuePair,QueuePairNegative}.lean "$work/"
cd "$work"
sha256sum -c <<'PINS'
5e54f6af55d56aa23a46dfe8676d260c24d0575e561172c69f4b025c1acf5cc6  IntegerWelchSuperpositionLaw.lean
78c21c010f823885ae19ed4618251f28d85877688acb10b051d89c4ef328ccfa  OmegaRoleEdits.lean
5f3f5251fb61ee906388b490358f7d5f44197fbd3da4b11456c0f5c00456781e  OmegaRnsFp64OnBf16Hmma.lean
98c93921729b5cb96faf458e3926e39337be0e5090ca5ba5f05fb35ec7670791  Interference.lean
PINS
export LEAN_PATH="$work"
for name in IntegerWelchSuperpositionLaw OmegaRoleEdits OmegaRnsFp64OnBf16Hmma \
            Rank1Locality Measurement Interference ProofLinks WeightMargins \
            LoomInterference LoomEvidentiaDual LoomOm4Weave QueuePolicy LoomWeightBridges \
            LoomPairBounds QueuePair; do
  echo "Checking $name"
  bounded "$lean" -DwarningAsError=true -o "$name.olean" "$name.lean" >"$name.log" ||
    { cat "$name.log" >&2; exit 1; }
done
cat QueuePolicy.log LoomWeightBridges.log LoomPairBounds.log QueuePair.log
bounded "$lean" -DwarningAsError=true CheckWeightBridges.lean >direct.log ||
  { cat direct.log >&2; exit 1; }
cat direct.log
cmp direct.log "$root/receipts/M13_PROOF_LINKS.txt"
rc=0
bounded "$lean" WeightBridgesNegative.lean >negative.log 2>&1 || rc=$?
test "$rc" = 1
grep -F 'no direct dependency from LoomWeightBridges.welch_for_loom to Astra.gap' negative.log
test "$(grep -c '^is false$' negative.log)" = 3
test "$(grep -c 'error:' negative.log)" = 4
bounded "$lean" -DwarningAsError=true CheckQueuePair.lean >pair.log ||
  { cat pair.log >&2; exit 1; }
cat pair.log
cmp pair.log "$root/receipts/M13_PAIR_LINKS.txt"
rc=0
bounded "$lean" QueuePairNegative.lean >pair-negative.log 2>&1 || rc=$?
test "$rc" = 1
grep -F 'no direct dependency from QueuePair.math_pair to LoomPairBounds.physics_gain' pair-negative.log
test "$(grep -c '^is false$' pair-negative.log)" = 3
test "$(grep -c 'error:' pair-negative.log)" = 4
echo 'PASS Loom weight bridges, 14 bridge and 7 pair references, 6 refutations and 2 absent links'
