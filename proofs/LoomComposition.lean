/-
  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
  Copyright 2026 M. Drake Stapleton (omega-loom)

  proofs/LoomComposition.lean
  Standalone Lean 4.36.0 proofs covering ALL LoomComposition obligations
  from receipts/M0_EVIDENTIA_AUDIT.tsv (LC-01 through LC-07) plus broken-model
  negative controls for Mandatory Broken Variants #1, #2, #3, #4, #5, #8.

  Classification summary (honest M0 audit, zero weakening):
  - LC-01, LC-03, LC-05, LC-06, LC-07: LEAN_ONLY_EVIDENTIA_UNSUPPORTED
  - LC-02, LC-04: EVIDENTIA_SUPPORTED_DUAL (also dual-verified in LoomEvidentiaDual.lean)

  Model-to-system link:
  Models spec/composition.md (Sections 1, 5, 6, 7), spec/OMLOOM01.md (Sections 3, 5),
  and src/loom_core.om (F64_CANONICAL + Q28_OUTWARD_CERT post-trunk superposition).
  Complete kernel-checked proofs (no incomplete placeholders, no compiler-trusted tactics, zero Mathlib, 100% #print axioms audited).
-/

namespace LoomComposition

-- =====================================================================
-- 1. Core Finite-Sum & Linear-Algebra Primitives over Exact Rat / Int
-- =====================================================================

def sumR : Nat -> (Nat -> Rat) -> Rat
  | 0, _ => 0
  | n + 1, f => sumR n f + f n

def dotR (n : Nat) (a b : Nat -> Rat) : Rat :=
  sumR n (fun i => a i * b i)

def sqNormR (n : Nat) (a : Nat -> Rat) : Rat :=
  sumR n (fun i => a i * a i)

def matVecR (cols : Nat) (M : Nat -> Nat -> Rat) (x : Nat -> Rat) (row : Nat) : Rat :=
  sumR cols (fun j => M row j * x j)

def composeHidden (K : Nat) (z : Nat -> Rat) (R : Nat -> Nat -> Rat) (w : Nat -> Rat) (j : Nat) : Rat :=
  z j + sumR K (fun i => w i * R i j)

def hiddenGram (D : Nat) (H : Nat -> Nat -> Rat) (i j : Nat) : Rat :=
  sumR D (fun d => H d i * H d j)

def quadFormR (K : Nat) (G : Nat -> Nat -> Rat) (w : Nat -> Rat) : Rat :=
  sumR K (fun i => sumR K (fun j => w i * (G i j * w j)))

def convexComb (t : Rat) (u v : Nat -> Rat) (i : Nat) : Rat :=
  t * u i + (1 - t) * v i

theorem sumR_add (n : Nat) (f g : Nat -> Rat) :
    sumR n (fun i => f i + g i) = sumR n f + sumR n g := by
  induction n with
  | zero => simp [sumR]
            grind
  | succ k ih =>
    simp only [sumR]
    rw [ih]
    grind

theorem sumR_scale_left (n : Nat) (c : Rat) (f : Nat -> Rat) :
    sumR n (fun i => c * f i) = c * sumR n f := by
  induction n with
  | zero => simp [sumR]
  | succ k ih =>
    simp only [sumR]
    rw [ih]
    grind

theorem sumR_scale_right (n : Nat) (f : Nat -> Rat) (c : Rat) :
    sumR n (fun i => f i * c) = sumR n f * c := by
  induction n with
  | zero => simp [sumR]
  | succ k ih =>
    simp only [sumR]
    rw [ih]
    grind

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
    have h1 : sumR k f = sumR k g := ih (fun i hi => h i (Nat.lt_succ_of_lt hi))
    have h2 : f k = g k := h k (Nat.lt_succ_self k)
    rw [h1, h2]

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
    have h2 : 0 ≤ (-x) * (-x) := Rat.mul_nonneg h1 h1
    have h3 : (-x) * (-x) = x * x := by grind
    rw [← h3]
    exact h2

theorem rat_mul_le_of_nonneg_left (a b c : Rat) (hab : a ≤ b) (hc : 0 ≤ c) :
    c * a ≤ c * b := by
  have h1 : 0 ≤ b - a := by grind
  have h2 : 0 ≤ c * (b - a) := Rat.mul_nonneg hc h1
  grind

theorem rat_mul_le_of_nonpos_left (a b c : Rat) (hab : a ≤ b) (hc : c ≤ 0) :
    c * b ≤ c * a := by
  have h1 : 0 ≤ b - a := by grind
  have h2 : 0 ≤ -c := by grind
  have h3 : 0 ≤ (-c) * (b - a) := Rat.mul_nonneg h2 h1
  grind

theorem sqNormR_nonneg (n : Nat) (a : Nat -> Rat) : 0 ≤ sqNormR n a :=
  sumR_nonneg n (fun i => a i * a i) (fun i _ => rat_sq_nonneg (a i))

theorem sqNormR_eq_zero_imp (n : Nat) (a : Nat -> Rat) (hz : sqNormR n a ≤ 0) :
    ∀ i, i < n -> a i = 0 := by
  induction n with
  | zero =>
    intro i hi
    omega
  | succ k ih =>
    intro i hi
    simp only [sqNormR, sumR] at hz
    have hPrev : 0 ≤ sqNormR k a := sqNormR_nonneg k a
    have hLast : 0 ≤ a k * a k := rat_sq_nonneg (a k)
    have hPrevLe : sqNormR k a ≤ 0 := by
      simp only [sqNormR] at hPrev ⊢
      grind
    have hLastEq : a k * a k = 0 := by
      simp only [sqNormR] at hPrev
      grind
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

-- =====================================================================
-- 2. LC-01 (LEAN_ONLY_EVIDENTIA_UNSUPPORTED):
--    General K-strand post-trunk logit linearity, deterministic
--    canonical evaluation, and checked-range exact integer associativity.
-- =====================================================================

theorem lc01_post_trunk_logit_superposition
    (K D : Nat) (z : Nat -> Rat) (W_TE : Nat -> Nat -> Rat)
    (R : Nat -> Nat -> Rat) (w : Nat -> Rat) (v : Nat) :
    matVecR D W_TE (composeHidden K z R w) v =
    matVecR D W_TE z v + sumR K (fun i => w i * matVecR D W_TE (R i) v) := by
  unfold matVecR composeHidden
  have hExpand :
      sumR D (fun j => W_TE v j * (z j + sumR K (fun i => w i * R i j))) =
      sumR D (fun j => W_TE v j * z j + sumR K (fun i => W_TE v j * (w i * R i j))) := by
    apply sumR_congr
    intro j _
    have hSc := sumR_scale_left K (W_TE v j) (fun i => w i * R i j)
    grind
  rw [hExpand, sumR_add, sumR_swap]
  have hRight :
      sumR K (fun i => sumR D (fun j => W_TE v j * (w i * R i j))) =
      sumR K (fun i => w i * sumR D (fun j => W_TE v j * R i j)) := by
    apply sumR_congr
    intro i _
    have hIn :
        sumR D (fun j => W_TE v j * (w i * R i j)) =
        sumR D (fun j => w i * (W_TE v j * R i j)) := by
      apply sumR_congr
      intro j _
      grind
    rw [hIn, sumR_scale_left]
  rw [hRight]

def evalCanonical (l0 : Rat) (terms : List Rat) : Rat :=
  terms.foldl (fun acc x => acc + x) l0

theorem lc01_canonical_eval_deterministic
    (l0a l0b : Rat) (ta tb : List Rat) (h0 : l0a = l0b) (ht : ta = tb) :
    evalCanonical l0a ta = evalCanonical l0b tb := by
  rw [h0, ht]

def inSafeRange (M x : Int) : Prop := -M ≤ x ∧ x ≤ M

def checkedAdd (M a b : Int) : Option Int :=
  if -M ≤ a + b ∧ a + b ≤ M then some (a + b) else none

theorem lc01_checked_int_associativity
    (M a b c : Int)
    (hab : inSafeRange M (a + b))
    (hbc : inSafeRange M (b + c))
    (habc : inSafeRange M (a + b + c)) :
    (checkedAdd M a b).bind (fun s => checkedAdd M s c) =
    (checkedAdd M b c).bind (fun s => checkedAdd M a s) := by
  unfold inSafeRange at hab hbc habc
  have habc' : -M ≤ a + (b + c) ∧ a + (b + c) ≤ M := by omega
  have h1 : checkedAdd M a b = some (a + b) := by
    simp [checkedAdd, hab]
  have h2 : checkedAdd M b c = some (b + c) := by
    simp [checkedAdd, hbc]
  have h3 : checkedAdd M (a + b) c = some (a + b + c) := by
    simp [checkedAdd, habc]
  have h4 : checkedAdd M a (b + c) = some (a + (b + c)) := by
    simp [checkedAdd, habc']
  rw [h1, h2]
  simp only [Option.bind_some]
  rw [h3, h4]
  congr 1
  omega

-- =====================================================================
-- 3. LC-02 (EVIDENTIA_SUPPORTED_DUAL) & LC-03 (LEAN_ONLY_EVIDENTIA_UNSUPPORTED):
--    Outward-rounded Q28 integer interval add/sub, mul, and guarded div.
-- =====================================================================

structure IntInterval where
  lo : Int
  hi : Int

def enclosesInt (iv : IntInterval) (x : Int) : Prop :=
  iv.lo ≤ x ∧ x ≤ iv.hi

def ivAdd (a b : IntInterval) : IntInterval :=
  ⟨a.lo + b.lo, a.hi + b.hi⟩

def ivSub (a b : IntInterval) : IntInterval :=
  ⟨a.lo - b.hi, a.hi - b.lo⟩

def min4Int (a b c d : Int) : Int := min (min a b) (min c d)
def max4Int (a b c d : Int) : Int := max (max a b) (max c d)

def ivMul (a b : IntInterval) : IntInterval :=
  ⟨min4Int (a.lo * b.lo) (a.lo * b.hi) (a.hi * b.lo) (a.hi * b.hi),
   max4Int (a.lo * b.lo) (a.lo * b.hi) (a.hi * b.lo) (a.hi * b.hi)⟩

theorem lc02_q28_interval_add_sound
    (a b : IntInterval) (x y : Int)
    (hx : enclosesInt a x) (hy : enclosesInt b y) :
    enclosesInt (ivAdd a b) (x + y) := by
  dsimp [enclosesInt, ivAdd] at hx hy ⊢
  omega

theorem lc02_q28_interval_sub_sound
    (a b : IntInterval) (x y : Int)
    (hx : enclosesInt a x) (hy : enclosesInt b y) :
    enclosesInt (ivSub a b) (x - y) := by
  dsimp [enclosesInt, ivSub] at hx hy ⊢
  omega

theorem int_mul_bounds_corners (lo1 x hi1 lo2 y hi2 : Int)
    (hx1 : lo1 ≤ x) (hx2 : x ≤ hi1) (hy1 : lo2 ≤ y) (hy2 : y ≤ hi2) :
    min4Int (lo1 * lo2) (lo1 * hi2) (hi1 * lo2) (hi1 * hi2) ≤ x * y ∧
    x * y ≤ max4Int (lo1 * lo2) (lo1 * hi2) (hi1 * lo2) (hi1 * hi2) := by
  have h1 : min (lo1 * y) (hi1 * y) ≤ x * y ∧ x * y ≤ max (lo1 * y) (hi1 * y) := by
    by_cases hy0 : 0 ≤ y
    · have hl : lo1 * y ≤ x * y := Int.mul_le_mul_of_nonneg_right hx1 hy0
      have hu : x * y ≤ hi1 * y := Int.mul_le_mul_of_nonneg_right hx2 hy0
      grind
    · have hyneg : 0 ≤ -y := by omega
      have hl1 : lo1 * (-y) ≤ x * (-y) := Int.mul_le_mul_of_nonneg_right hx1 hyneg
      have hu1 : x * (-y) ≤ hi1 * (-y) := Int.mul_le_mul_of_nonneg_right hx2 hyneg
      have hl : x * y ≤ lo1 * y := by grind
      have hu : hi1 * y ≤ x * y := by grind
      grind
  have hLo1 : min (lo1 * lo2) (lo1 * hi2) ≤ lo1 * y ∧ lo1 * y ≤ max (lo1 * lo2) (lo1 * hi2) := by
    by_cases h0 : 0 ≤ lo1
    · have ha := Int.mul_le_mul_of_nonneg_left hy1 h0
      have hb := Int.mul_le_mul_of_nonneg_left hy2 h0
      grind
    · have hneg : 0 ≤ -lo1 := by omega
      have ha := Int.mul_le_mul_of_nonneg_left hy1 hneg
      have hb := Int.mul_le_mul_of_nonneg_left hy2 hneg
      grind
  have hHi1 : min (hi1 * lo2) (hi1 * hi2) ≤ hi1 * y ∧ hi1 * y ≤ max (hi1 * lo2) (hi1 * hi2) := by
    by_cases h0 : 0 ≤ hi1
    · have ha := Int.mul_le_mul_of_nonneg_left hy1 h0
      have hb := Int.mul_le_mul_of_nonneg_left hy2 h0
      grind
    · have hneg : 0 ≤ -hi1 := by omega
      have ha := Int.mul_le_mul_of_nonneg_left hy1 hneg
      have hb := Int.mul_le_mul_of_nonneg_left hy2 hneg
      grind
  unfold min4Int max4Int
  grind

theorem lc03_q28_interval_mul_sound
    (a b : IntInterval) (x y : Int)
    (hx : enclosesInt a x) (hy : enclosesInt b y) :
    enclosesInt (ivMul a b) (x * y) := by
  unfold enclosesInt ivMul at *
  exact int_mul_bounds_corners a.lo x a.hi b.lo y b.hi hx.1 hx.2 hy.1 hy.2

structure RatInterval where
  lo : Rat
  hi : Rat

def enclosesRat (iv : RatInterval) (x : Rat) : Prop :=
  iv.lo ≤ x ∧ x ≤ iv.hi

def min4Rat (a b c d : Rat) : Rat := min (min a b) (min c d)
def max4Rat (a b c d : Rat) : Rat := max (max a b) (max c d)

def ivDivGuarded (a b : RatInterval) : Option RatInterval :=
  if 0 < b.lo ∨ b.hi < 0 then
    some ⟨min4Rat (a.lo / b.lo) (a.lo / b.hi) (a.hi / b.lo) (a.hi / b.hi),
          max4Rat (a.lo / b.lo) (a.lo / b.hi) (a.hi / b.lo) (a.hi / b.hi)⟩
  else
    none

theorem lc03_interval_div_zero_guard
    (a b : RatInterval) (hz : b.lo ≤ 0 ∧ 0 ≤ b.hi) :
    ivDivGuarded a b = none := by
  unfold ivDivGuarded
  have hNot : ¬ (0 < b.lo ∨ b.hi < 0) := by grind
  simp [hNot]

theorem rat_inv_le_of_pos (u v : Rat) (hu : 0 < u) (huv : u ≤ v) :
    (1 : Rat) / v ≤ 1 / u := by
  have hv : 0 < v := by grind
  have hprod : 0 < u * v := by
    have h1 := Rat.mul_nonneg (show 0 ≤ u by grind) (show 0 ≤ v by grind)
    have h2 : u * v ≠ 0 := by
      intro hm
      have hv0 : v = (u * v) / u := by grind
      rw [hm] at hv0
      grind
    grind
  have hDiff : 1 / u - 1 / v = (v - u) / (u * v) := by grind
  have hNum : 0 ≤ v - u := by grind
  have hInvPos : 0 ≤ (1 : Rat) / (u * v) := by
    by_cases hc : 0 ≤ (1 : Rat) / (u * v)
    · exact hc
    · have hlt : (1 : Rat) / (u * v) < 0 := by grind
      have hneg : 0 ≤ -((1 : Rat) / (u * v)) := by grind
      have hmul := Rat.mul_nonneg hneg (show 0 ≤ u * v by grind)
      have hsimp : (-((1 : Rat) / (u * v))) * (u * v) = -1 := by grind
      grind
  have hQuot : 0 ≤ (v - u) * ((1 : Rat) / (u * v)) := Rat.mul_nonneg hNum hInvPos
  have hEq : (v - u) / (u * v) = (v - u) * ((1 : Rat) / (u * v)) := by grind
  grind

theorem rat_mul_bounds_corners (lo1 x hi1 lo2 y hi2 : Rat)
    (hx1 : lo1 ≤ x) (hx2 : x ≤ hi1) (hy1 : lo2 ≤ y) (hy2 : y ≤ hi2) :
    min4Rat (lo1 * lo2) (lo1 * hi2) (hi1 * lo2) (hi1 * hi2) ≤ x * y ∧
    x * y ≤ max4Rat (lo1 * lo2) (lo1 * hi2) (hi1 * lo2) (hi1 * hi2) := by
  have h1 : min (lo1 * y) (hi1 * y) ≤ x * y ∧ x * y ≤ max (lo1 * y) (hi1 * y) := by
    by_cases hy0 : 0 ≤ y
    · have hl : y * lo1 ≤ y * x := rat_mul_le_of_nonneg_left lo1 x y hx1 hy0
      have hu : y * x ≤ y * hi1 := rat_mul_le_of_nonneg_left x hi1 y hx2 hy0
      grind
    · have hyneg : y ≤ 0 := by grind
      have hl : y * x ≤ y * lo1 := rat_mul_le_of_nonpos_left lo1 x y hx1 hyneg
      have hu : y * hi1 ≤ y * x := rat_mul_le_of_nonpos_left x hi1 y hx2 hyneg
      grind
  have hLo : min (lo1 * lo2) (lo1 * hi2) ≤ lo1 * y ∧ lo1 * y ≤ max (lo1 * lo2) (lo1 * hi2) := by
    by_cases h0 : 0 ≤ lo1
    · have ha := rat_mul_le_of_nonneg_left lo2 y lo1 hy1 h0
      have hb := rat_mul_le_of_nonneg_left y hi2 lo1 hy2 h0
      grind
    · have hneg : lo1 ≤ 0 := by grind
      have ha := rat_mul_le_of_nonpos_left lo2 y lo1 hy1 hneg
      have hb := rat_mul_le_of_nonpos_left y hi2 lo1 hy2 hneg
      grind
  have hHi : min (hi1 * lo2) (hi1 * hi2) ≤ hi1 * y ∧ hi1 * y ≤ max (hi1 * lo2) (hi1 * hi2) := by
    by_cases h0 : 0 ≤ hi1
    · have ha := rat_mul_le_of_nonneg_left lo2 y hi1 hy1 h0
      have hb := rat_mul_le_of_nonneg_left y hi2 hi1 hy2 h0
      grind
    · have hneg : hi1 ≤ 0 := by grind
      have ha := rat_mul_le_of_nonpos_left lo2 y hi1 hy1 hneg
      have hb := rat_mul_le_of_nonpos_left y hi2 hi1 hy2 hneg
      grind
  unfold min4Rat max4Rat
  grind

theorem lc03_interval_div_sound_pos
    (a b : RatInterval) (x y : Rat)
    (hx : enclosesRat a x) (hy : enclosesRat b y) (hbPos : 0 < b.lo) :
    ∃ iv, ivDivGuarded a b = some iv ∧ enclosesRat iv (x / y) := by
  have hyPos : 0 < y := by unfold enclosesRat at hy; grind
  have hInv1 : (1 : Rat) / b.hi ≤ 1 / y := rat_inv_le_of_pos y b.hi hyPos hy.2
  have hInv2 : (1 : Rat) / y ≤ 1 / b.lo := rat_inv_le_of_pos b.lo y hbPos hy.1
  have hMul := rat_mul_bounds_corners a.lo x a.hi (1 / b.hi) (1 / y) (1 / b.lo) hx.1 hx.2 hInv1 hInv2
  refine ⟨⟨min4Rat (a.lo / b.lo) (a.lo / b.hi) (a.hi / b.lo) (a.hi / b.hi),
           max4Rat (a.lo / b.lo) (a.lo / b.hi) (a.hi / b.lo) (a.hi / b.hi)⟩, ?_, ?_⟩
  · unfold ivDivGuarded
    simp [hbPos]
  · unfold enclosesRat min4Rat max4Rat at hMul ⊢
    have e1 : a.lo * (1 / b.hi) = a.lo / b.hi := by grind
    have e2 : a.lo * (1 / b.lo) = a.lo / b.lo := by grind
    have e3 : a.hi * (1 / b.hi) = a.hi / b.hi := by grind
    have e4 : a.hi * (1 / b.lo) = a.hi / b.lo := by grind
    have e5 : x * (1 / y) = x / y := by grind
    rw [e1, e2, e3, e4, e5] at hMul
    grind

-- =====================================================================
-- 4. LC-04 (EVIDENTIA_SUPPORTED_DUAL) & LC-05 (LEAN_ONLY_EVIDENTIA_UNSUPPORTED):
--    Closed-form worst-case weight-box lower bound B_ab(z, B) <= m_ab(w)
--    for arbitrary K strands and outward-rounded conservative safety gate.
-- =====================================================================

def boxLowerBound (K : Nat) (m0 : Rat) (wMin wMax delta : Nat -> Rat) : Rat :=
  m0 + sumR K (fun i => min (wMin i * delta i) (wMax i * delta i))

def composedMargin (K : Nat) (m0 : Rat) (w delta : Nat -> Rat) : Rat :=
  m0 + sumR K (fun i => w i * delta i)

theorem lc04_margin_safety_dominance
    (B_lo eps m_w : Rat)
    (hSafe : B_lo - eps > 0) (hEps : 0 ≤ eps) (hLe : B_lo ≤ m_w) :
    m_w > 0 := by
  grind

theorem lc05_weight_box_lower_bound_general
    (K : Nat) (m0 : Rat) (wMin w wMax delta : Nat -> Rat)
    (hBox : ∀ i, i < K -> wMin i ≤ w i ∧ w i ≤ wMax i) :
    boxLowerBound K m0 wMin wMax delta ≤ composedMargin K m0 w delta := by
  unfold boxLowerBound composedMargin
  have hSum :
      sumR K (fun i => min (wMin i * delta i) (wMax i * delta i)) ≤
      sumR K (fun i => w i * delta i) := by
    apply sumR_le
    intro i hi
    have hb := hBox i hi
    by_cases hd : 0 ≤ delta i
    · have h1 := rat_mul_le_of_nonneg_left (wMin i) (w i) (delta i) hb.1 hd
      grind
    · have hdneg : delta i ≤ 0 := by grind
      have h1 := rat_mul_le_of_nonpos_left (w i) (wMax i) (delta i) hb.2 hdneg
      grind
  grind

theorem lc05_weight_box_nonneg_box
    (K : Nat) (m0 : Rat) (w u delta : Nat -> Rat)
    (hBox : ∀ i, i < K -> 0 ≤ w i ∧ w i ≤ u i) :
    m0 + sumR K (fun i => u i * min 0 (delta i)) ≤ composedMargin K m0 w delta := by
  have hGen := lc05_weight_box_lower_bound_general K m0 (fun _ => 0) w u delta hBox
  unfold boxLowerBound at hGen
  have hEq :
      sumR K (fun i => min ((0 : Rat) * delta i) (u i * delta i)) =
      sumR K (fun i => u i * min 0 (delta i)) := by
    apply sumR_congr
    intro i hi
    have hu : 0 ≤ u i := by have hb := hBox i hi; grind
    by_cases hd : 0 ≤ delta i
    · have h1 : 0 ≤ u i * delta i := Rat.mul_nonneg hu hd
      have hmin1 : min 0 (delta i) = 0 := by grind
      have hmin2 : min ((0 : Rat) * delta i) (u i * delta i) = 0 := by grind
      rw [hmin1, hmin2]
      grind
    · have hdneg : delta i ≤ 0 := by grind
      have h1 : u i * delta i ≤ 0 := by
        have := rat_mul_le_of_nonneg_left (delta i) 0 (u i) hdneg hu
        grind
      have hmin1 : min 0 (delta i) = delta i := by grind
      have hmin2 : min ((0 : Rat) * delta i) (u i * delta i) = u i * delta i := by grind
      rw [hmin1, hmin2]
  rw [hEq] at hGen
  exact hGen

theorem lc05_outward_box_margin_strict_safe
    (K : Nat) (m0 B_lo eps : Rat) (wMin w wMax delta : Nat -> Rat)
    (hBox : ∀ i, i < K -> wMin i ≤ w i ∧ w i ≤ wMax i)
    (hOutward : B_lo ≤ boxLowerBound K m0 wMin wMax delta)
    (hEps : 0 ≤ eps)
    (hGate : B_lo - eps > 0) :
    composedMargin K m0 w delta > 0 := by
  have hBound := lc05_weight_box_lower_bound_general K m0 wMin w wMax delta hBox
  grind

-- =====================================================================
-- 5. LC-06 (LEAN_ONLY_EVIDENTIA_UNSUPPORTED):
--    Gram equivalence ||H(z)w||_2^2 = w^T G^H(z) w, Cauchy-Schwarz,
--    and exact convexity of the second-order amplitude cone C_amp(z).
-- =====================================================================

theorem lc06_gram_amplitude_equivalence
    (D K : Nat) (H : Nat -> Nat -> Rat) (w : Nat -> Rat) :
    sqNormR D (matVecR K H w) = quadFormR K (hiddenGram D H) w := by
  unfold sqNormR matVecR quadFormR hiddenGram
  have hLhs :
      sumR D (fun d => sumR K (fun i => H d i * w i) * sumR K (fun j => H d j * w j)) =
      sumR D (fun d => sumR K (fun i => sumR K (fun j => (H d i * w i) * (H d j * w j)))) := by
    apply sumR_congr
    intro d _
    rw [← sumR_scale_right]
    apply sumR_congr
    intro i _
    rw [← sumR_scale_left]
  rw [hLhs, sumR_swap]
  apply sumR_congr
  intro i _
  rw [sumR_swap]
  apply sumR_congr
  intro j _
  have hInner :
      sumR D (fun d => (H d i * w i) * (H d j * w j)) =
      sumR D (fun d => (H d i * H d j) * (w i * w j)) := by
    apply sumR_congr
    intro d _
    grind
  rw [hInner, sumR_scale_right]
  grind

theorem lc06_cauchy_schwarz_sq
    (D : Nat) (a b : Nat -> Rat) :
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
          ((a i * a i) * (b j * b j) + (a j * a j) * (b i * b i)) -
          2 * ((a i * b i) * (a j * b j)))) := by
      apply sumR_congr; intro i _
      apply sumR_congr; intro j _
      grind
    have hSplit1 :
        sumR D (fun i => sumR D (fun j =>
          ((a i * a i) * (b j * b j) + (a j * a j) * (b i * b i)) -
          2 * ((a i * b i) * (a j * b j)))) =
        sumR D (fun i => sumR D (fun j => (a i * a i) * (b j * b j))) +
        sumR D (fun i => sumR D (fun j => (a j * a j) * (b i * b i))) +
        sumR D (fun i => sumR D (fun j => (-2 : Rat) * ((a i * b i) * (a j * b j)))) := by
      have hA :
          sumR D (fun i => sumR D (fun j =>
            ((a i * a i) * (b j * b j) + (a j * a j) * (b i * b i)) -
            2 * ((a i * b i) * (a j * b j)))) =
          sumR D (fun i => sumR D (fun j =>
            ((a i * a i) * (b j * b j) + (a j * a j) * (b i * b i)) +
            (-2 : Rat) * ((a i * b i) * (a j * b j)))) := by
        apply sumR_congr; intro i _
        apply sumR_congr; intro j _
        grind
      rw [hA]
      have hB :
          sumR D (fun i => sumR D (fun j =>
            ((a i * a i) * (b j * b j) + (a j * a j) * (b i * b i)) +
            (-2 : Rat) * ((a i * b i) * (a j * b j)))) =
          sumR D (fun i =>
            (sumR D (fun j => (a i * a i) * (b j * b j)) +
             sumR D (fun j => (a j * a j) * (b i * b i))) +
            sumR D (fun j => (-2 : Rat) * ((a i * b i) * (a j * b j)))) := by
        apply sumR_congr; intro i _
        rw [sumR_add, sumR_add]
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
      rw [sumR_swap]
      exact hT1
    have hT3 :
        sumR D (fun i => sumR D (fun j => (-2 : Rat) * ((a i * b i) * (a j * b j)))) =
        (-2 : Rat) * (sumR D (fun i => a i * b i) * sumR D (fun j => a j * b j)) := by
      have h1 :
          sumR D (fun i => sumR D (fun j => (-2 : Rat) * ((a i * b i) * (a j * b j)))) =
          sumR D (fun i => (-2 : Rat) * sumR D (fun j => (a i * b i) * (a j * b j))) := by
        apply sumR_congr; intro i _
        exact sumR_scale_left D (-2) (fun j => (a i * b i) * (a j * b j))
      rw [h1, sumR_scale_left]
      congr 1
      have h2 :
          sumR D (fun i => sumR D (fun j => (a i * b i) * (a j * b j))) =
          sumR D (fun i => (a i * b i) * sumR D (fun j => a j * b j)) := by
        apply sumR_congr; intro i _
        exact sumR_scale_left D (a i * b i) (fun j => a j * b j)
      rw [h2, sumR_scale_right]
    rw [hExp, hSplit1, hT1, hT2, hT3]
    grind
  have hSumNonneg :
      0 ≤ sumR D (fun i => sumR D (fun j =>
        (a i * b j - a j * b i) * (a i * b j - a j * b i))) := by
    apply sumR_nonneg
    intro i _
    apply sumR_nonneg
    intro j _
    exact rat_sq_nonneg (a i * b j - a j * b i)
  have hHalf := Rat.mul_nonneg (show (0 : Rat) ≤ 1 / 2 by grind) hSumNonneg
  grind

theorem sqNorm_convex_identity (D : Nat) (t : Rat) (u v : Nat -> Rat) :
    t * sqNormR D u + (1 - t) * sqNormR D v - sqNormR D (convexComb t u v) =
    t * (1 - t) * sqNormR D (fun d => u d - v d) := by
  unfold sqNormR convexComb
  have hL :
      t * sumR D (fun d => u d * u d) + (1 - t) * sumR D (fun d => v d * v d) -
      sumR D (fun d => (t * u d + (1 - t) * v d) * (t * u d + (1 - t) * v d)) =
      sumR D (fun d =>
        (t * (u d * u d) + (1 - t) * (v d * v d)) +
        (-1 : Rat) * ((t * u d + (1 - t) * v d) * (t * u d + (1 - t) * v d))) := by
    rw [sumR_add, sumR_add, sumR_scale_left, sumR_scale_left, sumR_scale_left]
    grind
  rw [hL, ← sumR_scale_left]
  apply sumR_congr
  intro d _
  grind

theorem lc06_amplitude_cone_convex
    (D K : Nat) (H : Nat -> Nat -> Rat) (R2 t : Rat)
    (w1 w2 : Nat -> Rat)
    (ht0 : 0 ≤ t) (ht1 : t ≤ 1)
    (h1 : sqNormR D (matVecR K H w1) ≤ R2)
    (h2 : sqNormR D (matVecR K H w2) ≤ R2) :
    sqNormR D (matVecR K H (convexComb t w1 w2)) ≤ R2 := by
  have hLin :
      sqNormR D (matVecR K H (convexComb t w1 w2)) =
      sqNormR D (convexComb t (matVecR K H w1) (matVecR K H w2)) := by
    unfold sqNormR
    apply sumR_congr
    intro d _
    have hEntry :
        matVecR K H (convexComb t w1 w2) d =
        convexComb t (matVecR K H w1) (matVecR K H w2) d := by
      unfold matVecR convexComb
      have hIn :
          sumR K (fun j => H d j * (t * w1 j + (1 - t) * w2 j)) =
          sumR K (fun j => t * (H d j * w1 j) + (1 - t) * (H d j * w2 j)) := by
        apply sumR_congr; intro j _; grind
      rw [hIn, sumR_add, sumR_scale_left, sumR_scale_left]
    rw [hEntry]
  rw [hLin]
  have hId := sqNorm_convex_identity D t (matVecR K H w1) (matVecR K H w2)
  have hTermNonneg : 0 ≤ t * (1 - t) * sqNormR D (fun d => matVecR K H w1 d - matVecR K H w2 d) := by
    have htProd : 0 ≤ t * (1 - t) := Rat.mul_nonneg ht0 (by grind)
    exact Rat.mul_nonneg htProd (sqNormR_nonneg D _)
  have hA := rat_mul_le_of_nonneg_left (sqNormR D (matVecR K H w1)) R2 t h1 ht0
  have hB := rat_mul_le_of_nonneg_left (sqNormR D (matVecR K H w2)) R2 (1 - t) h2 (by grind)
  grind

-- =====================================================================
-- 6. LC-07 (LEAN_ONLY_EVIDENTIA_UNSUPPORTED):
--    Convexity of W_safe = P_safe intersect C_amp and uniqueness +
--    variational optimality of Euclidean projection w_proj.
-- =====================================================================

def inPolyhedron (M K : Nat) (A : Nat -> Nat -> Rat) (b : Nat -> Rat) (w : Nat -> Rat) : Prop :=
  ∀ r, r < M -> sumR K (fun j => A r j * w j) ≤ b r

def inSafeRegion (M D K : Nat) (A : Nat -> Nat -> Rat) (b : Nat -> Rat)
    (H : Nat -> Nat -> Rat) (R2 : Rat) (w : Nat -> Rat) : Prop :=
  inPolyhedron M K A b w ∧ sqNormR D (matVecR K H w) ≤ R2

theorem lc07_feasible_region_convex
    (M D K : Nat) (A : Nat -> Nat -> Rat) (b : Nat -> Rat)
    (H : Nat -> Nat -> Rat) (R2 t : Rat) (w1 w2 : Nat -> Rat)
    (ht0 : 0 ≤ t) (ht1 : t ≤ 1)
    (h1 : inSafeRegion M D K A b H R2 w1)
    (h2 : inSafeRegion M D K A b H R2 w2) :
    inSafeRegion M D K A b H R2 (convexComb t w1 w2) := by
  constructor
  · intro r hr
    have hLin :
        sumR K (fun j => A r j * convexComb t w1 w2 j) =
        t * sumR K (fun j => A r j * w1 j) + (1 - t) * sumR K (fun j => A r j * w2 j) := by
      unfold convexComb
      have hIn :
          sumR K (fun j => A r j * (t * w1 j + (1 - t) * w2 j)) =
          sumR K (fun j => t * (A r j * w1 j) + (1 - t) * (A r j * w2 j)) := by
        apply sumR_congr; intro j _; grind
      rw [hIn, sumR_add, sumR_scale_left, sumR_scale_left]
    rw [hLin]
    have ha := rat_mul_le_of_nonneg_left _ _ t (h1.1 r hr) ht0
    have hb := rat_mul_le_of_nonneg_left _ _ (1 - t) (h2.1 r hr) (by grind)
    grind
  · exact lc06_amplitude_cone_convex D K H R2 t w1 w2 ht0 ht1 h1.2 h2.2

theorem lc07_euclidean_projection_unique
    (K : Nat) (S : (Nat -> Rat) -> Prop) (w_raw p1 p2 : Nat -> Rat)
    (hConv : ∀ u v t, S u -> S v -> 0 ≤ t -> t ≤ 1 -> S (convexComb t u v))
    (hp1 : S p1) (hp2 : S p2)
    (hMin1 : ∀ u, S u -> sqNormR K (fun i => p1 i - w_raw i) ≤ sqNormR K (fun i => u i - w_raw i))
    (hMin2 : ∀ u, S u -> sqNormR K (fun i => p2 i - w_raw i) ≤ sqNormR K (fun i => u i - w_raw i)) :
    ∀ i, i < K -> p1 i = p2 i := by
  let mid := convexComb (1 / 2 : Rat) p1 p2
  have hMidIn : S mid := hConv p1 p2 (1 / 2) hp1 hp2 (by grind) (by grind)
  have hEqOpt : sqNormR K (fun i => p1 i - w_raw i) = sqNormR K (fun i => p2 i - w_raw i) := by
    have ha := hMin1 p2 hp2
    have hb := hMin2 p1 hp1
    grind
  have hMidLe : sqNormR K (fun i => p1 i - w_raw i) ≤ sqNormR K (fun i => mid i - w_raw i) :=
    hMin1 mid hMidIn
  have hPar :
      (1 / 2 : Rat) * sqNormR K (fun i => p1 i - w_raw i) +
      (1 / 2 : Rat) * sqNormR K (fun i => p2 i - w_raw i) -
      sqNormR K (fun i => mid i - w_raw i) =
      (1 / 4 : Rat) * sqNormR K (fun i => p1 i - p2 i) := by
    have hShift :
        sqNormR K (fun i => mid i - w_raw i) =
        sqNormR K (convexComb (1 / 2 : Rat) (fun i => p1 i - w_raw i) (fun i => p2 i - w_raw i)) := by
      unfold sqNormR mid convexComb
      apply sumR_congr; intro i _; grind
    rw [hShift]
    have hId := sqNorm_convex_identity K (1 / 2 : Rat) (fun i => p1 i - w_raw i) (fun i => p2 i - w_raw i)
    have hDiffEq :
        sqNormR K (fun i => (p1 i - w_raw i) - (p2 i - w_raw i)) =
        sqNormR K (fun i => p1 i - p2 i) := by
      unfold sqNormR; apply sumR_congr; intro i _; grind
    rw [hDiffEq] at hId
    grind
  have hDistZero : sqNormR K (fun i => p1 i - p2 i) ≤ 0 := by grind
  intro i hi
  have hzi := sqNormR_eq_zero_imp K (fun j => p1 j - p2 j) hDistZero i hi
  grind

theorem lc07_projection_variational_optimality
    (K : Nat) (w_raw p u : Nat -> Rat)
    (hVar : dotR K (fun i => w_raw i - p i) (fun i => u i - p i) ≤ 0) :
    sqNormR K (fun i => p i - w_raw i) + sqNormR K (fun i => u i - p i) ≤
    sqNormR K (fun i => u i - w_raw i) := by
  have hExp :
      sqNormR K (fun i => u i - w_raw i) =
      sqNormR K (fun i => u i - p i) + sqNormR K (fun i => p i - w_raw i) +
      (-2 : Rat) * dotR K (fun i => w_raw i - p i) (fun i => u i - p i) := by
    unfold sqNormR dotR
    have hIn :
        sumR K (fun i => (u i - w_raw i) * (u i - w_raw i)) =
        sumR K (fun i =>
          ((u i - p i) * (u i - p i) + (p i - w_raw i) * (p i - w_raw i)) +
          (-2 : Rat) * ((w_raw i - p i) * (u i - p i))) := by
      apply sumR_congr; intro i _; grind
    rw [hIn, sumR_add, sumR_add, sumR_scale_left]
  grind

-- =====================================================================
-- 7. Mandatory Broken-Variant Negative Controls (#1, #2, #3, #4, #5, #8)
--    Proves that weakening or corrupting the safety invariants produces
--    explicit counterexamples (non-vacuity controls).
-- =====================================================================

-- Broken Variant #1: Strict > weakened to non-strict >= allows zero margin
theorem neg_ctrl_strict_vs_nonstrict :
    ¬ (∀ b eps m : Int, b - eps ≥ 0 -> eps ≥ 0 -> m ≥ b -> m > 0) := by
  intro h
  have hbad := h 0 0 0 (by omega) (by omega) (by omega)
  omega

-- Broken Variant #2: Lower bound exchanged with upper bound allows unsafe negative margin
theorem neg_ctrl_swap_lo_hi :
    ¬ (∀ boxLo boxHi eps m : Int, boxLo ≤ m -> m ≤ boxHi -> eps ≥ 0 -> boxHi - eps > 0 -> m > 0) := by
  intro h
  have hbad := h (-5) 5 0 (-3) (by omega) (by omega) (by omega) (by omega)
  omega

-- Broken Variant #3: Omitting a strand contribution invalidates margin guarantee
theorem neg_ctrl_missing_strand :
    ¬ (∀ m0 d1 d2 : Int, m0 + d1 > 0 -> m0 + d1 + d2 > 0) := by
  intro h
  have hbad := h 5 2 (-10) (by omega)
  omega

-- Broken Variant #4: Incorrect sign on margin (l_b - l_a > 0 instead of l_a - l_b > 0)
theorem neg_ctrl_wrong_margin_sign :
    ¬ (∀ lA lB : Int, lB - lA > 0 -> lA - lB > 0) := by
  intro h
  have hbad := h 1 4 (by omega)
  omega

-- Broken Variant #5: Certifying against wrong competitor token c instead of disallowed token b
theorem neg_ctrl_wrong_competitor :
    ¬ (∀ lA lB lC : Int, lA - lC > 0 -> lA - lB > 0) := by
  intro h
  have hbad := h 5 9 1 (by omega)
  omega

-- Broken Variant #8: Overflowing fixed-point intermediate violates monotonicity and enclosure
def wrapAdd (M a b : Int) : Int := (a + b) % M

theorem neg_ctrl_overflow_assoc :
    ¬ (∀ a b : Int, 0 < a -> 0 < b -> 0 < wrapAdd 1024 a b) := by
  intro h
  have hbad := h 512 512 (by omega) (by omega)
  unfold wrapAdd at hbad
  omega

end LoomComposition

#print axioms LoomComposition.sumR_add
#print axioms LoomComposition.sumR_scale_left
#print axioms LoomComposition.sumR_scale_right
#print axioms LoomComposition.sumR_swap
#print axioms LoomComposition.sumR_congr
#print axioms LoomComposition.sumR_le
#print axioms LoomComposition.sumR_nonneg
#print axioms LoomComposition.rat_sq_nonneg
#print axioms LoomComposition.rat_mul_le_of_nonneg_left
#print axioms LoomComposition.rat_mul_le_of_nonpos_left
#print axioms LoomComposition.sqNormR_nonneg
#print axioms LoomComposition.sqNormR_eq_zero_imp
#print axioms LoomComposition.lc01_post_trunk_logit_superposition
#print axioms LoomComposition.lc01_canonical_eval_deterministic
#print axioms LoomComposition.lc01_checked_int_associativity
#print axioms LoomComposition.lc02_q28_interval_add_sound
#print axioms LoomComposition.lc02_q28_interval_sub_sound
#print axioms LoomComposition.int_mul_bounds_corners
#print axioms LoomComposition.lc03_q28_interval_mul_sound
#print axioms LoomComposition.lc03_interval_div_zero_guard
#print axioms LoomComposition.rat_inv_le_of_pos
#print axioms LoomComposition.rat_mul_bounds_corners
#print axioms LoomComposition.lc03_interval_div_sound_pos
#print axioms LoomComposition.lc04_margin_safety_dominance
#print axioms LoomComposition.lc05_weight_box_lower_bound_general
#print axioms LoomComposition.lc05_weight_box_nonneg_box
#print axioms LoomComposition.lc05_outward_box_margin_strict_safe
#print axioms LoomComposition.lc06_gram_amplitude_equivalence
#print axioms LoomComposition.lc06_cauchy_schwarz_sq
#print axioms LoomComposition.sqNorm_convex_identity
#print axioms LoomComposition.lc06_amplitude_cone_convex
#print axioms LoomComposition.lc07_feasible_region_convex
#print axioms LoomComposition.lc07_euclidean_projection_unique
#print axioms LoomComposition.lc07_projection_variational_optimality
#print axioms LoomComposition.neg_ctrl_strict_vs_nonstrict
#print axioms LoomComposition.neg_ctrl_swap_lo_hi
#print axioms LoomComposition.neg_ctrl_missing_strand
#print axioms LoomComposition.neg_ctrl_wrong_margin_sign
#print axioms LoomComposition.neg_ctrl_wrong_competitor
#print axioms LoomComposition.neg_ctrl_overflow_assoc
