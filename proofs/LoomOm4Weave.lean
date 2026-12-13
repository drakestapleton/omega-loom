/-
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
Copyright 2026 M. Drake Stapleton (Omega Loom)

LoomOm4Weave.lean -- Standalone Lean 4.36.0 formal verification of
Milestone M13 (Dynamic Zero-Drift Principia Weave for arbitrary N,
R_trunc > 0 honest flagging of unencapsulated external Zenodo volumes,
strict 4-axis individual retention, empirical crystallization queue
monotonicity, and OM4C01 receiver non-self-certification).

Model-to-system link:
  Normative OM-4 spec: /home/drakestapleton/omega-mv/spec/omegese-om4.md
  Pure OM-2 engine:    src/loom_om4_weave.om

Audit requirements:
  Zero proof holes, zero compiler-trusted decision procedures, standard core
  axioms only, #print axioms on every theorem, 6 broken-model negative controls
  named neg_ctrl_*.
-/

namespace LoomOm4Weave

/-! ## 1. Dynamic N-Paper Zero-Unwoven Invariant (Zero Hardcoded N) -/

def ACTIVE_STRANDS : Nat := 8

def strandValid (sid : Nat) : Bool :=
  decide (sid < ACTIVE_STRANDS)

def coverageOk (liveTotal verifiedLive : Nat) : Bool :=
  decide (liveTotal > 0 ∧ verifiedLive = liveTotal)

def countUnwoven : List Nat → Nat
  | [] => 0
  | s :: rest => (if strandValid s then 0 else 1) + countUnwoven rest

/-- M13-T1: Any total routing of N live papers into Fin 8 yields 0 unwoven papers for ANY N. -/
theorem dynamic_n_paper_zero_unwoven (N : Nat) (route : Fin N → Fin ACTIVE_STRANDS) :
    ∀ i : Fin N, strandValid (route i).val = true := by
  intro i
  simp [strandValid]

/-- M13-T2: Any list of strand IDs all strictly below 8 has exactly 0 unwoven papers. -/
theorem dynamic_list_zero_unwoven (sids : List Nat)
    (hall : ∀ s, s ∈ sids → s < ACTIVE_STRANDS) :
    countUnwoven sids = 0 := by
  induction sids with
  | nil => rfl
  | cons x xs ih =>
    have hx : x < ACTIVE_STRANDS := hall x (List.mem_cons_self ..)
    have hxs : ∀ s, s ∈ xs → s < ACTIVE_STRANDS :=
      fun s hs => hall s (List.mem_cons_of_mem x hs)
    simp [countUnwoven, strandValid, hx, ih hxs]

/-- M13-T3: For every N > 0, dynamic coverage passes iff verifiedLive = N. -/
theorem dynamic_coverage_iff (N v : Nat) (hpos : N > 0) :
    coverageOk N v = true ↔ v = N := by
  simp [coverageOk, hpos]

/-! ## 2. Honest R_trunc > 0 Flagging for Unencapsulated External Zenodo Volumes -/

structure PaperRecord where
  hasCapsule : Bool
  rtrunc     : Nat
  deriving DecidableEq, Repr

def paperUncertaintyHonest (p : PaperRecord) : Bool :=
  if p.hasCapsule then decide (p.rtrunc = 0) else decide (p.rtrunc ≥ 1)

def ymVolumeExternal : PaperRecord := ⟨false, 1⟩
def encapsulatedPaper : PaperRecord := ⟨true, 0⟩

/-- M13-T4: Unencapsulated external Zenodo volumes must carry R_trunc >= 1 and differ from encapsulated papers. -/
theorem unencapsulated_rtrunc_honest_and_separated :
    paperUncertaintyHonest ymVolumeExternal = true ∧
    paperUncertaintyHonest encapsulatedPaper = true ∧
    ymVolumeExternal.rtrunc ≥ 1 ∧
    ymVolumeExternal.rtrunc ≠ encapsulatedPaper.rtrunc := by
  decide

/-- M13-T5: Under the honesty invariant, any paper with hasCapsule = false strictly has rtrunc >= 1. -/
theorem unencapsulated_implies_rtrunc_pos (p : PaperRecord)
    (hh : paperUncertaintyHonest p = true) (hno : p.hasCapsule = false) :
    p.rtrunc ≥ 1 := by
  simp [paperUncertaintyHonest, hno] at hh
  exact hh

/-! ## 3. Strict 4-Axis Individual Retention vs Aggregate Pass Count -/

def indivRetained (k : Nat) (parent cand : Fin k → Bool) : Prop :=
  ∀ i : Fin k, parent i = true → cand i = true

def passCountList : List Bool → Nat
  | [] => 0
  | true :: xs => 1 + passCountList xs
  | false :: xs => passCountList xs

def indivRetainedList : List Bool → List Bool → Prop
  | [], [] => True
  | p :: ps, c :: cs => (p = true → c = true) ∧ indivRetainedList ps cs
  | _, _ => False

/-- M13-T6: Strict individual retention implies aggregate non-regression across any task list. -/
theorem indiv_retention_implies_aggregate_ge :
    ∀ (ps cs : List Bool), indivRetainedList ps cs → passCountList ps ≤ passCountList cs
  | [], [], _ => Nat.le_refl 0
  | p :: ps, c :: cs, ⟨hhead, htail⟩ => by
    have ih := indiv_retention_implies_aggregate_ge ps cs htail
    cases p <;> cases c <;> simp [passCountList] at hhead ⊢ <;> omega
  | [], _ :: _, h => by cases h
  | _ :: _, [], h => by cases h

/-- M13-T7: Bitwise strict individual retention guard matching src/loom_om4_weave.om. -/
def bitIndivOk (parentBits candBits : UInt64) : Bool :=
  decide ((parentBits &&& (~~~ candBits)) = 0)

theorem bit_indiv_reflexive (m : UInt64) : bitIndivOk m m = true := by
  simp [bitIndivOk]

/-! ## 4. Empirical Crystallization Queue Monotonicity (Micro-Nat CE Deltas) -/

structure EvalItem where
  pillarId   : Nat
  modeId     : Nat
  deltaMicro : Int
  deriving DecidableEq, Repr

def isRegressing (item : EvalItem) : Bool :=
  decide (item.deltaMicro > 0)

def crystallizationQueue (items : List EvalItem) : List EvalItem :=
  items.filter isRegressing

/-- M13-T8: Crystallization queue membership is exact (iff item is in input and delta > 0). -/
theorem queue_mem_iff (items : List EvalItem) (x : EvalItem) :
    x ∈ crystallizationQueue items ↔ x ∈ items ∧ x.deltaMicro > 0 := by
  simp [crystallizationQueue, isRegressing]

/-- M13-T9: Crystallization queue is strictly monotone under list inclusion. -/
theorem queue_monotone (xs ys : List EvalItem)
    (hsub : ∀ x, x ∈ xs → x ∈ ys) :
    ∀ x, x ∈ crystallizationQueue xs → x ∈ crystallizationQueue ys := by
  intro x hx
  rw [queue_mem_iff] at hx ⊢
  exact ⟨hsub x hx.1, hx.2⟩

def m12PhysicsCouncil7 : EvalItem := ⟨1, 1, 26980⟩
def m12MathPrimary     : EvalItem := ⟨2, 0, 3199⟩
def m12PhysicsPrimary  : EvalItem := ⟨1, 0, -11638⟩
def m12ZeroIdPrimary   : EvalItem := ⟨8, 0, 0⟩

/-- M13-T10: Live M12 empirical deltas queue both 01_physics_ym council7 (+26980) and 02_math_nt primary (+3199). -/
theorem m12_regressions_queued_cleanly :
    crystallizationQueue [m12PhysicsPrimary, m12PhysicsCouncil7, m12MathPrimary, m12ZeroIdPrimary] =
      [m12PhysicsCouncil7, m12MathPrimary] := by
  decide

/-! ## 5. OM4C01 Receiver Non-Self-Certification & Policy Soundness -/

structure Om4CapHeader where
  version          : Nat
  objectMask       : Nat
  fieldMask        : Nat
  evidenceTier     : Nat
  claimTier        : Nat
  receiverVerified : Nat
  testedDomainHi   : Nat
  claimedDomainHi  : Nat
  proofNonZero     : Bool
  indivOk          : Bool
  deriving DecidableEq, Repr

def receiverAccepts (h : Om4CapHeader) : Nat :=
  if h.version ≠ 1 then 61
  else if h.objectMask ≠ 1023 ∨ h.fieldMask ≠ 16383 then 72
  else if h.evidenceTier = 0 ∨ h.proofNonZero = false then 61
  else if h.claimTier > h.evidenceTier then 73
  else if h.receiverVerified = 128 then 76
  else if h.receiverVerified ≠ 1 then 61
  else if h.claimedDomainHi > h.testedDomainHi then 74
  else if h.indivOk = false then 73
  else 0

/-- M13-T11: Any accepted OM4C01 capsule has independent receiverVerified = 1 (never 0x80), claim <= evidence, domain <= tested. -/
theorem receiver_accepts_implies_safety (h : Om4CapHeader)
    (hacc : receiverAccepts h = 0) :
    h.receiverVerified = 1 ∧
    h.receiverVerified ≠ 128 ∧
    h.claimTier ≤ h.evidenceTier ∧
    h.claimedDomainHi ≤ h.testedDomainHi ∧
    h.proofNonZero = true ∧
    h.indivOk = true := by
  unfold receiverAccepts at hacc
  split at hacc
  · omega
  · split at hacc
    · omega
    · split at hacc
      · omega
      · split at hacc
        · omega
        · split at hacc
          · omega
          · split at hacc
            · omega
            · split at hacc
              · omega
              · split at hacc
                · omega
                · rename_i _ _ h3 h4 h5 h6 h7 h8
                  have hpnz : h.proofNonZero = true := by
                    cases hb : h.proofNonZero
                    · exact False.elim (h3 (Or.inr hb))
                    · rfl
                  have hind : h.indivOk = true := by
                    cases hb : h.indivOk
                    · exact False.elim (h8 hb)
                    · rfl
                  refine ⟨?_, h5, ?_, ?_, hpnz, hind⟩ <;> omega

/-! ## 6. Broken-Model Negative Controls (6 Mandatory Controls) -/

/-- NC-1: Dropping even 1 live paper (N - 1 < N) fails dynamic coverage for any N > 0. -/
theorem neg_ctrl_dropped_live_paper_rejected (N : Nat) (hpos : N > 0) :
    coverageOk N (N - 1) = false := by
  simp only [coverageOk, decide_eq_false_iff_not]
  omega

/-- NC-2: Masking an unencapsulated external Zenodo paper as R_trunc = 0 fails honesty. -/
theorem neg_ctrl_masked_unencapsulated_rtrunc_rejected :
    paperUncertaintyHonest ⟨false, 0⟩ = false := by
  decide

/-- NC-3: Aggregate pass-count equality (1 == 1) hides individual regression (PASS,FAIL)->(FAIL,PASS). -/
theorem neg_ctrl_aggregate_hides_individual_regress :
    passCountList [true, false] = passCountList [false, true] ∧
    ¬ indivRetainedList [true, false] [false, true] ∧
    bitIndivOk 1 2 = false := by
  refine ⟨by decide, ?_, by decide⟩
  intro h
  have h0 := h.1 rfl
  cases h0

/-- NC-4: A broken queue that ignores positive deltas misses live M12 regressions. -/
def brokenAlwaysEmptyQueue (_items : List EvalItem) : List EvalItem := []

theorem neg_ctrl_queue_dropping_positive_delta_unsound :
    ¬ (∀ items x, x ∈ items → x.deltaMicro > 0 → x ∈ brokenAlwaysEmptyQueue items) := by
  intro h
  have h1 := h [m12MathPrimary] m12MathPrimary (List.mem_cons_self ..) (by decide)
  cases h1

/-- NC-5: Proposer self-certification (receiverVerified = 0x80 = 128) is refused with rc=76. -/
theorem neg_ctrl_self_certified_om4c01_refused :
    receiverAccepts ⟨1, 1023, 16383, 1, 1, 128, 1000000, 1000000, true, true⟩ = 76 := by
  decide

/-- NC-6: Epistemic promotion (claimTier = 2 on empirical evidenceTier = 1) is refused with rc=73. -/
theorem neg_ctrl_empirical_formal_promotion_refused :
    receiverAccepts ⟨1, 1023, 16383, 1, 2, 1, 1000000, 1000000, true, true⟩ = 73 := by
  decide

end LoomOm4Weave

#print axioms LoomOm4Weave.dynamic_n_paper_zero_unwoven
#print axioms LoomOm4Weave.dynamic_list_zero_unwoven
#print axioms LoomOm4Weave.dynamic_coverage_iff
#print axioms LoomOm4Weave.unencapsulated_rtrunc_honest_and_separated
#print axioms LoomOm4Weave.unencapsulated_implies_rtrunc_pos
#print axioms LoomOm4Weave.indiv_retention_implies_aggregate_ge
#print axioms LoomOm4Weave.bit_indiv_reflexive
#print axioms LoomOm4Weave.queue_mem_iff
#print axioms LoomOm4Weave.queue_monotone
#print axioms LoomOm4Weave.m12_regressions_queued_cleanly
#print axioms LoomOm4Weave.receiver_accepts_implies_safety
#print axioms LoomOm4Weave.neg_ctrl_dropped_live_paper_rejected
#print axioms LoomOm4Weave.neg_ctrl_masked_unencapsulated_rtrunc_rejected
#print axioms LoomOm4Weave.neg_ctrl_aggregate_hides_individual_regress
#print axioms LoomOm4Weave.neg_ctrl_queue_dropping_positive_delta_unsound
#print axioms LoomOm4Weave.neg_ctrl_self_certified_om4c01_refused
#print axioms LoomOm4Weave.neg_ctrl_empirical_formal_promotion_refused
