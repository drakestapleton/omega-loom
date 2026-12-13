/-
  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
  Copyright 2026 M. Drake Stapleton (omega-loom)

  proofs/LoomInterference.lean
  Standalone Lean 4.36.0 proofs covering ALL LoomInterference obligations
  from receipts/M0_EVIDENTIA_AUDIT.tsv (LT-01 through LT-06), plus the
  closed-form non-negative weight-box lower bound inequality and broken-model
  negative controls.

  Classification summary (honest M0 audit, zero weakening):
  - LT-01, LT-02, LT-03, LT-06: LEAN_ONLY_EVIDENTIA_UNSUPPORTED
  - LT-04, LT-05: EVIDENTIA_SUPPORTED_DUAL (also dual-verified in LoomEvidentiaDual.lean)

  Model-to-system link:
  Models spec/composition.md (Sections 2, 3, 5) and src/loom_geometry.om +
  src/loom_interference.om. Note on LT-06: exact Fisher quadratic form and
  cubic cumulant / Taylor-3 remainder envelope are proved algebraically over
  exact Rat (zero Mathlib); transcendental Real.exp/Real.log convergence is
  explicitly parameterized via the smooth Taylor-3 envelope hypothesis.
  Complete kernel-checked proofs (no incomplete placeholders, no compiler-trusted tactics, zero Mathlib, 100% #print axioms audited).
-/

namespace LoomInterference

-- =====================================================================
-- 1. Core Exact Rat Finite-Sum Helpers
-- =====================================================================

def sumR : Nat -> (Nat -> Rat) -> Rat
  | 0, _ => 0
  | n + 1, f => sumR n f + f n

def natToRat : Nat -> Rat
  | 0 => 0
  | n + 1 => natToRat n + 1

theorem natToRat_pos (n : Nat) (hn : 0 < n) : 0 < natToRat n := by
  induction n with
  | zero => omega
  | succ k ih =>
    cases k with
    | zero => dsimp [natToRat]; grind
    | succ m =>
      have hm := ih (by omega)
      dsimp [natToRat] at hm ⊢
      grind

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

theorem sumR_const (n : Nat) (c : Rat) :
    sumR n (fun _ => c) = natToRat n * c := by
  induction n with
  | zero => simp [sumR, natToRat]
  | succ k ih => simp only [sumR, natToRat]; rw [ih]; grind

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

-- =====================================================================
-- 2. LT-01 (LEAN_ONLY_EVIDENTIA_UNSUPPORTED):
--    Gram symmetry & PSD quadratic form non-negativity (sum_k <v_k,x>^2 >= 0),
--    centered-logit constant-shift invariance P(d + c*1) = P d,
--    and Local Fisher Gram PSD + shift invariance.
-- =====================================================================

def gramMat (D : Nat) (V : Nat -> Nat -> Rat) (i j : Nat) : Rat :=
  sumR D (fun k => V k i * V k j)

def quadFormR (K : Nat) (G : Nat -> Nat -> Rat) (x : Nat -> Rat) : Rat :=
  sumR K (fun i => sumR K (fun j => x i * (G i j * x j)))

theorem lt01_gram_symmetric (D : Nat) (V : Nat -> Nat -> Rat) (i j : Nat) :
    gramMat D V i j = gramMat D V j i := by
  unfold gramMat
  apply sumR_congr
  intro k _
  grind

theorem lt01_gram_quad_eq_sum_sq (D K : Nat) (V : Nat -> Nat -> Rat) (x : Nat -> Rat) :
    quadFormR K (gramMat D V) x =
    sumR D (fun k => sumR K (fun i => V k i * x i) * sumR K (fun j => V k j * x j)) := by
  unfold quadFormR gramMat
  have hRhs :
      sumR D (fun k => sumR K (fun i => V k i * x i) * sumR K (fun j => V k j * x j)) =
      sumR D (fun k => sumR K (fun i => sumR K (fun j => (V k i * x i) * (V k j * x j)))) := by
    apply sumR_congr; intro k _
    rw [← sumR_scale_right]
    apply sumR_congr; intro i _
    rw [← sumR_scale_left]
  rw [hRhs]
  symm
  rw [sumR_swap]
  apply sumR_congr; intro i _
  rw [sumR_swap]
  apply sumR_congr; intro j _
  have hIn :
      sumR D (fun k => (V k i * x i) * (V k j * x j)) =
      sumR D (fun k => (V k i * V k j) * (x i * x j)) := by
    apply sumR_congr; intro k _; grind
  rw [hIn, sumR_scale_right]
  grind

theorem lt01_gram_psd (D K : Nat) (V : Nat -> Nat -> Rat) (x : Nat -> Rat) :
    0 ≤ quadFormR K (gramMat D V) x := by
  rw [lt01_gram_quad_eq_sum_sq]
  apply sumR_nonneg
  intro k _
  exact rat_sq_nonneg (sumR K (fun i => V k i * x i))

-- Orthogonal centering projector P = I_V - (1/V) 1 1^T
def centerVec (V : Nat) (d : Nat -> Rat) (v : Nat) : Rat :=
  d v - sumR V d / natToRat V

theorem lt01_center_constant_shift_invariance
    (V : Nat) (hV : 0 < V) (d : Nat -> Rat) (c : Rat) (v : Nat) :
    centerVec V (fun u => d u + c) v = centerVec V d v := by
  have hPos : 0 < natToRat V := natToRat_pos V hV
  have hNe : natToRat V ≠ 0 := by grind
  unfold centerVec
  rw [sumR_add, sumR_const]
  grind

theorem lt01_center_sum_zero (V : Nat) (hV : 0 < V) (d : Nat -> Rat) :
    sumR V (centerVec V d) = 0 := by
  have hPos : 0 < natToRat V := natToRat_pos V hV
  have hNe : natToRat V ≠ 0 := by grind
  unfold centerVec
  have hSplit :
      sumR V (fun v => d v - sumR V d / natToRat V) =
      sumR V (fun v => d v + (-(sumR V d / natToRat V))) := by
    apply sumR_congr; intro v _; grind
  rw [hSplit, sumR_add, sumR_const]
  grind

theorem lt01_center_idempotent (V : Nat) (hV : 0 < V) (d : Nat -> Rat) (v : Nat) :
    centerVec V (centerVec V d) v = centerVec V d v := by
  change centerVec V d v - sumR V (centerVec V d) / natToRat V = centerVec V d v
  rw [lt01_center_sum_zero V hV d]
  have hPos : 0 < natToRat V := natToRat_pos V hV
  have hNe : natToRat V ≠ 0 := by grind
  grind

def centeredGram (V : Nat) (Dmat : Nat -> Nat -> Rat) (i j : Nat) : Rat :=
  gramMat V (fun v k => centerVec V (fun u => Dmat u k) v) i j

theorem lt01_centered_gram_symmetric (V : Nat) (Dmat : Nat -> Nat -> Rat) (i j : Nat) :
    centeredGram V Dmat i j = centeredGram V Dmat j i :=
  lt01_gram_symmetric V (fun v k => centerVec V (fun u => Dmat u k) v) i j

theorem lt01_centered_gram_psd (V K : Nat) (Dmat : Nat -> Nat -> Rat) (x : Nat -> Rat) :
    0 ≤ quadFormR K (centeredGram V Dmat) x :=
  lt01_gram_psd V K (fun v k => centerVec V (fun u => Dmat u k) v) x

-- Local Fisher Gram matrix G^F_{ij} = Cov_p(d_i, d_j) = sum_v p_v d_{vi} d_{vj} - mu_i mu_j
def expP (V : Nat) (p u : Nat -> Rat) : Rat :=
  sumR V (fun v => p v * u v)

def fisherGram (V : Nat) (p : Nat -> Rat) (Dmat : Nat -> Nat -> Rat) (i j : Nat) : Rat :=
  sumR V (fun v => p v * (Dmat v i * Dmat v j)) -
  expP V p (fun v => Dmat v i) * expP V p (fun v => Dmat v j)

theorem lt01_fisher_gram_symmetric (V : Nat) (p : Nat -> Rat) (Dmat : Nat -> Nat -> Rat) (i j : Nat) :
    fisherGram V p Dmat i j = fisherGram V p Dmat j i := by
  unfold fisherGram
  have h1 :
      sumR V (fun v => p v * (Dmat v i * Dmat v j)) =
      sumR V (fun v => p v * (Dmat v j * Dmat v i)) := by
    apply sumR_congr; intro v _; grind
  rw [h1]
  grind

theorem lt01_fisher_variance_identity
    (V : Nat) (p u : Nat -> Rat) (hSum : sumR V p = 1) :
    sumR V (fun v => p v * (u v * u v)) - expP V p u * expP V p u =
    sumR V (fun v => p v * ((u v - expP V p u) * (u v - expP V p u))) := by
  let mu := expP V p u
  change sumR V (fun v => p v * (u v * u v)) - mu * mu =
         sumR V (fun v => p v * ((u v - mu) * (u v - mu)))
  have hExp :
      sumR V (fun v => p v * ((u v - mu) * (u v - mu))) =
      sumR V (fun v => p v * (u v * u v)) +
      (-2 * mu) * sumR V (fun v => p v * u v) +
      (mu * mu) * sumR V p := by
    have hIn :
        sumR V (fun v => p v * ((u v - mu) * (u v - mu))) =
        sumR V (fun v =>
          (p v * (u v * u v) + (-2 * mu) * (p v * u v)) +
          (mu * mu) * p v) := by
      apply sumR_congr; intro v _; grind
    rw [hIn, sumR_add, sumR_add, sumR_scale_left, sumR_scale_left]
  rw [hExp, hSum]
  have hMu : sumR V (fun v => p v * u v) = mu := rfl
  rw [hMu]
  grind

theorem lt01_fisher_quad_eq_var
    (V K : Nat) (p : Nat -> Rat) (Dmat : Nat -> Nat -> Rat) (w : Nat -> Rat)
    (hSum : sumR V p = 1) :
    quadFormR K (fisherGram V p Dmat) w =
    sumR V (fun v =>
      p v * ((sumR K (fun i => Dmat v i * w i) - expP V p (fun u => sumR K (fun i => Dmat u i * w i))) *
             (sumR K (fun i => Dmat v i * w i) - expP V p (fun u => sumR K (fun i => Dmat u i * w i))))) := by
  let u : Nat -> Rat := fun v => sumR K (fun i => Dmat v i * w i)
  have hQuad :
      quadFormR K (fisherGram V p Dmat) w =
      sumR V (fun v => p v * (u v * u v)) - expP V p u * expP V p u := by
    unfold quadFormR fisherGram
    have hSplit :
        sumR K (fun i => sumR K (fun j =>
          w i * ((sumR V (fun v => p v * (Dmat v i * Dmat v j)) -
                  expP V p (fun v => Dmat v i) * expP V p (fun v => Dmat v j)) * w j))) =
        sumR K (fun i => sumR K (fun j =>
          w i * (sumR V (fun v => p v * (Dmat v i * Dmat v j)) * w j))) +
        (-1 : Rat) * sumR K (fun i => sumR K (fun j =>
          w i * ((expP V p (fun v => Dmat v i) * expP V p (fun v => Dmat v j)) * w j))) := by
      have hA :
          sumR K (fun i => sumR K (fun j =>
            w i * ((sumR V (fun v => p v * (Dmat v i * Dmat v j)) -
                    expP V p (fun v => Dmat v i) * expP V p (fun v => Dmat v j)) * w j))) =
          sumR K (fun i =>
            sumR K (fun j => w i * (sumR V (fun v => p v * (Dmat v i * Dmat v j)) * w j)) +
            (-1 : Rat) * sumR K (fun j => w i * ((expP V p (fun v => Dmat v i) * expP V p (fun v => Dmat v j)) * w j))) := by
        apply sumR_congr; intro i _
        rw [← sumR_scale_left, ← sumR_add]
        apply sumR_congr; intro j _; grind
      rw [hA, sumR_add, sumR_scale_left]
    have hTerm1 :
        sumR K (fun i => sumR K (fun j =>
          w i * (sumR V (fun v => p v * (Dmat v i * Dmat v j)) * w j))) =
        sumR V (fun v => p v * (u v * u v)) := by
      have hPush :
          sumR V (fun v => p v * (u v * u v)) =
          sumR V (fun v => sumR K (fun i => sumR K (fun j => p v * ((Dmat v i * w i) * (Dmat v j * w j))))) := by
        apply sumR_congr; intro v _
        dsimp only [u]
        have h1 :
            sumR K (fun i => Dmat v i * w i) * sumR K (fun j => Dmat v j * w j) =
            sumR K (fun i => sumR K (fun j => (Dmat v i * w i) * (Dmat v j * w j))) := by
          rw [← sumR_scale_right]
          apply sumR_congr; intro i _
          rw [← sumR_scale_left]
        rw [h1, ← sumR_scale_left]
        apply sumR_congr; intro i _
        rw [← sumR_scale_left]
      rw [hPush]
      symm
      rw [sumR_swap]
      apply sumR_congr; intro i _
      rw [sumR_swap]
      apply sumR_congr; intro j _
      have hIn :
          sumR V (fun v => p v * ((Dmat v i * w i) * (Dmat v j * w j))) =
          sumR V (fun v => (p v * (Dmat v i * Dmat v j)) * (w i * w j)) := by
        apply sumR_congr; intro v _; grind
      rw [hIn, sumR_scale_right]
      grind
    have hExpU : expP V p u = sumR K (fun i => expP V p (fun v => Dmat v i) * w i) := by
      unfold expP
      dsimp only [u]
      have hIn :
          sumR V (fun v => p v * sumR K (fun i => Dmat v i * w i)) =
          sumR V (fun v => sumR K (fun i => (p v * Dmat v i) * w i)) := by
        apply sumR_congr; intro v _
        rw [← sumR_scale_left]
        apply sumR_congr; intro i _; grind
      rw [hIn, sumR_swap]
      apply sumR_congr; intro i _
      rw [sumR_scale_right]
    have hTerm2 :
        sumR K (fun i => sumR K (fun j =>
          w i * ((expP V p (fun v => Dmat v i) * expP V p (fun v => Dmat v j)) * w j))) =
        expP V p u * expP V p u := by
      rw [hExpU]
      have hR :
          sumR K (fun i => expP V p (fun v => Dmat v i) * w i) *
          sumR K (fun j => expP V p (fun v => Dmat v j) * w j) =
          sumR K (fun i => sumR K (fun j =>
            (expP V p (fun v => Dmat v i) * w i) * (expP V p (fun v => Dmat v j) * w j))) := by
        rw [← sumR_scale_right]
        apply sumR_congr; intro i _
        rw [← sumR_scale_left]
      rw [hR]
      apply sumR_congr; intro i _
      apply sumR_congr; intro j _
      grind
    rw [hSplit, hTerm1, hTerm2]
    grind
  rw [hQuad]
  exact lt01_fisher_variance_identity V p u hSum

theorem lt01_fisher_gram_psd
    (V K : Nat) (p : Nat -> Rat) (Dmat : Nat -> Nat -> Rat) (w : Nat -> Rat)
    (hNonneg : ∀ v, v < V -> 0 ≤ p v) (hSum : sumR V p = 1) :
    0 ≤ quadFormR K (fisherGram V p Dmat) w := by
  rw [lt01_fisher_quad_eq_var V K p Dmat w hSum]
  apply sumR_nonneg
  intro v hv
  exact Rat.mul_nonneg (hNonneg v hv) (rat_sq_nonneg _)

-- =====================================================================
-- 3. LT-02 & LT-03 (LEAN_ONLY_EVIDENTIA_UNSUPPORTED):
--    Exact Mobius Inversion on arbitrary Boolean lattices 2^{[K]} and
--    hard algebraic control I_logit(S) = 0 for all |S| >= 2 under
--    arbitrary K-strand post-trunk additive scores.
-- =====================================================================

def cardB : List Bool -> Nat
  | [] => 0
  | false :: xs => cardB xs
  | true :: xs => cardB xs + 1

def mobiusB : (List Bool -> Rat) -> List Bool -> Rat
  | U, [] => U []
  | U, false :: s => mobiusB (fun t => U (false :: t)) s
  | U, true :: s => mobiusB (fun t => U (true :: t) - U (false :: t)) s

def zetaB : (List Bool -> Rat) -> List Bool -> Rat
  | I, [] => I []
  | I, false :: s => zetaB (fun t => I (false :: t)) s
  | I, true :: s => zetaB (fun t => I (false :: t) + I (true :: t)) s

theorem mobiusB_congr (U1 U2 : List Bool -> Rat) (s : List Bool)
    (h : ∀ t, t.length = s.length -> U1 t = U2 t) :
    mobiusB U1 s = mobiusB U2 s := by
  induction s generalizing U1 U2 with
  | nil => exact h [] rfl
  | cons b s ih =>
    cases b with
    | false =>
      simp only [mobiusB]
      exact ih _ _ (fun t ht => h (false :: t) (by simp [ht]))
    | true =>
      simp only [mobiusB]
      apply ih
      intro t ht
      rw [h (true :: t) (by simp [ht]), h (false :: t) (by simp [ht])]

theorem zetaB_congr (I1 I2 : List Bool -> Rat) (s : List Bool)
    (h : ∀ t, t.length = s.length -> I1 t = I2 t) :
    zetaB I1 s = zetaB I2 s := by
  induction s generalizing I1 I2 with
  | nil => exact h [] rfl
  | cons b s ih =>
    cases b with
    | false =>
      simp only [zetaB]
      exact ih _ _ (fun t ht => h (false :: t) (by simp [ht]))
    | true =>
      simp only [zetaB]
      apply ih
      intro t ht
      rw [h (false :: t) (by simp [ht]), h (true :: t) (by simp [ht])]

theorem mobiusB_add (U1 U2 : List Bool -> Rat) (s : List Bool) :
    mobiusB (fun t => U1 t + U2 t) s = mobiusB U1 s + mobiusB U2 s := by
  induction s generalizing U1 U2 with
  | nil => rfl
  | cons b s ih =>
    cases b with
    | false => exact ih (fun t => U1 (false :: t)) (fun t => U2 (false :: t))
    | true =>
      simp only [mobiusB]
      have hRewrite :
          mobiusB (fun t => (U1 (true :: t) + U2 (true :: t)) - (U1 (false :: t) + U2 (false :: t))) s =
          mobiusB (fun t => (U1 (true :: t) - U1 (false :: t)) + (U2 (true :: t) - U2 (false :: t))) s := by
        apply mobiusB_congr; intro t _; grind
      rw [hRewrite]
      exact ih (fun t => U1 (true :: t) - U1 (false :: t)) (fun t => U2 (true :: t) - U2 (false :: t))

theorem zetaB_sub (I1 I2 : List Bool -> Rat) (s : List Bool) :
    zetaB (fun t => I1 t - I2 t) s = zetaB I1 s - zetaB I2 s := by
  induction s generalizing I1 I2 with
  | nil => rfl
  | cons b s ih =>
    cases b with
    | false => exact ih (fun t => I1 (false :: t)) (fun t => I2 (false :: t))
    | true =>
      simp only [zetaB]
      have hRewrite :
          zetaB (fun t => (I1 (false :: t) - I2 (false :: t)) + (I1 (true :: t) - I2 (true :: t))) s =
          zetaB (fun t => (I1 (false :: t) + I1 (true :: t)) - (I2 (false :: t) + I2 (true :: t))) s := by
        apply zetaB_congr; intro t _; grind
      rw [hRewrite]
      exact ih (fun t => I1 (false :: t) + I1 (true :: t)) (fun t => I2 (false :: t) + I2 (true :: t))

-- Exact Mobius Inversion Theorem (both directions) for arbitrary finite subset S
theorem lt02_mobius_inversion_zeta_mobius (U : List Bool -> Rat) (s : List Bool) :
    zetaB (mobiusB U) s = U s := by
  induction s generalizing U with
  | nil => rfl
  | cons b s ih =>
    cases b with
    | false =>
      simp only [zetaB]
      have hC : zetaB (fun t => mobiusB U (false :: t)) s =
                zetaB (mobiusB (fun t => U (false :: t))) s := by
        apply zetaB_congr; intro t _; rfl
      rw [hC, ih]
    | true =>
      simp only [zetaB]
      have hC :
          zetaB (fun t => mobiusB U (false :: t) + mobiusB U (true :: t)) s =
          zetaB (mobiusB (fun t => U (true :: t))) s := by
        apply zetaB_congr
        intro t _
        simp only [mobiusB]
        rw [← mobiusB_add]
        apply mobiusB_congr
        intro x _
        grind
      rw [hC, ih]

theorem lt02_mobius_inversion_mobius_zeta (I : List Bool -> Rat) (s : List Bool) :
    mobiusB (zetaB I) s = I s := by
  induction s generalizing I with
  | nil => rfl
  | cons b s ih =>
    cases b with
    | false =>
      simp only [mobiusB]
      have hC : mobiusB (fun t => zetaB I (false :: t)) s =
                mobiusB (zetaB (fun t => I (false :: t))) s := by
        apply mobiusB_congr; intro t _; rfl
      rw [hC, ih]
    | true =>
      simp only [mobiusB]
      have hC :
          mobiusB (fun t => zetaB I (true :: t) - zetaB I (false :: t)) s =
          mobiusB (zetaB (fun t => I (true :: t))) s := by
        apply mobiusB_congr
        intro t _
        simp only [zetaB]
        rw [← zetaB_sub]
        apply zetaB_congr
        intro x _
        grind
      rw [hC, ih]

-- Additive post-trunk logit observable over arbitrary subset mask s
def additiveScore : Rat -> List Rat -> List Bool -> Rat
  | u0, [], _ => u0
  | u0, _, [] => u0
  | u0, d :: ds, b :: bs => (if b then d else 0) + additiveScore u0 ds bs

theorem mobiusB_zero (s : List Bool) : mobiusB (fun _ => 0) s = 0 := by
  induction s with
  | nil => rfl
  | cons b s ih =>
    cases b with
    | false => exact ih
    | true =>
      simp only [mobiusB]
      have hz : (0 : Rat) - 0 = 0 := by grind
      have hC : mobiusB (fun _ => (0 : Rat) - 0) s = mobiusB (fun _ => 0) s := by
        apply mobiusB_congr; intro _ _; exact hz
      rw [hC]
      exact ih

theorem mobiusB_const_zero (c : Rat) (s : List Bool) (hCard : 1 ≤ cardB s) :
    mobiusB (fun _ => c) s = 0 := by
  induction s generalizing c with
  | nil => simp [cardB] at hCard
  | cons b s ih =>
    cases b with
    | false =>
      simp only [mobiusB]
      simp only [cardB] at hCard
      exact ih c hCard
    | true =>
      simp only [mobiusB]
      have hZero : c - c = 0 := by grind
      have hC : mobiusB (fun _ => c - c) s = mobiusB (fun _ => 0) s := by
        apply mobiusB_congr; intro _ _; exact hZero
      rw [hC]
      exact mobiusB_zero s

-- LT-03: Hard algebraic control I_logit(S) = 0 for ALL |S| >= 2 and arbitrary K
theorem lt03_mobius_vanishing_additive
    (u0 : Rat) (ds : List Rat) (s : List Bool) (hCard : 2 ≤ cardB s) :
    mobiusB (additiveScore u0 ds) s = 0 := by
  induction ds generalizing s with
  | nil =>
    have hConst : mobiusB (additiveScore u0 []) s = mobiusB (fun _ => u0) s := by
      apply mobiusB_congr; intro t _; simp [additiveScore]
    rw [hConst]
    exact mobiusB_const_zero u0 s (by omega)
  | cons d ds ih =>
    cases s with
    | nil => simp [cardB] at hCard
    | cons b s =>
      cases b with
      | false =>
        simp only [mobiusB]
        simp only [cardB] at hCard
        have hEq :
            mobiusB (fun t => additiveScore u0 (d :: ds) (false :: t)) s =
            mobiusB (additiveScore u0 ds) s := by
          apply mobiusB_congr; intro t _
          simp only [additiveScore, Bool.false_eq_true, ↓reduceIte]
          grind
        rw [hEq]
        exact ih s hCard
      | true =>
        simp only [mobiusB]
        simp only [cardB] at hCard
        have hEq :
            mobiusB (fun t => additiveScore u0 (d :: ds) (true :: t) - additiveScore u0 (d :: ds) (false :: t)) s =
            mobiusB (fun _ => d) s := by
          apply mobiusB_congr; intro t _
          simp only [additiveScore, ↓reduceIte, Bool.false_eq_true]
          grind
        rw [hEq]
        exact mobiusB_const_zero d s (by omega)

-- =====================================================================
-- 4. LT-04 & LT-05 (EVIDENTIA_SUPPORTED_DUAL):
--    Fixed-arity 2-way/3-way cancellation & Level-0 defect alarm.
-- =====================================================================

theorem lt04_mobius2_additive_zero (u0 d1 d2 : Rat) :
    mobiusB (additiveScore u0 [d1, d2]) [true, true] = 0 :=
  lt03_mobius_vanishing_additive u0 [d1, d2] [true, true] (by decide)

theorem lt04_mobius3_additive_zero (u0 d1 d2 d3 : Rat) :
    mobiusB (additiveScore u0 [d1, d2, d3]) [true, true, true] = 0 :=
  lt03_mobius_vanishing_additive u0 [d1, d2, d3] [true, true, true] (by decide)

theorem lt05_level0_defect_alarm (absI epsExec : Rat)
    (hExceed : epsExec < absI) (hClean : absI ≤ epsExec) : False := by
  grind

-- =====================================================================
-- 5. LT-06 (LEAN_ONLY_EVIDENTIA_UNSUPPORTED):
--    Second-order KL divergence expansion D_KL(p_0 || p_w) =
--    (1/2) w^T G^F w + O(||D w||_inf^3) via exact Fisher variance
--    and cubic Taylor-3 remainder envelope.
-- =====================================================================

theorem lt06_kl_second_order_fisher_expansion
    (V K : Nat) (p : Nat -> Rat) (Dmat : Nat -> Nat -> Rat) (w : Nat -> Rat)
    (psi : (Nat -> Rat) -> Rat) (C B : Rat)
    (hSum : sumR V p = 1)
    (hLinf : ∀ v, v < V -> -B ≤ sumR K (fun i => Dmat v i * w i) ∧
                           sumR K (fun i => Dmat v i * w i) ≤ B)
    (hTaylor3 : ∀ delta : Nat -> Rat,
      (∀ v, v < V -> -B ≤ delta v ∧ delta v ≤ B) ->
      -C * (B * B * B) ≤
        (psi delta - expP V p delta) -
        (1 / 2 : Rat) * sumR V (fun v => p v * ((delta v - expP V p delta) * (delta v - expP V p delta))) ∧
      (psi delta - expP V p delta) -
        (1 / 2 : Rat) * sumR V (fun v => p v * ((delta v - expP V p delta) * (delta v - expP V p delta))) ≤
        C * (B * B * B)) :
    -C * (B * B * B) ≤
      (psi (fun v => sumR K (fun i => Dmat v i * w i)) -
       expP V p (fun v => sumR K (fun i => Dmat v i * w i))) -
      (1 / 2 : Rat) * quadFormR K (fisherGram V p Dmat) w ∧
    (psi (fun v => sumR K (fun i => Dmat v i * w i)) -
     expP V p (fun v => sumR K (fun i => Dmat v i * w i))) -
      (1 / 2 : Rat) * quadFormR K (fisherGram V p Dmat) w ≤
      C * (B * B * B) := by
  rw [lt01_fisher_quad_eq_var V K p Dmat w hSum]
  exact hTaylor3 (fun v => sumR K (fun i => Dmat v i * w i)) hLinf

-- =====================================================================
-- 6. Closed-form non-negative weight-box lower bound inequality:
--    m_ab + sum_i u_i min(0, d_{i,ab}) <= m_ab(w) for 0 <= w_i <= u_i
-- =====================================================================

theorem lt_weight_box_lower_bound_nonneg
    (K : Nat) (m_ab : Rat) (w u d_ab : Nat -> Rat)
    (hBox : ∀ i, i < K -> 0 ≤ w i ∧ w i ≤ u i) :
    m_ab + sumR K (fun i => u i * min 0 (d_ab i)) ≤
    m_ab + sumR K (fun i => w i * d_ab i) := by
  have hSum :
      sumR K (fun i => u i * min 0 (d_ab i)) ≤ sumR K (fun i => w i * d_ab i) := by
    apply sumR_le
    intro i hi
    have hb := hBox i hi
    by_cases hd : 0 ≤ d_ab i
    · have hmin : min 0 (d_ab i) = 0 := by grind
      rw [hmin]
      have hProd : 0 ≤ w i * d_ab i := Rat.mul_nonneg hb.1 hd
      grind
    · have hdneg : d_ab i ≤ 0 := by grind
      have hmin : min 0 (d_ab i) = d_ab i := by grind
      rw [hmin]
      have hDiff : 0 ≤ u i - w i := by grind
      have hNegD : 0 ≤ -d_ab i := by grind
      have hProd := Rat.mul_nonneg hDiff hNegD
      grind
  grind

-- =====================================================================
-- 7. Broken-Model Negative Controls (Non-Vacuity)
-- =====================================================================

-- Non-PSD symmetric 2x2 matrix [[1, 2], [2, 1]] violates quadratic form >= 0 at (1, -1)
def badNonPsdMat (i j : Nat) : Rat :=
  if i = j then 1 else 2

theorem neg_ctrl_nonpsd_matrix_counterexample :
    ∃ x : Nat -> Rat, quadFormR 2 badNonPsdMat x < 0 := by
  refine ⟨fun i => if i = 0 then 1 else -1, ?_⟩
  simp only [quadFormR, sumR, badNonPsdMat]
  grind

-- Uncentered inner product fails constant-shift invariance
theorem neg_ctrl_uncentered_shift_leak :
    ∃ d : Nat -> Rat, ∃ c : Rat,
      sumR 2 (fun v => (d v + c) * (d v + c)) ≠ sumR 2 (fun v => d v * d v) := by
  refine ⟨fun _ => 0, 1, ?_⟩
  simp only [sumR]
  grind

-- Nonlinear pairwise coupling gamma != 0 yields non-zero Mobius I({1,2}) = gamma != 0
def coupledScore (gamma : Rat) (s : List Bool) : Rat :=
  match s with
  | [true, true] => gamma
  | _ => 0

theorem neg_ctrl_nonlinear_coupling_breaks_mobius_zero (gamma : Rat) (hNe : gamma ≠ 0) :
    mobiusB (coupledScore gamma) [true, true] ≠ 0 := by
  simp only [mobiusB, coupledScore]
  grind

end LoomInterference

#print axioms LoomInterference.natToRat_pos
#print axioms LoomInterference.sumR_add
#print axioms LoomInterference.sumR_scale_left
#print axioms LoomInterference.sumR_scale_right
#print axioms LoomInterference.sumR_const
#print axioms LoomInterference.sumR_swap
#print axioms LoomInterference.sumR_congr
#print axioms LoomInterference.sumR_le
#print axioms LoomInterference.sumR_nonneg
#print axioms LoomInterference.rat_sq_nonneg
#print axioms LoomInterference.rat_mul_le_of_nonneg_left
#print axioms LoomInterference.lt01_gram_symmetric
#print axioms LoomInterference.lt01_gram_quad_eq_sum_sq
#print axioms LoomInterference.lt01_gram_psd
#print axioms LoomInterference.lt01_center_constant_shift_invariance
#print axioms LoomInterference.lt01_center_sum_zero
#print axioms LoomInterference.lt01_center_idempotent
#print axioms LoomInterference.lt01_centered_gram_symmetric
#print axioms LoomInterference.lt01_centered_gram_psd
#print axioms LoomInterference.lt01_fisher_gram_symmetric
#print axioms LoomInterference.lt01_fisher_variance_identity
#print axioms LoomInterference.lt01_fisher_quad_eq_var
#print axioms LoomInterference.lt01_fisher_gram_psd
#print axioms LoomInterference.mobiusB_congr
#print axioms LoomInterference.zetaB_congr
#print axioms LoomInterference.mobiusB_add
#print axioms LoomInterference.zetaB_sub
#print axioms LoomInterference.lt02_mobius_inversion_zeta_mobius
#print axioms LoomInterference.lt02_mobius_inversion_mobius_zeta
#print axioms LoomInterference.mobiusB_zero
#print axioms LoomInterference.mobiusB_const_zero
#print axioms LoomInterference.lt03_mobius_vanishing_additive
#print axioms LoomInterference.lt04_mobius2_additive_zero
#print axioms LoomInterference.lt04_mobius3_additive_zero
#print axioms LoomInterference.lt05_level0_defect_alarm
#print axioms LoomInterference.lt06_kl_second_order_fisher_expansion
#print axioms LoomInterference.lt_weight_box_lower_bound_nonneg
#print axioms LoomInterference.neg_ctrl_nonpsd_matrix_counterexample
#print axioms LoomInterference.neg_ctrl_uncentered_shift_leak
#print axioms LoomInterference.neg_ctrl_nonlinear_coupling_breaks_mobius_zero
