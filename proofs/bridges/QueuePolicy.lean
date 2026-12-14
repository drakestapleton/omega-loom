import Std

/- SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
   A window has 256 aligned positions. A success is a top-1 match to the
   next-token label. Scores are nonnegative micro-nats. This model starts
   after the independent executable has verified the panel and both hashes. -/
namespace QueuePolicy

structure Site where
  label : Nat
  frozen : Nat
  parent : Nat
  proposal : Nat

def protect (s : Site) : Bool := s.frozen == s.label || s.parent == s.label
def pass (s : Site) : Bool := s.proposal == s.label
def missed (s : Site) : Bool := protect s && !pass s
def bits (s : Site) : Bool × Bool := (protect s, pass s)

def accepts (xs : List Site) (base prior next : Nat) : Prop :=
  xs.length = 256 ∧ (xs.filter missed).length = 0 ∧ next < base ∧ next < prior

theorem no_swaps (xs : List Site) (base prior next : Nat)
    (ok : accepts xs base prior next) (s : Site) (mem : s ∈ xs) :
    (s.frozen = s.label ∨ s.parent = s.label) → s.proposal = s.label := by
  intro protectedSite
  by_cases hit : s.proposal = s.label
  · exact hit
  have bad : s ∈ xs.filter missed := by
    exact List.mem_filter.mpr ⟨mem, by simp [missed, protect, pass, protectedSite, hit]⟩
  have empty := List.length_eq_zero_iff.mp ok.2.1
  rw [empty] at bad
  contradiction

/-- For normal binary32 scales the integer mantissa and signed nibble are
    unchanged. Exponent bias and the common 2^-23 factor cancel on both sides.
    The executable refuses zero-crossing and subnormal exponent adjustments. -/
theorem scaled_digit (mantissa q : Int) (e k : Nat) (safe : k < e) :
    q * mantissa * 2 ^ (e - k) * 2 ^ k = q * mantissa * 2 ^ e := by
  rw [Int.mul_assoc, ← Int.pow_add, Nat.sub_add_cancel (Nat.le_of_lt safe)]

theorem neg_ctrl_trade :
    let a : Site := ⟨10, 10, 0, 0⟩
    let b : Site := ⟨10, 0, 0, 10⟩
    ([a,b].filter protect).length = ([a,b].filter pass).length ∧
    ([a,b].filter missed).length = 1 := by decide

theorem neg_ctrl_parent_only :
    missed ⟨12, 3, 12, 4⟩ = true := by decide

theorem neg_ctrl_empty :
    ¬ accepts [] 4 3 2 := by simp [accepts]

#print axioms no_swaps
#print axioms scaled_digit
#print axioms neg_ctrl_trade
#print axioms neg_ctrl_parent_only
#print axioms neg_ctrl_empty
end QueuePolicy
