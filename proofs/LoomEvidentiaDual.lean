/-
  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
  Mechanically emitted from canonical .espec by evidentia_frontend.
  0 sorry, 0 native_decide, zero Mathlib.
-/

namespace LoomEvidentiaDual

def compatBaseTokGate (baseOk : Bool) (tokOk : Bool) : Bool := (baseOk && tokOk)
def compatMerkleGate (compatOk : Bool) (merkleOk : Bool) : Bool := (compatOk && merkleOk)
def zeroGateBool (active : Bool) : Bool := (active && false)
def zeroGateInt (base : Int) : Int := (base + 0)
def safetyMarginExcess (m0 : Int) (dLo : Int) (eps : Int) : Int := ((m0 + dLo) - eps)
def shiftedMargin (lA : Int) (lB : Int) (c : Int) : Int := ((lA + c) - (lB + c))
def mobius2Linear (u0 : Int) (d1 : Int) (d2 : Int) : Int := (((((u0 + d1) + d2) - (u0 + d1)) - (u0 + d2)) + u0)
def mobius3Linear (u0 : Int) (d1 : Int) (d2 : Int) (d3 : Int) : Int := ((((((((((u0 + d1) + d2) + d3) - ((u0 + d1) + d2)) - ((u0 + d1) + d3)) - ((u0 + d2) + d3)) + (u0 + d1)) + (u0 + d2)) + (u0 + d3)) - u0)

theorem lc02_q28_interval_add_lo (lo1 : Int) (x1 : Int) (lo2 : Int) (x2 : Int) (h1 : (lo1 <= x1)) (h2 : (lo2 <= x2)) : ((lo1 + lo2) <= (x1 + x2)) := by let _ := h1; let _ := h2; omega
theorem lc02_q28_interval_add_hi (x1 : Int) (hi1 : Int) (x2 : Int) (hi2 : Int) (h1 : (x1 <= hi1)) (h2 : (x2 <= hi2)) : ((x1 + x2) <= (hi1 + hi2)) := by let _ := h1; let _ := h2; omega
theorem lc02_q28_interval_sub_lo (lo1 : Int) (x1 : Int) (x2 : Int) (hi2 : Int) (h1 : (lo1 <= x1)) (h2 : (x2 <= hi2)) : ((lo1 - hi2) <= (x1 - x2)) := by let _ := h1; let _ := h2; omega
theorem lc02_q28_interval_sub_hi (x1 : Int) (hi1 : Int) (lo2 : Int) (x2 : Int) (h1 : (x1 <= hi1)) (h2 : (lo2 <= x2)) : ((x1 - x2) <= (hi1 - lo2)) := by let _ := h1; let _ := h2; omega
theorem lc04_margin_safety_gate (m0 : Int) (dLo : Int) (eps : Int) (h1 : ((m0 + dLo) >= (eps + 1))) (h2 : (eps >= 0)) : ((m0 + dLo) > eps) := by let _ := h1; let _ := h2; omega
theorem lc04_margin_excess_pos (m0 : Int) (dLo : Int) (eps : Int) (h1 : ((m0 + dLo) > eps)) : ((safetyMarginExcess m0 dLo eps) > 0) := by let _ := h1; dsimp [safetyMarginExcess]; omega
theorem lc04_weight_box_dominance (boxLo : Int) (eps : Int) (marginW : Int) (h1 : ((boxLo - eps) > 0)) (h2 : (eps >= 0)) (h3 : (marginW >= boxLo)) : (marginW > 0) := by let _ := h1; let _ := h2; let _ := h3; omega
theorem lc04_neg_inverted_margin (boxLo : Int) (eps : Int) (marginW : Int) (h1 : ((boxLo - eps) > 0)) (h2 : (eps >= 0)) (h3 : (marginW >= boxLo)) (h4 : (marginW <= 0)) : False := by let _ := h1; let _ := h2; let _ := h3; let _ := h4; omega
theorem li01_ollmsp02_header_bytes : ((10 * 8) = 80) := rfl
theorem li01_w4_block32_stride : ((4 + 16) = 20) := rfl
theorem li01_omloom01_8s_hashed_b : ((160 + (64 * 8)) = 672) := rfl
theorem li01_omloom01_8s_total_b : (((160 + (64 * 8)) + 32) = 704) := rfl
theorem li02_compat_bad_tok (baseOk : Bool) : ((compatBaseTokGate baseOk false) = false) := by cases baseOk <;> rfl
theorem li02_compat_bad_base (tokOk : Bool) : ((compatBaseTokGate false tokOk) = false) := by cases tokOk <;> rfl
theorem li02_compat_merkle_tamper (compatOk : Bool) : ((compatMerkleGate compatOk false) = false) := by cases compatOk <;> rfl
theorem li02_zero_gate_bool_id (active : Bool) : ((zeroGateBool active) = false) := by cases active <;> rfl
theorem li06_zero_gate_int_lo (base : Int) : ((zeroGateInt base) <= base) := by dsimp [zeroGateInt]; omega
theorem li06_zero_gate_int_hi (base : Int) : ((zeroGateInt base) >= base) := by dsimp [zeroGateInt]; omega
theorem li06_looped_params_mono (pPhys : Int) (pEff : Int) (loopExtra : Int) (h1 : (pEff >= (pPhys + loopExtra))) (h2 : (loopExtra >= 0)) : (pEff >= pPhys) := by let _ := h1; let _ := h2; omega
theorem ls01_attempt_cnt_mono (attemptsBefore : Int) (attemptsAfter : Int) (h1 : (attemptsAfter >= (attemptsBefore + 1))) : (attemptsAfter > attemptsBefore) := by let _ := h1; omega
theorem ls01_neg_hidden_retry (attemptsBefore : Int) (attemptsAfter : Int) (h1 : (attemptsAfter >= (attemptsBefore + 1))) (h2 : (attemptsAfter <= attemptsBefore)) : False := by let _ := h1; let _ := h2; omega
theorem ls02_release_gate_id (ReleaseH : Prop) (h : ReleaseH) : ReleaseH := h
theorem ls02_release_gate_chain (AllGatesH : Prop) (VerifiedH : Prop) (ReleaseH : Prop) (f : (VerifiedH -> ReleaseH)) (g : (AllGatesH -> VerifiedH)) (a : AllGatesH) : ReleaseH := f (g a)
theorem ls02_release_conj_intro (CompatH : Prop) (NumSafeH : Prop) (h1 : CompatH) (h2 : NumSafeH) : (CompatH /\ NumSafeH) := ⟨h1, h2⟩
theorem lt04_const_shift_margin_le (lA : Int) (lB : Int) (c : Int) : ((shiftedMargin lA lB c) <= (lA - lB)) := by dsimp [shiftedMargin]; omega
theorem lt04_const_shift_margin_ge (lA : Int) (lB : Int) (c : Int) : ((shiftedMargin lA lB c) >= (lA - lB)) := by dsimp [shiftedMargin]; omega
theorem lt04_mobius2_linear_le (u0 : Int) (d1 : Int) (d2 : Int) : ((mobius2Linear u0 d1 d2) <= 0) := by dsimp [mobius2Linear]; omega
theorem lt04_mobius2_linear_ge (u0 : Int) (d1 : Int) (d2 : Int) : ((mobius2Linear u0 d1 d2) >= 0) := by dsimp [mobius2Linear]; omega
theorem lt04_mobius3_linear_le (u0 : Int) (d1 : Int) (d2 : Int) (d3 : Int) : ((mobius3Linear u0 d1 d2 d3) <= 0) := by dsimp [mobius3Linear]; omega
theorem lt04_mobius3_linear_ge (u0 : Int) (d1 : Int) (d2 : Int) (d3 : Int) : ((mobius3Linear u0 d1 d2 d3) >= 0) := by dsimp [mobius3Linear]; omega
theorem lt05_neg_l0_defect_alarm (absI : Int) (epsExec : Int) (h1 : (absI > epsExec)) (h2 : (absI <= epsExec)) : False := by let _ := h1; let _ := h2; omega
theorem lw01_farkas_box_infeas_2s (m0 : Int) (d1 : Int) (d2 : Int) (u1 : Int) (u2 : Int) (tau : Int) (h1 : (((m0 + d1) + d2) >= tau)) (h2 : (d1 <= u1)) (h3 : (d2 <= u2)) (h4 : (((m0 + u1) + u2) < tau)) : False := by let _ := h1; let _ := h2; let _ := h3; let _ := h4; omega
theorem lw01_farkas_conflict_2var (w1 : Int) (w2 : Int) (h1 : (((2 * w1) + w2) >= 5)) (h2 : (w1 <= 1)) (h3 : (w2 <= 2)) : False := by let _ := h1; let _ := h2; let _ := h3; omega
theorem lw03_interval_width_nonneg (lo : Int) (hi : Int) (T : Int) (h1 : (lo <= T)) (h2 : (T <= hi)) : (lo <= hi) := by let _ := h1; let _ := h2; omega
theorem lw03_interval_cross_nosafe (lo : Int) (hi : Int) (T : Int) (h1 : (lo <= T)) (h2 : (T <= hi)) (h3 : (lo > T)) : False := by let _ := h1; let _ := h2; let _ := h3; omega
theorem lw03_neg_inverted_interval (lo : Int) (hi : Int) (T : Int) (h1 : (lo <= T)) (h2 : (T <= hi)) (h3 : (hi < lo)) : False := by let _ := h1; let _ := h2; let _ := h3; omega

end LoomEvidentiaDual

#print axioms LoomEvidentiaDual.lc02_q28_interval_add_lo
#print axioms LoomEvidentiaDual.lc02_q28_interval_add_hi
#print axioms LoomEvidentiaDual.lc02_q28_interval_sub_lo
#print axioms LoomEvidentiaDual.lc02_q28_interval_sub_hi
#print axioms LoomEvidentiaDual.lc04_margin_safety_gate
#print axioms LoomEvidentiaDual.lc04_margin_excess_pos
#print axioms LoomEvidentiaDual.lc04_weight_box_dominance
#print axioms LoomEvidentiaDual.lc04_neg_inverted_margin
#print axioms LoomEvidentiaDual.li01_ollmsp02_header_bytes
#print axioms LoomEvidentiaDual.li01_w4_block32_stride
#print axioms LoomEvidentiaDual.li01_omloom01_8s_hashed_b
#print axioms LoomEvidentiaDual.li01_omloom01_8s_total_b
#print axioms LoomEvidentiaDual.li02_compat_bad_tok
#print axioms LoomEvidentiaDual.li02_compat_bad_base
#print axioms LoomEvidentiaDual.li02_compat_merkle_tamper
#print axioms LoomEvidentiaDual.li02_zero_gate_bool_id
#print axioms LoomEvidentiaDual.li06_zero_gate_int_lo
#print axioms LoomEvidentiaDual.li06_zero_gate_int_hi
#print axioms LoomEvidentiaDual.li06_looped_params_mono
#print axioms LoomEvidentiaDual.ls01_attempt_cnt_mono
#print axioms LoomEvidentiaDual.ls01_neg_hidden_retry
#print axioms LoomEvidentiaDual.ls02_release_gate_id
#print axioms LoomEvidentiaDual.ls02_release_gate_chain
#print axioms LoomEvidentiaDual.ls02_release_conj_intro
#print axioms LoomEvidentiaDual.lt04_const_shift_margin_le
#print axioms LoomEvidentiaDual.lt04_const_shift_margin_ge
#print axioms LoomEvidentiaDual.lt04_mobius2_linear_le
#print axioms LoomEvidentiaDual.lt04_mobius2_linear_ge
#print axioms LoomEvidentiaDual.lt04_mobius3_linear_le
#print axioms LoomEvidentiaDual.lt04_mobius3_linear_ge
#print axioms LoomEvidentiaDual.lt05_neg_l0_defect_alarm
#print axioms LoomEvidentiaDual.lw01_farkas_box_infeas_2s
#print axioms LoomEvidentiaDual.lw01_farkas_conflict_2var
#print axioms LoomEvidentiaDual.lw03_interval_width_nonneg
#print axioms LoomEvidentiaDual.lw03_interval_cross_nosafe
#print axioms LoomEvidentiaDual.lw03_neg_inverted_interval
