# Milestone M4 Deterministic Conductor, Convex Safe Region, Logged Projection, and Projection Pressure Receipt

Date: 2026-12-13
Repository: `omega-loom` (Pure Seeded OM-2)
Pinned Unforked Proof Kernel: `omega-evidentia` patched `2b4737d2673162f284f9313be744973c45f6573e` (`evidentia_kernel` SHA-256 `0e664d3d3f6fd46e84827787ae446e7ca0c2f436aebf121c8f967574a6057cc8`; zero kernel forks; live re-validated from `v1.0.0` `f85e1488c0f7011689a54809b59e388c83d5ca3b` after `EVID-SOUNDNESS-002`)
Pinned Lean Verifier: `Lean 4.36.0` (`~/.elan/bin/lean -DwarningAsError=true`; zero Mathlib; inherited M3 theorems `LoomComposition` and `LoomWitness` verified with `sorry_count: 0`, `native_decide_count: 0`, `axioms: [propext, Classical.choice, Quot.sound]`, `negative_controls: 11 broken-model variants refuted`)
Execution Scope: CPU-only live AArch64 Grace execution over `fixtures/m1_cpu15m_probes.bin` (frozen `CPU_15.8M`, `D=384, V=4096`, 4 protected prefixes x 8 canonical `OLLMSP02` strands). Zero GPU or VFIO execution; GB10 GPU verdict: `NOT_RUN` (`CPU_ONLY_GB10_PENDING_M9`); `XID_DELTA`: `NOT_RUN`.

## What This Unlocks

Milestone M4 delivers the live runtime **Deterministic Conductor (`src/loom_conductor.om`)** that routes multi-strand chords without an LLM or forced-sum-to-1 softmax, evaluates the complete convex safe region $\mathcal{W}_{\text{safe}} = \{w : 0 \le w \le u,\; A w \ge b + \delta,\; \|H(z) w\|_2 \le R_{\max}(\|z\|_2 + \varepsilon)\}$ in zero-float outward-rounded `Q28_OUTWARD_CERT`, and enforces policy-pinned fail-closed safety across all five live execution outcomes:

1. **Deterministic Tier-0 Non-Softmax Routing (`router_sha256 = e8a0a8ee1dcc0217...`):** Computes raw candidate chords $w_{\text{raw}}$ deterministically from live hidden norms and logit affinities in canonical `(sid, strand_sha256)` ascending order (`shared_sid_ties=1`), with exact `w_i == 0` skip (`54` raw zero-weight skips across 12 requests) and unconstrained weight sums (`sum_w_raw` ranging from `0.193` to `1.781`, never forced to `1.0`).
2. **Default `FAIL_CLOSED_REJECT` Plus Explicitly Opted-In `LOGGED_PROJECTION`:** Under default `POL_FAIL_CLOSED` (`policy_sha256 = 39b57300e3d6f4d1...`, `allow_proj=0`), candidates exceeding $R_{\max}$ (`REQ_04`), protected margins (`REQ_05`), or all three constraints (`REQ_06`) are rejected without silent amplitude normalization (`--neg-silent-norm rc=71`) and routed to independently Q28-certified fallbacks (`SAFE_SINGLE_SCI_PHYSICS_0.12`, `SAFE_SINGLE_SCI_ADVERSARY_0.10`). Under explicitly opted-in `POL_OPTIN_PROJ` (`policy_sha256 = 610c309c7a6b4bb0...`, `allow_proj=1`), Dykstra's algorithm with exact eigendecomposition-based ellipsoid projection (`eig_max_err = 3.55e-14`) solves $w^\star = \arg\min_{w \in \mathcal{W}_{\text{safe}}} \frac{1}{2}\|w - w_{\text{raw}}\|_2^2$, achieves strictly lower **Projection Pressure $P_{\text{proj}}$** than naive radial scaling on every projected request (`0.2469` vs `0.2880`, `0.4788` vs `0.4874`, `0.6826` vs `0.7093`), passes independent zero-float Q28 recertification across all `16,380` protected competitors plus the second-order amplitude cone before execution, and emits a canonical `OMLOOM01` manifest (`fixtures/m4_projected_chord.oml`) independently verified by `build/loom_manifest` and `build/loom_core`.
3. **Zero-Solver-Trust Empty-Region Farkas Refutation and Honest Recorded Abstention:** When constraints conflict (`REQ_11`, `POL_CONFLICT_FARKAS`, even with `allow_proj=1`), the conductor emits an independently verified zero-float Q28 Farkas witness (`nnz_y=5`, `max_yA_up_q28=0 <= 0`, `yb_lo_q28=107,598,832 > 0`, `zero_solver_trust=1`) and drops cleanly to certified `FROZEN_BASE_SPINE_W0`. When neither the candidate nor any fallback satisfies the active release policy (`REQ_12`, `POL_STRICT_ABSTAIN`, `0/2` fallbacks eligible), the conductor refuses to return an uncertified fallback (`--neg-unsafe-fallback rc=74`) and emits `NO_ELIGIBLE_FALLBACK->RECORDED_ABSTENTION`.

## Pinned M4 Artifacts and Digests

| Artifact | Role | Size (B) | Audit / Static Verification | FIPS 180-4 SHA-256 |
|---|---|---:|---|---|
| `src/loom_conductor.om` | Pure-OM-2 deterministic conductor, Dykstra solver, Q28 recertifier | `130,487` | `omega-inspector CLEAN` (`rc=0, call_cycles=0`) | `d465176ceedd176951aee538288f4c9695238786d55f0f3db675a594e99e67dc` |
| `build/loom_conductor` | Compiled AArch64 OM-2 binary (`omc` pinned) | `149,168` | bit-exact rebuild; `--selftest PASS` | `1219fed9701e9c74816b275704060671b74a408f8c501acd381fe1aebc01406a` |
| `fixtures/m4_projected_chord.oml` | Canonical `OMLOOM01` manifest for `REQ_09` projected chord $w^\star$ | `704` | `loom_manifest verify PASS`; `loom_core 4/4 SAFE` | `a606adca83318de4c4ab50ecd8f32fe14b64c30d4e69499a8e07a065ac5c03db` |
| `receipts/M4_CONDUCTOR_RECEIPT.tsv` | Complete 12-request routing trace, $R(z,w)$, $P_{\text{proj}}$, Farkas, summary | `12,610` | `25` lines x `16` cols, bit-exact repro | `e0f9937732de58be6dd0080fc2207961b8cd9add3658fa1313d4485b42d933a4` |
| `receipts/m4_om4d_shards.tsv` | `OM4D02` shard (`37 NODE, 27 EDGE, 3 HYPEREDGE`, `t_causal=4`) | `13,742` | `68` lines x `12` cols, `49 MEASURED, 18 CONTRADICTED` | `4040fdb401c64b30c26fa8b55af155972b5b50071ad1fb1d7202562e60e11733` |

Note: `fixtures/m4_projected_chord.oml` stores canonical internal `manifest_sha256 = 74fb78967fdd2e2e9337559cf7f35d099b5902ff20937c592848151d91850dd6` (verified bit-for-bit against independent `head -c 672 fixtures/m4_projected_chord.oml | sha256sum`, strictly distinct from `REQ_09` raw manifest prefix `8e1216f6e0c847cb`).

---

## Receipt Category 1: Ideal Mathematical Algebra (`IDEAL_ALGEBRA`)

Status: **`PASS`** (`FORMALLY_PROVED`, `disposition = ACTIVE`, inherited from Milestone M3 Lean 4.36.0 mechanization; zero kernel forks).
Lean 4 Audit Metadata: `sorry_count: 0`, `native_decide_count: 0`, `axioms: [propext, Classical.choice, Quot.sound]`, `negative_controls: 11 broken-model variants refuted` (verified by `tests/test_m3.sh` across all 6 Lean 4.36.0 files and unforked `omega-evidentia` patched `2b4737d`).

The algebraic properties enforced by `src/loom_conductor.om` rest on the exact rational theorems proved in Milestone M3 (without claiming that formal ideal-algebra proofs replace executable or behavioral verification):

- **Amplitude Cone & Safe Region Convexity (`proofs/LoomComposition.lean`):** `lc06_gram_amplitude_equivalence`, `lc06_amplitude_cone_convex`, and `lc07_feasible_region_convex` prove that $\mathcal{W}_{\text{safe}} = \mathcal{P}_{\text{safe}} \cap \mathcal{C}_{\text{amp}}$ is closed and convex.
- **Unique Euclidean Projection & Variational Optimality (`proofs/LoomComposition.lean`, `proofs/LoomWitness.lean`):** `lc07_euclidean_projection_unique`, `lc07_projection_variational_optimality` ($\langle w_{\text{raw}} - w^\star, u - w^\star \rangle \le 0$), `lw06_proj_pressure_nonneg`, `lw06_proj_pressure_zero_iff_feasible` ($P_{\text{proj}} = 0 \iff w_{\text{raw}} \in \mathcal{W}_{\text{safe}}$), and `lw06_euclidean_projection_nonexpansive`.
- **Farkas Infeasibility Soundness & Completeness (`proofs/LoomWitness.lean`):** `lw01_farkas_soundness_nonneg_ge` ($y \ge 0 \land y^T A \le 0 \land y^T b > 0 \implies \mathcal{P}_{\text{safe}} = \emptyset$) and constructive Fourier-Motzkin completeness `lw02_farkas_completeness_general`.
- **Zero-Gate Identity & Canonical Order (`proofs/LoomIdentity.lean`):** `li03_zero_weight_identity` (`w_i == 0` exact skip) and strict `(sid, sha256)` total order uniqueness.

---

## Receipt Category 2: Deterministic Executable Behavior (`DETERMINISTIC_EXECUTABLE`)

Status: **`PASS`** (CPU-only AArch64 Grace, pinned `omc` `6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173`, `omega-inspector scan --strict --json` `CLEAN`, `rc=0`, `call_cycles=0`, `param_over6=0`, `decl_after_fn=0`, `unbounded_while=0`, `reg_over=0`, zero `.c`/`.h`/`.py` files, bit-exact deterministic reproduction of TSV, `OM4D02` shard, and `OMLOOM01` manifest).
Epistemic State: `MEASURED` (`disposition = ACTIVE`, with `CONTRADICTED` on rejected infeasible candidates, Farkas empty region, and recorded abstention).

### 2.1 Pinned Policies & Tier-0 Non-Softmax Router Digests

- **Tier-0 Router (`TIER0_NONSOFTMAX_V1`):** `router_sha256 = e8a0a8ee1dcc0217421099b527c5f4128b54b743e124f1feaa1f3514826b8357` (`canon_order=1`, `shared_sid_ties=1`, `softmax=0`, `zero_skip=1`, `8x8` Hidden Gram eigensolver `max_err = 3.552714e-14`).

| Policy ID | Mode | `allow_proj` | `R_max` | `u_box` | `tau_prot` | `P_max` | `all4` | Pinned `policy_sha256` |
|---|---|---:|---:|---:|---:|---:|---:|---|
| `POL_FAIL_CLOSED` | `FAIL_CLOSED_REJECT` | `0` | `0.10` | `0.50` | `0.25` | `0.00` | `0` | `39b57300e3d6f4d1c42050e25e467109a908cfc5631deee64ae51490580a6597` |
| `POL_OPTIN_PROJ` | `LOGGED_PROJECTION` | `1` | `0.10` | `0.50` | `0.25` | `0.95` | `1` | `610c309c7a6b4bb08b8a1d98ef25ce8af74b1d8b22c8c34f51bbf1739c63359e` |
| `POL_OPTIN_PROJ_TIGHT_PMAX` | `LOGGED_PROJECTION` | `1` | `0.10` | `0.50` | `0.25` | `0.10` | `0` | `da3fdcacf597c853cc8fe0c47a1467c93a19caf0ca9d5b918be7bd88273a51eb` |
| `POL_CONFLICT_FARKAS` | `LOGGED_PROJECTION` | `1` | `0.20` | `0.50` | `0.50` | `0.95` | `1` | `a1cd209270b343138a1fcf90a707c776111990d85ee1ae3a150e87b7bf742ac8` |
| `POL_STRICT_ABSTAIN` | `FAIL_CLOSED_REJECT` | `0` | `0.02` | `0.50` | `1.00` | `0.00` | `0` | `5cdde09ed7c29edce57513a8e389faae44e7148be8b3c4a1dc78571831d50caa` |

### 2.2 Complete 12-Request Live Routing Trace (`receipts/M4_CONDUCTOR_RECEIPT.tsv`)

| Req | Probe | Policy | Violation / Trigger | Decision Path | Exec State | $R(z, w_{\text{raw}})$ | $R(z, w_{\text{exec}})$ | $P_{\text{proj}}$ | Fallback / Detail |
|---|---:|---|---|---|---|---:|---:|---:|---|
| `REQ_01` | `0` | `POL_FAIL_CLOSED` | `NONE` | `EXEC_REQUESTED` | `CERTIFIED_SAFE` | `0.027107` | `0.027107` | `0.000000` | Direct (`sum_w=0.283`, `5` zero-skips) |
| `REQ_02` | `1` | `POL_FAIL_CLOSED` | `NONE` | `EXEC_REQUESTED` | `CERTIFIED_SAFE` | `0.013071` | `0.013071` | `0.000000` | Direct (`sum_w=0.193`, `5` zero-skips) |
| `REQ_03` | `3` | `POL_OPTIN_PROJ` | `NONE` | `EXEC_REQUESTED` | `CERTIFIED_SAFE` | `0.019700` | `0.019700` | `0.000000` | Feasible under opt-in -> `P_proj=0` |
| `REQ_04` | `0` | `POL_FAIL_CLOSED` | `AMP_CONE_EXCEEDED` | `FAIL_CLOSED_REJECT->FALLBACK_EXECUTED` | `CERTIFIED_SAFE` | `0.132259` | `0.012620` | `NONE` | `SAFE_SINGLE_SCI_PHYSICS_0.12` (`1/1`) |
| `REQ_05` | `1` | `POL_FAIL_CLOSED` | `PROT_MARGIN_VIOLATED` | `FAIL_CLOSED_REJECT->FALLBACK_EXECUTED` | `CERTIFIED_SAFE` | `0.068533` | `0.012449` | `NONE` | `SAFE_SINGLE_SCI_ADVERSARY_0.10` (`1/1`) |
| `REQ_06` | `2` | `POL_FAIL_CLOSED` | `BOX_AND_AMP_AND_MARGIN_VIOLATED` | `FAIL_CLOSED_REJECT->FALLBACK_EXECUTED` | `CERTIFIED_SAFE` | `0.184507` | `0.015026` | `NONE` | `SAFE_SINGLE_SCI_ADVERSARY_0.10` (`1/1`) |
| `REQ_07` | `0` | `POL_OPTIN_PROJ` | `AMP_AND_MARGIN_VIOLATED` | `LOGGED_PROJECTION->RECERT_PASS->EXEC_PROJECTED` | `CERTIFIED_SAFE` | `0.132259` | `0.099950` | `0.246939` | Dykstra `186` iters, `2` cuts (`rad=0.2880`) |
| `REQ_08` | `1` | `POL_OPTIN_PROJ` | `PROT_MARGIN_VIOLATED` | `LOGGED_PROJECTION->RECERT_PASS->EXEC_PROJECTED` | `CERTIFIED_SAFE` | `0.068533` | `0.036246` | `0.478796` | Dykstra `2` iters, `0` cuts (`rad=0.4874`) |
| `REQ_09` | `2` | `POL_OPTIN_PROJ` | `BOX_AND_AMP_AND_MARGIN_VIOLATED` | `LOGGED_PROJECTION->RECERT_PASS->EXEC_PROJECTED` | `CERTIFIED_SAFE` | `0.184507` | `0.056710` | `0.682553` | Dykstra `6` iters; `m4_projected_chord.oml` |
| `REQ_10` | `3` | `POL_OPTIN_PROJ_TIGHT_PMAX` | `P_PROJ_CEILING_EXCEEDED` | `LOGGED_PROJECTION->PMAX_EXCEEDED->FALLBACK_EXECUTED` | `CERTIFIED_SAFE` | `0.095296` | `0.013366` | `0.330892` | `P_proj=0.331 > P_max=0.10` -> safe fallback |
| `REQ_11` | `2` | `POL_CONFLICT_FARKAS` | `EMPTY_POLYHEDRON_FARKAS` | `EMPTY_SAFE_REGION->FARKAS_WITNESS->FALLBACK_EXECUTED` | `CERTIFIED_SAFE` | `0.135951` | `0.000000` | `NONE` | Farkas `nnz=5, yA<=0, yb=+0.4008` -> `W0` |
| `REQ_12` | `3` | `POL_STRICT_ABSTAIN` | `NO_ELIGIBLE_FALLBACK` | `NO_ELIGIBLE_FALLBACK->RECORDED_ABSTENTION` | `ABSTAINED` | `0.043084` | `0.000000` | `NONE` | `0/2` fallbacks eligible; refused execution |

### 2.3 Aggregate Routing, Projection Pressure, and Optimality Metrics

- **Path Distribution (`12` total requests):** `3` `EXEC_REQUESTED` (`25.0%`), `3` `EXEC_PROJECTED` (`25.0%`), `3` default `FAIL_CLOSED_REJECT -> FALLBACK_EXECUTED` (`25.0%`), `1` `P_max`-exceeded fallback (`8.3%`), `1` `EMPTY_SAFE_REGION -> FARKAS_WITNESS -> FALLBACK_EXECUTED` (`8.3%`), `1` `NO_ELIGIBLE_FALLBACK -> RECORDED_ABSTENTION` (`8.3%`).
- **Rejection / Non-Direct Frequency:** `9 / 12` (`0.750000000`) raw requests required rejection, projection, Farkas fallback, or abstention.
- **Projection Pressure $P_{\text{proj}}$ (executed projections `REQ_07..REQ_09`):** `mean_p_proj = 0.469429282`, `max_p_proj = 0.682553160` (`REQ_09`), with `P_proj = 0.000000000` on all 3 feasible `EXEC_REQUESTED` requests.
- **KKT Variational Optimality & Radial Scaling Comparison:** Across all 4 projected solves (`PROJ_07..PROJ_10`), maximum variational inequality residual $\max_u \langle w_{\text{raw}} - w^\star, u - w^\star \rangle$ is strictly negative (`-2.91e-02`, `-1.24e-02`, `-3.53e-02`, `-1.22e-02`), and exact Euclidean Dykstra projection beats naive radial scaling on every case (`0.2469` vs `0.2880`; `0.4788` vs `0.4874`; `0.6826` vs `0.7093`; `0.3309` vs `0.5700`).
- **Independent `OMLOOM01` Manifest Cross-Check (`fixtures/m4_projected_chord.oml`):** Verified by `build/loom_manifest verify` (`LOOM_MANIFEST_VERIFY_PASS k=8 accum_mode=3 shared_sid_ties=1 sp2_checked=8`, `manifest_sha256 = 74fb78967fdd2e2e9337559cf7f35d099b5902ff20937c592848151d91850dd6`) and evaluated live across all 4 `CPU_15.8M` probes by `build/loom_core eval-manifest` (`active=7`, `zero_id` skipped exactly, `4096/4096` Q28 vocab enclosure on both `sup` and `hid`, `cert_state=CERTIFIED_SAFE` on `4/4` probes).

### 2.4 Mandatory M4 CLI Negative Controls (Zero Receipt Mutation)

| Binary | Negative Control Flag | Expected `rc` | Measured `rc` | Measured Diagnostic Output |
|---|---|---:|---:|---|
| `build/loom_conductor` | `--neg-silent-norm` | `71` | `71` | `LOOM_CONDUCTOR_NEG_SILENT_NORM_REJECTED clean_reject_rc=0 silent_scale_rc=71 mutated_w_rc=71 receipt_writes=0 rc=71` |
| `build/loom_conductor` | `--neg-unauth-proj` | `72` | `72` | `LOOM_CONDUCTOR_NEG_UNAUTH_PROJ_REJECTED optin_pol_rc=0 fail_closed_proj_rc=72 spoofed_pol_sha_rc=72 receipt_writes=0 rc=72` |
| `build/loom_conductor` | `--neg-unrecert-proj` | `73` | `73` | `LOOM_CONDUCTOR_NEG_UNRECERT_PROJ_REJECTED clean_recert_rc=0 bad_margin_proj_rc=73 bad_amp_proj_rc=73 skip_recert_rc=73 receipt_writes=0 rc=73` |
| `build/loom_conductor` | `--neg-unsafe-fallback` | `74` | `74` | `LOOM_CONDUCTOR_NEG_UNSAFE_FALLBACK_REJECTED clean_fb_rc=0 unsafe_fb_rc=74 skip_fb_cert_rc=74 enforced_abstention=1 receipt_writes=0 rc=74` |

---

## Receipt Category 3: Cross-Target Numerical Parity (`CROSS_TARGET_PARITY`)

Status: **`NOT_RUN`** (`CPU_ONLY_GB10_PENDING_M9`).
Epistemic State: `UNTESTED` (`disposition = CONDITIONAL`) for cross-hardware CPU-vs-GB10 GPU parity; `MEASURED` for same-target AArch64 CPU cross-binary agreement (`build/loom_conductor` vs `build/loom_manifest` + `build/loom_core eval-manifest` on `fixtures/m4_projected_chord.oml`, matching `R(z, w*) = 0.056709` on Probe 2 and `4096/4096` Q28 enclosure across all 4 probes).

- Milestone M4 runs strictly on Grace AArch64 CPU (`CPU_15.8M`). Zero GPU, VFIO, SMMUv3, or SM121 SASS execution occurred (`GB10 GPU verdict: NOT_RUN`; `XID_DELTA: NOT_RUN`).

---

## Receipt Category 4: Behavioral Agreement (`BEHAVIORAL_AGREEMENT`)

Status: **`PASS`** (`MEASURED`, `disposition = ACTIVE`; empirical behavioral checks NEVER auto-promote to formal theorems).

- **Zero Protected Argmax Flips (`0 / 12` Requests, `0` Flips Across All Executed Chords):** Live `F64_CANONICAL` evaluation over `fixtures/m1_cpu15m_probes.bin` confirms `0` protected argmax flips across all 3 `EXEC_REQUESTED` chords, all 3 `EXEC_PROJECTED` chords (including all 4 protected prefixes on `REQ_07`, `REQ_08`, and `REQ_09`), and all 5 certified `FALLBACK_EXECUTED` chords (`REQ_04..REQ_06`, `REQ_10`, `REQ_11`), while `REQ_12` cleanly abstains (`executed=0`).
- **Live Checkpoint Cross-Check on Projected Manifest (`fixtures/m4_projected_chord.oml`):** Independent live `build/loom_core eval-manifest` evaluation against `omega-llm-15.8m-om2.ck` and the 8 external `.sp2` files reproduces base protected argmax on all `4/4` probes (`p=0: 695`, `p=1: 32`, `p=2: 41`, `p=3: 305`; `0` flips) with `max |ell_sup - ell_hid| <= 2.1e-14`.

---

## `OM4D02` Epistemic Graph Shard (`receipts/m4_om4d_shards.tsv`)

`receipts/m4_om4d_shards.tsv` records `67` validated `OM4D02` rows (`37 NODE`, `27 EDGE`, `3 HYPEREDGE`, `t_causal=4`, `12` columns) generated deterministically by `build/loom_conductor`:

- **`MEASURED` (`49` rows, `z_evid=2`):** Spine, probe dump, `loom_conductor`, Tier-0 router, all 5 pinned policies, all 8 unified `CPU_15.8M` strands, feasible requests `REQ_01..03`, recertified projections `proj:REQ_07_star..REQ_09_star` with `supersedes` (`gauge=1`) edges over their raw trajectories, `fixture:m4_projected_chord.oml`, verified Q28 Farkas witness `witness:FARKAS_REQ_11`, certified fallback chain, and multi-strand projection hyperedges (`he:m4_req07_proj_chord`, `he:m4_req09_proj_oml`).
- **`CONTRADICTED` (`18` rows, `z_evid=2`, `gauge=2`):** Infeasible raw candidate trajectories (`REQ_04..REQ_12`, `disposition=REJECTED_ARCHIVE`), policy rejection edges (`POL_FAIL_CLOSED`, `POL_OPTIN_PROJ_TIGHT_PMAX`), Farkas empty-region contradiction edge (`REQ_11`), multi-strand Farkas conflict hyperedge (`he:m4_req11_farkas_conflict`), and recorded abstention (`abstain:REQ_12_RECORDED_ABSTENTION`).

## Reproducible Verification Command

```sh
cd /home/drakestapleton/workspace/omega-loom
bash tests/test_m0.sh && bash tests/test_m1.sh && bash tests/test_m2.sh && bash tests/test_m3.sh && bash tests/test_m4.sh
```
