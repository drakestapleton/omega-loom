import ProofLinks
import QueuePair

/- SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception -/
open QueuePair
open LoomPairBounds

run_cmd do
  checkProofLinks ``math_quote []
  checkProofLinks ``math_gain []
  checkProofLinks ``physics_quote []
  checkProofLinks ``physics_gain []
  checkProofLinks ``separated []
  checkProofLinks ``math_pair [``math_quote, ``math_gain, ``separated]
  checkProofLinks ``physics_pair [``physics_quote, ``physics_gain, ``separated]
  checkProofLinks ``incompatible [``QueuePolicy.no_swaps]
