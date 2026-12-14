import QueuePolicy
import LoomPairBounds

/- SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
   p / q is a multiplier on the *whole* post-trunk addition in one route.
   The unit multiplier is the original local replay at quarter blend.
   Endpoints are measured nanologits. An additive error up to 100000
   nanologits on the favorable side is allowed at the queried multiplier.
   No assumption about the identity of other competitors is necessary. -/
namespace QueuePair

def upper (a b p q : Int) := a * (q-p) + b * p + 100000 * q

/-- At or above half the old hit is lost. Below half, the new hit is
    lost. These are necessary conditions even if ties favor the target. -/
theorem separated (a b c d p q : Int) (den : 0 < q)
    (falls : b ≤ a) (rises : c ≤ d)
    (oldHalf : a + b + 100000 + 100000 < 0)
    (newHalf : d + c + 100000 + 100000 < 0) :
    upper a b p q < 0 ∨ upper c d p q < 0 := by
  unfold upper
  by_cases h : q ≤ p+p
  · left
    have loss := Int.mul_nonneg (Int.sub_nonneg.mpr falls) (Int.sub_nonneg.mpr h)
    have strict := Int.mul_neg_of_neg_of_pos oldHalf den
    simp only [Int.mul_add, Int.add_mul, Int.mul_sub, Int.sub_mul] at loss strict ⊢
    omega
  · right
    have loss := Int.mul_nonneg (Int.sub_nonneg.mpr rises)
      (show 0 ≤ q-(p+p) by omega)
    have strict := Int.mul_neg_of_neg_of_pos newHalf den
    simp only [Int.mul_add, Int.add_mul, Int.mul_sub, Int.sub_mul] at loss strict ⊢
    omega

/-- Label 1224 against space and label 3577 against token 2568. -/
theorem math_pair (p q : Int) (den : 0 < q) :
    upper 4033288 (-5816569) p q < 0 ∨ upper (-7650798) 1275391 p q < 0 := by
  have a := LoomPairBounds.math_quote 0 100000 (by decide) (by decide)
  have b := LoomPairBounds.math_gain 0 100000 (by decide) (by decide)
  exact separated _ _ _ _ p q den (by decide) (by decide)
    (by simpa only [Int.sub_eq_add_neg, Int.neg_zero, Int.add_zero] using a)
    (by simpa only [Int.sub_eq_add_neg, Int.neg_zero, Int.add_zero] using b)

/-- Label 1224 against space and label 3875 against token 264. -/
theorem physics_pair (p q : Int) (den : 0 < q) :
    upper 4033288 (-12949121) p q < 0 ∨ upper (-5708282) 437873 p q < 0 := by
  have a := LoomPairBounds.physics_quote 0 100000 (by decide) (by decide)
  have b := LoomPairBounds.physics_gain 0 100000 (by decide) (by decide)
  exact separated _ _ _ _ p q den (by decide) (by decide)
    (by simpa only [Int.sub_eq_add_neg, Int.neg_zero, Int.add_zero] using a)
    (by simpa only [Int.sub_eq_add_neg, Int.neg_zero, Int.add_zero] using b)

/-- The witnesses can be in different windows. Both independent checks
    would force hits. A negative upper bound rules out one of them. -/
theorem incompatible (xs ys : List QueuePolicy.Site) (old new : QueuePolicy.Site)
    (f g h i j k : Nat) (u v : Int)
    (xo : old ∈ xs) (yn : new ∈ ys)
    (base : old.frozen = old.label) (prior : new.parent = new.label)
    (boundOld : old.proposal = old.label → 0 ≤ u)
    (boundNew : new.proposal = new.label → 0 ≤ v)
    (sep : u < 0 ∨ v < 0) :
    ¬ (QueuePolicy.accepts xs f g h ∧ QueuePolicy.accepts ys i j k) := by
  rintro ⟨left, right⟩
  have hu := boundOld (QueuePolicy.no_swaps _ _ _ _ left old xo (.inl base))
  have hv := boundNew (QueuePolicy.no_swaps _ _ _ _ right new yn (.inr prior))
  omega

#print axioms separated
#print axioms math_pair
#print axioms physics_pair
#print axioms incompatible
end QueuePair
