/-
  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
  Copyright 2026 M. Drake Stapleton (omega-loom)

  proofs/LoomWitness.lean
  Standalone Lean 4.36.0 proofs covering ALL LoomWitness obligations
  from receipts/M0_EVIDENTIA_AUDIT.tsv (LW-01 through LW-06), distinguishing
  witness refutation, finite-domain minimal distinguishing witness existence,
  full general-dimension Farkas soundness & constructive Fourier-Motzkin
  completeness, Z_4 gauge holonomy invariance, 5-grade Evidentia diamond
  lattice GLB algebra + 6-state non-promotion, projection pressure stability,
  and Mandatory Broken Variant #11 negative controls.

  Classification summary (honest M0 audit, zero weakening):
  - LW-01, LW-03: EVIDENTIA_SUPPORTED_DUAL (also dual-verified in LoomEvidentiaDual.lean)
  - LW-02, LW-04, LW-05, LW-06: LEAN_ONLY_EVIDENTIA_UNSUPPORTED

  Model-to-system link:
  Models spec/composition.md (Section 7), spec/epistemic-contract.md (Sections 2-3),
  omega-evidentia/specs/EPISTEMIC_LATTICE_SPEC.md, and src/loom_witness.om.
  Complete kernel-checked proofs (no incomplete placeholders, no compiler-trusted tactics, zero Mathlib, 100% #print axioms audited).
-/

namespace LoomWitness

-- =====================================================================
-- 1. Core Exact Rat Finite-Sum Helpers
-- =====================================================================

def sumR : Nat -> (Nat -> Rat) -> Rat
  | 0, _ => 0
  | n + 1, f => sumR n f + f n

def dotR (n : Nat) (a b : Nat -> Rat) : Rat :=
  sumR n (fun i => a i * b i)

def sqNormR (n : Nat) (a : Nat -> Rat) : Rat :=
  sumR n (fun i => a i * a i)

theorem sumR_add (n : Nat) (f g : Nat -> Rat) :
    sumR n (fun i => f i + g i) = sumR n f + sumR n g := by
  induction n with
  | zero => simp [sumR]; grind
  | succ k ih => simp only [sumR]; rw [ih]; grind

theorem sumR_scale_left (n : Nat) (c : Rat) (f : Nat -> Rat) :
    sumR n (fun i => c * f i) = c * sumR n f := by
  induction n with
  | zero => simp [sumR]
  | succ k ih => simp only [sumR]; rw [ih]; grind

theorem sumR_scale_right (n : Nat) (f : Nat -> Rat) (c : Rat) :
    sumR n (fun i => f i * c) = sumR n f * c := by
  induction n with
  | zero => simp [sumR]
  | succ k ih => simp only [sumR]; rw [ih]; grind

theorem sumR_swap (m n : Nat) (f : Nat -> Nat -> Rat) :
    sumR m (fun i => sumR n (fun j => f i j)) =
    sumR n (fun j => sumR m (fun i => f i j)) := by
  induction m with
  | zero =>
    induction n with
    | zero => rfl
    | succ k ihk =>
      simp only [sumR] at ihk ⊢
      rw [← ihk]
      grind
  | succ m ihm =>
    simp only [sumR]
    rw [ihm, ← sumR_add]

theorem sumR_congr (n : Nat) (f g : Nat -> Rat) (h : ∀ i, i < n -> f i = g i) :
    sumR n f = sumR n g := by
  induction n with
  | zero => rfl
  | succ k ih =>
    simp only [sumR]
    rw [ih (fun i hi => h i (Nat.lt_succ_of_lt hi)), h k (Nat.lt_succ_self k)]

theorem sumR_le (n : Nat) (f g : Nat -> Rat) (h : ∀ i, i < n -> f i ≤ g i) :
    sumR n f ≤ sumR n g := by
  induction n with
  | zero => simp [sumR]
  | succ k ih =>
    simp only [sumR]
    have h1 := ih (fun i hi => h i (Nat.lt_succ_of_lt hi))
    have h2 := h k (Nat.lt_succ_self k)
    grind

theorem sumR_nonneg (n : Nat) (f : Nat -> Rat) (h : ∀ i, i < n -> 0 ≤ f i) :
    0 ≤ sumR n f := by
  induction n with
  | zero => simp [sumR]
  | succ k ih =>
    simp only [sumR]
    have h1 := ih (fun i hi => h i (Nat.lt_succ_of_lt hi))
    have h2 := h k (Nat.lt_succ_self k)
    grind

theorem sumR_nonpos (n : Nat) (f : Nat -> Rat) (h : ∀ i, i < n -> f i ≤ 0) :
    sumR n f ≤ 0 := by
  induction n with
  | zero => simp [sumR]
  | succ k ih =>
    simp only [sumR]
    have h1 := ih (fun i hi => h i (Nat.lt_succ_of_lt hi))
    have h2 := h k (Nat.lt_succ_self k)
    grind

theorem sumR_zero (n : Nat) (f : Nat -> Rat) (h : ∀ i, i < n -> f i = 0) :
    sumR n f = 0 := by
  induction n with
  | zero => rfl
  | succ k ih =>
    simp only [sumR]
    rw [ih (fun i hi => h i (Nat.lt_succ_of_lt hi)), h k (Nat.lt_succ_self k)]
    grind

theorem sumR_basis (m r : Nat) (hr : r < m) (f : Nat -> Rat) :
    sumR m (fun i => (if i = r then (1 : Rat) else 0) * f i) = f r := by
  induction m with
  | zero => omega
  | succ k ih =>
    simp only [sumR]
    by_cases heq : k = r
    · subst heq
      have hRest : sumR k (fun i => (if i = k then (1 : Rat) else 0) * f i) = 0 := by
        apply sumR_zero
        intro i hi
        have hne : i ≠ k := by omega
        simp [hne]
      rw [hRest]
      simp
      grind
    · have hlt : r < k := by omega
      rw [ih hlt]
      simp [heq]
      grind

theorem rat_sq_nonneg (x : Rat) : 0 ≤ x * x := by
  by_cases h : 0 ≤ x
  · exact Rat.mul_nonneg h h
  · have h1 : 0 ≤ -x := by grind
    have h2 := Rat.mul_nonneg h1 h1
    have h3 : (-x) * (-x) = x * x := by grind
    rw [← h3]
    exact h2

theorem rat_mul_le_of_nonneg_left (a b c : Rat) (hab : a ≤ b) (hc : 0 ≤ c) :
    c * a ≤ c * b := by
  have h1 : 0 ≤ b - a := by grind
  have h2 := Rat.mul_nonneg hc h1
  grind

theorem rat_div_nonneg (a b : Rat) (ha : 0 ≤ a) (hb : 0 < b) : 0 ≤ a / b := by
  by_cases h : 0 ≤ a / b
  · exact h
  · have hneg : 0 ≤ -(a / b) := by grind
    have hmul := Rat.mul_nonneg hneg (show 0 ≤ b by grind)
    have hEq : (-(a / b)) * b = -a := by grind
    have hNegA : 0 ≤ -a := by rw [← hEq]; exact hmul
    have hAz : a = 0 := by grind
    subst hAz
    grind

theorem rat_div_pos_of_pos (a b : Rat) (ha : 0 < a) (hb : 0 < b) : 0 < a / b := by
  have hnn := rat_div_nonneg a b (by grind) hb
  have hne : a / b ≠ 0 := by
    intro h0
    have h1 : a = (a / b) * b := by grind
    rw [h0] at h1
    grind
  grind

theorem sqNormR_nonneg (n : Nat) (a : Nat -> Rat) : 0 ≤ sqNormR n a :=
  sumR_nonneg n (fun i => a i * a i) (fun i _ => rat_sq_nonneg (a i))

theorem sqNormR_eq_zero_imp (n : Nat) (a : Nat -> Rat) (hz : sqNormR n a ≤ 0) :
    ∀ i, i < n -> a i = 0 := by
  induction n with
  | zero => intro i hi; omega
  | succ k ih =>
    intro i hi
    simp only [sqNormR, sumR] at hz
    have hPrev : 0 ≤ sqNormR k a := sqNormR_nonneg k a
    have hLast : 0 ≤ a k * a k := rat_sq_nonneg (a k)
    have hPrevLe : sqNormR k a ≤ 0 := by simp only [sqNormR] at hPrev ⊢; grind
    have hLastEq : a k * a k = 0 := by simp only [sqNormR] at hPrev; grind
    by_cases hik : i < k
    · exact ih hPrevLe i hik
    · have heq : i = k := by omega
      subst heq
      by_cases hzero : a i = 0
      · exact hzero
      · have hne : a i * a i ≠ 0 := by
          intro hm
          have h1 : a i = (a i * a i) / a i := by grind
          rw [hm] at h1
          grind
        exact False.elim (hne hLastEq)

theorem cauchy_schwarz_sq (D : Nat) (a b : Nat -> Rat) :
    dotR D a b * dotR D a b ≤ sqNormR D a * sqNormR D b := by
  have hDiff :
      sqNormR D a * sqNormR D b - dotR D a b * dotR D a b =
      (1 / 2 : Rat) * sumR D (fun i => sumR D (fun j =>
        (a i * b j - a j * b i) * (a i * b j - a j * b i))) := by
    unfold sqNormR dotR
    have hExp :
        sumR D (fun i => sumR D (fun j =>
          (a i * b j - a j * b i) * (a i * b j - a j * b i))) =
        sumR D (fun i => sumR D (fun j =>
          ((a i * a i) * (b j * b j) + (a j * a j) * (b i * b i)) +
          (-2 : Rat) * ((a i * b i) * (a j * b j)))) := by
      apply sumR_congr; intro i _; apply sumR_congr; intro j _; grind
    have hSplit :
        sumR D (fun i => sumR D (fun j =>
          ((a i * a i) * (b j * b j) + (a j * a j) * (b i * b i)) +
          (-2 : Rat) * ((a i * b i) * (a j * b j)))) =
        sumR D (fun i => sumR D (fun j => (a i * a i) * (b j * b j))) +
        sumR D (fun i => sumR D (fun j => (a j * a j) * (b i * b i))) +
        sumR D (fun i => sumR D (fun j => (-2 : Rat) * ((a i * b i) * (a j * b j)))) := by
      have hB :
          sumR D (fun i => sumR D (fun j =>
            ((a i * a i) * (b j * b j) + (a j * a j) * (b i * b i)) +
            (-2 : Rat) * ((a i * b i) * (a j * b j)))) =
          sumR D (fun i =>
            (sumR D (fun j => (a i * a i) * (b j * b j)) +
             sumR D (fun j => (a j * a j) * (b i * b i))) +
            sumR D (fun j => (-2 : Rat) * ((a i * b i) * (a j * b j)))) := by
        apply sumR_congr; intro i _; rw [sumR_add, sumR_add]
      rw [hB, sumR_add, sumR_add]
    have hT1 :
        sumR D (fun i => sumR D (fun j => (a i * a i) * (b j * b j))) =
        sumR D (fun i => a i * a i) * sumR D (fun j => b j * b j) := by
      have : sumR D (fun i => sumR D (fun j => (a i * a i) * (b j * b j))) =
             sumR D (fun i => (a i * a i) * sumR D (fun j => b j * b j)) := by
        apply sumR_congr; intro i _; exact sumR_scale_left D (a i * a i) (fun j => b j * b j)
      rw [this, sumR_scale_right]
    have hT2 :
        sumR D (fun i => sumR D (fun j => (a j * a j) * (b i * b i))) =
        sumR D (fun i => a i * a i) * sumR D (fun j => b j * b j) := by
      rw [sumR_swap]; exact hT1
    have hT3 :
        sumR D (fun i => sumR D (fun j => (-2 : Rat) * ((a i * b i) * (a j * b j)))) =
        (-2 : Rat) * (sumR D (fun i => a i * b i) * sumR D (fun j => a j * b j)) := by
      have h1 :
          sumR D (fun i => sumR D (fun j => (-2 : Rat) * ((a i * b i) * (a j * b j)))) =
          sumR D (fun i => (-2 : Rat) * sumR D (fun j => (a i * b i) * (a j * b j))) := by
        apply sumR_congr; intro i _; exact sumR_scale_left D (-2) (fun j => (a i * b i) * (a j * b j))
      rw [h1, sumR_scale_left]
      congr 1
      have h2 :
          sumR D (fun i => sumR D (fun j => (a i * b i) * (a j * b j))) =
          sumR D (fun i => (a i * b i) * sumR D (fun j => a j * b j)) := by
        apply sumR_congr; intro i _; exact sumR_scale_left D (a i * b i) (fun j => a j * b j)
      rw [h2, sumR_scale_right]
    rw [hExp, hSplit, hT1, hT2, hT3]
    grind
  have hSumNonneg :
      0 ≤ sumR D (fun i => sumR D (fun j =>
        (a i * b j - a j * b i) * (a i * b j - a j * b i))) := by
    apply sumR_nonneg; intro i _; apply sumR_nonneg; intro j _; exact rat_sq_nonneg _
  have hHalf := Rat.mul_nonneg (show (0 : Rat) ≤ 1 / 2 by grind) hSumNonneg
  grind

-- =====================================================================
-- 2. Distinguishing Witness Refutation & Finite-Domain Minimal Witness
-- =====================================================================

theorem lw_distinguishing_witness_refutation
    {α β : Type} (fA fB : α -> β) (xStar : α) (hDiff : fA xStar ≠ fB xStar) :
    ¬ (∀ x, fA x = fB x) := by
  intro hAll
  exact hDiff (hAll xStar)

theorem lw_finite_minimal_distinguishing_witness
    {β : Type} [DecidableEq β] (N : Nat) (fA fB : Nat -> β)
    (hEx : ∃ i, i < N ∧ fA i ≠ fB i) :
    ∃ iStar, iStar < N ∧ fA iStar ≠ fB iStar ∧ ∀ j, j < iStar -> fA j = fB j := by
  induction N with
  | zero =>
    rcases hEx with ⟨i, hi, _⟩
    omega
  | succ k ih =>
    by_cases hPrev : ∃ i, i < k ∧ fA i ≠ fB i
    · rcases ih hPrev with ⟨iStar, hiLt, hiDiff, hiMin⟩
      exact ⟨iStar, Nat.lt_succ_of_lt hiLt, hiDiff, hiMin⟩
    · rcases hEx with ⟨i, hiLt, hiDiff⟩
      have hiEq : i = k := by
        by_cases hlt : i < k
        · exact False.elim (hPrev ⟨i, hlt, hiDiff⟩)
        · omega
      subst hiEq
      refine ⟨i, Nat.lt_succ_self i, hiDiff, ?_⟩
      intro j hj
      by_cases hEq : fA j = fB j
      · exact hEq
      · exact False.elim (hPrev ⟨j, hj, hEq⟩)

theorem lw_minimal_distinguishing_witness_unique
    {β : Type} (fA fB : Nat -> β) (i1 i2 : Nat)
    (h1 : fA i1 ≠ fB i1 ∧ ∀ j, j < i1 -> fA j = fB j)
    (h2 : fA i2 ≠ fB i2 ∧ ∀ j, j < i2 -> fA j = fB j) :
    i1 = i2 := by
  by_cases hlt : i1 < i2
  · exact False.elim (h1.1 (h2.2 i1 hlt))
  · by_cases hgt : i2 < i1
    · exact False.elim (h2.1 (h1.2 i2 hgt))
    · omega

-- =====================================================================
-- 3. LW-01 (EVIDENTIA_SUPPORTED_DUAL):
--    Exact Farkas Infeasibility Soundness (BOTH canonical forms!)
-- =====================================================================

-- Form A (non-negative w >= 0, A w >= b):
-- y >= 0 /\ y^T A <= 0 /\ y^T b > 0  ==>  not exists w >= 0, A w >= b
theorem lw01_farkas_soundness_nonneg_ge
    (m n : Nat) (A : Nat -> Nat -> Rat) (b y : Nat -> Rat)
    (hyNonneg : ∀ r, r < m -> 0 ≤ y r)
    (hyA : ∀ j, j < n -> sumR m (fun r => y r * A r j) ≤ 0)
    (hyb : 0 < sumR m (fun r => y r * b r)) :
    ¬ (∃ w : Nat -> Rat,
        (∀ j, j < n -> 0 ≤ w j) ∧
        (∀ r, r < m -> b r ≤ sumR n (fun j => A r j * w j))) := by
  rintro ⟨w, hwNonneg, hwFeas⟩
  have hLo :
      sumR m (fun r => y r * b r) ≤
      sumR m (fun r => y r * sumR n (fun j => A r j * w j)) := by
    apply sumR_le
    intro r hr
    exact rat_mul_le_of_nonneg_left (b r) (sumR n (fun j => A r j * w j)) (y r) (hwFeas r hr) (hyNonneg r hr)
  have hSwap :
      sumR m (fun r => y r * sumR n (fun j => A r j * w j)) =
      sumR n (fun j => sumR m (fun r => y r * A r j) * w j) := by
    have hPush :
        sumR m (fun r => y r * sumR n (fun j => A r j * w j)) =
        sumR m (fun r => sumR n (fun j => (y r * A r j) * w j)) := by
      apply sumR_congr; intro r _
      rw [← sumR_scale_left]
      apply sumR_congr; intro j _; grind
    rw [hPush, sumR_swap]
    apply sumR_congr; intro j _
    rw [sumR_scale_right]
  have hHi : sumR n (fun j => sumR m (fun r => y r * A r j) * w j) ≤ 0 := by
    apply sumR_nonpos
    intro j hj
    have ha := hyA j hj
    have hw := hwNonneg j hj
    have hneg : 0 ≤ -sumR m (fun r => y r * A r j) := by grind
    have hprod := Rat.mul_nonneg hneg hw
    grind
  grind

-- Form B (unconstrained w, A w <= b, spec/composition.md Section 7.3):
-- y >= 0 /\ y^T A = 0 /\ y^T b < 0  ==>  not exists w, A w <= b
theorem lw01_farkas_soundness_unconstrained_le
    (m n : Nat) (A : Nat -> Nat -> Rat) (b y : Nat -> Rat)
    (hyNonneg : ∀ r, r < m -> 0 ≤ y r)
    (hyA : ∀ j, j < n -> sumR m (fun r => y r * A r j) = 0)
    (hyb : sumR m (fun r => y r * b r) < 0) :
    ¬ (∃ w : Nat -> Rat, ∀ r, r < m -> sumR n (fun j => A r j * w j) ≤ b r) := by
  rintro ⟨w, hwFeas⟩
  have hHi :
      sumR m (fun r => y r * sumR n (fun j => A r j * w j)) ≤
      sumR m (fun r => y r * b r) := by
    apply sumR_le
    intro r hr
    exact rat_mul_le_of_nonneg_left (sumR n (fun j => A r j * w j)) (b r) (y r) (hwFeas r hr) (hyNonneg r hr)
  have hSwap :
      sumR m (fun r => y r * sumR n (fun j => A r j * w j)) =
      sumR n (fun j => sumR m (fun r => y r * A r j) * w j) := by
    have hPush :
        sumR m (fun r => y r * sumR n (fun j => A r j * w j)) =
        sumR m (fun r => sumR n (fun j => (y r * A r j) * w j)) := by
      apply sumR_congr; intro r _
      rw [← sumR_scale_left]
      apply sumR_congr; intro j _; grind
    rw [hPush, sumR_swap]
    apply sumR_congr; intro j _
    rw [sumR_scale_right]
  have hZero : sumR n (fun j => sumR m (fun r => y r * A r j) * w j) = 0 := by
    apply sumR_zero
    intro j hj
    rw [hyA j hj]
    grind
  grind

-- =====================================================================
-- 4. LW-02 (LEAN_ONLY_EVIDENTIA_UNSUPPORTED):
--    Full General-Dimension Farkas Lemma Completeness over arbitrary (m, n)
--    proved constructively by Fourier-Motzkin variable elimination over Rat!
-- =====================================================================

structure FMRow where
  a : Nat -> Rat
  rhs : Rat
  cert : Nat -> Rat

def validFMRow (m n : Nat) (A0 : Nat -> Nat -> Rat) (b0 : Nat -> Rat) (row : FMRow) : Prop :=
  (∀ r, r < m -> 0 ≤ row.cert r) ∧
  (∀ j, j < n -> row.a j = sumR m (fun r => row.cert r * A0 r j)) ∧
  (∀ j, n ≤ j -> sumR m (fun r => row.cert r * A0 r j) = 0) ∧
  row.rhs = sumR m (fun r => row.cert r * b0 r)

def rowSat (n : Nat) (w : Nat -> Rat) (row : FMRow) : Prop :=
  sumR n (fun j => row.a j * w j) ≤ row.rhs

def scaleFMRow (c : Rat) (row : FMRow) : FMRow :=
  ⟨fun j => row.a j / c, row.rhs / c, fun r => row.cert r / c⟩

def addFMRow (p q : FMRow) : FMRow :=
  ⟨fun j => p.a j + q.a j, p.rhs + q.rhs, fun r => p.cert r + q.cert r⟩

theorem scaleFMRow_valid (m n : Nat) (A0 : Nat -> Nat -> Rat) (b0 : Nat -> Rat)
    (c : Rat) (hc : 0 < c) (row : FMRow) (hv : validFMRow m n A0 b0 row) :
    validFMRow m n A0 b0 (scaleFMRow c row) := by
  rcases hv with ⟨hC, hA, hZ, hR⟩
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro r hr
    exact rat_div_nonneg (row.cert r) c (hC r hr) hc
  · intro j hj
    dsimp [scaleFMRow]
    rw [hA j hj]
    have hIn :
        sumR m (fun r => row.cert r / c * A0 r j) =
        sumR m (fun r => (1 / c) * (row.cert r * A0 r j)) := by
      apply sumR_congr; intro r _; grind
    rw [hIn, sumR_scale_left]
    grind
  · intro j hj
    dsimp [scaleFMRow]
    have hIn :
        sumR m (fun r => row.cert r / c * A0 r j) =
        sumR m (fun r => (1 / c) * (row.cert r * A0 r j)) := by
      apply sumR_congr; intro r _; grind
    rw [hIn, sumR_scale_left, hZ j hj]
    grind
  · dsimp [scaleFMRow]
    rw [hR]
    have hIn :
        sumR m (fun r => row.cert r / c * b0 r) =
        sumR m (fun r => (1 / c) * (row.cert r * b0 r)) := by
      apply sumR_congr; intro r _; grind
    rw [hIn, sumR_scale_left]
    grind

theorem addFMRow_valid_elim (m k : Nat) (A0 : Nat -> Nat -> Rat) (b0 : Nat -> Rat)
    (p q : FMRow)
    (hp : validFMRow m (k + 1) A0 b0 p)
    (hq : validFMRow m (k + 1) A0 b0 q)
    (hCancel : p.a k + q.a k = 0) :
    validFMRow m k A0 b0 (addFMRow p q) := by
  rcases hp with ⟨hpC, hpA, hpZ, hpR⟩
  rcases hq with ⟨hqC, hqA, hqZ, hqR⟩
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro r hr
    dsimp [addFMRow]
    have h1 := hpC r hr
    have h2 := hqC r hr
    grind
  · intro j hj
    dsimp [addFMRow]
    rw [hpA j (Nat.lt_succ_of_lt hj), hqA j (Nat.lt_succ_of_lt hj), ← sumR_add]
    apply sumR_congr; intro r _; grind
  · intro j hj
    dsimp [addFMRow]
    have hSplit :
        sumR m (fun r => (p.cert r + q.cert r) * A0 r j) =
        sumR m (fun r => p.cert r * A0 r j) + sumR m (fun r => q.cert r * A0 r j) := by
      rw [← sumR_add]
      apply sumR_congr; intro r _; grind
    rw [hSplit]
    by_cases hEq : j = k
    · subst hEq
      rw [← hpA j (Nat.lt_succ_self j), ← hqA j (Nat.lt_succ_self j)]
      exact hCancel
    · have hGe : k + 1 ≤ j := by omega
      rw [hpZ j hGe, hqZ j hGe]
      grind
  · dsimp [addFMRow]
    rw [hpR, hqR, ← sumR_add]
    apply sumR_congr; intro r _; grind

theorem zeroFMRow_valid_elim (m k : Nat) (A0 : Nat -> Nat -> Rat) (b0 : Nat -> Rat)
    (row : FMRow) (hv : validFMRow m (k + 1) A0 b0 row) (hZero : row.a k = 0) :
    validFMRow m k A0 b0 row := by
  rcases hv with ⟨hC, hA, hZ, hR⟩
  refine ⟨hC, ?_, ?_, hR⟩
  · intro j hj; exact hA j (Nat.lt_succ_of_lt hj)
  · intro j hj
    by_cases hEq : j = k
    · subst hEq
      rw [← hA j (Nat.lt_succ_self j)]
      exact hZero
    · exact hZ j (by omega)

-- Helper: given non-empty list of lower bounds and upper bounds where every lo <= hi,
-- there exists a single Rat x simultaneously satisfying all lower and upper bounds.
theorem exists_between_lists (los his : List Rat)
    (hCompat : ∀ l, l ∈ los -> ∀ u, u ∈ his -> l ≤ u) :
    ∃ x : Rat, (∀ l, l ∈ los -> l ≤ x) ∧ (∀ u, u ∈ his -> x ≤ u) := by
  induction los with
  | nil =>
    induction his with
    | nil =>
      refine ⟨0, ?_, ?_⟩
      · intro l hl; cases hl
      · intro u hu; cases hu
    | cons u us ihu =>
      rcases ihu (fun l hl => by cases hl) with ⟨x, _, hUs⟩
      refine ⟨min x u, ?_, ?_⟩
      · intro l hl; cases hl
      · intro v hv
        rw [List.mem_cons] at hv
        rcases hv with rfl | hvUs
        · grind
        · have := hUs v hvUs; grind
  | cons l ls ihl =>
    have hCompatTail : ∀ l', l' ∈ ls -> ∀ u, u ∈ his -> l' ≤ u :=
      fun l' hl' u hu => hCompat l' (List.mem_cons_of_mem l hl') u hu
    rcases ihl hCompatTail with ⟨x, hLs, hHis⟩
    cases ls with
    | nil =>
      refine ⟨l, ?_, ?_⟩
      · intro l' hl'
        rw [List.mem_cons] at hl'
        rcases hl' with rfl | hNil
        · grind
        · cases hNil
      · intro u hu
        exact hCompat l List.mem_cons_self u hu
    | cons l2 ls2 =>
      refine ⟨max l x, ?_, ?_⟩
      · intro l' hl'
        rw [List.mem_cons] at hl'
        rcases hl' with rfl | hl'Tail
        · grind
        · have := hLs l' hl'Tail; grind
      · intro u hu
        have hlu := hCompat l List.mem_cons_self u hu
        have hxu := hHis u hu
        grind

theorem rat_fm_pos_step (s c x r : Rat) (hc : 0 < c) (hle : x ≤ r / c - s / c) :
    s + c * x ≤ r := by
  have hMul := rat_mul_le_of_nonneg_left x (r / c - s / c) c hle (by grind)
  have hSimp : c * (r / c - s / c) = r - s := by grind
  grind

theorem rat_fm_neg_step (s c x r : Rat) (hc : c < 0) (hle : s / (-c) - r / (-c) ≤ x) :
    s + c * x ≤ r := by
  have hMul := rat_mul_le_of_nonneg_left (s / (-c) - r / (-c)) x (-c) hle (by grind)
  have hSimp : (-c) * (s / (-c) - r / (-c)) = s - r := by grind
  grind

theorem fourier_motzkin_dichotomy
    (m n : Nat) (A0 : Nat -> Nat -> Rat) (b0 : Nat -> Rat) :
    ∀ rows : List FMRow,
      (∀ row, row ∈ rows -> validFMRow m n A0 b0 row) ->
      (∃ w : Nat -> Rat, ∀ row, row ∈ rows -> rowSat n w row) ∨
      (∃ y : Nat -> Rat,
        (∀ r, r < m -> 0 ≤ y r) ∧
        (∀ j, sumR m (fun r => y r * A0 r j) = 0) ∧
        sumR m (fun r => y r * b0 r) < 0) := by
  induction n with
  | zero =>
    intro rows hValid
    by_cases hNeg : ∃ row, row ∈ rows ∧ row.rhs < 0
    · right
      rcases hNeg with ⟨row, hMem, hNegRhs⟩
      rcases hValid row hMem with ⟨hC, _, hZ, hR⟩
      refine ⟨row.cert, hC, ?_, ?_⟩
      · intro j; exact hZ j (Nat.zero_le j)
      · rw [← hR]; exact hNegRhs
    · left
      refine ⟨fun _ => 0, ?_⟩
      intro row hMem
      unfold rowSat
      simp only [sumR]
      by_cases hLt : row.rhs < 0
      · exact False.elim (hNeg ⟨row, hMem, hLt⟩)
      · grind
  | succ k ih =>
    intro rows hValid
    let zRows := rows.filter (fun row => decide (row.a k = 0))
    let pRows := (rows.filter (fun row => decide (0 < row.a k))).map (fun row => scaleFMRow (row.a k) row)
    let nRows := (rows.filter (fun row => decide (row.a k < 0))).map (fun row => scaleFMRow (-row.a k) row)
    let pairRows := pRows.flatMap (fun p => nRows.map (fun q => addFMRow p q))
    let elimRows := zRows ++ pairRows
    have hPValid : ∀ p, p ∈ pRows -> validFMRow m (k + 1) A0 b0 p ∧ p.a k = 1 := by
      intro p hp
      simp only [pRows, List.mem_map, List.mem_filter, decide_eq_true_eq] at hp
      rcases hp with ⟨row, ⟨hMem, hPos⟩, rfl⟩
      refine ⟨scaleFMRow_valid m (k + 1) A0 b0 (row.a k) hPos row (hValid row hMem), ?_⟩
      dsimp [scaleFMRow]
      grind
    have hNValid : ∀ q, q ∈ nRows -> validFMRow m (k + 1) A0 b0 q ∧ q.a k = -1 := by
      intro q hq
      simp only [nRows, List.mem_map, List.mem_filter, decide_eq_true_eq] at hq
      rcases hq with ⟨row, ⟨hMem, hNeg⟩, rfl⟩
      have hPos : 0 < -row.a k := by grind
      refine ⟨scaleFMRow_valid m (k + 1) A0 b0 (-row.a k) hPos row (hValid row hMem), ?_⟩
      dsimp [scaleFMRow]
      grind
    have hElimValid : ∀ row, row ∈ elimRows -> validFMRow m k A0 b0 row := by
      intro row hMem
      simp only [elimRows, List.mem_append] at hMem
      rcases hMem with hZ | hPair
      · simp only [zRows, List.mem_filter, decide_eq_true_eq] at hZ
        exact zeroFMRow_valid_elim m k A0 b0 row (hValid row hZ.1) hZ.2
      · simp only [pairRows, List.mem_flatMap, List.mem_map] at hPair
        rcases hPair with ⟨p, hp, q, hq, rfl⟩
        have hPV := hPValid p hp
        have hNV := hNValid q hq
        exact addFMRow_valid_elim m k A0 b0 p q hPV.1 hNV.1 (by grind)
    rcases ih elimRows hElimValid with ⟨w, hWSat⟩ | hFarkas
    · left
      let los := nRows.map (fun q => sumR k (fun j => q.a j * w j) - q.rhs)
      let his := pRows.map (fun p => p.rhs - sumR k (fun j => p.a j * w j))
      have hCompat : ∀ l, l ∈ los -> ∀ u, u ∈ his -> l ≤ u := by
        intro l hl u hu
        simp only [los, List.mem_map] at hl
        simp only [his, List.mem_map] at hu
        rcases hl with ⟨q, hq, rfl⟩
        rcases hu with ⟨p, hp, rfl⟩
        have hInPair : addFMRow p q ∈ elimRows := by
          simp only [elimRows, pairRows, List.mem_append, List.mem_flatMap, List.mem_map]
          right
          exact ⟨p, hp, q, hq, rfl⟩
        have hSat := hWSat (addFMRow p q) hInPair
        unfold rowSat addFMRow at hSat
        have hSplit :
            sumR k (fun j => (p.a j + q.a j) * w j) =
            sumR k (fun j => p.a j * w j) + sumR k (fun j => q.a j * w j) := by
          rw [← sumR_add]
          apply sumR_congr; intro j _; grind
        rw [hSplit] at hSat
        grind
      rcases exists_between_lists los his hCompat with ⟨xk, hLoBound, hHiBound⟩
      let wExt : Nat -> Rat := fun j => if j = k then xk else w j
      refine ⟨wExt, ?_⟩
      intro row hMem
      have hPrefix : sumR k (fun j => row.a j * wExt j) = sumR k (fun j => row.a j * w j) := by
        apply sumR_congr
        intro j hj
        have hne : j ≠ k := by omega
        simp [wExt, hne]
      unfold rowSat
      simp only [sumR, hPrefix]
      have hWk : wExt k = xk := by simp [wExt]
      rw [hWk]
      by_cases hz : row.a k = 0
      · have hInZ : row ∈ elimRows := by
          simp only [elimRows, zRows, List.mem_append, List.mem_filter, decide_eq_true_eq]
          left
          exact ⟨hMem, hz⟩
        have hSat := hWSat row hInZ
        unfold rowSat at hSat
        rw [hz]
        grind
      · by_cases hpos : 0 < row.a k
        · let p := scaleFMRow (row.a k) row
          have hpMem : p ∈ pRows := by
            simp only [pRows, List.mem_map, List.mem_filter, decide_eq_true_eq]
            exact ⟨row, ⟨hMem, hpos⟩, rfl⟩
          have huMem : p.rhs - sumR k (fun j => p.a j * w j) ∈ his := by
            simp only [his, List.mem_map]
            exact ⟨p, hpMem, rfl⟩
          have hLe := hHiBound _ huMem
          have hSumP : sumR k (fun j => p.a j * w j) = sumR k (fun j => row.a j * w j) / row.a k := by
            dsimp [p, scaleFMRow]
            have hIn :
                sumR k (fun j => row.a j / row.a k * w j) =
                sumR k (fun j => (1 / row.a k) * (row.a j * w j)) := by
              apply sumR_congr; intro j _; grind
            rw [hIn, sumR_scale_left]
            grind
          rw [hSumP] at hLe
          dsimp [p, scaleFMRow] at hLe
          exact rat_fm_pos_step (sumR k (fun j => row.a j * w j)) (row.a k) xk row.rhs hpos hLe
        · have hneg : row.a k < 0 := by grind
          let q := scaleFMRow (-row.a k) row
          have hqMem : q ∈ nRows := by
            simp only [nRows, List.mem_map, List.mem_filter, decide_eq_true_eq]
            exact ⟨row, ⟨hMem, hneg⟩, rfl⟩
          have hlMem : sumR k (fun j => q.a j * w j) - q.rhs ∈ los := by
            simp only [los, List.mem_map]
            exact ⟨q, hqMem, rfl⟩
          have hGe := hLoBound _ hlMem
          have hSumQ : sumR k (fun j => q.a j * w j) = sumR k (fun j => row.a j * w j) / (-row.a k) := by
            dsimp [q, scaleFMRow]
            have hIn :
                sumR k (fun j => row.a j / (-row.a k) * w j) =
                sumR k (fun j => (1 / (-row.a k)) * (row.a j * w j)) := by
              apply sumR_congr; intro j _; grind
            rw [hIn, sumR_scale_left]
            grind
          rw [hSumQ] at hGe
          dsimp [q, scaleFMRow] at hGe
          exact rat_fm_neg_step (sumR k (fun j => row.a j * w j)) (row.a k) xk row.rhs hneg hGe
    · right
      exact hFarkas

def initFMRows (m : Nat) (A0 : Nat -> Nat -> Rat) (b0 : Nat -> Rat) : List FMRow :=
  (List.range m).map (fun r =>
    ⟨fun j => A0 r j, b0 r, fun i => if i = r then 1 else 0⟩)

-- General-dimension Farkas Lemma Completeness (arbitrary m, n over exact Rat!)
theorem lw02_farkas_completeness_general
    (m n : Nat) (A : Nat -> Nat -> Rat) (b : Nat -> Rat)
    (hInfeas : ¬ (∃ w : Nat -> Rat, ∀ r, r < m -> sumR n (fun j => A r j * w j) ≤ b r)) :
    ∃ y : Nat -> Rat,
      (∀ r, r < m -> 0 ≤ y r) ∧
      (∀ j, j < n -> sumR m (fun r => y r * A r j) = 0) ∧
      sumR m (fun r => y r * b r) < 0 := by
  let A0 : Nat -> Nat -> Rat := fun r j => if j < n then A r j else 0
  let rows := initFMRows m A0 b
  have hValid : ∀ row, row ∈ rows -> validFMRow m n A0 b row := by
    intro row hMem
    simp only [rows, initFMRows, List.mem_map, List.mem_range] at hMem
    rcases hMem with ⟨r, hr, rfl⟩
    refine ⟨?_, ?_, ?_, ?_⟩
    · intro i _
      by_cases hEq : i = r
      · simp [hEq]; grind
      · simp [hEq]
    · intro j _
      exact (sumR_basis m r hr (fun i => A0 i j)).symm
    · intro j hj
      rw [sumR_basis m r hr (fun i => A0 i j)]
      have hNotLt : ¬ (j < n) := by omega
      simp [A0, hNotLt]
    · exact (sumR_basis m r hr b).symm
  rcases fourier_motzkin_dichotomy m n A0 b rows hValid with ⟨w, hSat⟩ | ⟨y, hyC, hyA, hyb⟩
  · exfalso
    apply hInfeas
    refine ⟨w, ?_⟩
    intro r hr
    have hMem : (⟨fun j => A0 r j, b r, fun i => if i = r then 1 else 0⟩ : FMRow) ∈ rows := by
      simp only [rows, initFMRows, List.mem_map, List.mem_range]
      exact ⟨r, hr, rfl⟩
    have hSr := hSat _ hMem
    unfold rowSat at hSr
    have hEq : sumR n (fun j => A0 r j * w j) = sumR n (fun j => A r j * w j) := by
      apply sumR_congr; intro j hj; simp [A0, hj]
    rw [hEq] at hSr
    exact hSr
  · refine ⟨y, hyC, ?_, hyb⟩
    intro j hj
    have hAj := hyA j
    have hEq : sumR m (fun r => y r * A0 r j) = sumR m (fun r => y r * A r j) := by
      apply sumR_congr; intro r _; simp [A0, hj]
    rw [hEq] at hAj
    exact hAj

-- =====================================================================
-- 5. LW-03 (EVIDENTIA_SUPPORTED_DUAL):
--    Interval-crossing impossibility of CERTIFIED_SAFE.
-- =====================================================================

theorem lw03_interval_width_nonneg (lo hi T : Int) (h1 : lo ≤ T) (h2 : T ≤ hi) :
    lo ≤ hi := by
  omega

theorem lw03_interval_crossing_blocks_safe (lo hi T : Int)
    (h1 : lo ≤ T) (h2 : T ≤ hi) (hSafe : T < lo) : False := by
  let _ := h2
  omega

-- =====================================================================
-- 6. LW-04 (LEAN_ONLY_EVIDENTIA_UNSUPPORTED):
--    Discrete Z_4 gauge holonomy invariance H'(C) = H(C) under arbitrary
--    vertex gauge transform phi : V -> Z_4 over arbitrary closed cycles C.
-- =====================================================================

structure Z4Edge where
  u : Nat
  v : Nat
  g : Nat

def gaugeTransformEdge (phi : Nat -> Nat) (e : Z4Edge) : Z4Edge :=
  ⟨e.u, e.v, (e.g + phi e.v + (4 - phi e.u % 4)) % 4⟩

def rawPathSum : List Z4Edge -> Nat
  | [] => 0
  | e :: es => e.g + rawPathSum es

def holonomyZ4 (c : List Z4Edge) : Nat :=
  rawPathSum c % 4

def isChain : Nat -> Nat -> List Z4Edge -> Prop
  | startV, endV, [] => startV = endV
  | startV, endV, e :: es => e.u = startV ∧ isChain e.v endV es

theorem mod4_add_gauge_step (a b c d : Nat) :
    ((a + b + (4 - c % 4)) % 4 + d) % 4 = (a + b + (4 - c % 4) + d) % 4 := by
  omega

theorem z4_chain_holonomy_shift (phi : Nat -> Nat) (startV endV : Nat) (path : List Z4Edge)
    (hChain : isChain startV endV path) :
    (rawPathSum (path.map (gaugeTransformEdge phi)) + phi startV) % 4 =
    (rawPathSum path + phi endV) % 4 := by
  induction path generalizing startV with
  | nil =>
    unfold isChain at hChain
    subst hChain
    simp [rawPathSum]
  | cons e es ih =>
    unfold isChain at hChain
    rcases hChain with ⟨hU, hRest⟩
    subst hU
    simp only [List.map_cons, rawPathSum, gaugeTransformEdge]
    have hTail := ih e.v hRest
    omega

theorem lw04_z4_gauge_holonomy_invariant
    (phi : Nat -> Nat) (baseV : Nat) (cycle : List Z4Edge)
    (hClosed : isChain baseV baseV cycle) :
    holonomyZ4 (cycle.map (gaugeTransformEdge phi)) = holonomyZ4 cycle := by
  unfold holonomyZ4
  have hShift := z4_chain_holonomy_shift phi baseV baseV cycle hClosed
  omega

-- =====================================================================
-- 7. LW-05 (LEAN_ONLY_EVIDENTIA_UNSUPPORTED):
--    Evidentia 5-grade diamond lattice GLB algebra and OM4D02 6-state
--    non-promotion invariant over custom inductive types.
-- =====================================================================

inductive EvGrade where
  | unverified
  | provenance
  | reproduced
  | replicated
  | reproAndRepl
  deriving DecidableEq

def evMeet : EvGrade -> EvGrade -> EvGrade
  | .unverified, _ => .unverified
  | _, .unverified => .unverified
  | .provenance, _ => .provenance
  | _, .provenance => .provenance
  | .reproduced, .reproduced => .reproduced
  | .reproduced, .replicated => .provenance
  | .reproduced, .reproAndRepl => .reproduced
  | .replicated, .reproduced => .provenance
  | .replicated, .replicated => .replicated
  | .replicated, .reproAndRepl => .replicated
  | .reproAndRepl, b => b

def evLe (a b : EvGrade) : Bool := decide (evMeet a b = a)

def depGlb (deps : List EvGrade) : EvGrade :=
  deps.foldl evMeet .reproAndRepl

theorem lw05_diamond_meet_comm (a b : EvGrade) : evMeet a b = evMeet b a := by
  cases a <;> cases b <;> rfl

theorem lw05_diamond_meet_assoc (a b c : EvGrade) :
    evMeet (evMeet a b) c = evMeet a (evMeet b c) := by
  cases a <;> cases b <;> cases c <;> rfl

theorem lw05_diamond_meet_idem (a : EvGrade) : evMeet a a = a := by
  cases a <;> rfl

theorem lw05_diamond_meet_le_left (a b : EvGrade) : evLe (evMeet a b) a = true := by
  cases a <;> cases b <;> rfl

theorem lw05_diamond_meet_le_right (a b : EvGrade) : evLe (evMeet a b) b = true := by
  cases a <;> cases b <;> rfl

theorem lw05_diamond_meet_greatest (c a b : EvGrade)
    (h1 : evLe c a = true) (h2 : evLe c b = true) :
    evLe c (evMeet a b) = true := by
  cases c <;> cases a <;> cases b <;> simp_all [evLe, evMeet]

theorem lw05_diamond_incomparable_repro_repl :
    evLe .reproduced .replicated = false ∧
    evLe .replicated .reproduced = false ∧
    evMeet .reproduced .replicated = .provenance := by
  exact ⟨rfl, rfl, rfl⟩

theorem lw05_dep_glb_monotone_append (deps : List EvGrade) (g : EvGrade) :
    evLe (depGlb (deps ++ [g])) (depGlb deps) = true := by
  unfold depGlb
  rw [List.foldl_append]
  simp only [List.foldl_cons, List.foldl_nil]
  exact lw05_diamond_meet_le_left (deps.foldl evMeet .reproAndRepl) g

inductive Om4dState where
  | formallyProved
  | measured
  | inferred
  | hypothesized
  | contradicted
  | untested
  deriving DecidableEq

def canPromoteWithoutKernelProof : Om4dState -> Om4dState -> Bool
  | .formallyProved, .formallyProved => true
  | .measured, .measured => true
  | .measured, .inferred => true
  | .inferred, .inferred => true
  | .hypothesized, .hypothesized => true
  | .contradicted, .contradicted => true
  | .untested, .untested => true
  | _, _ => false

theorem lw05_non_promotion_measured_to_proved :
    canPromoteWithoutKernelProof .measured .formallyProved = false ∧
    canPromoteWithoutKernelProof .inferred .formallyProved = false ∧
    canPromoteWithoutKernelProof .untested .formallyProved = false := by
  exact ⟨rfl, rfl, rfl⟩

-- =====================================================================
-- 8. LW-06 (LEAN_ONLY_EVIDENTIA_UNSUPPORTED):
--    Projection pressure P_proj non-negativity, zero-iff-feasible,
--    and 1-Lipschitz non-expansiveness of Euclidean projection.
-- =====================================================================

def projPressureSq (K : Nat) (wRaw wProj : Nat -> Rat) (denom : Rat) : Rat :=
  sqNormR K (fun i => wProj i - wRaw i) / (denom * denom)

theorem lw06_proj_pressure_nonneg
    (K : Nat) (wRaw wProj : Nat -> Rat) (denom : Rat) (hDen : 0 < denom) :
    0 ≤ projPressureSq K wRaw wProj denom := by
  unfold projPressureSq
  have hD2 : 0 < denom * denom := by
    have h1 := Rat.mul_nonneg (show 0 ≤ denom by grind) (show 0 ≤ denom by grind)
    have h2 : denom * denom ≠ 0 := by
      intro h0
      have hEq : denom = (denom * denom) / denom := by grind
      rw [h0] at hEq
      grind
    grind
  exact rat_div_nonneg (sqNormR K (fun i => wProj i - wRaw i)) (denom * denom)
    (sqNormR_nonneg K _) hD2

theorem lw06_proj_pressure_zero_iff_feasible
    (K : Nat) (wRaw wProj : Nat -> Rat) (denom : Rat) (hDen : 0 < denom) :
    projPressureSq K wRaw wProj denom = 0 ↔ (∀ i, i < K -> wProj i = wRaw i) := by
  have hD2Ne : denom * denom ≠ 0 := by
    intro h0
    have hEq : denom = (denom * denom) / denom := by grind
    rw [h0] at hEq
    grind
  constructor
  · intro hZero
    unfold projPressureSq at hZero
    have hSqZero : sqNormR K (fun i => wProj i - wRaw i) = 0 := by
      have h1 : sqNormR K (fun i => wProj i - wRaw i) =
                (sqNormR K (fun i => wProj i - wRaw i) / (denom * denom)) * (denom * denom) := by grind
      rw [hZero] at h1
      grind
    intro i hi
    have hDiff := sqNormR_eq_zero_imp K (fun j => wProj j - wRaw j) (by grind) i hi
    grind
  · intro hEq
    unfold projPressureSq
    have hSqZero : sqNormR K (fun i => wProj i - wRaw i) = 0 := by
      unfold sqNormR
      apply sumR_zero
      intro i hi
      dsimp only
      rw [hEq i hi]
      grind
    rw [hSqZero]
    grind

-- 1-Lipschitz non-expansiveness of Euclidean projection onto any convex set S
theorem lw06_euclidean_projection_nonexpansive
    (K : Nat) (w1 w2 p1 p2 : Nat -> Rat)
    (hVI1 : dotR K (fun i => w1 i - p1 i) (fun i => p2 i - p1 i) ≤ 0)
    (hVI2 : dotR K (fun i => w2 i - p2 i) (fun i => p1 i - p2 i) ≤ 0) :
    sqNormR K (fun i => p1 i - p2 i) ≤ sqNormR K (fun i => w1 i - w2 i) := by
  have hInnerLe :
      sqNormR K (fun i => p1 i - p2 i) ≤
      dotR K (fun i => w1 i - w2 i) (fun i => p1 i - p2 i) := by
    have hSum :
        dotR K (fun i => w1 i - p1 i) (fun i => p2 i - p1 i) +
        dotR K (fun i => w2 i - p2 i) (fun i => p1 i - p2 i) =
        sqNormR K (fun i => p1 i - p2 i) -
        dotR K (fun i => w1 i - w2 i) (fun i => p1 i - p2 i) := by
      unfold dotR sqNormR
      rw [← sumR_add]
      have hEq :
          sumR K (fun i => (w1 i - p1 i) * (p2 i - p1 i) + (w2 i - p2 i) * (p1 i - p2 i)) =
          sumR K (fun i => (p1 i - p2 i) * (p1 i - p2 i) + (-1 : Rat) * ((w1 i - w2 i) * (p1 i - p2 i))) := by
        apply sumR_congr; intro i _; grind
      rw [hEq, sumR_add, sumR_scale_left]
      grind
    grind
  have hCS := cauchy_schwarz_sq K (fun i => w1 i - w2 i) (fun i => p1 i - p2 i)
  have hPNonneg := sqNormR_nonneg K (fun i => p1 i - p2 i)
  by_cases hPz : sqNormR K (fun i => p1 i - p2 i) = 0
  · rw [hPz]; exact sqNormR_nonneg K _
  · have hPPos : 0 < sqNormR K (fun i => p1 i - p2 i) := by grind
    have hSqLe :
        sqNormR K (fun i => p1 i - p2 i) * sqNormR K (fun i => p1 i - p2 i) ≤
        dotR K (fun i => w1 i - w2 i) (fun i => p1 i - p2 i) *
        dotR K (fun i => w1 i - w2 i) (fun i => p1 i - p2 i) := by
      have h1 := rat_mul_le_of_nonneg_left _ _ (sqNormR K (fun i => p1 i - p2 i)) hInnerLe hPNonneg
      have h2 := rat_mul_le_of_nonneg_left _ _ (dotR K (fun i => w1 i - w2 i) (fun i => p1 i - p2 i)) hInnerLe (by grind)
      grind
    have hProdLe :
        sqNormR K (fun i => p1 i - p2 i) * sqNormR K (fun i => p1 i - p2 i) ≤
        sqNormR K (fun i => w1 i - w2 i) * sqNormR K (fun i => p1 i - p2 i) := by
      grind
    have hDiffNonneg :
        0 ≤ (sqNormR K (fun i => w1 i - w2 i) - sqNormR K (fun i => p1 i - p2 i)) *
            sqNormR K (fun i => p1 i - p2 i) := by
      grind
    have hDiv := rat_div_nonneg _ (sqNormR K (fun i => p1 i - p2 i)) hDiffNonneg hPPos
    have hSimp :
        ((sqNormR K (fun i => w1 i - w2 i) - sqNormR K (fun i => p1 i - p2 i)) *
         sqNormR K (fun i => p1 i - p2 i)) / sqNormR K (fun i => p1 i - p2 i) =
        sqNormR K (fun i => w1 i - w2 i) - sqNormR K (fun i => p1 i - p2 i) := by
      grind
    grind

-- =====================================================================
-- 9. Mandatory Broken-Variant Negative Controls (#11 + broken Farkas)
-- =====================================================================

-- Broken Variant #11: Successful observation cannot be promoted to universal theorem
theorem neg_ctrl_obs_to_universal :
    ¬ (∀ (P : Nat -> Prop), P 0 -> ∀ x : Nat, P x) := by
  intro hPromote
  have hAll := hPromote (fun n => n = 0) rfl
  have hBad : (1 : Nat) = 0 := hAll 1
  omega

-- Broken Farkas negative control: negative multiplier y < 0 can falsely "refute" a feasible system
theorem neg_ctrl_farkas_negative_y_unsound :
    ∃ (A : Nat -> Nat -> Rat) (b y w : Nat -> Rat),
      (∀ r, r < 1 -> sumR 1 (fun j => A r j * w j) ≤ b r) ∧
      (∀ j, j < 1 -> sumR 1 (fun r => y r * A r j) = 0) ∧
      sumR 1 (fun r => y r * b r) < 0 ∧
      y 0 < 0 := by
  refine ⟨fun _ _ => 0, fun _ => 1, fun _ => -1, fun _ => 0, ?_, ?_, ?_, ?_⟩
  · intro r hr; simp only [sumR]; grind
  · intro j hj; simp only [sumR]; grind
  · simp only [sumR]; grind
  · grind

end LoomWitness

#print axioms LoomWitness.sumR_add
#print axioms LoomWitness.sumR_scale_left
#print axioms LoomWitness.sumR_scale_right
#print axioms LoomWitness.sumR_swap
#print axioms LoomWitness.sumR_congr
#print axioms LoomWitness.sumR_le
#print axioms LoomWitness.sumR_nonneg
#print axioms LoomWitness.sumR_nonpos
#print axioms LoomWitness.sumR_zero
#print axioms LoomWitness.sumR_basis
#print axioms LoomWitness.rat_sq_nonneg
#print axioms LoomWitness.rat_mul_le_of_nonneg_left
#print axioms LoomWitness.rat_div_nonneg
#print axioms LoomWitness.rat_div_pos_of_pos
#print axioms LoomWitness.sqNormR_nonneg
#print axioms LoomWitness.sqNormR_eq_zero_imp
#print axioms LoomWitness.cauchy_schwarz_sq
#print axioms LoomWitness.lw_distinguishing_witness_refutation
#print axioms LoomWitness.lw_finite_minimal_distinguishing_witness
#print axioms LoomWitness.lw_minimal_distinguishing_witness_unique
#print axioms LoomWitness.lw01_farkas_soundness_nonneg_ge
#print axioms LoomWitness.lw01_farkas_soundness_unconstrained_le
#print axioms LoomWitness.scaleFMRow_valid
#print axioms LoomWitness.addFMRow_valid_elim
#print axioms LoomWitness.zeroFMRow_valid_elim
#print axioms LoomWitness.exists_between_lists
#print axioms LoomWitness.rat_fm_pos_step
#print axioms LoomWitness.rat_fm_neg_step
#print axioms LoomWitness.fourier_motzkin_dichotomy
#print axioms LoomWitness.lw02_farkas_completeness_general
#print axioms LoomWitness.lw03_interval_width_nonneg
#print axioms LoomWitness.lw03_interval_crossing_blocks_safe
#print axioms LoomWitness.mod4_add_gauge_step
#print axioms LoomWitness.z4_chain_holonomy_shift
#print axioms LoomWitness.lw04_z4_gauge_holonomy_invariant
#print axioms LoomWitness.lw05_diamond_meet_comm
#print axioms LoomWitness.lw05_diamond_meet_assoc
#print axioms LoomWitness.lw05_diamond_meet_idem
#print axioms LoomWitness.lw05_diamond_meet_le_left
#print axioms LoomWitness.lw05_diamond_meet_le_right
#print axioms LoomWitness.lw05_diamond_meet_greatest
#print axioms LoomWitness.lw05_diamond_incomparable_repro_repl
#print axioms LoomWitness.lw05_dep_glb_monotone_append
#print axioms LoomWitness.lw05_non_promotion_measured_to_proved
#print axioms LoomWitness.lw06_proj_pressure_nonneg
#print axioms LoomWitness.lw06_proj_pressure_zero_iff_feasible
#print axioms LoomWitness.lw06_euclidean_projection_nonexpansive
#print axioms LoomWitness.neg_ctrl_obs_to_universal
#print axioms LoomWitness.neg_ctrl_farkas_negative_y_unsound
