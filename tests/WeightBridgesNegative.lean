import ProofLinks
import LoomWeightBridges

/- SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception -/
run_cmd checkProofLinks ``LoomWeightBridges.welch_for_loom [``Astra.gap]
example : QueuePolicy.missed ⟨12, 3, 12, 4⟩ = false := by decide
example : LoomEvidentiaDual.safetyMarginExcess 2 (-1) 1 > 0 := by decide
example : (1 : Int) * (1 * 3) + 1 * (0 * 3) = 0 := by decide
