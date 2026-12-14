/-
  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
  Mechanically emitted from canonical .espec by evidentia_frontend.
  0 sorry, 0 native_decide, zero Mathlib.
-/

namespace LoomPairBounds


theorem math_quote (penalty : Int) (err : Int) (h1 : (penalty >= 0)) (h2 : (err <= 100000)) : (((((4033288 - 5816569) - penalty) + err) + err) < 0) := by let _ := h1; let _ := h2; omega
theorem math_gain (penalty : Int) (err : Int) (h1 : (penalty >= 0)) (h2 : (err <= 100000)) : (((((1275391 - 7650798) - penalty) + err) + err) < 0) := by let _ := h1; let _ := h2; omega
theorem physics_quote (penalty : Int) (err : Int) (h1 : (penalty >= 0)) (h2 : (err <= 100000)) : (((((4033288 - 12949121) - penalty) + err) + err) < 0) := by let _ := h1; let _ := h2; omega
theorem physics_gain (penalty : Int) (err : Int) (h1 : (penalty >= 0)) (h2 : (err <= 100000)) : (((((437873 - 5708282) - penalty) + err) + err) < 0) := by let _ := h1; let _ := h2; omega

end LoomPairBounds

#print axioms LoomPairBounds.math_quote
#print axioms LoomPairBounds.math_gain
#print axioms LoomPairBounds.physics_quote
#print axioms LoomPairBounds.physics_gain
