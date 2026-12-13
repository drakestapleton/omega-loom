/-!
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
Copyright 2026 M. Drake Stapleton (Omega Loom)

# LoomWeightSurgeryBridge.lean -- Formal Bridge from Principia #64, #300, #588
# and Omega Conductor Rank-1 Row-1178 to Omega Loom M1-M3 & M10 Crystallization

Model-to-system link:
- Formally promotes the Loom-bound weight-surgery ancestry edges into kernel-checked
  Lean 4.36.0 `basis=code-proof` theorems:
  1. Paper #64 (`doi:10.5281/zenodo.24729385`, Welch superposition & ReLU co-trigger bound)
     -> `omega-loom` M1/M2 post-trunk linear superposition (`proofs/LoomInterference.lean`
     Gram PSD `G^H`/`G^C`/`G^F`, `proofs/LoomComposition.lean` Cauchy-Schwarz & box margin).
  2. Paper #300 (`doi:10.5281/zenodo.24807457`, 17-prime Eisenstein RNS `M_17 > 2^122`)
     -> `omega-loom` M3 Q28 integer interval & Farkas infeasibility certificate
     (`proofs/LoomComposition.lean`, `receipts/M3_DECISION_CERTIFICATES_RECEIPT.md`).
  3. Paper #588 (`doi:10.5281/zenodo.25129951`, zero-gradient closed-form reversible
     projection edit) -> `omega-loom` M10 zero-gradient rank-1 local synthesis
     (`receipts/M11_PRINCIPIA_SYNTHESIS_RECEIPT.md#L40`, 0 protected flips).
  4. Omega Conductor `rank1-row1178` (`OLLMSP01` dormant rank-1 edit `W_D = e_j v^T`)
     -> `omega-loom` M10 `OLLMSP02` strand composition (`l_w(z) = l_0(z) + D(z) w`,
     exact algebraic embedding, dormant 0-flip invariance, rollback via `w_K = 0`,
     and 2nd-order Mobius zero preservation).
- Standalone Lean 4.36.0 (zero Mathlib, no incomplete placeholders, no compiler-trusted tactics, standard core
  axioms only, 6 broken-model negative controls `neg_ctrl_*`).
-/

namespace LoomWeightSurgeryBridge

-- ============================================================================
-- 1. Exact Rat & Int Finite-Sum Primitives (Matching LoomInterference & LoomComposition)
-- ============================================================================

def sumR : Nat → (Nat → Rat) → Rat
  | 0, _ => 0
  | n + 1, f => sumR n f + f n

def sumZ : Nat → (Nat → Int) → Int
  | 0, _ => 0
  | n + 1, f => sumZ n f + f n

def dotR (n : Nat) (a b : Nat → Rat) : Rat :=
  sumR n (fun i => a i * b i)

def sqNormR (n : Nat) (a : Nat → Rat) : Rat :=
  dotR n a a

def gramMat (D : Nat) (V : Nat → Nat → Rat) (i j : Nat) : Rat :=
  sumR D (fun k => V k i * V k j)

def quadFormR (K : Nat) (G : Nat → Nat → Rat) (w : Nat → Rat) : Rat :=
  sumR K (fun i => sumR K (fun j => w i * G i j * w j))

def composeLogit (K : Nat) (l0 : Rat) (Drow : Nat → Rat) (w : Nat → Rat) : Rat :=
  l0 + sumR K (fun i => Drow i * w i)

def composedMargin (K : Nat) (m0 : Rat) (w delta : Nat → Rat) : Rat :=
  m0 + sumR K (fun i => w i * delta i)

def boxLowerBound (K : Nat) (m0 : Rat) (wMin wMax delta : Nat → Rat) : Rat :=
  m0 + sumR K (fun i => if 0 ≤ delta i then wMin i * delta i else wMax i * delta i)

theorem sumR_add (n : Nat) (f g : Nat → Rat) :
    sumR n (fun i => f i + g i) = sumR n f + sumR n g := by
  induction n with
  | zero => simp [sumR]; grind
  | succ k ih => simp only [sumR]; rw [ih]; grind

theorem sumR_sub (n : Nat) (f g : Nat → Rat) :
    sumR n (fun i => f i - g i) = sumR n f - sumR n g := by
  induction n with
  | zero => simp [sumR]; grind
  | succ k ih => simp only [sumR]; rw [ih]; grind

theorem sumR_scale_left (n : Nat) (c : Rat) (f : Nat → Rat) :
    sumR n (fun i => c * f i) = c * sumR n f := by
  induction n with
  | zero => simp [sumR]
  | succ k ih => simp only [sumR]; rw [ih]; grind

theorem sumR_scale_right (n : Nat) (f : Nat → Rat) (c : Rat) :
    sumR n (fun i => f i * c) = sumR n f * c := by
  induction n with
  | zero => simp [sumR]
  | succ k ih => simp only [sumR]; rw [ih]; grind

theorem sumR_swap (m n : Nat) (f : Nat → Nat → Rat) :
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

theorem sumR_congr (n : Nat) (f g : Nat → Rat) (h : ∀ i, i < n → f i = g i) :
    sumR n f = sumR n g := by
  induction n with
  | zero => rfl
  | succ k ih =>
    simp only [sumR]
    rw [ih (fun i hi => h i (Nat.lt_succ_of_lt hi)), h k (Nat.lt_succ_self k)]

theorem sumR_le (n : Nat) (f g : Nat → Rat) (h : ∀ i, i < n → f i ≤ g i) :
    sumR n f ≤ sumR n g := by
  induction n with
  | zero => simp [sumR]
  | succ k ih =>
    simp only [sumR]
    have h1 := ih (fun i hi => h i (Nat.lt_succ_of_lt hi))
    have h2 := h k (Nat.lt_succ_self k)
    grind

theorem sumR_nonneg (n : Nat) (f : Nat → Rat) (h : ∀ i, i < n → 0 ≤ f i) :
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

theorem rat_mul_le_of_nonpos_left (a b c : Rat) (hab : a ≤ b) (hc : c ≤ 0) :
    c * b ≤ c * a := by
  have h1 : 0 ≤ b - a := by grind
  have h2 : 0 ≤ -c := by grind
  have h3 := Rat.mul_nonneg h2 h1
  grind

theorem sumZ_add (n : Nat) (f g : Nat → Int) :
    sumZ n (fun i => f i + g i) = sumZ n f + sumZ n g := by
  induction n with
  | zero => rfl
  | succ k ih => simp only [sumZ]; rw [ih]; omega

theorem sumZ_scale_left (n : Nat) (c : Int) (f : Nat → Int) :
    sumZ n (fun i => c * f i) = c * sumZ n f := by
  induction n with
  | zero => simp [sumZ]
  | succ k ih => simp only [sumZ]; rw [ih, Int.mul_add]

theorem sumZ_scale_right (n : Nat) (f : Nat → Int) (c : Int) :
    sumZ n (fun i => f i * c) = sumZ n f * c := by
  induction n with
  | zero => simp [sumZ]
  | succ k ih => simp only [sumZ]; rw [ih, Int.add_mul]

theorem sumZ_swap (m n : Nat) (f : Nat → Nat → Int) :
    sumZ m (fun i => sumZ n (fun j => f i j)) =
    sumZ n (fun j => sumZ m (fun i => f i j)) := by
  induction m with
  | zero =>
    induction n with
    | zero => rfl
    | succ k ihk => simp only [sumZ] at ihk ⊢; omega
  | succ m ihm =>
    simp only [sumZ]
    rw [ihm, ← sumZ_add]

theorem sumZ_le (n : Nat) (f g : Nat → Int) (h : ∀ i, i < n → f i ≤ g i) :
    sumZ n f ≤ sumZ n g := by
  induction n with
  | zero => simp [sumZ]
  | succ k ih =>
    simp only [sumZ]
    have h1 := ih (fun i hi => h i (Nat.lt_succ_of_lt hi))
    have h2 := h k (Nat.lt_succ_self k)
    omega

theorem sumZ_nonpos (n : Nat) (f : Nat → Int) (h : ∀ i, i < n → f i ≤ 0) :
    sumZ n f ≤ 0 := by
  induction n with
  | zero => simp [sumZ]
  | succ k ih =>
    simp only [sumZ]
    have h1 := ih (fun i hi => h i (Nat.lt_succ_of_lt hi))
    have h2 := h k (Nat.lt_succ_self k)
    omega

-- ============================================================================
-- 2. Paper #64 -> Loom:m1-m2-superposition
--    Welch Superposition Gram Interference & Co-Trigger Envelope
-- ============================================================================

/-- Paper #64 + Loom M2: Gram matrix symmetry and positive-semidefiniteness. -/
theorem paper64_gram_psd_and_symm (D K : Nat) (V : Nat → Nat → Rat) (w : Nat → Rat) :
    (∀ i j, gramMat D V i j = gramMat D V j i) ∧
    0 ≤ quadFormR K (gramMat D V) w := by
  refine ⟨?_, ?_⟩
  · intro i j
    unfold gramMat
    apply sumR_congr
    intro k _
    grind
  · unfold quadFormR gramMat
    have hrew :
        sumR K (fun i => sumR K (fun j => w i * sumR D (fun k => V k i * V k j) * w j)) =
        sumR D (fun k =>
          (sumR K (fun i => w i * V k i)) * (sumR K (fun j => w j * V k j))) := by
      have h1 :
          sumR K (fun i => sumR K (fun j => w i * sumR D (fun k => V k i * V k j) * w j)) =
          sumR K (fun i => sumR D (fun k =>
            sumR K (fun j => (w i * V k i) * (w j * V k j)))) := by
        apply sumR_congr
        intro i _
        have ha :
            sumR K (fun j => w i * sumR D (fun k => V k i * V k j) * w j) =
            sumR K (fun j => sumR D (fun k => (w i * V k i) * (w j * V k j))) := by
          apply sumR_congr
          intro j _
          rw [← sumR_scale_left, ← sumR_scale_right]
          apply sumR_congr
          intro k _
          grind
        rw [ha, sumR_swap]
      rw [h1, sumR_swap]
      apply sumR_congr
      intro k _
      have hb :
          sumR K (fun i => sumR K (fun j => (w i * V k i) * (w j * V k j))) =
          sumR K (fun i => (w i * V k i) * sumR K (fun j => w j * V k j)) := by
        apply sumR_congr
        intro i _
        rw [sumR_scale_left]
      rw [hb, sumR_scale_right]
    rw [hrew]
    apply sumR_nonneg
    intro k _
    exact rat_sq_nonneg (sumR K (fun i => w i * V k i))

/-- Exact rational Cauchy-Schwarz for Gram entries `G(i,j)^2 <= G(i,i) * G(j,j)`. -/
theorem paper64_gram_cauchy_schwarz_exact (D : Nat) (V : Nat → Nat → Rat) (i j : Nat) :
    gramMat D V i j * gramMat D V i j ≤ gramMat D V i i * gramMat D V j j := by
  let a : Nat → Rat := fun k => V k i
  let b : Nat → Rat := fun k => V k j
  let s : Rat := gramMat D V i i
  let t : Rat := gramMat D V i j
  have hq : 0 ≤ sumR D (fun k => (s * b k - t * a k) * (s * b k - t * a k)) := by
    apply sumR_nonneg
    intro k _
    exact rat_sq_nonneg _
  have hexp :
      sumR D (fun k => (s * b k - t * a k) * (s * b k - t * a k)) =
      s * (s * gramMat D V j j - t * t) := by
    have hterm :
        sumR D (fun k => (s * b k - t * a k) * (s * b k - t * a k)) =
        sumR D (fun k => (s * s) * (b k * b k) + ((-2 * s * t) * (a k * b k) + (t * t) * (a k * a k))) := by
      apply sumR_congr
      intro k _
      grind
    rw [hterm, sumR_add, sumR_add, sumR_scale_left, sumR_scale_left, sumR_scale_left]
    change (s * s) * gramMat D V j j + ((-2 * s * t) * gramMat D V i j + (t * t) * gramMat D V i i) =
      s * (s * gramMat D V j j - t * t)
    dsimp [s, t]
    grind
  have hs_nonneg : 0 ≤ s := by
    dsimp [s, gramMat]
    apply sumR_nonneg
    intro k _
    exact rat_sq_nonneg (V k i)
  by_cases hs0 : s = 0
  · have hzero : ∀ k, k < D → V k i = 0 := by
      have hsq : sumR D (fun k => V k i * V k i) = 0 := hs0
      clear hexp hq hs_nonneg hs0 s t a b
      induction D with
      | zero => intro k hk; omega
      | succ m ih =>
        simp only [sumR] at hsq
        have hpre : 0 ≤ sumR m (fun k => V k i * V k i) :=
          sumR_nonneg m _ (fun k _ => rat_sq_nonneg _)
        have hlast : 0 ≤ V m i * V m i := rat_sq_nonneg _
        have hlast0 : V m i * V m i = 0 := by grind
        have hpre0 : sumR m (fun k => V k i * V k i) = 0 := by grind
        intro k hk
        by_cases hkm : k = m
        · subst hkm
          by_cases hv : V k i = 0
          · exact hv
          · have hpos : 0 < V k i * V k i := by
              by_cases hlt : 0 < V k i
              · exact Rat.mul_pos hlt hlt
              · have hneg : 0 < -V k i := by grind
                have hp := Rat.mul_pos hneg hneg
                have heq : (-V k i) * (-V k i) = V k i * V k i := by grind
                rw [← heq]; exact hp
            grind
        · exact ih hpre0 k (by omega)
    have ht0 : t = 0 := by
      dsimp [t, gramMat]
      have hz : sumR D (fun k => V k i * V k j) = sumR D (fun _ => 0) := by
        apply sumR_congr
        intro k hk
        rw [hzero k hk]
        grind
      rw [hz]
      clear hz hzero hexp hq hs_nonneg hs0 s t a b
      induction D with
      | zero => rfl
      | succ m ihm => simp only [sumR]; rw [ihm]; grind
    dsimp [s, t] at hs0 ht0 ⊢
    rw [hs0, ht0]
    grind
  · have hs_pos : 0 < s := by grind
    rw [hexp] at hq
    by_cases hge : t * t ≤ s * gramMat D V j j
    · exact hge
    · have hlt : s * gramMat D V j j - t * t < 0 := by grind
      have hneg_pos : 0 < -(s * gramMat D V j j - t * t) := by grind
      have hprod : 0 < s * (-(s * gramMat D V j j - t * t)) := Rat.mul_pos hs_pos hneg_pos
      grind

/-- Paper #64 -> Loom M1/M2: Welch off-diagonal coherence bound `|G(i,j)| <= mu` (for `i != j`)
    sandwiches the Loom Gram quadratic form `w^T G w` around its diagonal energy
    `sum_i w_i^2 G(i,i)` within `+- mu * ((sum_i w_i)^2 - sum_i w_i^2)` for all `w_i >= 0`. -/
theorem paper64_welch_cross_interference_bound (K : Nat) (G : Nat → Nat → Rat)
    (w : Nat → Rat) (mu : Rat)
    (hw : ∀ i, i < K → 0 ≤ w i)
    (hWelch : ∀ i j, i < K → j < K → i ≠ j → -mu ≤ G i j ∧ G i j ≤ mu) :
    let diagE := sumR K (fun i => w i * G i i * w i)
    let offMass := sumR K (fun i => sumR K (fun j => if i = j then 0 else w i * w j))
    diagE - mu * offMass ≤ quadFormR K G w ∧ quadFormR K G w ≤ diagE + mu * offMass := by
  dsimp only
  have hsplit :
      quadFormR K G w =
      sumR K (fun i => w i * G i i * w i) +
      sumR K (fun i => sumR K (fun j => if i = j then 0 else w i * G i j * w j)) := by
    unfold quadFormR
    rw [← sumR_add]
    apply sumR_congr
    intro i hi
    have hrow :
        sumR K (fun j => w i * G i j * w j) =
        sumR K (fun j => (if i = j then w i * G i j * w j else 0) +
                         (if i = j then 0 else w i * G i j * w j)) := by
      apply sumR_congr
      intro j _
      split <;> grind
    rw [hrow, sumR_add]
    congr 1
    have hdiag : ∀ m, i < m → sumR m (fun j => if i = j then w i * G i j * w j else 0) =
        w i * G i i * w i := by
      intro m hm
      induction m with
      | zero => omega
      | succ k ihk =>
        simp only [sumR]
        by_cases hik : i = k
        · subst hik
          have hpre : sumR i (fun j => if i = j then w i * G i j * w j else 0) = 0 := by
            have hz : ∀ n, (∀ j, j < n → i ≠ j) →
                sumR n (fun j => if i = j then w i * G i j * w j else 0) = 0 := by
              intro n hn
              induction n with
              | zero => rfl
              | succ r ihr =>
                simp only [sumR]
                have hne : i ≠ r := hn r (Nat.lt_succ_self r)
                rw [ihr (fun j hj => hn j (Nat.lt_succ_of_lt hj))]
                simp [hne]; grind
            exact hz i (fun j hj => by omega)
          rw [hpre]
          simp; grind
        · have hlt : i < k := by omega
          rw [ihk hlt]
          simp [hik]; grind
    exact hdiag K hi
  rw [hsplit]
  have hlow :
      -(mu * sumR K (fun i => sumR K (fun j => if i = j then 0 else w i * w j))) ≤
      sumR K (fun i => sumR K (fun j => if i = j then 0 else w i * G i j * w j)) := by
    have h1 :
        -(mu * sumR K (fun i => sumR K (fun j => if i = j then 0 else w i * w j))) =
        sumR K (fun i => sumR K (fun j => if i = j then 0 else w i * (-mu) * w j)) := by
      have hneg : -(mu * sumR K (fun i => sumR K (fun j => if i = j then 0 else w i * w j))) =
          (-mu) * sumR K (fun i => sumR K (fun j => if i = j then 0 else w i * w j)) := by grind
      rw [hneg, ← sumR_scale_left]
      apply sumR_congr
      intro i _
      rw [← sumR_scale_left]
      apply sumR_congr
      intro j _
      split <;> grind
    rw [h1]
    apply sumR_le
    intro i hi
    apply sumR_le
    intro j hj
    by_cases hij : i = j
    · simp [hij]
    · simp only [hij, ↓reduceIte]
      have hww : 0 ≤ w i * w j := Rat.mul_nonneg (hw i hi) (hw j hj)
      have hlo := (hWelch i j hi hj hij).1
      have hmul := rat_mul_le_of_nonneg_left (-mu) (G i j) (w i * w j) hlo hww
      grind
  have hhigh :
      sumR K (fun i => sumR K (fun j => if i = j then 0 else w i * G i j * w j)) ≤
      mu * sumR K (fun i => sumR K (fun j => if i = j then 0 else w i * w j)) := by
    have h1 :
        mu * sumR K (fun i => sumR K (fun j => if i = j then 0 else w i * w j)) =
        sumR K (fun i => sumR K (fun j => if i = j then 0 else w i * mu * w j)) := by
      rw [← sumR_scale_left]
      apply sumR_congr
      intro i _
      rw [← sumR_scale_left]
      apply sumR_congr
      intro j _
      split <;> grind
    rw [h1]
    apply sumR_le
    intro i hi
    apply sumR_le
    intro j hj
    by_cases hij : i = j
    · simp [hij]
    · simp only [hij, ↓reduceIte]
      have hww : 0 ≤ w i * w j := Rat.mul_nonneg (hw i hi) (hw j hj)
      have hhi := (hWelch i j hi hj hij).2
      have hmul := rat_mul_le_of_nonneg_left (G i j) mu (w i * w j) hhi hww
      grind
  constructor <;> grind

/-- Paper #64 ReLU co-trigger bound over exact `Rat` strand weights `w i >= 0`. -/
def cotrigR (K : Nat) (w delta : Nat → Rat) : Rat :=
  sumR K (fun i => if delta i < 0 then -(w i * delta i) else 0)

/-- Paper #64 -> Loom M3: Welch co-trigger bound lower-bounds Loom's composed margin
    and coincides with Loom's `[0, wMax]` weight-box lower bound when `wMin = 0`. -/
theorem paper64_relu_cotrig_bounds_loom_composed_margin
    (K : Nat) (m0 : Rat) (w wMax delta : Nat → Rat)
    (hwNonneg : ∀ i, i < K → 0 ≤ w i)
    (hwLeMax : ∀ i, i < K → w i ≤ wMax i)
    (hSafe : cotrigR K wMax delta < m0) :
    boxLowerBound K m0 (fun _ => 0) wMax delta = m0 - cotrigR K wMax delta ∧
    0 < composedMargin K m0 w delta := by
  have heq : boxLowerBound K m0 (fun _ => 0) wMax delta = m0 - cotrigR K wMax delta := by
    unfold boxLowerBound cotrigR
    have hsum :
        sumR K (fun i => if 0 ≤ delta i then (0 : Rat) * delta i else wMax i * delta i) =
        -(sumR K (fun i => if delta i < 0 then -(wMax i * delta i) else 0)) := by
      have hneg :
          -(sumR K (fun i => if delta i < 0 then -(wMax i * delta i) else 0)) =
          (-1 : Rat) * sumR K (fun i => if delta i < 0 then -(wMax i * delta i) else 0) := by grind
      rw [hneg, ← sumR_scale_left]
      apply sumR_congr
      intro i _
      by_cases hd : 0 ≤ delta i
      · have hnotlt : ¬(delta i < 0) := by grind
        simp [hd, hnotlt]
      · have hlt : delta i < 0 := by grind
        simp [hd, hlt]; grind
    rw [hsum]
    grind
  refine ⟨heq, ?_⟩
  have hdom : boxLowerBound K m0 (fun _ => 0) wMax delta ≤ composedMargin K m0 w delta := by
    unfold boxLowerBound composedMargin
    have hs : sumR K (fun i => if 0 ≤ delta i then (0 : Rat) * delta i else wMax i * delta i) ≤
        sumR K (fun i => w i * delta i) := by
      apply sumR_le
      intro i hi
      by_cases hd : 0 ≤ delta i
      · simp only [hd, ↓reduceIte]
        have hmul := Rat.mul_nonneg (hwNonneg i hi) hd
        grind
      · simp only [hd, ↓reduceIte]
        have hdle : delta i ≤ 0 := by grind
        have hmul := rat_mul_le_of_nonpos_left (w i) (wMax i) (delta i) (hwLeMax i hi) hdle
        grind
    grind
  grind

-- ============================================================================
-- 3. Paper #300 -> Loom:m3-q28-farkas-lean4
--    17-Prime Eisenstein RNS (`M_17 > 2^122`) & Q28 Farkas / Box Certificate Soundness
-- ============================================================================

def rns17Primes : List Nat :=
  [241, 229, 223, 211, 199, 193, 181, 163, 157, 151, 139, 127, 109, 103, 97, 79, 73]

def rnsModulus (ps : List Nat) : Nat :=
  ps.foldl (· * ·) 1

def isPrimeSmall (p : Nat) : Bool :=
  p ≥ 2 && (List.range p).all (fun d => d < 2 || p % d ≠ 0)

theorem paper300_rns17_all_eisenstein_primes :
    rns17Primes.all (fun p => isPrimeSmall p && decide (p % 3 = 1)) = true := by
  decide

theorem paper300_rns17_modulus_gt_2_122 :
    rnsModulus rns17Primes > 2 ^ 122 := by
  decide

/-- Paper #300 -> Loom M3: Q28 dot-product accumulation up to `K <= 4096` terms bounded by `2^72`
    fits strictly inside `[-M_17/2, M_17/2]` (`2 * 2^72 < M_17`), giving zero-ULP exactness. -/
theorem paper300_rns_q28_exact_representable :
    2 * (2 ^ 72) < rnsModulus rns17Primes := by
  decide

theorem paper300_rns_zero_ulp_exact_comparison (a b M : Nat)
    (ha : a < M) (hb : b < M) (hEqMod : a % M = b % M) :
    a = b := by
  rw [Nat.mod_eq_of_lt ha, Nat.mod_eq_of_lt hb] at hEqMod
  exact hEqMod

/-- Paper #300 + Loom M3: exact integer Q28 Farkas infeasibility witness soundness.
    If dual vector `y >= 0` satisfies `y^T A <= 0` componentwise and `y^T b_lo > 0`
    (verified with zero-ULP exact integer arithmetic), then NO nonnegative strand weight
    vector `w >= 0` can satisfy `A w >= b_lo`. -/
theorem paper300_q28_farkas_infeasibility_sound (M K : Nat)
    (A : Nat → Nat → Int) (b_lo y : Nat → Int)
    (hyNonneg : ∀ i, i < M → 0 ≤ y i)
    (hDualCols : ∀ j, j < K → sumZ M (fun i => y i * A i j) ≤ 0)
    (hDualPos : 0 < sumZ M (fun i => y i * b_lo i)) :
    ¬ ∃ w : Nat → Int,
        (∀ j, j < K → 0 ≤ w j) ∧
        (∀ i, i < M → b_lo i ≤ sumZ K (fun j => A i j * w j)) := by
  intro ⟨w, hwNonneg, hFeas⟩
  have h1 : sumZ M (fun i => y i * b_lo i) ≤
      sumZ M (fun i => y i * sumZ K (fun j => A i j * w j)) := by
    apply sumZ_le
    intro i hi
    have hdiff : 0 ≤ sumZ K (fun j => A i j * w j) - b_lo i := by
      have := hFeas i hi
      omega
    have hmul := Int.mul_nonneg (hyNonneg i hi) hdiff
    rw [Int.mul_sub] at hmul
    omega
  have h2 : sumZ M (fun i => y i * sumZ K (fun j => A i j * w j)) =
      sumZ K (fun j => sumZ M (fun i => y i * A i j) * w j) := by
    have hpush :
        sumZ M (fun i => y i * sumZ K (fun j => A i j * w j)) =
        sumZ M (fun i => sumZ K (fun j => (y i * A i j) * w j)) := by
      have hcongr : ∀ m, sumZ m (fun i => y i * sumZ K (fun j => A i j * w j)) =
          sumZ m (fun i => sumZ K (fun j => (y i * A i j) * w j)) := by
        intro m
        induction m with
        | zero => rfl
        | succ r ihr =>
          simp only [sumZ]
          rw [ihr, ← sumZ_scale_left]
          congr 1
          have hinner : ∀ n, sumZ n (fun j => y r * (A r j * w j)) =
              sumZ n (fun j => (y r * A r j) * w j) := by
            intro n
            induction n with
            | zero => rfl
            | succ q ihq =>
              simp only [sumZ]
              rw [ihq, Int.mul_assoc]
          exact hinner K
      exact hcongr M
    rw [hpush, sumZ_swap]
    have hpull : ∀ n, sumZ n (fun j => sumZ M (fun i => (y i * A i j) * w j)) =
        sumZ n (fun j => sumZ M (fun i => y i * A i j) * w j) := by
      intro n
      induction n with
      | zero => rfl
      | succ q ihq =>
        simp only [sumZ]
        rw [ihq, sumZ_scale_right]
    exact hpull K
  have h3 : sumZ K (fun j => sumZ M (fun i => y i * A i j) * w j) ≤ 0 := by
    apply sumZ_nonpos
    intro j hj
    have hcol : 0 ≤ -(sumZ M (fun i => y i * A i j)) := by
      have := hDualCols j hj
      omega
    have hmul := Int.mul_nonneg hcol (hwNonneg j hj)
    rw [Int.neg_mul] at hmul
    omega
  omega

/-- Paper #300 -> Loom M3: outward-rounded Q28 integer interval enclosure certifies strict margin. -/
theorem paper300_q28_interval_margin_cert_sound (lo m hi : Int)
    (hEncl : lo ≤ m ∧ m ≤ hi) (hPos : 0 < lo) :
    0 < m := by
  omega

-- ============================================================================
-- 4. Paper #588 & Conductor rank1-row1178 -> Loom:m10-rank1-crystallize
--    Zero-Gradient Rank-1 Synthesis & Exact `OLLMSP01 -> OLLMSP02` Embedding
-- ============================================================================

/-- Exact rational orthogonal projection `P_u(v) = <u,u> * v - <v,u> * u`. -/
def orthProjR (D : Nat) (u v : Nat → Rat) (k : Nat) : Rat :=
  dotR D u u * v k - dotR D v u * u k

/-- Paper #588 -> Loom M10: orthogonal projection annihilates any protected readout `u`,
    yielding 0 protected logit drift under rank-1 synthesis. -/
theorem paper588_orth_proj_protected_zero_flip (D : Nat) (u raw : Nat → Rat) :
    dotR D (orthProjR D u raw) u = 0 := by
  dsimp only [dotR, orthProjR]
  have hsplit :
      sumR D (fun k => (sumR D (fun i => u i * u i) * raw k -
                        sumR D (fun i => raw i * u i) * u k) * u k) =
      sumR D (fun k => (sumR D (fun i => u i * u i)) * (raw k * u k) -
                       (sumR D (fun i => raw i * u i)) * (u k * u k)) := by
    apply sumR_congr
    intro k _
    grind
  rw [hsplit, sumR_sub, sumR_scale_left, sumR_scale_left]
  grind

/-- Append a Conductor `OLLMSP01` rank-1 edit as strand `K` in a Loom `OLLMSP02` composition. -/
def appendStrand (K : Nat) (f : Nat → Rat) (xNew : Rat) (i : Nat) : Rat :=
  if i = K then xNew else f i

/-- **Edge 6 Core Theorem (`conductor:rank1-row1178 -> loom:m10-rank1-crystallize`):**
    A Conductor `OLLMSP01` rank-1 FFN edit (`delta_logit = h_j(z) * (W_U v)`) embeds
    algebraically with exact 0-bit fidelity as strand `K` of a Loom `OLLMSP02` post-trunk
    linear superposition with weight `w_K`. -/
theorem conductor_to_loom_ollmsp01_to_02_embedding
    (K : Nat) (l0 : Rat) (Drow w : Nat → Rat) (h_j vReadout wK : Rat) :
    composeLogit (K + 1) l0
      (appendStrand K Drow (h_j * vReadout))
      (appendStrand K w wK) =
    composeLogit K l0 Drow w + wK * (h_j * vReadout) := by
  unfold composeLogit
  simp only [sumR]
  have hpre :
      sumR K (fun i => appendStrand K Drow (h_j * vReadout) i * appendStrand K w wK i) =
      sumR K (fun i => Drow i * w i) := by
    apply sumR_congr
    intro i hi
    have hne : i ≠ K := by omega
    simp [appendStrand, hne]
  rw [hpre]
  simp only [appendStrand, ↓reduceIte]
  grind

/-- **Dormant Zero-Protected-Flip Invariance (`OLLMSP01 -> OLLMSP02`):**
    Whenever Conductor's dormant neuron `h_j(z_prot) = 0`, appending the crystallized
    `OLLMSP02` strand causes ZERO logit shift for EVERY strand weight `w_K`. -/
theorem conductor_to_loom_dormant_zero_protected_flips
    (K : Nat) (l0 : Rat) (Drow w : Nat → Rat) (vReadout wK : Rat) :
    composeLogit (K + 1) l0
      (appendStrand K Drow ((0 : Rat) * vReadout))
      (appendStrand K w wK) =
    composeLogit K l0 Drow w := by
  rw [conductor_to_loom_ollmsp01_to_02_embedding]
  grind

/-- **Exact Rollback & Target Probe Flip (`OLLMSP01 -> OLLMSP02`):**
    (1) Deactivating the crystallized strand (`w_K = 0`) recovers the exact base Loom logit
        (isomorphic to Conductor's `zeroRow` / Cortex M1 CPATCH rollback).
    (2) On an active target probe where `w_K * (h_j * deltaMargin) > -mBase`, the composed
        margin strictly flips positive (`> 0`). -/
theorem conductor_to_loom_rollback_and_target_flip
    (K : Nat) (l0 mBase : Rat) (Drow w : Nat → Rat)
    (h_j vReadout deltaMargin wK : Rat)
    (hFlip : -mBase < wK * (h_j * deltaMargin)) :
    composeLogit (K + 1) l0
      (appendStrand K Drow (h_j * vReadout))
      (appendStrand K w 0) = composeLogit K l0 Drow w ∧
    0 < mBase + wK * (h_j * deltaMargin) := by
  refine ⟨?_, ?_⟩
  · rw [conductor_to_loom_ollmsp01_to_02_embedding]
    grind
  · grind

/-- **M2 <-> M10 Mobius Zero Control Preservation:**
    Because the `OLLMSP01 -> OLLMSP02` rank-1 strand embeds linearly into `composeLogit`,
    the 2nd-order Boolean Mobius interaction between any existing strand delta `d1` and
    the newly crystallized rank-1 strand delta `d2 = h_j * vReadout` is identically 0. -/
theorem loom_m10_mobius_additive_zero_for_rank1_strand
    (l0 d1 h_j vReadout : Rat) :
    let d2 := h_j * vReadout
    let f : Bool → Bool → Rat := fun b1 b2 =>
      l0 + (if b1 then d1 else 0) + (if b2 then d2 else 0)
    f true true - f true false - f false true + f false false = 0 := by
  dsimp only
  grind

-- ============================================================================
-- 5. Unified Loom Ancestry Bridge Theorem
--    (Loom Half of `he:weight-surgery-ancestry-bridge`)
-- ============================================================================

theorem loom_weight_surgery_ancestry_unified
    (D K : Nat) (V : Nat → Nat → Rat) (l0 m0 : Rat)
    (Drow w wMax delta u raw : Nat → Rat) (vReadout wK : Rat)
    (hwNonneg : ∀ i, i < K → 0 ≤ w i)
    (hwLeMax : ∀ i, i < K → w i ≤ wMax i)
    (hCotrigSafe : cotrigR K wMax delta < m0) :
    (0 ≤ quadFormR K (gramMat D V) w ∧ 0 < composedMargin K m0 w delta) ∧
    (rnsModulus rns17Primes > 2 ^ 122 ∧ 2 * (2 ^ 72) < rnsModulus rns17Primes) ∧
    dotR D (orthProjR D u raw) u = 0 ∧
    composeLogit (K + 1) l0
      (appendStrand K Drow ((0 : Rat) * vReadout))
      (appendStrand K w wK) = composeLogit K l0 Drow w := by
  refine ⟨⟨(paper64_gram_psd_and_symm D K V w).2,
           (paper64_relu_cotrig_bounds_loom_composed_margin K m0 w wMax delta
              hwNonneg hwLeMax hCotrigSafe).2⟩,
          ⟨paper300_rns17_modulus_gt_2_122, paper300_rns_q28_exact_representable⟩,
          paper588_orth_proj_protected_zero_flip D u raw,
          conductor_to_loom_dormant_zero_protected_flips K l0 Drow w vReadout wK⟩

-- ============================================================================
-- 6. Broken-Model Negative Controls (6 Explicit Refutations, `neg_ctrl_*`)
-- ============================================================================

/-- Negative Control 1: When Welch co-trigger interference (`5`) exceeds base margin (`2`),
    composed margin flips negative (`2 - 5 = -3 <= 0`). -/
theorem neg_ctrl_welch_coherence_violated_flips_margin :
    let w : Nat → Rat := fun _ => 1
    let delta : Nat → Rat := fun _ => -5
    cotrigR 1 w delta = 5 ∧ composedMargin 1 2 w delta ≤ 0 := by
  dsimp only [cotrigR, composedMargin, sumR]
  grind

/-- Negative Control 2: Small modulus `M = 257` aliases distinct Q28 encodings `10 != 267`,
    refuting zero-ULP exactness without Paper #300's `M_17 > 2^122`. -/
theorem neg_ctrl_rns_small_modulus_breaks_q28_cert :
    ∃ a b M : Nat, M = 257 ∧ a < 512 ∧ b < 512 ∧ a ≠ b ∧ a % M = b % M := by
  exact ⟨10, 267, 257, rfl, by omega, by omega, by omega, by decide⟩

/-- Negative Control 3: Dropping `y >= 0` in Farkas infeasibility produces a bogus
    `y^T b_lo > 0` even when a feasible nonnegative weight `w = [2]` exists. -/
theorem neg_ctrl_farkas_negative_dual_invalid :
    let A : Nat → Nat → Int := fun _ _ => -1
    let b_lo : Nat → Int := fun _ => -3
    let y : Nat → Int := fun _ => -1
    let w : Nat → Int := fun _ => 2
    sumZ 1 (fun i => y i * b_lo i) > 0 ∧
    (0 ≤ w 0 ∧ b_lo 0 ≤ sumZ 1 (fun j => A 0 j * w j)) := by
  decide

/-- Negative Control 4: When Conductor neuron is active (`h_j = 2 != 0`) with negative
    protected readout (`delta = -3`), embedding into Loom at `w_K = 1` flips margin `+4 -> -2`. -/
theorem neg_ctrl_active_neuron_breaks_dormant_zero_flip :
    let mBase : Rat := 4
    let h_j : Rat := 2
    let deltaProt : Rat := -3
    let wK : Rat := 1
    mBase + wK * (h_j * deltaProt) ≤ 0 := by
  dsimp only
  grind

/-- Negative Control 5: Leaving `w_K = 1` instead of `w_K = 0` on an active rank-1 strand
    (`h_j = 2, vReadout = 3`) fails rollback (`composeLogit != base`). -/
theorem neg_ctrl_nonzero_weight_breaks_rollback :
    let Drow : Nat → Rat := fun _ => 0
    let w : Nat → Rat := fun _ => 0
    composeLogit 1 10 (appendStrand 0 Drow (2 * 3)) (appendStrand 0 w 1) ≠
      composeLogit 0 10 Drow w := by
  dsimp only [composeLogit, appendStrand, sumR]
  grind

/-- Negative Control 6: Adding a nonlinear quadratic coupling `gamma * b1 * b2` (`gamma = 1`)
    breaks Loom's 2nd-order Mobius zero control (`I_2 = 1 != 0`). -/
theorem neg_ctrl_nonlinear_coupling_breaks_mobius_zero :
    let f : Bool → Bool → Rat := fun b1 b2 =>
      1 + (if b1 then 2 else 0) + (if b2 then 3 else 0) + (if b1 && b2 then 1 else 0)
    f true true - f true false - f false true + f false false ≠ 0 := by
  dsimp only
  grind

-- ============================================================================
-- 7. Complete Axiom Audit (#print axioms for every exported theorem)
-- ============================================================================

#print axioms paper64_gram_psd_and_symm
#print axioms paper64_gram_cauchy_schwarz_exact
#print axioms paper64_welch_cross_interference_bound
#print axioms paper64_relu_cotrig_bounds_loom_composed_margin
#print axioms paper300_rns17_all_eisenstein_primes
#print axioms paper300_rns17_modulus_gt_2_122
#print axioms paper300_rns_q28_exact_representable
#print axioms paper300_rns_zero_ulp_exact_comparison
#print axioms paper300_q28_farkas_infeasibility_sound
#print axioms paper300_q28_interval_margin_cert_sound
#print axioms paper588_orth_proj_protected_zero_flip
#print axioms conductor_to_loom_ollmsp01_to_02_embedding
#print axioms conductor_to_loom_dormant_zero_protected_flips
#print axioms conductor_to_loom_rollback_and_target_flip
#print axioms loom_m10_mobius_additive_zero_for_rank1_strand
#print axioms loom_weight_surgery_ancestry_unified
#print axioms neg_ctrl_welch_coherence_violated_flips_margin
#print axioms neg_ctrl_rns_small_modulus_breaks_q28_cert
#print axioms neg_ctrl_farkas_negative_dual_invalid
#print axioms neg_ctrl_active_neuron_breaks_dormant_zero_flip
#print axioms neg_ctrl_nonzero_weight_breaks_rollback
#print axioms neg_ctrl_nonlinear_coupling_breaks_mobius_zero

end LoomWeightSurgeryBridge
