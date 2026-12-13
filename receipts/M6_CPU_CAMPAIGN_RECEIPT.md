# Milestone M6 Frozen A-to-G Protocol, CPU Baselines A-F, 4-Way Retention, and C_verified Campaign Receipt

Date: 2026-12-13
Repository: `omega-loom` (`Pure Seeded OM-2`)
Preregistered Protocol: `benchmarks/M6_PROTOCOL_A_TO_G.md` (locked prior to baseline scoring; SHA-256 commitments in `benchmarks/FINAL_SEALED_COMMITMENT.sha256`)
Pinned Unforked Proof Kernel: `omega-evidentia` patched `2b4737d2673162f284f9313be744973c45f6573e` (`evidentia_kernel` SHA-256 `0e664d3d3f6fd46e84827787ae446e7ca0c2f436aebf121c8f967574a6057cc8`; `evidentia_cert` SHA-256 `8c6b9a4f4d1cbcfc50d43217f2b771d53e9a4b2ddeb9db585552c3876b9fbc7e`; zero kernel forks)
Pinned Pure-OM-2 Turing Scorer: `/home/drakestapleton/workspace/omega-bio/build/turing_score` (`SELF_TEST PASS 8/8`)
Execution Scope: CPU-only live Grace AArch64 execution on frozen `CPU_15.8M` (`base_h = 0xa8c063795f3c9004`, `TOK_CPU_15.8M` `omega4096.bin`). Zero GPU or VFIO touch (`gpu_wakes = 0`); GB10 GPU verdict: `NOT_RUN` (`CPU_ONLY_GB10_PENDING_M9`); `XID_DELTA`: `NOT_RUN`.
Sealed Reserve Status: `benchmarks/partitions/08_final_sealed.tok` (`fd66c2cbf00293dd3457a986d4dc7d91eb37d37b22ff4291fa963fb0d5c1135f`) and Baseline `G` remain strictly untouched (`final_sealed_queries = 0`, `RESERVED_FOR_M8_UNTOUCHED`).

## What This Unlocks

Milestone M6 delivers an honest, head-to-head, equal-training-budget Grace CPU scientific benchmark across Baselines `A` through `F` on 7 disjoint Pure-OM-2 multi-domain evaluation partitions (`01_dev` through `07_composition`, reserving `08_final_sealed` untouched for Baseline `G` vs `F` in M8) without hiding any metric where an equal-budget monolith outperforms the modular hybrid instrument:

1. **Honest Head-to-Head Verdict (Where Hybrid `F` Wins vs Where Equal-Budget Monolith `B` Wins):**
   - **Where Hybrid Instrument `F` Wins:** Across all 7 active partitions (`1,792` live evaluated tokens), Hybrid `F` achieves the **lowest overall cross-entropy (`4.020788` nats, `-0.111351` vs frozen base `A`, `-0.045682` better than Monolith `B`)**, highest library-relative Turing Gain (**`+223.875584` `T_ideal`**, `+0.124930` `T_ideal/tok`), wins **`5 / 7` partitions** (`01_dev`, `02_calibration`, `03_heldout_examples`, `05_adversarial`, `06_retention`), keeps worst-case residual amplitude substantially lower than Monolith `B` (`R_max = 0.158203` vs `0.254664`), avoids Monolith `B`'s multi-domain forgetting on `06_retention` (`4.603746` vs `4.707988`, `-0.104242` nats), and is the **most cost-efficient independently verified baseline** (`N_verified = 6 / 7`, `C_verified = 28,630,263 us` = `28.63 s / verified`, **26.1% lower cost per verified success than Discrete Council `E`** at `38.76 s / verified`, while unverified Baselines `A`..`D` strictly report `C_verified = INF_UNDEFINED`).
   - **Where Equal-Budget Monolith `B` (`monolith_combined.sp2`, `sid=199`, `f_exp=384`, `6,144` tok) Genuinely Wins (Preserved Verbatim & Sealed in `OMEC01`):** Monolith `B` **genuinely outperforms Hybrid `F` on `2 / 7` partitions**, winning unseen combinatorics/graph families (`04_heldout_families`: `4.885755` vs `4.947267`, **`-0.061512` nats**) and beating Hybrid `F` decisively on interleaved multi-domain composition (`07_composition`: `2.869246` vs `3.170576`, **`-0.301330` nats**). Monolith `B` also pays zero routing, adversary, or kernel verification latency (`C_route = C_adv = C_verify = 0 us` vs `397,489 us` total verification overhead for `F` across 7 partitions) when unverified raw throughput is prioritized over independent safety certification.
2. **All Four Retention Metrics Reported Independently (`Pool_3 -> Pool_5` on `06_retention`):** Adding `sci_bio` + `sci_evidentia` to `{sci_physics, sci_math, sci_verify}` preserves **`1.000000` Artifact Retention** (`3/3`), **`0.833333` Routing Retention** (`10/12` Top-1, `11/12` Top-2 recall across 12 Physics+Math+Verify probes, honestly catching `2/12` real routing shifts as minimum cosine margin narrowed from `0.002740` to `0.001268`), **`0.999564` Behavioral Retention** (`4.361437 -> 4.363341` nats vs Monolith `B`'s degraded `4.707988` nats), and **`1.000000` Compositional Retention** (`4.163458 -> 4.156535` nats, `I_logit = 0.000000` across all 20 order-2 and order-3 Mobius subsets).
3. **Fail-Closed Discipline & Unforked Evidentia 3-Axis Certificates:** All 3 mandatory M6 CLI negative controls reject fail-closed with zero receipt mutation (`--neg-zero-denom rc=71`, `--neg-sealed-peek rc=72`, `--neg-forget-mask rc=73`), `14 / 14` adversary evaluations run in distinct fresh OS child processes (`retries = 0`), and all `4 / 4` Evidentia `OMEC01` certificates (explicitly including `m6_monolith_b_honest_win.omec` and `m6_final_sealed_m8_reserve.omec`) verify live via unforked `evidentia_cert` (`2b4737d`).

## Pinned M6 Artifacts and Digests

No `.ck`, `.sp`, or `.sp2` binary weight files are committed to git; external `monolith_combined.sp2` is stored outside the repository under `/home/drakestapleton/.local/share/omega-loom/strands/cpu15m/` and pinned strictly by path and FIPS 180-4 SHA-256.

| Artifact | Role | Size (B) | Audit / Verification | FIPS 180-4 SHA-256 |
|---|---|---:|---|---|
| `src/loom_retention.om` | Pure-OM-2 M6 A-F benchmark, 4-way retention, `C_verified`, & `OMEC01` engine | `150,980` | `omega-inspector CLEAN` (`rc=0, call_cycles=0`) | `65c83d2ca755de4cd2680faaa5f1c1e5f7b14c4ca735196f9eaaa12fed974da9` |
| `build/loom_retention` | Compiled AArch64 OM-2 binary (`omc` pinned) | `197,828` | bit-exact rebuild; `--selftest PASS` | `910812970c7fc601ace07b39ae2e1f1054ac12581afd1f56098462b74ca22462` |
| `monolith_combined.sp2` (external) | Equal-budget Monolith `B` (`sid=199`, `f_exp=384`, `6,144` tok, `W4`, `base_h=0xa8c063795f3c9004`) | `95,312` | Merkle FNV-64 OK; 1-bit tamper `rc=61` | `de75ae548bbe90d86fa88832e4f213e769772f4aabc08cf333e106149108bed9` |
| `benchmarks/FINAL_SEALED_COMMITMENT.sha256` | Frozen 8-partition SHA-256 manifest (`08_final_sealed.tok` untouched) | `862` | `sha256sum -c` 8/8 OK; `final_sealed_queries=0` | Recorded in `SHA256SUMS.txt` |
| `receipts/M6_BASELINES_A_TO_F.tsv` | Live 7-partition A-F metrics, `T_ideal`, `C_verified`, silicon telemetry, `G` reserve | `10,713` | `52` lines x `16` cols; non-timing/PID deterministic repro | `945dfcf9b31ca1b336239eca32f882485fcc3da1c1546a5123264c541faefb33` |
| `receipts/M6_RETENTION_4WAY.tsv` | Independent 4-way retention + 20 pairwise/triple Mobius rows + marginal utility | `3,099` | `28` lines x `10` cols; 100% byte-exact repro | `dd5021d77622a7d3334e01c3b2efc228b6e4aa15a2fdcfd40d9521b84e343d19` |
| `receipts/m6_om4d_shards.tsv` | `OM4D02` shard (`18 NODE, 8 EDGE, 10 HYPEREDGE`, `t_causal=6`) | `8,327` | `37` lines x `12` cols; 100% byte-exact repro | `59027962655d2963f6621600bc50aaaee3f8f0d251cf8d8310ee22fbe21ebd1f` |
| `receipts/certs/m6_hybrid_f_verified_advantage.omec` | Evidentia `OMEC01` cert: Hybrid `F` verified coverage & finite `C_verified` (`SUPPORTED`) | `512` | `evidentia_cert verify PASS` (`cert_sha256=f3d11729...`) | `f57093b06b02c2453c7cf3c3036f51cdf616b834982c6c855dd006ada633986e` |
| `receipts/certs/m6_monolith_b_honest_win.omec` | Evidentia `OMEC01` cert: Monolith `B` preserved honest win (`SUPPORTED`) | `512` | `evidentia_cert verify PASS` (`cert_sha256=4bb8ebc0...`) | `1737acd9444b4508315702f19d59609e436edaa36865247e4dd38935e8c41cd9` |
| `receipts/certs/m6_retention_4way_audit.omec` | Evidentia `OMEC01` cert: 4-way retention audit (`SUPPORTED`) | `512` | `evidentia_cert verify PASS` (`cert_sha256=acd59d87...`) | `d94b5c611d0f2ec761ab02745f2f1e7a5df2f31c6500eb9822ca57356a43452d` |
| `receipts/certs/m6_final_sealed_m8_reserve.omec` | Evidentia `OMEC01` cert: untouched `08_final_sealed` M8 reserve (`INCONCLUSIVE`) | `512` | `evidentia_cert verify PASS` (`cert_sha256=289fcf6b...`) | `bfb31faa6df8f6fb658f131bfcc1692f7e0f4a408462a383ad383b87ea780df5` |

---

## Receipt Category 1: Ideal Mathematical Algebra (`IDEAL_ALGEBRA`)

Status: **`PASS`** (`FORMALLY_PROVED` inherited from Milestone M3 Lean 4.36.0 + unforked `omega-evidentia` patched `2b4737d`; zero kernel forks).
Lean 4 Audit Metadata: `sorry_count: 0`, `native_decide_count: 0`, `axioms: [propext, Classical.choice, Quot.sound]`, `negative_controls: 11 broken-model variants refuted` across 6 Lean files (`227/227` theorems audited; `36/36` `OMEV01` dual-checked theorems live-verified by unforked `evidentia_kernel --verify fixtures/loom_m3_dual.omev`, `rc=0` in `2,637 us`).

Algebraic invariants enforced directly in M6:
- **Exact Post-Trunk Linearity Control:** On all 20 order-2 and order-3 subsets of `{sci_physics, sci_math, sci_verify, sci_bio, sci_evidentia}` evaluated on `06_retention`, the Boolean Mobius transform on target raw logits satisfies `max |I_logit(S)| = 0.000000 <= 1.0e-6` (`20/20` `PASS`), matching `LoomInterference.lt04_mobius_vanishes_on_linear_logits`.
- **Non-Promotion Invariant:** All empirical benchmark comparisons (`B` vs `F`, retention ratios, Turing Gains) carry `evidence_grade = 2` (`COMPUTATIONALLY_REPRODUCED`) with `promote_empirical_to_theorem = 0` and `conditional = CONDITIONAL`, matching `LoomWitness.lw05_non_promotion_measured_to_proved`.
- **Zero-Denominator Honesty:** $C_{\text{verified}}$ is mathematically undefined at $N_{\text{verified}} = 0$ and strictly emits `INF_UNDEFINED` rather than clamping the denominator.

---

## Receipt Category 2: Deterministic Executable Behavior (`DETERMINISTIC_EXECUTABLE`)

Status: **`PASS`** (CPU-only Grace AArch64, pinned `omc` `6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173`, `omega-inspector scan --strict --json src/loom_retention.om` `CLEAN`, `rc=0`, `call_cycles=0`, `param_over6=0`, `decl_after_fn=0`, `unbounded_while=0`, `reg_over=0`, zero `.c`/`.h`/`.py` files, zero `.ck`/`.sp`/`.sp2` weight binaries in git).
Epistemic State: `MEASURED` (`disposition = ACTIVE`; `08_final_sealed` and Baseline `G` tagged `UNTESTED`).

### 2.1 Mandatory M6 CLI Negative Controls (Zero Receipt Mutation)

| Binary | Negative Control Flag | Expected `rc` | Measured `rc` | Measured Diagnostic Output |
|---|---|---:|---:|---|
| `build/loom_retention` | `--neg-zero-denom` | `71` | `71` | `LOOM_RETENTION_NEG_ZERO_DENOM_REJECTED n_verified=0 emitted=INF_UNDEFINED clamp_workaround_rejected=1 receipt_writes=0 rc=71` |
| `build/loom_retention` | `--neg-sealed-peek` | `72` | `72` | `LOOM_RETENTION_NEG_SEALED_PEEK_REJECTED target=08_final_sealed.tok opened=0 final_sealed_queries=0 receipt_writes=0 rc=72` |
| `build/loom_retention` | `--neg-forget-mask` | `73` | `73` | `LOOM_RETENTION_NEG_FORGET_MASK_REJECTED artifact_ret=1.000000 behavioral_ret=0.420000 collapsed_mask_rejected=1 receipt_writes=0 rc=73` |
| `ollm-loom` | 1-bit tamper on `monolith_combined.sp2` | `61` | `61` | Payload bit-flip at byte 120 rejected fail-closed (`rc=61`, FNV-64 Merkle check) |
| `build/loom_council` (`NC-11`) | `--neg-reused-h` | `73` | `73` | Candidate identity swap `h1 -> h2` rejected fail-closed (`rc=73`, verified in M5 regression) |

### 2.2 Evidentia 3-Axis `OMEC01` Certificates (Unforked `evidentia_cert` `2b4737d`)

All `4 / 4` M6 certificates seal and verify cleanly via unforked `evidentia_cert` (`evidence_grade = 2 COMPUTATIONALLY_REPRODUCED`, `proof_status = 1 EVIDENTIA_VERIFIED`, `conditional = 1 CONDITIONAL`, `promote_empirical_to_theorem = 0`):

| Certificate File | Claim ID | Outcome | Bound Dataset | Point Est / Interval / Threshold | Verified `cert_sha256` |
|---|---|---|---|---|---|
| `receipts/certs/m6_hybrid_f_verified_advantage.omec` | `M6_HYBRID_F_VERIFIED_ADVANTAGE` | `SUPPORTED` (`1`) | `receipts/M6_BASELINES_A_TO_F.tsv` | `0.857143` (`[0.857133, 0.857153]` > `0.000000`) | `f3d11729c37bfb52bed2bf57253a04b94f457c91a29fe761d93054382b4b9b05` |
| `receipts/certs/m6_monolith_b_honest_win.omec` | `M6_MONOLITH_B_HONEST_WIN` | `SUPPORTED` (`1`) | `receipts/M6_BASELINES_A_TO_F.tsv` | `0.301330` (`[0.301320, 0.301340]` > `0.000000`, `B` beats `F` on `07_composition`) | `4bb8ebc009d7173a8270f18b03efb069a097d1db7eaaf4f77ee36937e9895ed4` |
| `receipts/certs/m6_retention_4way_audit.omec` | `M6_RETENTION_4WAY_AUDIT` | `SUPPORTED` (`1`) | `receipts/M6_RETENTION_4WAY.tsv` | `0.999564` (`[0.999554, 0.999574]` > `0.850000`) | `acd59d87e0d98791437b33aa83738fb38b8b0fe523f4dcf66dfecd972145e55f` |
| `receipts/certs/m6_final_sealed_m8_reserve.omec` | `M6_FINAL_SEALED_M8_RESERVE` | `INCONCLUSIVE` (`0`) | `receipts/m6_om4d_shards.tsv` | `0.000000` (`[-0.000010, +0.000010]` straddles `0.000000`; `final_sealed_queries=0`) | `289fcf6bb83d9a82c2b5f4e4048ba8b2dd2732a83920ddddac39fc54a9239e7a` |

---

## Receipt Category 3: Cross-Target Numerical Agreement (`CROSS_TARGET_PARITY`)

Status: **`NOT_RUN`** (`CPU_ONLY_GB10_PENDING_M9`).
Epistemic State: `UNTESTED` (`disposition = CONDITIONAL`) for CPU-vs-GB10 GPU cross-target parity; `MEASURED` for deterministic AArch64 CPU cross-run reproducibility (`M6_RETENTION_4WAY.tsv` and `m6_om4d_shards.tsv` are 100% byte-identical across independent runs, and all non-timing/non-PID fields of `M6_BASELINES_A_TO_F.tsv` match 100% across reruns while every fresh run generates `14 / 14` distinct fresh OS child adversary PIDs).

- Milestone M6 executes strictly on Grace AArch64 CPU (`CPU_15.8M`). Zero GPU, VFIO, SMMUv3, or SM121 SASS execution occurred (`GB10 GPU verdict: NOT_RUN`; `XID_DELTA: NOT_RUN`; `gpu_wakes = 0`).

---

## Receipt Category 4: Behavioral Agreement, 3-Axis A-F Comparison, 4-Way Retention, and Silicon Performance (`BEHAVIORAL_AGREEMENT`)

Status: **`PASS`** (`MEASURED`, `disposition = ACTIVE`; empirical benchmark outcomes NEVER auto-promote to mathematical theorems).

### 4.1 Axis 1 Headline Table: Baselines A through F Across Active Partitions `01..07` (`1,792` Live Tokens; Baseline G Untouched)

| Baseline | Mean CE (nats) | Mean BPB | Delta CE vs `A` | `L(M \| G_lib)` (bits) | `T_ideal` (Turings) | `T_ideal / tok` | Mean $R(z,w)$ | Max $R(z,w)$ | Mean $P_{\text{proj}}$ | $N_{\text{verified}}$ | Abstain | $C_{\text{verified}}$ (us / verified) |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `A` (`BASE_FROZEN`) | `4.132139` | `5.961417` | `0.000000` | `0` | `0.000000` | `0.000000` | `0.000000` | `0.000000` | `0.000000` | `0` | `0/7` | **`INF_UNDEFINED`** |
| `B` (`MONOLITH_COMBINED`) | `4.066470` | `5.866677` | `-0.065669` | `8` | `+161.773824` | `+0.090275` | `0.136956` | `0.254664` | `0.000000` | `0` | `0/7` | **`INF_UNDEFINED`** |
| `C` (`SINGLE_STRAND_DET`) | `4.200724` | `6.060364` | `+0.068585` | `16` | `-193.314560` | `-0.107876` | `0.130700` | `0.260600` | `0.000000` | `0` | `0/7` | **`INF_UNDEFINED`** |
| `D` (`CHORD_CONSTRUCTIVE`) | `4.039809` | `5.828213` | `-0.092330` | `96` | `+142.701568` | `+0.079632` | `0.059274` | `0.111870` | `0.000000` | `0` | `0/7` | **`INF_UNDEFINED`** |
| `E` (`DISCRETE_COUNCIL`) | `4.110289` | `5.929894` | `-0.021850` | `32` | `+24.488192` | `+0.013665` | `0.065350` | `0.130300` | `0.000000` | **`6 / 7`** | `1/7` | **`38,762,858`** (`38.76 s`) |
| `F` (`HYBRID_CONDUCTOR`) | **`4.020788`** | **`5.800772`** | **`-0.111351`** | `64` | **`+223.875584`** | **`+0.124930`** | `0.088366` | `0.158203` | `0.196019` | **`6 / 7`** | `1/7` | **`28,630,263`** (`28.63 s`) |
| `G` (`M8_SEALED_CHALLENGER`) | `RESERVED_FOR_M8_UNTOUCHED` | `RESERVED_FOR_M8_UNTOUCHED` | `NA` | `NA` | `NA` | `NA` | `NA` | `NA` | `NA` | `0` | `NA` | **`INF_UNDEFINED`** (`final_sealed_queries=0`) |

Full-weight MDL transparency note (relative to spine-only background $G_0$ without pre-shared strands): charging full serialized W4 payload bytes (`B`: `95,312 B` = `762,496` bits; `F`: `6 * 18,512 B` = `888,576` bits) gives break-even horizons $N_{\text{breakeven}}(B) \approx 8.05 \times 10^6$ tokens (`0.0947` bpb gain) and $N_{\text{breakeven}}(F) \approx 5.53 \times 10^6$ tokens (`0.1606` bpb gain), confirming that on a `1,792`-token eval slice full-weight `T_ideal(G_0)` is strictly negative for all adapted baselines while library-relative `T_ideal(G_lib)` cleanly separates predictive generalization (`F > B > D > E > A > C`).

### 4.2 Per-Partition Breakdown (`01_dev`..`07_composition`): Honest Monolith `B` vs Hybrid `F` Wins

| Partition | `A` Base CE | `B` Monolith CE | `C` Single CE | `D` Chord CE | `E` Council CE (`ver`) | `F` Hybrid CE (`ver`, $P_{\text{proj}}$) | Honest `B` vs `F` Raw-CE Winner |
|---|---:|---:|---:|---:|---|---|---|
| `01_dev` | `3.154076` | `3.207992` | `3.215169` | `3.019230` | `3.141440` (`PASS`) | **`2.853109`** (`REJECT`, `0.0000`) | **Hybrid `F`** (`-0.354883` nats; `loom_adversary` honestly rejected `F` on `01_dev`!) |
| `02_calibration` | `3.888894` | `4.068058` | `4.077377` | `3.856688` | `3.909066` (`REJECT`) | **`3.877761`** (`PASS`, `0.1950`) | **Hybrid `F`** (`-0.190297` nats) |
| `03_heldout_examples` | `4.007437` | `3.967295` | `4.087499` | `3.936285` | `3.992999` (`PASS`) | **`3.953455`** (`PASS`, `0.3244`) | **Hybrid `F`** (`-0.013840` nats) |
| `04_heldout_families` (unseen) | `5.044860` | **`4.885755`** | `5.047380` | `4.961215` | `4.992501` (`PASS`) | `4.947267` (`PASS`, `0.0000`) | **Monolith `B` WINS** (**`-0.061512` nats** on unseen combinatorics/graph!) |
| `05_adversarial` | `4.768304` | `4.758959` | `4.959948` | `4.719371` | `4.795693` (`PASS`) | **`4.739605`** (`PASS`, `0.2311`) | **Hybrid `F`** (`-0.019354` nats) |
| `06_retention` | `4.644161` | `4.707988` | `4.714239` | `4.572406` | `4.626936` (`PASS`) | **`4.603746`** (`PASS`, `0.4023`) | **Hybrid `F`** (`-0.104242` nats; Monolith `B` degraded `+0.0638` vs base!) |
| `07_composition` | `3.417241` | **`2.869246`** | `3.303458` | `3.213469` | `3.313390` (`PASS`) | `3.170576` (`PASS`, `0.2193`) | **Monolith `B` WINS** (**`-0.301330` nats** on interleaved cross-domain coupling!) |
| `08_final_sealed` | `RESERVED_FOR_M8_UNTOUCHED` | `RESERVED_FOR_M8_UNTOUCHED` | `RESERVED_FOR_M8_UNTOUCHED` | `RESERVED_FOR_M8_UNTOUCHED` | `RESERVED_FOR_M8_UNTOUCHED` | `RESERVED_FOR_M8_UNTOUCHED` | **UNOPENED (`final_sealed_queries = 0`; M8 Baseline G vs F)** |

### 4.3 Independent 4-Way Retention Scorecard (`receipts/M6_RETENTION_4WAY.tsv`, `Pool_3` -> `Pool_5` vs `Monolith B`)

Evaluating core domains `{sci_physics, sci_math, sci_verify}` on `06_retention.tok` before (`Pool_3`) vs after adding `{sci_bio, sci_evidentia}` (`Pool_5`):

| Retention Axis | Pre (`Pool_3`) | Post (`Pool_5`) | Monolith `B` Comparator | Retained Ratio | Gate Floor | Verdict | Key Telemetry |
|---|---|---|---|---:|---:|---|---|
| **1. Artifact Retention** | `1.000000` (`3/3`) | `1.000000` (`3/3`) | `1.000000` (`1/1`) | **`1.000000`** | `1.000000` | `PASS` | 100% Merkle FNV-64 + SHA-256 + `base_h` across core & expanded pools |
| **2. Routing Retention** | `min_cos_m = 0.002740` | `min_cos_m = 0.001268` | `NA` (no router) | **`0.833333`** | `0.700000` | `PASS` | `10/12` Top-1 recall, `11/12` Top-2 recall across 12 Physics+Math+Verify probes |
| **3. Behavioral Retention** | `4.361437` nats (`spweval`) | `4.363341` nats (`spweval`) | `4.707988` nats (`+0.346` worse!) | **`0.999564`** | `0.850000` | `PASS` | `Pool_5` preserves 99.96% of `Pool_3` CE while Monolith `B` degrades above base `A` |
| **4. Compositional Retention** | `4.163458` nats (`chord`) | `4.156535` nats (`chord`) | `4.707988` nats | **`1.000000`** | `0.750000` | `PASS` | Margin `14.7467 -> 14.6331` (vs `B` `12.4797`), `R=0.0528 -> 0.0704` (vs `B` `0.1375`) |

### 4.4 Axis 2: Real Measured Grace CPU Silicon Performance and Equal-Training vs Equal-Inference Budget Trade-Off

| Silicon Metric (Grace AArch64 CPU, `gpu_wakes = 0`) | Measured Value | Notes |
|---|---|---|
| Uncontended Base `A` `W=1` (`256` tok) end-to-end latency | `8,211,490 us` (`8.21 s`) | `31.18 tok/s` cold (incl. 380 MB ckpt load), **`60.79 tok/s` sustained forward pass** (live multi-tenant Grace CPU) |
| Live Kernel Peak RSS (`ollm-loom` `/proc/<pid>/status` `VmHWM`) | `743,048 KiB` (`725.6 MiB`) | `loom_retention` orchestrator Peak RSS: `428 KiB` |
| Cold Strand Load + FNV-64 Merkle (`1` specialist `18.5 KB`) | `P50=199 us / P95=204 us / P99=213 us` | `20` timed cold loads |
| Cold Strand Load + FNV-64 Merkle (Monolith `B` `95.3 KB`) | `P50=1,005 us / P95=1,011 us / P99=1,033 us` | `5.05x` higher cold load latency than 1 specialist |
| Cold Strand Load + FNV-64 Merkle (`6`-strand council `111.1 KB`) | `P50=1,202 us / P95=1,215 us / P99=1,217 us` | Modular load cost comparable to single `f_exp=384` monolith |
| Warm Post-Trunk Switch (Monolith `B` / Single `C`) | `P50=0 us` (`< 1 us` per probe) | In-memory residual accumulation |
| Warm Deterministic Conductor + Q28 Projection (`F`) | `P50=13,161 us / P95=16,178 us / P99=16,864 us` | Full outward-Q28 recertification across 4,096-vocab logits |
| Fresh OS `build/loom_adversary` (`fork`+`execenv`+6-file RO SHA-256) | `21.1 - 70.8 ms` per candidate | `14 / 14` distinct fresh OS child PIDs, `retries = 0`, `ISOLATED_PROCESS_SAME_SPINE` |
| Unforked `evidentia_kernel --verify fixtures/loom_m3_dual.omev` | `2,637 us` (`2.64 ms`) | `36/36` `OMEV01` theorems verified live |
| Equal-Training vs Equal-Inference Summary (`B` vs `F`) | Both `6,144` training tok & `384` sparse features | `B`: zero verification cost (`cad=0, cvr=0`), **`C_verified = INF_UNDEFINED`**; `F`: `397 ms` total verification across 7 partitions (`0.23%` of `F` compute), **`C_verified = 28.63 s / verified`** (`26.1%` cheaper than `E`'s `38.76 s / verified`) |

### 4.5 Axis 3: Compositional Integrity (32-Subset Mobius Interference, Marginal Utility, & Fresh-Process Independence)

- **Linear Hard Control (`|S| >= 2`):** `20 / 20` pairwise and triple subsets on `06_retention` satisfy `|I_logit(S)| = 0.000000 <= 1.0e-6` (`PASS`).
- **Pairwise & Triple Softmax NLL Interference:** Largest pairwise NLL interaction `I_nll(sci_physics, sci_math) = +0.012190` (`I_margin = +0.024660`); largest triple NLL interaction `I_nll(sci_math, sci_verify, sci_evidentia) = -0.000956` (`I_margin = -0.024660`), confirming bounded, smooth composition without catastrophic 3-way collapse.
- **Marginal Utility on `06_retention` (`Pool_3` base `U_nll = -7.041725`):** Adding `sci_bio` (`sid=104`) gives $\Delta_{\text{bio}}(\text{Pool}_3) = +0.057878$ (`Delta_margin = +0.128310`); adding `sci_evidentia` (`sid=105`) gives $\Delta_{\text{evid}}(\text{Pool}_3) = +0.036849$ (`Delta_margin = -0.222830`), with combined `Pool_5 - Pool_3 = +0.095764`.
- **Fresh-Process Adversary Independence:** `14 / 14` distinct OS child PIDs (`678729` through `679500`, every child with `adv_ppid == parent_pid`, `retries = 0`, clean 1-entry env, `0555`/`0444` DAC RO evidence store; labeled `ISOLATED_PROCESS_SAME_SPINE` per M5).

## `OM4D02` M6 Graph Shard (`receipts/m6_om4d_shards.tsv`)

`receipts/m6_om4d_shards.tsv` records `36` validated `OM4D02` rows (`18 NODE`, `8 EDGE`, `10 HYPEREDGE`, `t_causal = 6`, `12` columns, 100% byte-exact reproducible):
- `MEASURED` nodes and edges linking `spine:CPU_15.8M`, `strand:cpu15m_monolith_combined.sp2`, all 6 Science Council strands, `tool:loom_retention`, `tool:evidentia_2b4737d`, `receipt:M6_BASELINES_A_TO_F.tsv`, `receipt:M6_RETENTION_4WAY.tsv`, and `3` `MEASURED` `OMEC01` certs (explicitly including both `cert:m6_hybrid_f_verified_advantage` and `cert:m6_monolith_b_honest_win`).
- `UNTESTED` nodes and edges explicitly recording `part:08_final_sealed`, `baseline:G_m8_reserved`, and `cert:m6_final_sealed_m8_reserve` with `final_sealed_queries=0`.
- `10` order-3 `HYPEREDGE` rows (`he:m6_m7` .. `he:m6_m28`) carrying measured triple Mobius `I_nll` and `ctrl=0.000000` across `{sci_physics, sci_math, sci_verify, sci_bio, sci_evidentia}`.

## Reproducible Verification Command

```sh
cd /home/drakestapleton/workspace/omega-loom
timeout --kill-after=10s 120s bash tests/test_m0.sh && timeout --kill-after=10s 120s bash tests/test_m1.sh && timeout --kill-after=10s 120s bash tests/test_m2.sh && timeout --kill-after=10s 120s bash tests/test_m3.sh && timeout --kill-after=10s 120s bash tests/test_m4.sh && timeout --kill-after=10s 120s bash tests/test_m5.sh && timeout --kill-after=10s 120s bash tests/test_m6.sh
```
