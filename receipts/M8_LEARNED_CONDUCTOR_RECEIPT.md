# Milestone M8 Learned Conductor Baseline G vs Sealed Deterministic Baseline F Single-Shot Evaluation Receipt

Date: 2026-12-13
Repository: `omega-loom` (`Pure Seeded OM-2`)
Preregistered Protocol: `benchmarks/M6_PROTOCOL_A_TO_G.md` (locked prior to M6 and M8 evaluation; SHA-256 commitments in `benchmarks/FINAL_SEALED_COMMITMENT.sha256`)
Pinned Unforked Proof Kernel: `omega-evidentia` patched `2b4737d2673162f284f9313be744973c45f6573e` (`evidentia_kernel` SHA-256 `0e664d3d3f6fd46e84827787ae446e7ca0c2f436aebf121c8f967574a6057cc8`; `evidentia_cert` SHA-256 `8c6b9a4f4d1cbcfc50d43217f2b771d53e9a4b2ddeb9db585552c3876b9fbc7e`; zero kernel forks)
Pinned Pure-OM-2 Turing Scorer: `/home/drakestapleton/workspace/omega-bio/build/turing_score` (`SELF_TEST PASS 8/8`)
Execution Scope: CPU-only live Grace AArch64 execution on frozen `CPU_15.8M` (`base_h = 0xa8c063795f3c9004`, `TOK_CPU_15.8M` `omega4096.bin`). Zero GPU or VFIO touch (`gpu_wakes = 0`); GB10 GPU verdict: `NOT_RUN` (`CPU_ONLY_GB10_PENDING_M9`); `XID_DELTA`: `NOT_RUN`.
Single-Shot Sealed Selection Lock: `selection_count = 1`, `sealed_train_accessed = 0`, `0` post-hoc retunes.

## What This Unlocks

Milestone M8 completes the CPU-only scientific evaluation of `omega-loom` by training a Pure Seeded OM-2 linear/centroid-feature Learned Conductor (`Baseline G`) strictly on `01_dev.tok` and `02_calibration.tok`, locking it into an immutable router artifact (`fixtures/m8_learned_router.omr`), and running **one single-shot evaluation (`selection_count = 1`)** against Baselines `A` through `F` on the previously untouched `benchmarks/partitions/08_final_sealed.tok` (`768` tokens across all 3 disjoint 256-token windows) with zero post-hoc retuning:

1. **Honest Single-Shot Evidentia Verdict: `CONTRADICTED` (`outcome = 2`, `evidence_grade = 2`, `proof_status = 1`, `cert_sha256 = 42edbaf015c5cb0002ae53a4225ff1b39aed962eafae2c7729b3d5e36fc6de07`):**
   - On untouched `08_final_sealed.tok` (`768` live tokens), **Learned Conductor `G` (`4.873218` nats, `T_ideal = -226.135040` bits)** does **NOT** beat either **Sealed Deterministic Hybrid Conductor `F` (`4.786857` nats, `T_ideal = +45.551872` bits, delta `-0.086361` nats)** or **Equal-Budget Monolith `B` (`4.725765` nats, `T_ideal = +169.240832` bits, delta `-0.147453` nats, 95% paired window CI `[-0.253337, -0.041568]`)**.
   - Both `F` and `B` win all `3 / 3` sealed windows against `G` on raw cross-entropy. In strict compliance with single-shot anti-leakage discipline (`selection_count = 1`), this negative result is preserved verbatim with zero retuning and sealed as a first-class `CONTRADICTED` Evidentia `OMEC01` certificate.
2. **Real Projection Pressure & Retention Trade-Off Discovered:**
   - Although `G` underperformed `F` and `B` on sealed NLL due to overfitting per-strand biases to the small `16`-probe `01_dev + 02_calibration` training set (pruning `sci_physics`, `sci_verify`, and `sci_bio`), optimizing Drake's objective $\max_{S,w} [U(S,w) - \lambda C(S,w) - \mu R(S,w) - \gamma D(S,w)]$ with the smooth `W_safe` amplitude barrier and M2 centered-logit/Fisher penalties **completely eliminated projection pressure**:
     * **`08_final_sealed.tok` (`3` windows):** `G` achieved **`mean P_proj = 0.000000`** (`0/3` raw `W_safe` rejections) vs `F`'s **`mean P_proj = 0.246357`** (`3/3 = 100%` raw `W_safe` rejections, `max P_proj = 0.335075`).
     * **All `03..08` (`8` windows):** `G` achieved **`mean P_proj = 0.000000`** (`0/8` raw `W_safe` rejections) vs `F`'s **`mean P_proj = 0.239523`** (`7/8 = 87.5%` raw `W_safe` rejections, `max P_proj = 0.402311`).
   - `G` also achieved `3/3` independently verified sealed windows (`100%` coverage, `0%` abstention) with `14.3%` lower `C_verified` than `F` (`30.09 s` vs `35.13 s / verified`, routing time `17.2 ms` vs `41.8 ms`), beat `F` on `05_adversarial` (`4.731700` vs `4.739605`) and `06_retention` (`4.586648` vs `4.603746`), and improved 4-way Routing Retention to `1.000000` (`12/12` probes vs `F`'s `0.833333` `10/12`) with `|I_logit(S)| = 0.000000` across all 20 order-2/3 subsets.
   - **Operational Takeaway:** Deterministic Hybrid Conductor `F` remains the strongest independently verified CPU conductor on overall generalization (`T_ideal = +45.55` on sealed, `+108.61` on heldout `03..07`), while M8 empirically proves that small-sample learned routing can eliminate projection pressure (`P_proj -> 0`) yet suffers severe bias overfitting unless trained on a broader multi-family corpus.
3. **Hard Outer-Gate Isolation & Fail-Closed Negative Controls:**
   - All `19 / 19` fresh OS `build/loom_adversary` evaluations ran in distinct child PIDs (`retries = 0`, clean 1-entry env, `0555`/`0444` RO evidence store, `ISOLATED_PROCESS_SAME_SPINE`) strictly outside learned routing.
   - All 3 mandatory M8 CLI negative controls reject fail-closed with zero receipt mutation (`--neg-bypass-verify rc=71`, `--neg-sealed-train rc=72`, `--neg-reopen-sealed rc=73`).

## Pinned M8 Artifacts and Digests

| Artifact | Role | Size (B) | Audit / Verification | FIPS 180-4 SHA-256 |
|---|---|---:|---|---|
| `src/loom_learned_conductor.om` | Pure-OM-2 M8 learned conductor trainer, single-shot A-G sealed evaluator, 4-way retention & `OMEC01` engine | `174,550` | `omega-inspector CLEAN` (`rc=0, call_cycles=0`) | `f1771e23729ad1c360230f7f12ad069693348630c673b821524b10df17f4f09d` |
| `build/loom_learned_conductor` | Compiled AArch64 OM-2 binary (`omc` pinned) | `224,300` | bit-exact rebuild; `--selftest PASS` | `10303813105539a2a798d0cd7f8e2b4d0daa982ef3f5df9148e72298ae9151b7` |
| `fixtures/m8_learned_router.omr` | Immutable learned router trained strictly on `01_dev + 02_calibration` (`sealed_train_accessed=0, selection_count=1`) | `961` | byte-exact `train` repro; `router_sha256=6035c797...` | `95020ae1e5ca48529659fefb72948cfd51ea1c44c81ad50ccff9971092557d93` |
| `receipts/M8_LEARNED_CONDUCTOR.tsv` | Complete single-shot sealed A-G, heldout `03..07` A-G, 4-way retention, `P_proj` audit, & verdict | `15,135` | `83` lines x `16` cols; `19/19` distinct OS PIDs | `9d9d3b5d4473152fc32c7ab38e68cd8adf7f290463acf53a252773511066c8c3` |
| `receipts/m8_om4d_shards.tsv` | `OM4D02` M8 shard (`15 NODE, 5 EDGE`, `t_causal=8`) | `4,767` | `21` lines x `12` cols; schema audited | `40ea86ccefb676ca73c12877405e3829fed0ddf9dd88b9e61fd5ee784c659d24` |
| `receipts/certs/m8_baseline_g_vs_f.omec` | Evidentia `OMEC01` certificate (`CONTRADICTED`, `outcome=2`, `grade=2`, `proof_status=1`) | `512` | `evidentia_cert verify PASS` (`cert_sha256=42edbaf0...`) | `115bd4b6a919384cedfa6ae470f54363f6fd671cd8cb5c44802f968981b7eb62` |
| `receipts/certs/m8_baseline_g_vs_f.emanifest.tsv` | Evidentia `OMEC01` companion manifest | `1,092` | `evidentia_cert verify PASS` | `9ad8cc386e9b491850a24c7481edced7f666f7dad1de9155398eb3c710944e9b` |

---

## Receipt Category 1: Ideal Mathematical Algebra (`IDEAL_ALGEBRA`)

Status: **`PASS`** (`FORMALLY_PROVED` inherited from Milestone M3 Lean 4.36.0 + unforked `omega-evidentia` patched `2b4737d`; zero kernel forks).
Lean 4 Audit Metadata: `sorry_count: 0`, `native_decide_count: 0`, `axioms: [propext, Classical.choice, Quot.sound]`, `negative_controls: 11 broken-model variants refuted` across 6 Lean files (`227/227` theorems audited; `36/36` `OMEV01` dual-checked theorems live-verified by unforked `evidentia_kernel --verify fixtures/loom_m3_dual.omev`, `rc=0` in `4,444 us`).

Algebraic invariants enforced directly in M8:
- **Exact Analytical Gradient of Drake's Objective:** Verified in `--selftest` via central finite difference (`|grad_analytic - grad_fd| < 1e-4`, `grad_check=PASS`) for $\mathcal{J}(\theta) = U(S,w) - \lambda C(S,w) - \mu R(S,w) - \gamma D(S,w) - \eta \|\theta - \theta_0\|_2^2$ with $\lambda = 0.15$, $\mu = 0.08$, $\gamma = 0.12$, $\eta = 0.02$.
- **Exact Post-Trunk Linear Mobius Control Under Learned Weights:** Across all 20 order-2 and order-3 subsets of `Pool_5` weighted by `G_LEARNED_CONDUCTOR` on `06_retention`, `max |I_logit(S)| = 0.000000 <= 1.0e-6` (`PASS`), matching `LoomInterference.lt04_mobius_vanishes_on_linear_logits`.
- **Zero-Denominator & Non-Promotion Invariants:** $C_{\text{verified}}$ strictly emits `INF_UNDEFINED` whenever $N_{\text{verified}} = 0$ (Baselines `A`, `B`, `C`, `D`). Empirical sealed evaluation carries `evidence_grade = 2` (`COMPUTATIONALLY_REPRODUCED`) with `promote_empirical_to_theorem = 0` and `conditional = CONDITIONAL`.

---

## Receipt Category 2: Deterministic Executable Behavior (`DETERMINISTIC_EXECUTABLE`)

Status: **`PASS`** (CPU-only Grace AArch64, pinned `omc` `6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173`, `omega-inspector scan --strict --json src/loom_learned_conductor.om` `CLEAN`, `rc=0`, `call_cycles=0`, `param_over6=0`, `decl_after_fn=0`, `unbounded_while=0`, `reg_over=0`, zero `.c`/`.h`/`.py` compute files, zero `.ck`/`.sp`/`.sp2` weight binaries in git).
Epistemic State: `MEASURED` (`disposition = ACTIVE` for execution and artifacts; `CONDITIONAL` for empirical Evidentia claim disposition `CONTRADICTED`).

### 2.1 Mandatory M8 CLI Negative Controls (Zero Receipt Mutation)

| Binary | Negative Control Flag | Expected `rc` | Measured `rc` | Measured Diagnostic Output |
|---|---|---:|---:|---|
| `build/loom_learned_conductor` | `--neg-bypass-verify` | `71` | `71` | `LOOM_M8_NEG_BYPASS_VERIFY_REJECTED bypass_adv=1 bypass_kern=1 adv_gate_enforced=1 kernel_gate_enforced=1 receipt_writes=0 rc=71` |
| `build/loom_learned_conductor` | `--neg-sealed-train` | `72` | `72` | `LOOM_M8_NEG_SEALED_TRAIN_REJECTED target=08_final_sealed.tok opened=0 train_allowed=01_dev,02_calibration receipt_writes=0 rc=72` |
| `build/loom_learned_conductor` | `--neg-reopen-sealed` | `73` | `73` | `LOOM_M8_NEG_REOPEN_SEALED_REJECTED selection_count=1 attempted_pass=2 retune_blocked=1 receipt_writes=0 rc=73` |

### 2.2 Immutable Router Training Trace (`fixtures/m8_learned_router.omr`)

Trained strictly on `01_dev.tok` (W0, W1) and `02_calibration.tok` (W0, W1) (`4` windows, `16` real probes, `sealed_train_accessed = 0`, `selection_count = 1`, `80` deterministic gradient steps, 100% byte-identical reproduction on re-train):
- Objective progression: `j_init = -0.347398` -> `j_final = +0.204902` (`+0.552300` gain; `u_final = 0.238166`, `c_final = 0.123496`, `r_final = 0.065957`, `d_final = 0.030911`).
- Learned feature signs: `alpha_1 = +0.046774` (centroid affinity), `alpha_2 = -0.022939` (amplitude cone penalty), `alpha_3 = -0.006688` (Fisher norm), `alpha_4 = +0.016061` (centered-logit overlap), `alpha_5 = -0.096046` (Fisher destructive interference penalty).
- Cryptographic binding: `router_sha256 = 6035c7979c7687a32272fd9a86fdb8c6493d723ccdeb1d4c2698d9715cc398d7` bound directly into `OMLOOM01` candidate digests `h` for every Baseline `G` adversary evaluation.

### 2.3 Evidentia 3-Axis `OMEC01` Certificate (Unforked `evidentia_cert` `2b4737d`)

| Certificate File | Claim ID | Outcome | Bound Dataset | Point Est / 95% CI / Threshold | Verified `cert_sha256` |
|---|---|---|---|---|---|
| `receipts/certs/m8_baseline_g_vs_f.omec` | `M8_BASELINE_G_VS_SEALED_F` | **`CONTRADICTED` (`2`)** | `receipts/M8_LEARNED_CONDUCTOR.tsv` | `-0.147453` (`[-0.253337, -0.041568]` < `0.000000`, `B` and `F` both beat `G`) | `42edbaf015c5cb0002ae53a4225ff1b39aed962eafae2c7729b3d5e36fc6de07` |

---

## Receipt Category 3: Cross-Target Numerical Agreement (`CROSS_TARGET_PARITY`)

Status: **`NOT_RUN`** (`CPU_ONLY_GB10_PENDING_M9`).
Epistemic State: `UNTESTED` (`disposition = CONDITIONAL`) for CPU-vs-GB10 GPU cross-target parity; `MEASURED` for AArch64 CPU deterministic training reproducibility (`fixtures/m8_learned_router.omr` reproduces 100% byte-identically strictly from `01_dev.tok` + `02_calibration.tok`, and live Baseline `F` on `03..07` reproduces M6 `receipts/M6_BASELINES_A_TO_F.tsv` with `0` micro-nat drift across all 5 heldout partitions).

- Milestone M8 executes strictly on Grace AArch64 CPU (`CPU_15.8M`). Zero GPU, VFIO, SMMUv3, or SM121 SASS execution occurred (`GB10 GPU verdict: NOT_RUN`; `XID_DELTA: NOT_RUN`; `gpu_wakes = 0`).

---

## Receipt Category 4: Behavioral Agreement, Single-Shot Sealed A-G Results, Heldout 03-07, Projection Pressure, and 4-Way Retention (`BEHAVIORAL_AGREEMENT`)

Status: **`PASS`** (Protocol executed faithfully with honest `CONTRADICTED` empirical outcome; `MEASURED`, `disposition = ACTIVE`; empirical measurements NEVER auto-promote to mathematical theorems).

### 4.1 Single-Shot Sealed Headline Table: Baselines A through G on Untouched `08_final_sealed.tok` (`W=3`, `768` Live Tokens, `selection_count = 1`)

| Baseline | Mean CE (nats) | Mean BPB | Delta CE vs `A` | `L(M \| G_lib)` (bits) | `T_ideal` (Turings) | `T_ideal / tok` | Mean $R(z,w)$ | Max $R(z,w)$ | Mean $P_{\text{proj}}$ | Raw `W_safe` Rej | $N_{\text{verified}}$ | Abstain | $C_{\text{verified}}$ (us / verified) |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `A` (`BASE_FROZEN`) | `4.885732` | `7.048621` | `0.000000` | `0` | `0.000000` | `0.000000` | `0.000000` | `0.000000` | `0.000000` | `0/3` | `0` | `0/3` | **`INF_UNDEFINED`** |
| `B` (`MONOLITH_COMBINED`) | **`4.725765`** | **`6.817838`** | **`-0.159966`** | `8` | **`+169.240832`** | **`+0.220365`** | `0.134651` | `0.187200` | `0.000000` | `0/3` | `0` | `0/3` | **`INF_UNDEFINED`** |
| `C` (`SINGLE_STRAND_DET`) | `4.973125` | `7.174703` | `+0.087394` | `16` | `-112.831232` | `-0.146915` | `0.129577` | `0.207919` | `0.000000` | `0/3` | `0` | `0/3` | **`INF_UNDEFINED`** |
| `D` (`CHORD_CONSTRUCTIVE`) | `4.770228` | `6.881984` | `-0.115504` | `96` | `+31.976704` | `+0.041636` | `0.058498` | `0.088208` | `0.000000` | `0/3` | `0` | `0/3` | **`INF_UNDEFINED`** |
| `E` (`DISCRETE_COUNCIL`) | `4.872034` | `7.028859` | `-0.013698` | `32` | `-16.823040` | `-0.021905` | `0.064789` | `0.103959` | `0.000000` | `0/3` | **`3 / 3`** | `0/3` | **`30,471,583`** (`30.47 s`) |
| `F` (`HYBRID_CONDUCTOR`) | **`4.786857`** | **`6.905975`** | **`-0.098875`** | `64` | **`+45.551872`** | **`+0.059312`** | `0.076953` | `0.118900` | `0.246357` | `3/3` (`100%`) | **`3 / 3`** | `0/3` | **`35,131,733`** (`35.13 s`) |
| `G` (`LEARNED_CONDUCTOR`) | `4.873218` | `7.030567` | `-0.012514` | `240` | `-226.135040` | `-0.294446` | `0.071115` | `0.124215` | **`0.000000`** | **`0/3` (`0%`)** | **`3 / 3`** | `0/3` | **`30,091,347`** (`30.09 s`) |

Per-window sealed breakdown (`08_final_sealed` `W0`, `W1`, `W2`):
- `W0`: `B = 4.658261`, **`F = 4.635517`** (`P_proj = 0.335075`, `PASS`, PID `1493430`), `G = 4.706761` (`P_proj = 0.000000`, `PASS`, PID `1493538`)
- `W1`: **`B = 4.927221`**, `F = 5.039849` (`P_proj = 0.111229`, `PASS`, PID `1493848`), `G = 5.161722` (`P_proj = 0.000000`, `PASS`, PID `1493973`)
- `W2`: **`B = 4.591814`**, `F = 4.685205` (`P_proj = 0.292768`, `PASS`, PID `1494304`), `G = 4.751171` (`P_proj = 0.000000`, `PASS`, PID `1494370`)

### 4.2 Complete Heldout Table: Baselines A through G Across `03_heldout_examples..07_composition` (`1,280` Live Tokens)

| Baseline | Mean CE (nats) | Mean BPB | Delta CE vs `A` | `T_ideal` (Turings) | Mean $P_{\text{proj}}$ | Raw `W_safe` Rej | $N_{\text{verified}}$ | $C_{\text{verified}}$ (us / verified) |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `A` (`BASE_FROZEN`) | `4.376401` | `6.313812` | `0.000000` | `0.000000` | `0.000000` | `0/5` | `0` | **`INF_UNDEFINED`** |
| `B` (`MONOLITH_COMBINED`) | **`4.237849`** | **`6.113923`** | **`-0.138552`** | **`+247.857152`** | `0.000000` | `0/5` | `0` | **`INF_UNDEFINED`** |
| `C` (`SINGLE_STRAND_DET`) | `4.422505` | `6.380326` | `+0.046104` | `-101.138432` | `0.000000` | `0/5` | `0` | **`INF_UNDEFINED`** |
| `D` (`CHORD_CONSTRUCTIVE`) | `4.280549` | `6.175527` | `-0.095851` | `+81.004032` | `0.000000` | `0/5` | `0` | **`INF_UNDEFINED`** |
| `E` (`DISCRETE_COUNCIL`) | `4.344304` | `6.267506` | `-0.032097` | `+27.271424` | `0.000000` | `0/5` | `5 / 5` | `33,283,496` |
| `F` (`HYBRID_CONDUCTOR`) | **`4.282930`** | **`6.178962`** | **`-0.093471`** | **`+108.608000`** | `0.235423` | `4/5` (`80%`) | `5 / 5` | **`29,109,758`** |
| `G` (`LEARNED_CONDUCTOR`) | `4.351232` | `6.277501` | `-0.025169` | `-193.522432` | **`0.000000`** | **`0/5` (`0%`)** | `5 / 5` | `31,495,373` |

Per-partition `F` vs `G` on `03..07`:
- `03_heldout_examples`: `F = 3.953455` (`P_proj = 0.3244`) vs `G = 4.020220` (`P_proj = 0.0000`) -> `F` wins
- `04_heldout_families`: `F = 4.947267` (`P_proj = 0.0000`) vs `G = 5.026794` (`P_proj = 0.0000`) -> `F` wins (`B = 4.885755` overall)
- `05_adversarial`: `F = 4.739605` (`P_proj = 0.2311`) vs **`G = 4.731700`** (`P_proj = 0.0000`) -> **`G` wins** (`-0.007905` nats!)
- `06_retention`: `F = 4.603746` (`P_proj = 0.4023`) vs **`G = 4.586648`** (`P_proj = 0.0000`) -> **`G` wins** (`-0.017098` nats!)
- `07_composition`: `F = 3.170576` (`P_proj = 0.2193`) vs `G = 3.390797` (`P_proj = 0.0000`) -> `F` wins (`B = 2.869246` overall)

### 4.3 Projection Pressure Audit (`F` vs `G`) and 4-Way Retention Comparison (`06_retention`, `Pool_3` -> `Pool_5`)

| Retention Axis | Deterministic `F` (`Pool_3 -> Pool_5`) | Learned `G` (`Pool_3 -> Pool_5`) | `|I_logit(S)|` Hard Control |
|---|---|---|---|
| **1. Artifact Retention** | `1.000000` (`3/3` strands) | `1.000000` (`3/3` strands + `router_sha256`) | `0.000000` |
| **2. Routing Retention** | `0.833333` (`10/12` Top-1 recall) | **`1.000000`** (`12/12` Top-1 recall, weight cos `0.999074`) | `0.000000` |
| **3. Behavioral Retention** | `1.000000` (`4.204788 -> 4.179090` nats) | `1.000000` (`4.177998 -> 4.177359` nats) | `0.000000` |
| **4. Compositional Retention** | `1.000000` (margin `14.1645 -> 14.2910`, `P_proj = 0.3981`) | `1.000000` (margin `14.9757 -> 14.9923`, **`P_proj = 0.0000`**) | `0.000000` |

Fresh-process independence: `19 / 19` distinct fresh OS child PIDs (`9` on `08_final_sealed` for `E, F, G` + `10` on `03..07` for `F, G`, `retries = 0`, clean 1-entry env, `0555`/`0444` RO evidence store, `ISOLATED_PROCESS_SAME_SPINE`).

## Reproducible Verification Command

```sh
cd /home/drakestapleton/workspace/omega-loom
timeout --kill-after=10s 120s bash tests/test_m8.sh
```
