import ProofLinks
import QueuePair

/- SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception -/
open QueuePair
run_cmd checkProofLinks ``math_pair [``LoomPairBounds.physics_gain]
example : 0 ≤ upper 4033288 (-5816569) 1 2 := by decide
example : 0 ≤ upper (-5708282) 437873 1 2 := by decide
example : upper 4033288 (-5816569) 0 0 < 0 := by decide
