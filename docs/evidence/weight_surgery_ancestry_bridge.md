# Omega Loom Weight-Surgery Ancestry Bridge Receipt

**Verdict:** `PROVED (axioms: subset of [propext, Classical.choice, Quot.sound])` for `proofs/LoomWeightSurgeryBridge.lean` (`22` exported kernel-checked bridge theorems: `16` positive + `6` broken-model negative controls `neg_ctrl_*`; `39` total `theorem` declarations including `17` algebraic helper lemmas).

## What This Unlocks

Instead of leaving the connections from Principia Papers #64, #300, #588 and `omega-conductor` (`rank1-row1178`) into `omega-loom` as informal `basis=thematic` links, `proofs/LoomWeightSurgeryBridge.lean` proves every bridge algebraically inside the Lean 4.36.0 kernel with zero external dependencies. Any fresh clone can re-check the full bridge in seconds with `lean -DwarningAsError=true proofs/LoomWeightSurgeryBridge.lean`.

## Formal Ancestry Edge Coverage (`om4d2_weight_surgery_ancestry.tsv`)

| Ancestry Edge | Formal Theorems in `proofs/LoomWeightSurgeryBridge.lean` | Lines | Status |
|---|---|---|---|
| `paper:paper64 -> loom:m1-m2-superposition` (`doi:10.5281/zenodo.24729385`) | `paper64_gram_psd_and_symm`, `paper64_gram_cauchy_schwarz_exact`, `paper64_welch_cross_interference_bound`, `paper64_relu_cotrig_bounds_loom_composed_margin` | L208-L492 | `FORMALLY_PROVED` |
| `paper:paper300 -> loom:m3-q28-farkas-lean4` (`doi:10.5281/zenodo.24807457`) | `paper300_rns17_all_eisenstein_primes`, `paper300_rns17_modulus_gt_2_122`, `paper300_rns_q28_exact_representable`, `paper300_rns_zero_ulp_exact_comparison`, `paper300_q28_farkas_infeasibility_sound`, `paper300_q28_interval_margin_cert_sound` | L507-L600 | `FORMALLY_PROVED` |
| `paper:paper588 -> loom:m10-rank1-crystallize` (`doi:10.5281/zenodo.25129951`) | `paper588_orth_proj_protected_zero_flip`, `conductor_to_loom_rollback_and_target_flip`, `loom_m10_mobius_additive_zero_for_rank1_strand` | L612-L695 | `FORMALLY_PROVED` |
| `conductor:rank1-row1178 -> loom:m10-rank1-crystallize` (`OLLMSP01 -> OLLMSP02`) | `conductor_to_loom_ollmsp01_to_02_embedding`, `conductor_to_loom_dormant_zero_protected_flips`, `conductor_to_loom_rollback_and_target_flip`, `loom_m10_mobius_additive_zero_for_rank1_strand` | L634-L695 | `FORMALLY_PROVED` |
| `he:weight-surgery-ancestry-bridge` (Loom half) | `loom_weight_surgery_ancestry_unified` | L701-L719 | `FORMALLY_PROVED` |

## Audit Summary (2026-11-28 Lean 4 Floor)

- File: `proofs/LoomWeightSurgeryBridge.lean`
- SHA-256: `0846a55bc5cb5d0f62fd898cc194695055c01843704cf01434248ff253cad789`
- Lean Toolchain: `Lean (version 4.36.0, aarch64-unknown-linux-gnu, commit 611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9, Release)`
- Command: `timeout --kill-after=10s 120s ~/.elan/bin/lean -DwarningAsError=true proofs/LoomWeightSurgeryBridge.lean` (`rc=0`)
- sorry_count: 0
- native_decide_count: 0
- axioms: [propext, Classical.choice, Quot.sound]
  (`4` use `[]`, `1` uses `[propext]`, `2` use `[propext, Quot.sound]`, `15` use `[propext, Classical.choice, Quot.sound]`)
- broken_model_controls: 6/6 refuted (`REFUTED_AS_EXPECTED`)
  1. `neg_ctrl_welch_coherence_violated_flips_margin` (L726): Welch co-trigger leakage `5 > 2` flips composed margin negative (`-3 <= 0`) -> `REFUTED_AS_EXPECTED`
  2. `neg_ctrl_rns_small_modulus_breaks_q28_cert` (L735): small modulus `M = 257` aliases distinct Q28 encodings `10 != 267` -> `REFUTED_AS_EXPECTED`
  3. `neg_ctrl_farkas_negative_dual_invalid` (L741): negative dual `y = -1` produces bogus `y^T b_lo > 0` on feasible `w = 2` -> `REFUTED_AS_EXPECTED`
  4. `neg_ctrl_active_neuron_breaks_dormant_zero_flip` (L752): active neuron `h_j = 2` flips protected margin `+4 -> -2` -> `REFUTED_AS_EXPECTED`
  5. `neg_ctrl_nonzero_weight_breaks_rollback` (L763): leaving `w_K = 1` instead of `0` fails rollback (`composeLogit != base`) -> `REFUTED_AS_EXPECTED`
  6. `neg_ctrl_nonlinear_coupling_breaks_mobius_zero` (L773): quadratic coupling breaks 2nd-order Mobius zero control (`I_2 != 0`) -> `REFUTED_AS_EXPECTED`

## Regression & Scope Notes

- Existing Loom Lean 4.36.0 proof suite checked in isolated `main` clone (`/tmp/omega-loom-bridge`): `LoomComposition.lean`, `LoomEvidentiaDual.lean`, `LoomIdentity.lean`, `LoomInterference.lean`, `LoomIsolation.lean`, `LoomOm4Weave.lean`, `LoomPrincipiaWeave.lean`, `LoomWitness.lean`, `LoomWitnessV13.lean`, and `LoomWeightSurgeryBridge.lean` verified under `lean -DwarningAsError=true`.
- Canonical `LICENSE` (`c4cdd93ac70fe25b664c71dff5380032ad3d6b0b4474c43ad4d0edf7c7881fb2`) and `NOTICE` intact.
- GPU scope: `NOT_RUN` (pure mathematical / CPU proof verification milestone; `~/workspace/omega-loom` untouched).
