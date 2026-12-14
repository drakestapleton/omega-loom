import ProofLinks
import LoomWeightBridges

/- SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception -/
open LoomWeightBridges
open LoomInterference
open LoomEvidentiaDual
open LoomOm4Weave
open OmegaConductor.Rank1Locality
open OmegaRnsFp64OnBf16Hmma

run_cmd do
  checkProofLinks ``lift_gram []
  checkProofLinks ``welch_for_loom
    [``IntegerWelchSuperpositionLaw.welch_off_diag_sum_bound, ``lt01_gram_psd, ``lift_gram]
  checkProofLinks ``q28_residue_gate
    [``crt_signed_unique_list, ``WeightMargins.bank17_pairwise,
     ``lc04_margin_safety_gate, ``lc04_margin_excess_pos]
  checkProofLinks ``two_key_crystal
    [``Astra.silence, ``WeightMargins.solved_row, ``rank1_zero_collateral]
  checkProofLinks ``no_loss_to_list [``ReplayMeasure.survives]
  checkProofLinks ``external_retention [``indiv_retention_implies_aggregate_ge, ``no_loss_to_list]
  checkProofLinks ``accepted_queue [``no_loss_to_list]
  checkProofLinks ``neg_ctrl_passing_aggregate_can_swap []
  checkProofLinks ``neg_ctrl_nonpositive_q28 []
  checkProofLinks ``neg_ctrl_unsolved_key []
  checkProofLinks ``QueuePolicy.no_swaps []
  checkProofLinks ``QueuePolicy.scaled_digit []
  checkProofLinks ``QueuePolicy.neg_ctrl_trade []
  checkProofLinks ``QueuePolicy.neg_ctrl_parent_only []
  checkProofLinks ``QueuePolicy.neg_ctrl_empty []
