/-
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
Copyright 2026 M. Drake Stapleton (Omega Loom)

LoomWitnessV13.lean -- Standalone Lean 4.36.0 formal verification of
omega-loom Milestone W2 (OM-3 4-Channel Witness v1.3, 8-Bit ObserverMask,
Cell = (W_causal, Gamma_gauge, H_morphism) Coordinate vs Causal Separation,
Outward-Rounded Interval Non-Associativity, and ADAPTER_LOOM_V1 / ADAPTER_CORTEX_V1
Exit-Code Soundness).

Model-to-system link:
  Normative wire spec: /home/drakestapleton/omega-mv/spec/OMWN01_WITNESS.md
  Pure OM-2 engine:    src/loom_witness_v13.om

Audit requirements:
  Zero proof holes, zero compiler-trusted decision procedures, standard core axioms only,
  #print axioms on every theorem, 6 broken-model negative controls named neg_ctrl_*.
-/

namespace LoomWitnessV13

/-! ## 1. Four-Channel Witness Accounting W4 = (P, N, R_alg, R_trunc) -/

structure W4 where
  p      : Nat
  n      : Nat
  ralg   : Nat
  rtrunc : Nat
  deriving DecidableEq, Repr

def W4.zero : W4 := ⟨0, 0, 0, 0⟩
def W4.live (w : W4) : Nat := w.p + w.n
def W4.exactMass (w : W4) : Nat := w.p + w.n + w.ralg
def W4.total (w : W4) : Nat := w.p + w.n + w.ralg + w.rtrunc
def W4.net (w : W4) : Int := (w.p : Int) - (w.n : Int)
def W4.tension (w : W4) : Nat := min w.p w.n

def W4.add (a b : W4) : W4 :=
  ⟨a.p + b.p, a.n + b.n, a.ralg + b.ralg, a.rtrunc + b.rtrunc⟩

inductive Orient where
  | pos
  | neg
  | zero
  deriving DecidableEq, Repr

def W4.mul (sig : Orient) (a b : W4) : W4 :=
  let e1 := a.exactMass
  let e2 := b.exactMass
  let l1 := a.live
  let l2 := b.live
  let rt := e1 * b.rtrunc + e2 * a.rtrunc + a.rtrunc * b.rtrunc
  match sig with
  | .pos  => ⟨a.p * b.p + a.n * b.n, a.p * b.n + a.n * b.p, e1 * e2 - l1 * l2, rt⟩
  | .neg  => ⟨a.p * b.n + a.n * b.p, a.p * b.p + a.n * b.n, e1 * e2 - l1 * l2, rt⟩
  | .zero => ⟨0, 0, e1 * e2, rt⟩

/-- Packed 32-bit (9/9/11/3) witness bounds matching OMWN01 Section 5 and W1. -/
def W4.fitsPacked32 (w : W4) : Bool :=
  decide (w.p ≤ 511 ∧ w.n ≤ 511 ∧ w.ralg ≤ 2047 ∧ w.rtrunc = 0)

theorem w4_add_comm (a b : W4) : W4.add a b = W4.add b a := by
  cases a; cases b
  simp only [W4.add, Nat.add_comm]

theorem w4_add_assoc (a b c : W4) :
    W4.add (W4.add a b) c = W4.add a (W4.add b c) := by
  cases a; cases b; cases c
  simp only [W4.add, Nat.add_assoc]

theorem w4_add_total (a b : W4) : (W4.add a b).total = a.total + b.total := by
  simp only [W4.add, W4.total]
  omega

theorem w4_add_net (a b : W4) : (W4.add a b).net = a.net + b.net := by
  simp only [W4.add, W4.net]
  omega

private theorem live_mul_le_exact_mul (a b : W4) :
    a.live * b.live ≤ a.exactMass * b.exactMass := by
  have h1 : a.live ≤ a.exactMass := by simp only [W4.live, W4.exactMass]; omega
  have h2 : b.live ≤ b.exactMass := by simp only [W4.live, W4.exactMass]; omega
  exact Nat.mul_le_mul h1 h2

private theorem live_prod_expand (p1 n1 p2 n2 : Nat) :
    (p1 * p2 + n1 * n2) + (p1 * n2 + n1 * p2) = (p1 + n1) * (p2 + n2) := by
  rw [Nat.add_mul, Nat.mul_add, Nat.mul_add]
  omega

private theorem total_prod_expand (e1 r1 e2 r2 : Nat) :
    e1 * e2 + (e1 * r2 + e2 * r1 + r1 * r2) = (e1 + r1) * (e2 + r2) := by
  rw [Nat.add_mul, Nat.mul_add, Nat.mul_add, Nat.mul_comm r1 e2]
  omega

theorem w4_mul_total (sig : Orient) (a b : W4) :
    (W4.mul sig a b).total = a.total * b.total := by
  have hle := live_mul_le_exact_mul a b
  have ha : a.total = a.exactMass + a.rtrunc := by simp only [W4.total, W4.exactMass]
  have hb : b.total = b.exactMass + b.rtrunc := by simp only [W4.total, W4.exactMass]
  rw [ha, hb, ← total_prod_expand]
  cases sig <;> simp only [W4.mul, W4.total]
  · have h1 := live_prod_expand a.p a.n b.p b.n
    have h2 : a.live * b.live = (a.p + a.n) * (b.p + b.n) := rfl
    omega
  · have h1 := live_prod_expand a.p a.n b.p b.n
    have h2 : a.live * b.live = (a.p + a.n) * (b.p + b.n) := rfl
    omega
  · omega

theorem w4_three_channel_compat (sig : Orient) (a b : W4)
    (ha : a.rtrunc = 0) (hb : b.rtrunc = 0) :
    (W4.mul sig a b).rtrunc = 0 ∧ (W4.add a b).rtrunc = 0 := by
  constructor
  · cases sig <;> simp [W4.mul, ha, hb]
  · simp [W4.add, ha, hb]

theorem w4_uncertainty_product_enclosure
    (a b : W4) (x1 x2 : Int)
    (h1 : Int.natAbs (x1 - a.net) ≤ a.rtrunc)
    (h2 : Int.natAbs (x2 - b.net) ≤ b.rtrunc) :
    Int.natAbs (x1 * x2 - a.net * b.net) ≤ (W4.mul .pos a b).rtrunc := by
  have hd1 : Int.natAbs a.net ≤ a.exactMass := by
    simp only [W4.net, W4.exactMass]; omega
  have hd2 : Int.natAbs b.net ≤ b.exactMass := by
    simp only [W4.net, W4.exactMass]; omega
  have hdecomp :
      x1 * x2 - a.net * b.net =
      a.net * (x2 - b.net) + b.net * (x1 - a.net) + (x1 - a.net) * (x2 - b.net) := by
    have t1 : (x1 - a.net) * (x2 - b.net) = x1 * x2 - x1 * b.net - a.net * x2 + a.net * b.net := by
      rw [Int.sub_mul, Int.mul_sub, Int.mul_sub]; omega
    have t2 : a.net * (x2 - b.net) = a.net * x2 - a.net * b.net := Int.mul_sub _ _ _
    have t3 : b.net * (x1 - a.net) = b.net * x1 - b.net * a.net := Int.mul_sub _ _ _
    have hc1 : b.net * x1 = x1 * b.net := Int.mul_comm _ _
    have hc2 : b.net * a.net = a.net * b.net := Int.mul_comm _ _
    omega
  rw [hdecomp]
  have tri1 := Int.natAbs_add_le
    (a.net * (x2 - b.net) + b.net * (x1 - a.net)) ((x1 - a.net) * (x2 - b.net))
  have tri2 := Int.natAbs_add_le (a.net * (x2 - b.net)) (b.net * (x1 - a.net))
  rw [Int.natAbs_mul] at tri1
  rw [Int.natAbs_mul, Int.natAbs_mul] at tri2
  have m1 : Int.natAbs a.net * Int.natAbs (x2 - b.net) ≤ a.exactMass * b.rtrunc :=
    Nat.mul_le_mul hd1 h2
  have m2 : Int.natAbs b.net * Int.natAbs (x1 - a.net) ≤ b.exactMass * a.rtrunc :=
    Nat.mul_le_mul hd2 h1
  have m3 : Int.natAbs (x1 - a.net) * Int.natAbs (x2 - b.net) ≤ a.rtrunc * b.rtrunc :=
    Nat.mul_le_mul h1 h2
  simp only [W4.mul]
  omega

/-! ## 2. 8-Bit ObserverMask (0:NET .. 7:BOUNDS) & Non-Bypassable Safety -/

structure ObserverMask where
  obsNet         : Bool
  obsLive        : Bool
  obsTotal       : Bool
  obsTension     : Bool
  obsRejection   : Bool
  obsUncertainty : Bool
  obsHistory     : Bool
  obsBounds      : Bool
  deriving DecidableEq, Repr

def ObserverMask.sub (m1 m2 : ObserverMask) : Prop :=
  (m1.obsNet = true → m2.obsNet = true) ∧
  (m1.obsLive = true → m2.obsLive = true) ∧
  (m1.obsTotal = true → m2.obsTotal = true) ∧
  (m1.obsTension = true → m2.obsTension = true) ∧
  (m1.obsRejection = true → m2.obsRejection = true) ∧
  (m1.obsUncertainty = true → m2.obsUncertainty = true) ∧
  (m1.obsHistory = true → m2.obsHistory = true) ∧
  (m1.obsBounds = true → m2.obsBounds = true)

def obsEq (m : ObserverMask) (a b : W4) : Prop :=
  (m.obsNet = true → a.net = b.net) ∧
  (m.obsLive = true → a.live = b.live) ∧
  (m.obsTotal = true → a.total = b.total) ∧
  (m.obsTension = true → a.tension = b.tension) ∧
  (m.obsRejection = true → a.ralg = b.ralg) ∧
  (m.obsUncertainty = true → a.rtrunc = b.rtrunc) ∧
  (m.obsBounds = true →
    a.net - (a.rtrunc : Int) = b.net - (b.rtrunc : Int) ∧
    a.net + (a.rtrunc : Int) = b.net + (b.rtrunc : Int))

def maskV12 : ObserverMask := ⟨true, true, true, true, false, false, false, false⟩
def maskV13Sign : ObserverMask := ⟨true, true, true, true, true, true, false, true⟩
def maskFull : ObserverMask := ⟨true, true, true, true, true, true, true, true⟩

def witnessA : W4 := ⟨1, 0, 2, 0⟩
def witnessB : W4 := ⟨1, 0, 0, 2⟩

def safePack32 (_m : ObserverMask) (w : W4) : Bool := w.fitsPacked32

theorem observer_mask_monotone (m1 m2 : ObserverMask) (a b : W4)
    (hsub : ObserverMask.sub m1 m2) (heq : obsEq m2 a b) :
    obsEq m1 a b := by
  rcases hsub with ⟨s0, s1, s2, s3, s4, s5, _, s7⟩
  rcases heq with ⟨e0, e1, e2, e3, e4, e5, e7⟩
  exact ⟨fun h => e0 (s0 h), fun h => e1 (s1 h), fun h => e2 (s2 h),
         fun h => e3 (s3 h), fun h => e4 (s4 h), fun h => e5 (s5 h),
         fun h => e7 (s7 h)⟩

theorem observer_v13_separates_A_B :
    obsEq maskV12 witnessA witnessB ∧ ¬ obsEq maskV13Sign witnessA witnessB := by
  constructor
  · simp [obsEq, maskV12, witnessA, witnessB, W4.net, W4.live, W4.total, W4.tension]
  · intro h
    have hrej := h.2.2.2.2.1 rfl
    simp [witnessA, witnessB] at hrej

theorem observer_safety_non_bypassable (m : ObserverMask) (w : W4)
    (hov : w.p > 511 ∨ w.n > 511 ∨ w.ralg > 2047 ∨ w.rtrunc > 0) :
    safePack32 m w = false := by
  simp only [safePack32, W4.fitsPacked32, decide_eq_false_iff_not]
  omega

/-! ## 3. Outward-Rounded Interval Soundness & Non-Associativity -/

structure Interval10 where
  lo : Nat
  hi : Nat
  deriving DecidableEq, Repr

def mulT10 (x y : Interval10) : Interval10 :=
  ⟨(x.lo * y.lo) / 10, (x.hi * y.hi + 9) / 10⟩

structure LawDescriptor where
  assocMath           : Bool
  assocRep            : Bool
  comm                : Bool
  dist                : Bool
  enclosurePreserving : Bool
  deriving DecidableEq, Repr

def omwdInterval : LawDescriptor := ⟨true, false, true, false, true⟩

theorem outward_interval_enclosure
    (a b : Interval10) (x y : Nat)
    (hxlo : a.lo ≤ x) (hxhi : x ≤ a.hi)
    (hylo : b.lo ≤ y) (hyhi : y ≤ b.hi) :
    (mulT10 a b).lo * 10 ≤ x * y ∧ x * y ≤ (mulT10 a b).hi * 10 := by
  simp only [mulT10]
  have hlo : a.lo * b.lo ≤ x * y := Nat.mul_le_mul hxlo hylo
  have hhi : x * y ≤ a.hi * b.hi := Nat.mul_le_mul hxhi hyhi
  constructor
  · have hdiv : (a.lo * b.lo) / 10 * 10 ≤ a.lo * b.lo := by omega
    omega
  · have hceil : a.hi * b.hi ≤ (a.hi * b.hi + 9) / 10 * 10 := by omega
    omega

theorem outward_interval_law_separation :
    omwdInterval.assocMath = true ∧
    omwdInterval.assocRep = false ∧
    omwdInterval.enclosurePreserving = true ∧
    mulT10 (mulT10 ⟨5, 5⟩ ⟨5, 5⟩) ⟨20, 20⟩ = ⟨4, 6⟩ ∧
    mulT10 ⟨5, 5⟩ (mulT10 ⟨5, 5⟩ ⟨20, 20⟩) = ⟨5, 5⟩ := by
  decide

/-! ## 4. Cell = (W_causal, Gamma_gauge, H_morphism) Gauge Separation -/

inductive GaugeFrame where
  | hiddenBasis
  | centeredLogit
  | fisherBasis
  deriving DecidableEq, Repr

structure Cell where
  wCausal   : W4
  gamma     : GaugeFrame
  wCoord    : W4
  hMorphism : Nat
  deriving DecidableEq, Repr

def cellHidden : Cell := ⟨⟨7, 3, 2, 0⟩, .hiddenBasis, ⟨6, 2, 0, 0⟩, 101⟩
def cellCentered : Cell := ⟨⟨7, 3, 2, 0⟩, .centeredLogit, ⟨4, 0, 0, 0⟩, 202⟩
def cellFisher : Cell := ⟨⟨7, 3, 2, 0⟩, .fisherBasis, ⟨5, 1, 0, 0⟩, 303⟩

theorem cell_causal_gauge_invariant :
    cellHidden.wCausal = cellCentered.wCausal ∧
    cellCentered.wCausal = cellFisher.wCausal ∧
    cellHidden.wCoord.net = cellCentered.wCoord.net ∧
    cellCentered.wCoord.net = cellFisher.wCoord.net ∧
    cellHidden.wCoord.tension ≠ cellCentered.wCoord.tension ∧
    cellCentered.wCoord.tension ≠ cellFisher.wCoord.tension ∧
    cellHidden.wCausal.tension ≠ cellCentered.wCoord.tension := by
  decide

/-! ## 5. Versioned Exit-Code Adapter Soundness (Loom-66 vs Cortex-75 vs Native-75) -/

inductive CanonError where
  | ok
  | io
  | tamper
  | overflow
  | observer
  | rnsBound
  | reassoc
  deriving DecidableEq, Repr

inductive Adapter where
  | om3Native
  | cortexV1
  | loomV1
  deriving DecidableEq, Repr

def mapExitCode (ad : Adapter) (e : CanonError) : Nat :=
  match ad, e with
  | _, .ok       => 0
  | _, .io       => 11
  | _, .tamper   => 61
  | .loomV1, .overflow => 66
  | _, .overflow => 75
  | _, .observer => 76
  | _, .rnsBound => 77
  | _, .reassoc  => 78

theorem adapter_loom_cortex_soundness :
    mapExitCode .loomV1    .overflow = 66 ∧
    mapExitCode .cortexV1  .overflow = 75 ∧
    mapExitCode .om3Native .overflow = 75 ∧
    mapExitCode .loomV1    .observer = 76 ∧
    mapExitCode .loomV1    .rnsBound = 77 ∧
    mapExitCode .loomV1    .reassoc  = 78 ∧
    mapExitCode .loomV1    .tamper   = 61 := by
  decide

theorem adapter_injective (ad : Adapter) (e1 e2 : CanonError)
    (h : mapExitCode ad e1 = mapExitCode ad e2) : e1 = e2 := by
  cases ad <;> cases e1 <;> cases e2 <;> simp [mapExitCode] at h ⊢

theorem adapter_error_nonzero (ad : Adapter) (e : CanonError) (hne : e ≠ .ok) :
    mapExitCode ad e ≠ 0 := by
  cases ad <;> cases e <;> simp [mapExitCode] at hne ⊢

/-! ## 6. Broken-Model Negative Controls (6 Mandatory Controls) -/

/-- NC-1: Broken 3-channel accounting that drops rtrunc fails W4 total conservation. -/
def brokenTotal3Ch (w : W4) : Nat := w.p + w.n + w.ralg

theorem neg_ctrl_w4_total_drop_rtrunc :
    ¬ (∀ w : W4, brokenTotal3Ch w = w.total) := by
  intro h
  have h1 := h ⟨1, 0, 0, 2⟩
  simp [brokenTotal3Ch, W4.total] at h1

/-- NC-2: v1.2 mask (0x0f) conflates A=(1,0,2,0) and B=(1,0,0,2) with opposite sign bounds. -/
theorem neg_ctrl_observer_sign_conflation :
    ¬ (∀ x y : W4, obsEq maskV12 x y →
      (x.net - (x.rtrunc : Int) > 0 ↔ y.net - (y.rtrunc : Int) > 0)) := by
  intro h
  have heq : obsEq maskV12 witnessA witnessB := observer_v13_separates_A_B.1
  have hiff := h witnessA witnessB heq
  have ha : witnessA.net - (witnessA.rtrunc : Int) > 0 := by decide
  have hb : ¬ (witnessB.net - (witnessB.rtrunc : Int) > 0) := by decide
  exact hb (hiff.mp ha)

/-- NC-3: Outward-rounded interval multiplication is strictly non-associative. -/
theorem neg_ctrl_interval_assoc_refuted :
    ¬ (∀ x y z : Interval10, mulT10 (mulT10 x y) z = mulT10 x (mulT10 y z)) := by
  intro h
  have h1 := h ⟨5, 5⟩ ⟨5, 5⟩ ⟨20, 20⟩
  have hneq : mulT10 (mulT10 ⟨5, 5⟩ ⟨5, 5⟩) ⟨20, 20⟩ ≠
              mulT10 ⟨5, 5⟩ (mulT10 ⟨5, 5⟩ ⟨20, 20⟩) := by decide
  exact hneq h1

/-- NC-4: Broken adapter colliding Loom overflow (66) and observer onto 66 breaks injectivity. -/
def brokenLoomAdapter (e : CanonError) : Nat :=
  match e with
  | .ok       => 0
  | .io       => 11
  | .tamper   => 61
  | .overflow => 66
  | .observer => 66
  | .rnsBound => 77
  | .reassoc  => 78

theorem neg_ctrl_adapter_loom_cortex_collision :
    ¬ (∀ e1 e2 : CanonError, brokenLoomAdapter e1 = brokenLoomAdapter e2 → e1 = e2) := by
  intro h
  have h1 := h .overflow .observer rfl
  cases h1

/-- NC-5: Equating coordinate-basis tension with causal tension fails across gauge frames. -/
theorem neg_ctrl_gauge_cancellation_conflation :
    ¬ (∀ c1 c2 : Cell, c1.wCausal = c2.wCausal → c1.wCoord.tension = c2.wCoord.tension) := by
  intro h
  have h1 := h cellHidden cellCentered rfl
  simp [cellHidden, cellCentered, W4.tension] at h1

/-- NC-6: Mask-gated overflow check allows silent 32-bit overflow when obsBounds is false. -/
def brokenMaskGatedPack32 (m : ObserverMask) (w : W4) : Bool :=
  if m.obsBounds then w.fitsPacked32 else true

theorem neg_ctrl_overflow_mask_bypass :
    ¬ (∀ (m : ObserverMask) (w : W4),
      (w.p > 511 ∨ w.n > 511 ∨ w.ralg > 2047 ∨ w.rtrunc > 0) →
      brokenMaskGatedPack32 m w = false) := by
  intro h
  have h1 := h maskV12 ⟨512, 0, 0, 0⟩ (by decide)
  simp [brokenMaskGatedPack32, maskV12] at h1

end LoomWitnessV13

#print axioms LoomWitnessV13.w4_add_comm
#print axioms LoomWitnessV13.w4_add_assoc
#print axioms LoomWitnessV13.w4_add_total
#print axioms LoomWitnessV13.w4_add_net
#print axioms LoomWitnessV13.w4_mul_total
#print axioms LoomWitnessV13.w4_three_channel_compat
#print axioms LoomWitnessV13.w4_uncertainty_product_enclosure
#print axioms LoomWitnessV13.observer_mask_monotone
#print axioms LoomWitnessV13.observer_v13_separates_A_B
#print axioms LoomWitnessV13.observer_safety_non_bypassable
#print axioms LoomWitnessV13.outward_interval_enclosure
#print axioms LoomWitnessV13.outward_interval_law_separation
#print axioms LoomWitnessV13.cell_causal_gauge_invariant
#print axioms LoomWitnessV13.adapter_loom_cortex_soundness
#print axioms LoomWitnessV13.adapter_injective
#print axioms LoomWitnessV13.adapter_error_nonzero
#print axioms LoomWitnessV13.neg_ctrl_w4_total_drop_rtrunc
#print axioms LoomWitnessV13.neg_ctrl_observer_sign_conflation
#print axioms LoomWitnessV13.neg_ctrl_interval_assoc_refuted
#print axioms LoomWitnessV13.neg_ctrl_adapter_loom_cortex_collision
#print axioms LoomWitnessV13.neg_ctrl_gauge_cancellation_conflation
#print axioms LoomWitnessV13.neg_ctrl_overflow_mask_bypass
