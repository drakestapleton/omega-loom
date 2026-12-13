# Milestone M6 Preregistered A-to-G Evaluation Protocol

Version: 1
Date: 2026-12-13
Status: Frozen Preregistration (Locked BEFORE Baseline Evaluation)
Repository: `omega-loom` (`Pure Seeded OM-2`)
License: `Apache-2.0 WITH LLVM-exception`
Execution Scope: CPU-only Grace AArch64 (`CPU_15.8M`, `base_h = 0xa8c063795f3c9004`); GB10 GPU execution `NOT_RUN` (`CPU_ONLY_GB10_PENDING_M9`); `XID_DELTA`: `NOT_RUN`; GPU wakes: `0`.

## 1. Purpose and Scientific Integrity Contract

This protocol preregisters the frozen 8-partition multi-domain benchmark suite, equal-training-budget vs equal-inference-budget accounting, Baselines A through G, 4-way retention metrics, total cost per independently verified success ($C_{\text{verified}}$), and Evidentia 3-axis `OMEC01` certification rules for Milestone M6 of `omega-loom`.

Non-negotiable scientific honesty rules locked prior to scoring any baseline:
1. **No Synthetic Victory on Hybrid F:** Where Monolithic Combined Baseline `B` outperforms Hybrid Instrument `F` (whether on raw NLL, latency, peak RSS, unverified throughput, or any individual partition), that result MUST be preserved verbatim in `receipts/M6_BASELINES_A_TO_F.tsv`, `receipts/M6_CPU_CAMPAIGN_RECEIPT.md`, and sealed Evidentia `OMEC01` certificates.
2. **Strict Blinding of `08_final_sealed.tok` (`FINAL_SEALED`):** Partition 8 (`benchmarks/partitions/08_final_sealed.tok`, SHA-256 `fd66c2cbf00293dd3457a986d4dc7d91eb37d37b22ff4291fa963fb0d5c1135f`) is committed prior to M6 evaluation and MUST NEVER be opened, decoded, tuned on, or scored during M6 (`final_sealed_queries = 0`). It is reserved strictly untouched for Baseline G vs frozen Hybrid F in Milestone M8. Attempting to open or score it in M6 fails closed (`rc=72`, `--neg-sealed-peek`).
3. **Zero Denominator Cheats on $C_{\text{verified}}$:** Whenever $N_{\text{verified}} = 0$, $C_{\text{verified}}$ MUST emit `INF_UNDEFINED` (never clamped to `max(1, N)` or `N + eps`; verified by `--neg-zero-denom`, `rc=71`).
4. **No Retention Metric Collapsing:** Artifact, Routing, Behavioral, and Compositional retention are measured and reported as four independent quantities. Passing 100% Artifact Retention while Behavioral Retention degrades MUST fail the retention audit (`--neg-forget-mask`, `rc=73`).
5. **Four Separated Receipt Categories:** Per `spec/OMLOOM01.md` Section 4, `IDEAL_ALGEBRA`, `DETERMINISTIC_EXECUTABLE`, `CROSS_TARGET_PARITY`, and `BEHAVIORAL_AGREEMENT` are reported in strictly separate sections. Empirical measurements never auto-promote to formal theorems (`promote_empirical_to_theorem = 0`).

## 2. Pinned Shared Background $G$

All baselines share the identical frozen spine, tokenizer, compiler, and unforked proof kernel:

| Component | Path | Pin / Digest |
|---|---|---|
| Frozen Spine (`CPU_15.8M`) | `/home/drakestapleton/.local/opt/ollm/omega-llm-15.8m-om2.ck` | `base_h = 0xa8c063795f3c9004`, `OLLMCK03`, `V=4096, T=256, D=384, L=8, LV_eff=16`, SHA-256 `4139c5fb673b936a8ace1d0a041e1de0bb9e398dba66a3f11b1a3d38583798cb` |
| Tokenizer (`TOK_CPU_15.8M`) | `/home/drakestapleton/.local/opt/ollm/omega4096.bin` | `OLLMBPE1`, `V=4096`, SHA-256 `889fe7f7a44c737ef2b475ac08abb9a7e735c3534d48eb54ef8a7f712c85e7a5` |
| Pure-OM-2 Compiler (`omc`) | `/home/drakestapleton/omega-mv/seed/out/omc` | SHA-256 `6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173` |
| Static Scanner (`omega-inspector`) | `/home/drakestapleton/.local/bin/omega-inspector` | SHA-256 `2b996a2f142ce66b74a3db24dfce50fe9047c922f028a19dae220ad8c14bf655` |
| Helix Reference Engine (`ollm-loom`) | `/home/drakestapleton/workspace/omega-helix/build/ollm-loom` | Commit `95663fb0`, SHA-256 `3bbd80e7f101ebcd77bc397aafa52acfad163cd365df96a601037dc61d571a85` |
| Unforked Evidentia Kernel (`2b4737d`) | `/home/drakestapleton/workspace/omega-evidentia/build/evidentia_kernel` | SHA-256 `0e664d3d3f6fd46e84827787ae446e7ca0c2f436aebf121c8f967574a6057cc8` |
| Unforked Evidentia Certifier (`2b4737d`) | `/home/drakestapleton/workspace/omega-evidentia/build/evidentia_cert` | SHA-256 `8c6b9a4f4d1cbcfc50d43217f2b771d53e9a4b2ddeb9db585552c3876b9fbc7e` |
| Pure-OM-2 Turing Scorer (`turing_score`) | `/home/drakestapleton/workspace/omega-bio/build/turing_score` | Pure Seeded OM-2 integer micro-bit scorer (`SELF_TEST PASS 8/8`) |

## 3. Preregistered 8-Partition Multi-Domain Benchmark Suite

All 8 evaluation partitions are BPE-encoded with `TOK_CPU_15.8M` (`omega4096.bin`, `V=4096`) from real, non-overlapping Pure Seeded OM-2 `.om` source files across physics (lattice gauge / SU(2) / SU(3)), mathematics (number theory / NTT / sieve / FMM), formal verification (`omega-whole-stack-proofs`), non-operational biology-interval modeling (`omega-bio`), Evidentia proof kernels (`omega-evidentia`), adversarial repair/mutation (`omega-droids`), and unseen combinatorics/graph families (`cwc_z31`, `qldpc`, `omega-mind4d`).

File-level disjointness is strictly enforced: **0 `.om` files are shared** between the 6-domain training set used for `monolith_combined.sp2` and any of partitions `01` through `08`, and **0 `.om` files are shared** between any two partitions `i != j`.

| Partition | File | Tokens (`W`) | Bytes | Domain Composition (Disjoint Real `.om` Sources) | M6 Access Policy | Frozen SHA-256 (`FINAL_SEALED_COMMITMENT.sha256`) |
|---|---|---:|---:|---|---|---|
| `01_dev` | `benchmarks/partitions/01_dev.tok` | `514` (`W=2`) | `1,028` | Math (`00_io_sha256.om`), Verify (`omc_safety_core_oracle.om`), Bio-interval (`obio_vault_check.om`), Evidentia (`evidentia_interval_core.om`) | Active M6 Dev | `4d6af6151e42c7e908a4f07115fc1856de4324be5992265bbbbddca6f6eb5808` |
| `02_calibration` | `benchmarks/partitions/02_calibration.tok` | `514` (`W=2`) | `1,028` | Math (`40_main.om`), Verify (`ollm_arboris_gate_oracle.om`), Bio-interval (`obio_adaptive_schedule.om`), Evidentia (`omega_proof_kernel_su3.om`) | Active M6 Threshold/Chord Calibration ONLY | `75a1dab997a6da1e83a35235e952ad117b310d6c80a199c286f24459616073b8` |
| `03_heldout_examples` | `benchmarks/partitions/03_heldout_examples.tok` | `770` (`W=3`) | `1,540` | Physics (`su3_multiprobe_select.om`), Math (`om_f2_flip_collider.om`), Verify (`omap01_fpga_interlock_oracle.om`, `ym_dyadic_interval_oracle.om`), Bio-interval (`obio_escape_sat.om`), Evidentia (`evidentia_reval.om`) | Held-out In-Family Eval | `9ad3ef49c7b3125e78c068f3c38a74f34d4ab66de03fa3c986bdb75180277e94` |
| `04_heldout_families` | `benchmarks/partitions/04_heldout_families.tok` | `514` (`W=2`) | `1,028` | Unseen Families: Combinatorics/Graph (`bch32_konig_bipartite.om`, `ab32_all_coset_orbits.om`), qLDPC (`qldpc_orbit_search.om`), 4D Graph (`om4d_cli.om`) | Held-out Unseen-Family Eval | `002a046ea156c2c32772d5e5c36f698f45d0665264c77e5796b7fe561b5c6168` |
| `05_adversarial` | `benchmarks/partitions/05_adversarial.tok` | `514` (`W=2`) | `1,028` | Adversarial / Repair / Traps (`run_repair.om`, `sci_council_tools.om`, `sci_adversary/p_0200..0209.om`) | Adversarial Trap Eval | `a6f1faaf547f541ed008d0f27b7ff7a721e59891a74599c967cae5aa41572085` |
| `06_retention` | `benchmarks/partitions/06_retention.tok` | `770` (`W=3`) | `1,540` | Pre-expansion 3-Domain Core: W0 Physics (`su3_b600_L16_analyze.om`, `sci_physics/p_0400..0402.om`), W1 Math (`polymath8b_p2p3_m3.om`, `sci_math/p_0200..0202.om`), W2 Verify (`vfio_dma_guard_oracle.om`, `sci_verify/p_0200..0202.om`) | 4-Way Retention Eval (`Pool_3` vs `Pool_5`) | `d9173d54ac63ea1513902460c45b600c4812e6986c0b603144525c8beef225ff` |
| `07_composition` | `benchmarks/partitions/07_composition.tok` | `514` (`W=2`) | `1,028` | Cross-Domain Interleaved Coupling: Physics (`su3_frozen_p03_p05.om`), Math (`om_f3_flip_collider.om`), Verify (`gb10_live_gpu_qual.om`), Bio-interval (`obio_turing_eval.om`), Evidentia (`evidentia_store.om`) | Multi-Strand Composition Eval | `d0eccfb1d303058819eeb671754a49143ae75e54d8c7af45ad7e5f19ecc15211` |
| `08_final_sealed` | `benchmarks/partitions/08_final_sealed.tok` | `770` (`W=3`) | `1,540` | Unseen Multi-Domain + Combinatorics (`su3_multiprobe_time_sep.om`, `om_f4_flip_collider.om`, `fmm_wave2_zt_verifier.om`, `obio_capsule.om`, `evidentia_frontend.om`, `cwc32_konig_bipartite.om`, `qldpc_verify_export.om`) | **SEALED UNTOUCHED IN M6 (`final_sealed_queries=0`; M8 ONLY)** | `fd66c2cbf00293dd3457a986d4dc7d91eb37d37b22ff4291fa963fb0d5c1135f` |

## 4. Baselines A Through G and Budget Equivalence

### 4.1 Equal Training Budget Specification

Each of the 6 specialist Science Council strands (`sci_physics` `sid=101`, `sci_math` `sid=102`, `sci_verify` `sid=103`, `sci_bio` `sid=104`, `sci_evidentia` `sid=105`, `sci_adversary` `sid=106`) was crystallized onto `CPU_15.8M` with `f_exp = 64`, `lambda_milli = 1000`, `max_toks = 1024`, `qbits = 4` (`18,512 B` each; total `384` sparse features, `6,144` training tokens, `111,072 B` across 6 strands).

Monolithic Combined Baseline `B` (`monolith_combined.sp2`, `sid=199`, stored strictly outside git at `/home/drakestapleton/.local/share/omega-loom/strands/cpu15m/monolith_combined.sp2`) is crystallized onto the exact same frozen `CPU_15.8M` spine with:
- **Matched Feature Capacity:** `f_exp = 384` (`= 6 * 64`, within `OSP2_MAXF = 640`).
- **Matched Token Budget:** `max_toks = 6144` (`= 6 * 1024`, balanced 32-token round-robin interleaving across all 6 Science Council training domains, strictly disjoint from partitions `01..08`).
- **Matched Regularization and Quantization:** `lambda_milli = 1000`, `qbits = 4` (`95,312 B` W4 pack: `80 B` header + `3,072 B` centroid + `92,160 B` W4 weights).

### 4.2 Baseline Matrix (A through G)

| Baseline | Label | Architecture / Mechanism | Active Strands / Features | Equal Training Budget? | Equal Inference Budget? | M6 Status |
|---|---|---|---|---|---|---|
| `A` | `BASE_FROZEN` | Frozen `CPU_15.8M` trunk only (`0` strands) | `0` strands (`0` features) | Base reference | Lower inference cost (trunk only) | Executed (`01..07`) |
| `B` | `MONOLITH_COMBINED` | Single combined `monolith_combined.sp2` (`sid=199`, `w=1.0`) | `1` strand (`384` features) | **YES** (`6,144` tok, `384` feat) | Lower than E/F (no adversary/verifier) | Executed (`01..07`) |
| `C` | `SINGLE_STRAND_DET` | Deterministic single-strand centroid selection (`top-1` cosine from 6-strand pool, `w=1.0`) | `1` active / `6` pooled (`64` active feat) | **YES** (`6 * 1024` tok, `6 * 64` feat) | Lower active FFN FLOPs than B/D/F | Executed (`01..07`) |
| `D` | `CHORD_CONSTRUCTIVE` | Continuous fixed constructive chord (`sp2_chord_apply`, deterministic fixed weights over 6 strands) | `6` active (`384` active feat) | **YES** (`6 * 1024` tok, `6 * 64` feat) | **YES** vs B (`384` active feat, 0 adversary) | Executed (`01..07`) |
| `E` | `DISCRETE_COUNCIL` | Single selected strand -> fresh OS `loom_adversary` -> unforked `evidentia_kernel` -> `Release(h)` | `1` active (`64` feat) + fresh adversary + kernel | **YES** (`6 * 1024` tok, `6 * 64` feat) | Higher per-query cost (verification overhead) | Executed (`01..07`) |
| `F` | `HYBRID_CONDUCTOR` | Deterministic Tier-0 `loom_conductor` ($\mathcal{W}_{\text{safe}}$ + opt-in Dykstra projection + Q28 recert) -> `sp2_chord_apply` -> fresh OS `loom_adversary` -> unforked `evidentia_kernel` -> `Release(h)` | `<= 6` active (`<= 384` feat) + conductor + fresh adversary + kernel | **YES** (`6 * 1024` tok, `6 * 64` feat) | Higher per-query cost; compared on equal-training AND $C_{\text{verified}}$ | Executed (`01..07`) |
| `G` | `M8_SEALED_CHALLENGER` | Frozen challenger benchmarked strictly against frozen `F` on `08_final_sealed.tok` in M8 | TBD in M8 | Reserved for M8 | Reserved for M8 | **`RESERVED_FOR_M8_UNTOUCHED`** (`final_sealed_queries=0`) |

## 5. Three-Axis Comparison Metrics and Formulas

### 5.1 Axis 1: Scientific Capability and 4-Way Retention

- **Held-out NLL and BPB:** Exact cross-entropy loss in nats (`ce_nats`) and bits per byte/token (`bpb = ce_nats / ln(2)`) evaluated live via `ollm-loom spchord` across all windows of partitions `01..07`.
- **Turing Gain (`T_ideal`):** Computed strictly via Pure-OM-2 `turing_score bits <lb_bits> <ld_b_ub> <lm_bits> <ld_m_ub> <n_obs>` with baseline $B = \text{Baseline A}$ ($L(A \mid G) = 0$ bits), predictive codelength $L(D \mid M, G) = N_{\text{tok}} \cdot \text{BPB}_M$ in micro-bits (`1 bit = 1,000,000 ub`), and model description cost $L(M \mid G)$ explicitly accounting for the serialized `.sp2` payload weight bits (or active routing metadata bits), reporting BOTH raw `T_ideal` and specific rate `T_ideal / tok` (and additionally reporting zero-complexity predictive gain $\Delta L_{\text{pred}}$ separately so neither hides the other!).
- **Verification / Release Pass Rate, Adversarial Trap Rejection, Abstention, and Coverage:** Measured across all 28 real probe items (`4` probes per partition x `7` active partitions), counting exact `Q28_OUTWARD_CERT` safety pass rate, adversarial trap rejection rate on `05_adversarial` + unsafe compositions, abstention rate (explicitly blocked/abstained rather than unsafe release), and verified coverage $N_{\text{verified}} / N_{\text{total}}$.
- **4-Way Retention Metrics (Independent, Never Collapsed):** Evaluated on `06_retention.tok` (`W=3`: Physics, Math, Verify) comparing `Pool_3 = {sci_physics, sci_math, sci_verify}` (pre-expansion) vs `Pool_5 = {sci_physics, sci_math, sci_verify, sci_bio, sci_evidentia}` (post-expansion) and `monolith_combined.sp2`:
  1. `Artifact Retention`: Fraction of core strands passing 100% `OLLMSP02` Merkle FNV-64 + FIPS SHA-256 + `base_h`/`L`/`D` structural verification.
  2. `Routing Retention`: Top-1 and Top-2 centroid cosine recall and minimum cosine margin preservation on `06_retention` core probes under `Pool_5` vs `Pool_3` (cross-checked with live `ollm-loom spweval`).
  3. `Behavioral Retention`: Retained CE/NLL improvement ratio and probe-argmax preservation across Physics, Math, and Verify windows in `Pool_5` vs `Pool_3` and vs `monolith_combined.sp2`.
  4. `Compositional Retention`: Preservation of worst-case outward-Q28 safety margin $B_{ab} - \varepsilon_{ab}^{exec}$, amplitude ratio $R(z, w)$, Mobius pairwise/triple interference ($I_{ij}, I_{ABC}$), and projection pressure $P_{\text{proj}}$ under `Pool_5` vs `Pool_3`.

### 5.2 Axis 2: Silicon Performance and $C_{\text{verified}}$

- **Measured Grace CPU Metrics:** Uncontended cold and warm latency (`P50`, `P95`, `P99` in microseconds via `monons`), strand load/switch latency in microseconds, sustained throughput (`tok/s`), peak RSS in `KiB` (from `/proc/self/status` `VmHWM` and `/usr/bin/time -f %M`), GPU wakes (`0`), and equal-training-budget vs equal-inference-budget accounting.
- **Total Cost per Independently Verified Success ($C_{\text{verified}}$):**
  $$C_{\text{verified}} = \frac{C_{\text{gen}} + C_{\text{route}} + C_{\text{adv}} + C_{\text{verify}} + C_{\text{retries}}}{N_{\text{verified}}}$$
  measured in microseconds of real Grace CPU wall-clock cost per independently verified candidate passing all 5 `Release(h)` conjuncts (compatible, Q28 numerically safe, fresh-OS `loom_adversary` PASS, unforked `evidentia_kernel` PASS, live RO-store evidence PASS).
  - Baselines `A`, `B`, `C`, and `D` do NOT execute independent fresh-process adversary + kernel verification, so their independently verified count is strictly **`N_verified = 0`** and their $C_{\text{verified}}$ MUST emit **`INF_UNDEFINED`** (zero fake credit for unverified outputs, zero denominator clamping!).
  - Baselines `E` and `F` execute the full independent verification chain (`retries = 0`, `C_retries = 0`) and report real finite $C_{\text{verified}}$ whenever $N_{\text{verified}} > 0$ (or `INF_UNDEFINED` if $N_{\text{verified}} = 0$).

### 5.3 Axis 3: Compositional Integrity

- Pairwise Mobius interference $I_{ij}$ and triple Mobius interference $I_{ABC}$ across `{sci_physics, sci_math, sci_verify, sci_bio, sci_evidentia}` with hard Level-1 linear logit control $|I_{\text{logit}}(S)| \le \varepsilon_{\text{exec}}$ for all $|S| \ge 2$.
- Marginal utility $\Delta_i(S) = U(S \cup \{i\}) - U(S)$ for each strand added to `Pool_3`.
- Router stability (fraction of probes retaining identical top-1 strand assignment after adding `sci_bio` and `sci_evidentia`).
- Adversarial fresh-process independence (`distinct_child_pids` via `fork` + `/dev/null` + `execenv` clean env + `0555`/`0444` RO store, labeled `ISOLATED_PROCESS_SAME_SPINE`).
- Receipt reproducibility (deterministic non-timing/non-PID field parity across independent reruns).

## 6. Mandatory Negative Controls

| CLI Flag | Expected `rc` | Invariant Proved | Receipt Mutation |
|---|---:|---|---|
| `--neg-zero-denom` | `71` | Proves $N_{\text{verified}} = 0$ strictly emits `INF_UNDEFINED` and rejects finite denominator clamping (`max(1, N)` / `N + eps`). | `0` |
| `--neg-sealed-peek` | `72` | Refuses opening, hashing-for-eval, or scoring `benchmarks/partitions/08_final_sealed.tok` during M6 (`final_sealed_queries = 0`). | `0` |
| `--neg-forget-mask` | `73` | Proves degraded Behavioral Retention is caught and fails the retention gate even when Artifact byte retention is `100%` (`1.000000`). | `0` |
| `NC-11` (`--neg-candidate-swap` / M5 `loom_council --neg-reused-h`) | `73` | 1-bit candidate/weight/policy mutation invalidates `Release(h)`. | `0` |
