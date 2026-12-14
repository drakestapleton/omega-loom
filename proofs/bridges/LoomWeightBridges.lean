import IntegerWelchSuperpositionLaw
import OmegaRnsFp64OnBf16Hmma
import OmegaRoleEdits
import WeightMargins
import LoomInterference
import LoomEvidentiaDual
import LoomOm4Weave
import QueuePolicy

/- SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
   The hypotheses are about exact integers, rational projections and lists of
   observed success bits. Floating-point and wire fidelity require replay. -/
namespace LoomWeightBridges

open LoomInterference
open IntegerWelchSuperpositionLaw
open OmegaRnsFp64OnBf16Hmma
open OmegaConductor.Rank1Locality
open LoomEvidentiaDual
open LoomOm4Weave

/-- A column-oriented Gram matrix in the two libraries has identical entries
    on integer codes after the canonical embedding into the rationals. -/
theorem lift_gram (d : Nat) (W : Nat → Nat → Int) (i j : Nat) :
    gramMat d (fun k l => (W k l : Rat)) i j = (gram d W i j : Rat) := by
  unfold gramMat gram
  induction d with
  | zero => simp [sumR, sumNat]
  | succ n ih => simp only [sumR, sumNat, ih, Rat.intCast_add, Rat.intCast_mul]

/-- One set of Loom column norms supplies both PSD and paper 64's lower
    bound on off-diagonal energy. No division by a possibly zero dimension. -/
theorem welch_for_loom (d m : Nat) (W : Nat → Nat → Int) (L : Int) (x : Nat → Rat)
    (hn : ∀ i, i < m → gramMat d (fun k l => (W k l : Rat)) i i = (L : Rat)) :
    0 ≤ quadFormR m (gramMat d (fun k l => (W k l : Rat))) x ∧
      Int.ofNat m * (Int.ofNat m - Int.ofNat d) * (L * L) ≤
        Int.ofNat d * offDiagSqSum d m W := by
  refine ⟨lt01_gram_psd _ _ _ _, welch_off_diag_sum_bound d m L W ?_⟩
  intro i hi
  apply Rat.intCast_inj.mp
  rw [← lift_gram]
  exact hn i hi

/-- Verify a decoded strictly positive Q28 surplus using *every* paper 300
    residue, then discharge the same LC-04 integer gate as the dual suite.
    The two strict range obligations prevent modular wraparound. -/
theorem q28_residue_gate (m d eps decoded : Int)
    (same : ∀ p ∈ fp64_17p, (m + d - eps) % (p : Int) = decoded % (p : Int))
    (range : 2 * (m + d - eps).natAbs < prodList fp64_17p)
    (liftRange : 2 * decoded.natAbs < prodList fp64_17p)
    (pos : 0 < decoded) (error : 0 ≤ eps) :
    m + d > eps ∧ safetyMarginExcess m d eps > 0 := by
  have h := crt_signed_unique_list WeightMargins.bank17_pairwise same range liftRange
  have good := lc04_margin_safety_gate m d eps (by omega) error
  exact ⟨good, lc04_margin_excess_pos m d eps good⟩

/-- One solved row, two keys. A protected activation that factors through
    the paper 588 cancellation identity is dormant, so even a nonlinear
    final projection of the protected input is unchanged. -/
theorem two_key_crystal {D F V : Nat}
    (project : Vec Int D → Vec Int D → Vec Int V)
    (attn : Vec Int D → Vec Int D) (ffn : Vec Int D → Vec Int F)
    (j : Fin F) (v u w x keep gain : Vec Int D) (goal a b p q s : Int)
    (target : ffn x j * dot v (vecSub u w) = goal - (dot x u - dot x w))
    (key : ffn keep j = a * (p * s) + b * (q * s)) (cancel : a * p + b * q = 0) :
    let ed := evalHidden attn ffn (rank1Mat j v) x
    (dot ed u - dot ed w = goal) ∧
      evalEdited project attn ffn (rank1Mat j v) gain keep = evalParent project gain keep := by
  refine ⟨WeightMargins.solved_row attn ffn j v u w x goal target, ?_⟩
  apply rank1_zero_collateral
  change ffn keep j = (0 : Int)
  exact key.trans (Astra.silence a b p q s cancel)

/-- An external breaker emits (frozen OR parent, candidate) per position.
    The Conductor zero-loss guard implies the stronger Loom list guard. -/
theorem no_loss_to_list (xs : List ReplayMeasure.Site) (h : ReplayMeasure.losses xs = 0) :
    indivRetainedList (xs.map Prod.fst) (xs.map Prod.snd) := by
  have safe := ReplayMeasure.survives xs h
  clear h
  induction xs with
  | nil => exact True.intro
  | cons x xs ih =>
    refine ⟨safe x (by simp), ih ?_⟩
    intro y hy
    exact safe y (by simp [hy])

theorem external_retention (xs : List ReplayMeasure.Site)
    (h : ReplayMeasure.losses xs = 0) :
    passCountList (xs.map Prod.fst) ≤ passCountList (xs.map Prod.snd) :=
  indiv_retention_implies_aggregate_ge _ _ (no_loss_to_list xs h)

/-- Match the zero counter in the external program to the per-site
    Conductor measure, then recover the two original Loom guard lists. -/
theorem accepted_queue (xs : List QueuePolicy.Site) (base prior next : Nat)
    (ok : QueuePolicy.accepts xs base prior next) :
    indivRetainedList (xs.map QueuePolicy.protect) (xs.map QueuePolicy.pass) := by
  have zero : ReplayMeasure.losses (xs.map QueuePolicy.bits) = 0 := by
    unfold ReplayMeasure.losses ReplayMeasure.hit
    rw [List.filter_map, List.length_map]
    exact ok.2.1
  simpa only [List.map_map, Function.comp_def, QueuePolicy.bits] using
    no_loss_to_list _ zero

theorem neg_ctrl_passing_aggregate_can_swap :
    passCountList [true,false] = passCountList [false,true] ∧
    ¬ indivRetainedList [true,false] [false,true] := by
  simp [passCountList, indivRetainedList]

theorem neg_ctrl_nonpositive_q28 :
    ¬ ((2 : Int) + (-1) > 1) ∧ ¬ (safetyMarginExcess 2 (-1) 1 > 0) := by decide

theorem neg_ctrl_unsolved_key :
    (1 : Int) * (1 * 3) + 1 * (0 * 3) ≠ 0 := by decide

#print axioms lift_gram
#print axioms welch_for_loom
#print axioms q28_residue_gate
#print axioms two_key_crystal
#print axioms no_loss_to_list
#print axioms external_retention
#print axioms accepted_queue
#print axioms neg_ctrl_passing_aggregate_can_swap
#print axioms neg_ctrl_nonpositive_q28
#print axioms neg_ctrl_unsolved_key
end LoomWeightBridges
