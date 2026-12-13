# Milestone M3 Decision-Boundary Certificates, Farkas Witnesses, and Dual-Verified Proof Modules Receipt

Date: 2026-12-13
Repository: `omega-loom` (Pure Seeded OM-2)
Pinned Unforked Proof Kernel: `omega-evidentia` patched `2b4737d2673162f284f9313be744973c45f6573e` (`evidentia_kernel` SHA-256 `0e664d3d3f6fd46e84827787ae446e7ca0c2f436aebf121c8f967574a6057cc8`; zero kernel forks; live re-validated from `v1.0.0` `f85e1488c0f7011689a54809b59e388c83d5ca3b` after upstream `EVID-SOUNDNESS-002` quarantined `1d9c0f07...` as `LEGACY_UNTRUSTED`)
Pinned Lean Verifier: `Lean 4.36.0` (`~/.elan/bin/lean -DwarningAsError=true`; zero Mathlib)
Execution Scope: CPU-only live AArch64 Grace execution over `fixtures/m1_cpu15m_probes.bin` (frozen `CPU_15.8M`, `D=384, V=4096`, 4 protected prefixes x 8 canonical `OLLMSP02` strands). Zero GPU or VFIO execution; GB10 GPU verdict: `NOT_RUN` (`CPU_ONLY_GB10_PENDING_M9`); `XID_DELTA`: `NOT_RUN`.
Lean 4 Audit Metadata: `sorry_count: 0`, `native_decide_count: 0`, `axioms: [propext, Classical.choice, Quot.sound]`, `negative_controls: 11 broken-model variants refuted` (`BV-01` through `BV-11`, plus `evidentia_frontend --neg-flip-ge-gt` `rc=81`, `evidentia_cert --neg-emp-to-thm` `rc=73`, `evidentia_cert --neg-interval-cross` `rc=77`, and `loom_witness` CLI negative controls `rc=71/72/66/73/74`).

## What This Unlocks

Milestone M3 turns `omega-loom` from a diagnostic measurement tool into a **fail-closed, proof-carrying decision-boundary certification engine** that answers the core question of multi-strand composition with mathematical honesty across all three possible scientific outcomes:

1. **Certified Safe Weight Boxes with Live Boundary Tightness (`src/loom_witness.om`):** Computes exact outward-rounded (`Q28_OUTWARD_CERT` + higher-precision `Q44_OUTWARD_RETRY`) worst-case margin lower bounds across all `4,095` competitor tokens per protected prefix. Across all 4 protected prefixes simultaneously, the certified safe isotropic box radius is `u_max8_all = 0.181645174` (`ALL8_CANONICAL`, bottleneck `p*=1`, base winner `32` vs competitor `458`) and `u_max6_all = 0.189975005` (`SCI6_COUNCIL`), verified with **`0 / 20,992` argmax flips** inside the safe boxes under live `F64_CANONICAL` evaluation and explicit live flip witnesses just `1.12e-8` to `2.61e-8` outside each prefix boundary.
2. **Equal-Standing Three-Outcome Composition Experiments Sealed in Evidentia `OMEC01`:** Demonstrates all three scientific outcomes on real `CPU_15.8M` strands and seals each into an independently verified 512-byte `omega-evidentia` 3-axis `OMEC01` certificate (`grade=2 COMPUTATIONALLY_REPRODUCED`, `proof_status=EVIDENTIA_VERIFIED`, `CONDITIONAL`):
   - **Outcome 1 (`COMPATIBLE_COMPOSITION_EXISTS` -> `SUPPORTED`):** Explicit admissible weight vector `w*` with certified safe box half-radius `r = 0.018517170` (`min B_lo_adj = +0.250000019 >= 0.25` across all `16,380` protected competitors; certified target gains `+0.807` on `p=0` and `+0.389` on `p=3`; `0 / 2,048` live flips; `512 / 512` target checks PASS).
   - **Outcome 2 (`NO_COMPATIBLE_COMPOSITION_INFEASIBLE` -> `CONTRADICTED`):** Conflicting multi-prefix constraint set (`14 x 8`, individually feasible subsets) refuted by an explicit non-negative **Farkas dual witness `y >= 0`** (`nnz=5`) verified independently in zero-float outward-rounded Q28 arithmetic (`max_j (y^T A_up)_j = 0 <= 0` on `8/8` columns, `y^T b_lo = +107,598,832 / 2^28 = +0.400836885 > 0`, zero solver trust).
   - **Outcome 3 (`INCONCLUSIVE_ADDITIONAL_EVIDENCE_REQUIRED` -> `INCONCLUSIVE`):** Near-boundary straddling intervals honestly classified as `INCONCLUSIVE_PRECISION` (never coerced to safe or violation), emitting exact uncertainty widths (`6.71e-8` under `Q28`, `2.98e-11` under `Q44`, `2.44e-4` under coarse `Q16`), limiting assumptions, and the smallest additional evidence needed (`Q28 -> Q44` upgrade resolves the `Q28` straddle cleanly; `Q64` exec resolves the sub-`eps_exec` `Q44` straddle).
3. **Complete Mechanization of All 31 Formal Obligations Across 6 Lean 4.36.0 Files and Unforked Evidentia Dual-Check:** Mechanizes all 31 obligations audited in `receipts/M0_EVIDENTIA_AUDIT.tsv` (`227 / 227` theorems with 100% `#print axioms`, `0 sorry`, `0 native_decide`, core axioms only, zero Mathlib), keeping the boundary strictly honest: `11` obligations (`36` theorems) are genuinely `DUAL_VERIFIED` across `evidentia_kernel` (`used_axioms=NONE`) + Lean 4.36.0 (`--neg-flip-ge-gt rc=81`), while `20` higher-order/rational obligations remain explicitly tagged `LEAN_ONLY_EVIDENTIA_UNSUPPORTED` with zero theorem weakening, and `11 / 11` deliberately broken variants (`BV-01..BV-11`) are refuted.

## Pinned M3 Artifacts and Digests

| Artifact | Role | Size (B) | Audit / Static Verification | FIPS 180-4 SHA-256 |
|---|---|---:|---|---|
| `src/loom_witness.om` | Pure-OM-2 decision cert, Farkas verifier, witness finder | `107,968` | `omega-inspector CLEAN` (`rc=0, call_cycles=0`) | `360e61dacb4a88b703bf3ccaaa73d10055f200a88f8a8c978fab865c807bc05d` |
| `build/loom_witness` | Compiled AArch64 OM-2 binary (`omc` pinned) | `148,952` | bit-exact rebuild; `--selftest PASS` | `942a024e3be0c4b5944941e9f1a3e2c47c0520034e68c26779a3d7ec029e6541` |
| `spec/loom_m3_dual.espec` | Shared Evidentia spec covering all 11 dual obligations | `7,890` | `8 defs, 36 thms`, `verify-dual PASS` | `63b6fb5bc0be09b53368ba55cf653d855f356695bd4d03be6159ff176a3eb9ea` |
| `fixtures/loom_m3_dual.omev` | Emitted `OMEV01` binary proof term (`36/36 PASS`) | `53,048` | `evidentia_kernel` `used_axioms=NONE` | `69c4211364cf3772a6d875a471cbe8a69a2dd660c1c74109fbff7db8ab577b66` |
| `fixtures/loom_m3_dual.manifest.tsv` | Kernel verification manifest (`36/36 PASS`, `2b4737d`) | `6,280` | bit-exact kernel emit determinism | `89d4a32a728643c8adb8dd95569c6cfdd65446698edde1781753f2299022ac16` |
| `proofs/LoomEvidentiaDual.lean` | Dual-verified Lean 4.36.0 companion (`36/36` thms) | `8,460` | `DUAL_VERIFIED`; `ax=36/36`; `neg-flip rc=81` | `31eebfb137136c449801b45e27be9323364c897bef123c5cfe6b037840d8688c` |
| `proofs/LoomComposition.lean` | `LC-01..LC-07` + 6 broken-model controls (`40/40` thms) | `35,471` | `ax=40/40`; `sorry=0`; `native_decide=0` | `70abd68077d2e8d03b956ee642f997551a9a10fe8808922b5820af49c313dce4` |
| `proofs/LoomIdentity.lean` | `LI-01..LI-07` + 3 broken-model controls (`39/39` thms) | `22,683` | `ax=39/39`; `sorry=0`; `native_decide=0` | `fbba455752a07c6a0ac68b43935ed21b06a266d0af7764c0959be842d543ec6c` |
| `proofs/LoomIsolation.lean` | `LS-01..LS-05` + 3 broken-model controls (`23/23` thms) | `14,582` | `ax=23/23`; `sorry=0`; `native_decide=0` | `8b486aaf662c9c191bd73317f8b165ca8431df5124d8c3e712434a7737218679` |
| `proofs/LoomInterference.lean` | `LT-01..LT-06` + 3 broken-model controls (`40/40` thms) | `29,082` | `ax=40/40`; `sorry=0`; `native_decide=0` | `9dc67036fb77b893dd26af75dbfba12712eab61e0681b4b8341b9abe94ff406c` |
| `proofs/LoomWitness.lean` | `LW-01..LW-06` + FM Farkas completeness (`49/49` thms) | `43,763` | `ax=49/49`; `sorry=0`; `native_decide=0` | `4680f49d20a935fad8d06589d2fe3a242644d7f87216e6bc288d83a2b6370a2b` |
| `receipts/M3_DECISION_CERTIFICATES.tsv` | Safe boxes, flips, retries, 5 states, Outcome 1 box | `7,587` | `29` lines x `14` cols, bit-exact repro | `8bba88bf09e5461fc6c2a7e3c7ee236913e1096065bd14e716c27d65ec3f1ea1` |
| `receipts/M3_FARKAS_AND_WITNESSES.tsv` | 3 outcomes, 14x8 Farkas check, 36-pair witnesses | `12,742` | `64` lines x `12` cols, bit-exact repro | `be533018623c99ad89869ad7527e39095a73ced85658ca185b7b3e1e95d8ea97` |
| `receipts/M3_PROOF_SEMANTIC_AUDIT.tsv` | 31 obligations + 11 broken-variant audit table | `16,950` | `6` files, `31` obligations, `11/11` BV | `eec2a6d95f4d80f08040bf4cff6ddd9859f0abbf23bc37f1c0d82eead0bb17c6` |
| `receipts/m3_om4d_shards.tsv` | `OM4D02` shard (`34 NODE, 24 EDGE, 2 HYPEREDGE`) | `15,630` | `61` lines x `12` cols, 4 epistemic states | `58173338c328303627568ef77e9399949429e81ba34fc8972544b6c780a3977d` |
| `receipts/certs/m3_outcome1_compatible.omec` | Evidentia `OMEC01` Outcome 1 (`SUPPORTED`, re-sealed `2b4737d`) | `512` | `evidentia_cert verify rc=0` | `3955a51a733abe3efa93cd4eb85e37ab8b17a22a6e4344e2a8b9cf05bdbcf542` |
| `receipts/certs/m3_outcome2_infeasible.omec` | Evidentia `OMEC01` Outcome 2 (`CONTRADICTED`, re-sealed `2b4737d`) | `512` | `evidentia_cert verify rc=0` | `33c76dfd707a288691dc32b84534386bc641285c50a57418eeee1690d4159efe` |
| `receipts/certs/m3_outcome3_inconclusive.omec` | Evidentia `OMEC01` Outcome 3 (`INCONCLUSIVE`, re-sealed `2b4737d`) | `512` | `evidentia_cert verify rc=0` | `f9fdee94d060c9091f3a6905581346ff9a28bf94db2c1bee5a60f78e5b29357d` |

---

## Receipt Category 1: Ideal Mathematical Algebra (`IDEAL_ALGEBRA`)

Status: **`PASS`** (`FORMALLY_PROVED`, `disposition = ACTIVE`).
Verifier Suite: Lean 4.36.0 (`timeout --kill-after=10s 120s ~/.elan/bin/lean -DwarningAsError=true`) + Unforked `omega-evidentia` patched `2b4737d` (`evidentia_kernel` SHA-256 `0e664d3d3f6fd46e84827787ae446e7ca0c2f436aebf121c8f967574a6057cc8`, `evidentia_frontend` SHA-256 `dc80fa7a87c4ba9fb20fcedd9f04235959f599854483d174231689a037648701`; re-validated after `EVID-SOUNDNESS-002` quarantined `v1.0.0` `f85e148` / `1d9c0f07...`, with all `36/36` `OMEV01` theorems passing unchanged and all `3/3` `OMEC01` certificates re-sealed).

### 1.1 Honest Dual-Verified vs Lean-Only Proof Boundary (Zero Weakening)

Matching `receipts/M0_EVIDENTIA_AUDIT.tsv` exactly (31 total obligations, 0 weakened, 0 fabricated `DUAL_VERIFIED` claims):

- **Evidentia Dual-Check (`verify-dual`):** `DUAL_VERIFIED defs=8 thms=36 kernel_rc=0 lean_checked=1` (`rc=0`), covering all `11` `EVIDENTIA_SUPPORTED_DUAL` obligations (`LC-02, LC-04, LI-01, LI-02, LI-06, LS-01, LS-02, LT-04, LT-05, LW-01, LW-03`) with `used_axioms=NONE` in `fixtures/loom_m3_dual.manifest.tsv`.
- **No-Lean Native Evidentia Verification (`verify-dual --no-lean`):** `EVIDENTIA_VERIFIED_ONLY defs=8 thms=36 kernel_rc=0 lean_checked=0` (`rc=0`).
- **Semantic Mutation Negative Control (`--neg-flip-ge-gt spec/loom_m3_dual.espec`):** `NEG_FLIP_GE_GT: PASS evidentia_rc=0 lean_mutated_rc=0 verify_dual_refused_rc=81` (`rc=81`).
- **Lean-Only Obligations (`20` `LEAN_ONLY_EVIDENTIA_UNSUPPORTED`):** Proved in full generality in Lean 4.36.0 over arbitrary `K`, arbitrary dimensions `(m, n)`, rational vectors/matrices, symbolic polynomial counts, and inductive types (including constructive Fourier-Motzkin general-dimension Farkas completeness `lw02_farkas_completeness_general` and arbitrary-`K` Boolean Mobius inversion + additive vanishing `lt03_mobius_vanishing_additive`). Explicitly NOT tagged `DUAL_VERIFIED`.

### 1.2 Per-File Lean 4.36.0 Audit Summary (227 / 227 Theorems, 100% `#print axioms`)

| File | Classification | Theorems | `#print axioms` | `sorry` | `native_decide` | Verified Axiom Subsets | Key Coverage |
|---|---|---:|---:|---:|---:|---|---|
| `proofs/LoomEvidentiaDual.lean` | `DUAL_VERIFIED` | `36` | `36 / 36` | `0` | `0` | `[]`, `[propext, Quot.sound]` | All `11` `EVIDENTIA_SUPPORTED_DUAL` obligations (`36` thms; `OMEV01` `used_axioms=NONE`) |
| `proofs/LoomComposition.lean` | `MIXED_DUAL_AND_LEAN_ONLY` | `40` | `40 / 40` | `0` | `0` | `[propext, Quot.sound]`, `[propext, Classical.choice, Quot.sound]` | `LC-01..LC-07`: arbitrary-`K` superposition, Q28 add/sub/mul/div, box bound, Cauchy-Schwarz cone convexity, unique projection + 6 broken controls |
| `proofs/LoomIdentity.lean` | `MIXED_DUAL_AND_LEAN_ONLY` | `39` | `39 / 39` | `0` | `0` | `[]`, `[propext]`, `[propext, Quot.sound]`, `[propext, Classical.choice, Quot.sound]` | `LI-01..LI-07`: layout sizes, zero-gate `A+0=A`, strict `(sid, sha256)` total order + perm uniqueness + nodup, collision reduction, symbolic `P_phys`/`P_eff` + 3 broken controls |
| `proofs/LoomIsolation.lean` | `MIXED_DUAL_AND_LEAN_ONLY` | `23` | `23 / 23` | `0` | `0` | `[]`, `[propext]`, `[propext, Quot.sound]`, `[propext, Classical.choice, Quot.sound]` | `LS-01..LS-05`: monotonic attempts, 5-conjunct `Release(h)` + `h1 != h2` non-transferability, abstract state-machine fresh-process non-interference, shared-spine covariance gap + 3 broken controls |
| `proofs/LoomInterference.lean` | `MIXED_DUAL_AND_LEAN_ONLY` | `40` | `40 / 40` | `0` | `0` | `[propext, Classical.choice, Quot.sound]` | `LT-01..LT-06`: Gram symmetry/PSD, `P(d+c1)=Pd`, Fisher PSD, arbitrary-`K` Mobius inversion & vanishing `I_logit(S)=0` (`|S|>=2`), KL Fisher Taylor-3, box lower bound + 3 broken controls |
| `proofs/LoomWitness.lean` | `MIXED_DUAL_AND_LEAN_ONLY` | `49` | `49 / 49` | `0` | `0` | `[]`, `[propext]`, `[propext, Quot.sound]`, `[propext, Classical.choice, Quot.sound]` | `LW-01..LW-06`: distinguishing witness refutation & finite minimal witness, Farkas soundness + constructive Fourier-Motzkin completeness, interval crossing, `Z_4` holonomy, 5-grade diamond GLB & non-promotion, projection pressure + 2 broken controls |
| **Total (6 files)** | `11` dual + `20` Lean-only | **`227`** | **`227 / 227`** | **`0`** | **`0`** | Core Lean 4 axioms only (`[]` to `[propext, Classical.choice, Quot.sound]`) | 100% of M0 obligations (`31/31`) + `11/11` broken variants |

**Scope Boundary on `LoomIsolation.lean` (`LS-04`):** `ls04_fresh_process_non_interference` and `ls04_non_interference_multi_step` prove relational non-interference over an abstract state-machine model where the adversary reads only public low-state inputs `(candidate_h, policy_h, attempt_id)`. Actual OS-level fresh-process isolation (`fork`/`execve`, clean environment, separate address space, zero shared KV/scratchpad file descriptors) is an executable systems invariant verified separately in Milestone M5 (`NOT_RUN` in M3).

### 1.3 Eleven Mandatory Broken-Variant Negative Controls (11 / 11 `REFUTED_AS_EXPECTED`)

| ID | Deliberately Broken Variant | Lean 4 Refutation Theorem | Independent CLI / Kernel Gate | Result |
|---|---|---|---|---|
| `BV-01` | Strict `>` changed to non-strict `>=` | `LoomComposition.neg_ctrl_strict_vs_nonstrict` (`b=0, eps=0, m=0`) | `evidentia_frontend --neg-flip-ge-gt spec/loom_m3_dual.espec` (`rc=81`) | `REFUTED_AS_EXPECTED` |
| `BV-02` | Lower bound exchanged with upper bound | `LoomComposition.neg_ctrl_swap_lo_hi` (`boxLo=-5, boxHi=5, m=-3`) | `lean -DwarningAsError=true proofs/LoomComposition.lean` | `REFUTED_AS_EXPECTED` |
| `BV-03` | Missing strand contribution | `LoomComposition.neg_ctrl_missing_strand` (`m0=5, d1=2, d2=-10`) | `lean -DwarningAsError=true proofs/LoomComposition.lean` | `REFUTED_AS_EXPECTED` |
| `BV-04` | Incorrect sign on margin (`l_b - l_a`) | `LoomComposition.neg_ctrl_wrong_margin_sign` (`lA=1, lB=4`) | `lean -DwarningAsError=true proofs/LoomComposition.lean` | `REFUTED_AS_EXPECTED` |
| `BV-05` | Incorrect competitor token (`c` vs `b`) | `LoomComposition.neg_ctrl_wrong_competitor` (`lA=5, lB=9, lC=1`) | `lean -DwarningAsError=true proofs/LoomComposition.lean` | `REFUTED_AS_EXPECTED` |
| `BV-06` | Missing protected prefix | `LoomIdentity.neg_ctrl_missing_prefix` (`m(0)=5>0, m(1)=-3<=0`) | `lean -DwarningAsError=true proofs/LoomIdentity.lean` | `REFUTED_AS_EXPECTED` |
| `BV-07` | Altered spine or tokenizer identity | `LoomIdentity.neg_ctrl_altered_spine_tok` + `li02_compat_bad_tok`/`base` | `loom_manifest --neg-tok-mismatch` (`rc=72`), `--neg-base-mismatch` (`rc=62`) | `REFUTED_AS_EXPECTED` |
| `BV-08` | Overflowing fixed-point intermediate | `LoomComposition.neg_ctrl_overflow_assoc` (`wrapAdd 1024 512 512`) | `loom_core --neg-overflow` (`rc=66`), `loom_witness --neg-overflow-cert` (`rc=66`) | `REFUTED_AS_EXPECTED` |
| `BV-09` | Missing mandatory adversary result | `LoomIsolation.neg_ctrl_missing_adversary` (`okAdv=false`) | `lean -DwarningAsError=true proofs/LoomIsolation.lean` | `REFUTED_AS_EXPECTED` |
| `BV-10` | Reused certificate under `h1 != h2` | `LoomIsolation.neg_ctrl_reused_cert_h` (`h1=[1] != h2=[2]`) | `loom_witness --neg-reused-cert` (`rc=74`) | `REFUTED_AS_EXPECTED` |
| `BV-11` | Observation promoted to universal theorem | `LoomWitness.neg_ctrl_obs_to_universal` + `lw05_non_promotion_measured_to_proved` | `evidentia_cert --neg-emp-to-thm` (`rc=73`) | `REFUTED_AS_EXPECTED` |

---

## Receipt Category 2: Deterministic Executable Behavior (`DETERMINISTIC_EXECUTABLE`)

Status: **`PASS`** (CPU-only AArch64 Grace, pinned `omc` `6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173`, `omega-inspector scan --strict --json` `CLEAN`, `rc=0`, `call_cycles=0`, `param_over6=0`, `unbounded_while=0`, `reg_over=0`, zero `.c`/`.h`/`.py` files, bit-exact deterministic rebuild and TSV reproduction).
Epistemic State: `MEASURED` (`disposition = ACTIVE`, with `CONTRADICTED` on Outcome 2 infeasibility and `HYPOTHESIZED` on Outcome 3 inconclusive cases).

### 2.1 Closed-Form Outward-Rounded Weight-Box Safe Radii & Boundary Witnesses (`receipts/M3_DECISION_CERTIFICATES.tsv`)

Evaluated across all `4,095` competitors $b \neq a$ per protected prefix (`16,380` total constraints for all-prefix intersections) under `Q28_OUTWARD_CERT` (`eps_exec = 7.450581e-09`):

| Scope | Prefix `p` | Base Top-1 `a` | Bottleneck `b*` | Certified `u_max` | `B_lo_adj` (`> 0`) | Live Grid Flips | Tightest Boundary Flip `u_flip` (`CERTIFIED_VIOLATION`) | Gap `u_flip - u_max` |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `ALL8_CANONICAL` | `0` | `695` | `1020` | `0.325971618` | `+7.450581e-09` | `0 / 1,280` | `0.325971641` (flip -> `1020`) | `+2.235e-08` |
| `ALL8_CANONICAL` | `1` | `32` | `458` | `0.181645174` | `+2.235174e-08` | `0 / 1,280` | `0.181645185` (flip -> `458`) | `+1.118e-08` |
| `ALL8_CANONICAL` | `2` | `41` | `95` | `0.197603930` | `+2.235174e-08` | `0 / 1,280` | `0.197603941` (flip -> `95`) | `+1.118e-08` |
| `ALL8_CANONICAL` | `3` | `305` | `894` | `0.324001659` | `+3.725290e-09` | `0 / 1,280` | `0.324001685` (flip -> `894`) | `+2.608e-08` |
| **`ALL8_INTERSECTION`** | **`p*=1`** | **`32`** | **`458`** | **`0.181645174`** | **`+2.235174e-08`** | **`0 / 5,120`** | `0.181645185` (flip -> `458`) | `+1.118e-08` |
| `SCI6_COUNCIL` | `0` | `695` | `1020` | `0.326758862` | `+1.117587e-08` | `0 / 1,088` | n/a (`ALL8` stricter) | n/a |
| `SCI6_COUNCIL` | `1` | `32` | `458` | `0.189975005` | `+1.862645e-08` | `0 / 1,088` | n/a | n/a |
| `SCI6_COUNCIL` | `2` | `41` | `32` | `0.313798323` | `+2.980232e-08` | `0 / 1,088` | n/a | n/a |
| `SCI6_COUNCIL` | `3` | `305` | `894` | `0.365379922` | `+3.725290e-09` | `0 / 1,088` | n/a | n/a |
| **`SCI6_INTERSECTION`** | **`p*=1`** | **`32`** | **`458`** | **`0.189975005`** | **`+1.862645e-08`** | **`0 / 4,352`** | n/a | n/a |

### 2.2 Higher-Precision Retry (`Q44_OUTWARD_RETRY`) and Exhaustive 5-State Coverage

- **Coarse `Q16 -> Q44` Retry (`p=1`, `u=0.181632996`):** Under `Q16_COARSE`, `B_lo_adj = -0.000045776`, `B_hi_adj = +0.000198364` (`width = 2.44141e-4`), returning `INCONCLUSIVE_PRECISION` (`h_sha256=100d5766...`). Retrying under `Q44_OUTWARD_RETRY` (`eps_exec = 1.466560e-11`, `width = 2.972911e-11`) resolves cleanly to **`CERTIFIED_SAFE`** (`B_lo_adj = +0.000092989`) with a new precision-identified receipt digest (`h_sha256=bde360be...`).
- **Tight `Q28 -> Q44` Retry (`p=1`, `u=0.181645177`):** Under `Q28_OUTWARD_CERT`, `B_lo_adj = -3.725290e-09`, `B_hi_adj = +6.332994e-08` (`width = 6.705523e-08`), returning `INCONCLUSIVE_PRECISION` (`h_sha256=463f7d46...`). Retrying under `Q44_OUTWARD_RETRY` (`width = 2.978595e-11`) resolves cleanly to **`CERTIFIED_SAFE`** (`B_lo_adj = +2.238551e-08`) with new receipt digest (`h_sha256=6ee8648e...`).
- **All 5 Exhaustive Certificate States Verified Live (`M3_DECISION_CERTIFICATES.tsv` rows 20-24):** `CERTIFIED_SAFE`, `CERTIFIED_VIOLATION`, `INCONCLUSIVE_PRECISION`, `INCONCLUSIVE_RANGE` (oversized box `1e12 > Q28_SAFE_MAX`, `trap_free=1`), and `INVALID_INPUT` (inverted box `lo > hi` and `NaN` guard, `trap_free=1`).

### 2.3 Drake's Three Equal-Standing Composition Outcomes & Sealed Evidentia `OMEC01` Certificates

All three scientific outcomes are demonstrated on live `CPU_15.8M` strand perturbations (`receipts/M3_FARKAS_AND_WITNESSES.tsv`) and sealed into 512-byte `omega-evidentia` 3-axis `OMEC01` certificates verified via `evidentia_cert verify` (`rc=0`):

| Outcome | Scientific Classification | Evidentia `OMEC01` 3-Axis Seal (`grade / proof / outcome / cond`) | Key Independently Verified Quantitative Evidence |
|---|---|---|---|
| **Outcome 1** | `COMPATIBLE_COMPOSITION_EXISTS` | `2 (REPRODUCED)` / `EVIDENTIA_VERIFIED` / **`SUPPORTED`** / `CONDITIONAL` (`cert_sha256=19e2fc5f...`) | Cutting-plane LP finds `w* = [0.276715424, 0, 0.221519288, 0.445776176, 2.123e-7, 0, 0.159115475, 0]`; certified safe box half-radius `r = 0.018517170` (`h=cc3366b8...`); weakest protected margin across `16,380` competitors `B_lo_adj = +0.250000019 >= 0.25` (`p=1, b*=600`); certified target improvements `dy_p0_lo = +0.807146959 >= 0.60`, `dy_p3_lo = +0.388673145 >= 0.30`. |
| **Outcome 2** | `NO_COMPATIBLE_COMPOSITION_INFEASIBLE` | `2 (REPRODUCED)` / `EVIDENTIA_VERIFIED` / **`CONTRADICTED`** / `CONDITIONAL` (`cert_sha256=42c90ca2...`) | `14`-row x `8`-strand conflicting multi-prefix LP (individually feasible subsets: protection holds at `w=0`, target `p2` achievable to `2.095`, target `p1` achievable to `0.328`) refuted by explicit non-negative **Farkas witness `y >= 0`** (`nnz=5`: `FK_ROW_02 y=1`, `FK_ROW_03 y=2`, `FK_ROW_10 y=82460357`, `FK_ROW_12 y=118645501`, `FK_ROW_13 y=67329597` in Q28). Independently verified in zero-float outward Q28 arithmetic (`zero_solver_trust=1`): `max_j (y^T A_up)_j = 0 <= 0` on all `8/8` columns, `y^T b_lo = +107,598,832 / 2^28 = +0.400836885 > 0`. |
| **Outcome 3** | `INCONCLUSIVE_ADDITIONAL_EVIDENCE_REQUIRED` | `2 (REPRODUCED)` / `EVIDENTIA_VERIFIED` / **`INCONCLUSIVE`** / `CONDITIONAL` (`cert_sha256=2952d88b...`) | Never misclassified as violation (`not_violation=1`) or safe (`--neg-interval-cross rc=77`). Demonstrated at three scales: (a) `Q16_COARSE` (`point_est=+0.000093 > 0` while `[-0.000046, +0.000199]` straddles `0`, sealed in `m3_outcome3_inconclusive.omec` with `interval_crosses=1`); (b) `Q28` near-boundary (`width=6.71e-8`, `1/4095` straddling competitor `p=1, b*=458`, smallest evidence: `Q28 -> Q44`, `+16` fractional bits); (c) `Q44` sub-`eps_exec` (`width=2.98e-11`, smallest evidence: exec contract `< 1.46e-11` or `Q64` exec on `p=1, tok=458`). |

### 2.4 Behavioral Equivalence & Minimal Distinguishing Witnesses (36 / 36 Pairs Verified)

Full sweep across all $\binom{9}{2} = 36$ distinct pairs of the 8 canonical strands plus `EMPTY_BASE` over cached trunk states $z(x_0..x_3)$ (`16,384` total `(prefix, vocab)` logits per pair, minimality independently verified):

- **`EQUIVALENT_ON_D` (1 / 36):** `zero_id` vs `EMPTY_BASE` (`PAIR_35`) with `0.000000000` maximum logit difference and `0` argmax differences across all `16,384` checked entries (`exact_zero_bits=1`).
- **`DISTINGUISHED_ARGMAX_AND_LOGIT` (33 / 36):** Includes same-`sid=102` canonical tie pair `sci_math` vs `sci_math_alt` (`PAIR_08`: minimal witness at `p=0`, `argA=1020`, `argB=695`, `arg_diffs=4/4`, `max_linf=5.773548227`) and widest pair `sci_math` vs `sci_bio` (`PAIR_10`: `p=0`, `1020` vs `695`, `max_linf=14.608213820`).
- **`DISTINGUISHED_LOGIT_ONLY` (2 / 36):** `sci_adversary` vs `zero_id` (`PAIR_33`) and `sci_adversary` vs `EMPTY_BASE` (`PAIR_34`) preserve base argmax on all `4/4` prefixes (`arg_diffs=0`) yet diverge cleanly in logit space (`max_linf=5.583906937`, minimal logit witness `(p=0, v=0)`, `q28_diff_lo=18230670`).

### 2.5 Mandatory M3 CLI Negative Controls (Zero Receipt Mutation)

| Binary | Negative Control Flag | Expected `rc` | Measured `rc` | Measured Diagnostic Output |
|---|---|---:|---:|---|
| `build/loom_witness` | `--neg-fake-safe` | `71` | `71` | `LOOM_WITNESS_NEG_FAKE_SAFE_REJECTED clean_safe_rc=0 viol_box_claimed_safe_rc=71 corrupted_margin_rc=71 receipt_writes=0 rc=71` |
| `build/loom_witness` | `--neg-bad-farkas` | `72` | `72` | `LOOM_WITNESS_NEG_BAD_FARKAS_REJECTED clean_farkas_rc=0 neg_y_rc=72 pos_yA_rc=72 nonpos_yb_rc=72 receipt_writes=0 rc=72` |
| `build/loom_witness` | `--neg-overflow-cert` | `66` | `66` | `LOOM_WITNESS_NEG_OVERFLOW_CERT_REJECTED add_ovf=INCONCLUSIVE_RANGE mul_ovf=INCONCLUSIVE_RANGE box_ovf=INCONCLUSIVE_RANGE q44_ovf=INCONCLUSIVE_RANGE trap_free=1 receipt_writes=0 rc=66` |
| `build/loom_witness` | `--neg-inconclusive-as-violation` | `73` | `73` | `LOOM_WITNESS_NEG_INCONCLUSIVE_AS_VIOLATION_REJECTED true_state=INCONCLUSIVE_PRECISION as_viol_rc=73 as_safe_rc=73 receipt_writes=0 rc=73` |
| `build/loom_witness` | `--neg-reused-cert` | `74` | `74` | `LOOM_WITNESS_NEG_REUSED_CERT_REJECTED same_h1_rc=0 reused_on_h2_rc=74 h1_ne_h2=1 receipt_writes=0 rc=74` |
| `evidentia_frontend` | `--neg-flip-ge-gt spec/loom_m3_dual.espec` | `81` | `81` | `NEG_FLIP_GE_GT: PASS evidentia_rc=0 lean_mutated_rc=0 verify_dual_refused_rc=81` |
| `evidentia_cert` | `--neg-emp-to-thm` | `73` | `73` | `EVIDENTIA_CERT_REJECT rc=73 reason=EMPIRICAL_TO_THEOREM_PROMOTION_FORBIDDEN` |
| `evidentia_cert` | `seal ... --neg-interval-cross` | `77` | `77` | `EVIDENTIA_CERT_REJECT rc=77 reason=INTERVAL_CROSSES_THRESHOLD_MUST_BE_INCONCLUSIVE` |

---

## Receipt Category 3: Cross-Target Numerical Parity (`CROSS_TARGET_PARITY`)

Status: **`NOT_RUN`** (`CPU_ONLY_GB10_PENDING_M9`).
Epistemic State: `UNTESTED` (`disposition = CONDITIONAL`).

- Milestone M3 runs strictly on Grace AArch64 CPU (`CPU_15.8M`). Zero GPU, VFIO, SMMUv3, or SM121 SASS execution occurred (`GB10 GPU verdict: NOT_RUN`; `XID_DELTA: NOT_RUN`).
- All three `OMEC01` certificates carry `conditional=CONDITIONAL` explicitly reflecting CPU-only scope until cross-target GB10 parity closes in Milestone M9+.

---

## Receipt Category 4: Behavioral Agreement (`BEHAVIORAL_AGREEMENT`)

Status: **`PASS`** (`MEASURED`, `disposition = ACTIVE`).

- **Zero Flips Inside Certified Safe Boxes (`0 / 20,992`):** Live `F64_CANONICAL` grid sweeps inside certified safe regions yield `0 / 10,240` argmax flips across `ALL8_CANONICAL` (`4 x 1,280` per-prefix + `5,120` intersection), `0 / 8,704` across `SCI6_COUNCIL` (`4 x 1,088` per-prefix + `4,352` intersection), and `0 / 2,048` inside Outcome 1's safe box (`r = 0.018517170`), plus `512 / 512` verified Outcome 1 target logit gain checks (`dy_p0 >= 0.60`, `dy_p3 >= 0.30`).
- **Live Boundary Flip Confirmation (`4 / 4`):** Each boundary witness (`FLIP8_P0..P3`) just `1.12e-8` to `2.61e-8` outside `u_max(p)` triggers an exact argmax flip to the predicted bottleneck competitor token `b*` (`1020`, `458`, `95`, `894`) under live `F64_CANONICAL` execution.

---

## `OM4D02` Epistemic Graph Shard (`receipts/m3_om4d_shards.tsv`)

`receipts/m3_om4d_shards.tsv` records `60` validated `OM4D02` records (`34 NODE`, `24 EDGE`, `2 HYPEREDGE`, `t_causal=3`) spanning all four required epistemic states without conflation:

- `FORMALLY_PROVED` (`19` rows, `z_evid=3`): canonical `.espec`/`.omev` + all 6 Lean 4.36.0 modules + `proves` edges linking each formal proof module to its verified obligations.
- `MEASURED` (`30` rows, `z_evid=2`): live `CPU_15.8M` strands, `loom_witness`, safe boxes, Outcome 1 (`SUPPORTED`) certificate, and behavioral distinguishing witnesses.
- `CONTRADICTED` (`5` rows, `z_evid=2`, `gauge=2`): Outcome 2 infeasibility hypothesis refuted by verified Q28 Farkas witness + `m3_outcome2_infeasible.omec` + multi-strand conflict hyperedge.
- `HYPOTHESIZED` (`6` rows, `z_evid=0`, `disposition=INVESTIGATION_CANDIDATE`): Outcome 3 near-boundary Q28 and sub-`eps_exec` Q44 inconclusive claims + `m3_outcome3_inconclusive.omec`.

## Reproducible Verification Command

```sh
cd /home/drakestapleton/workspace/omega-loom
bash tests/test_m0.sh && bash tests/test_m1.sh && bash tests/test_m2.sh && bash tests/test_m3.sh
```
