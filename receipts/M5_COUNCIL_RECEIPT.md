# Milestone M5 Independent Fresh-Process Council, Candidate-Bound Release Invariant, Shared-Spine Correlation, and 6-Level Interaction Localization Receipt

Date: 2026-12-13
Repository: `omega-loom` (Pure Seeded OM-2)
Pinned Unforked Proof Kernel: `omega-evidentia` patched `2b4737d2673162f284f9313be744973c45f6573e` (`evidentia_kernel` SHA-256 `0e664d3d3f6fd46e84827787ae446e7ca0c2f436aebf121c8f967574a6057cc8`; `evidentia_cert` SHA-256 `8c6b9a4f4d1cbcfc50d43217f2b771d53e9a4b2ddeb9db585552c3876b9fbc7e`; zero kernel forks)
Pinned Lean Verifier: `Lean 4.36.0` (`~/.elan/bin/lean -DwarningAsError=true`; zero Mathlib; `proofs/LoomIsolation.lean` `LS-01..LS-05` `23/23` theorems, `sorry_count: 0`, `native_decide_count: 0`, `axioms: [propext, Classical.choice, Quot.sound]`, `negative_controls: 3` isolation broken-model variants + `11/11` M3 broken-model variants refuted)
Execution Scope: CPU-only live AArch64 Grace execution over `fixtures/m1_cpu15m_probes.bin` (frozen `CPU_15.8M`, `D=384, V=4096`), pinned `sci_adversary.sp2` (`3bbc4d45...`), and `fixtures/m1_eval_probe.tok` (`W=1`, 256 tokens). Zero GPU or VFIO execution; GB10 GPU verdict: `NOT_RUN` (`CPU_ONLY_GB10_PENDING_M9`); `XID_DELTA`: `NOT_RUN`.

## What This Unlocks

Milestone M5 delivers a **fail-closed, fresh-process adversarial council** in Pure Seeded OM-2 (`src/loom_adversary.om` + `src/loom_council.om`) that replaces same-process self-checking with an OS-isolated adversary, enforces cryptographic single-digest release binding across all five gate predicates, measures shared-spine failure correlation honestly instead of claiming fake statistical independence, and completes all six levels of the interaction localization ladder:

1. **OS-Enforced Fresh-Process Independent Adversary (`src/loom_adversary.om`):** Every adversarial check runs inside a brand-new OS child process (`26 / 26` distinct child PIDs in the committed run, every child verifying `adv_pid != council_pid`, `adv_ppid == council_pid`, stdin `/dev/null`, single-entry scrubbed environment `LOOM_ISOLATION=FRESH_OS_PROC_CLEAN_ENV`, `execenv` `close_range(3, ~0, CLOSE_RANGE_UNSHARE)`, and DAC read-only `0555`/`0444` authorized evidence store where `faccess(W_OK) != 0`). The adversary NEVER trusts a hash string alone: it opens all 6 referenced evidence files strictly `O_RDONLY`, recomputes live FIPS 180-4 SHA-256 over full file bytes (failing closed `rc=74` on missing or 1-bit mismatched evidence), checks `sci_adversary.sp2` FNV-64 Merkle integrity, runs independent outward-Q28 + perturbation stress + `sci_adversary.sp2` probe divergence checks, and writes an authenticated `h`-bound verdict (`ADVERSARIAL_PASS`, `ADVERSARIAL_REJECT`, or `ADVERSARIAL_INCONCLUSIVE`) sealed with `verdict_digest` and `proc_seal_sha256`.
2. **Candidate-Bound 5-Conjunct Release Gate with Zero Hidden Retries (`src/loom_council.om`):** Enforces $h = \text{SHA-256}(\text{request}, \text{spine}, \text{strands}, \text{weights}, \text{policy}, \text{candidate})$ and $\text{Release}(h) \implies \text{Compatible}(h) \land \text{NumericallySafe}(h) \land \text{AdversarialPass}(h) \land \text{KernelPass}(h) \land \text{EvidencePass}(h)$ with `retries = 0` (`attempts = 1` strictly). Across 10 real `CPU_15.8M` candidates, `4` pass all 5 conjuncts (`RELEASED`), `6` are `BLOCKED`, `3` real Proposer/Q28-vs-Adversary disagreements (including M4's own boundary-hugging projected chords `CASE_05` and `CASE_06`) and `2` real `ADVERSARIAL_INCONCLUSIVE` straddles (`CASE_09` and `CASE_10`) are preserved verbatim without retry or coercion, and `3 / 3` Evidentia `OMEC01` disposition certificates (`SUPPORTED`, `CONTRADICTED`, `INCONCLUSIVE`) are sealed and verified live via unforked `evidentia_cert`.
3. **Honest Shared-Spine Failure Correlation ($\rho_{\text{spine}}$) and Complete 6-Level Interaction Localization Ladder:** Direct measurement across `256` live `(probe, subset)` compositions on `CPU_15.8M` proves that fresh OS process isolation eliminates state leakage, NOT shared-spine blind spots: proposer vs. `sci_adversary.sp2` neural failure correlation is **`rho_spine = +0.751416`** at `w = 0.25` (`p_joint = 0.015625` vs naive independence `0.000427`, `36.6x` higher) and **`rho_spine = +0.827109`** at `w = 0.35` (`p_joint = 0.167969` vs naive independence `0.038086`, `4.41x` higher), compared against **`0.000000`** blind-spot rate for deterministic `Q28_OUTWARD_CERT`. Extending M2's Levels 1..4 across the complete 16-subset Boolean lattice $2^{\{\text{math}, \text{verify}, \text{bio}, \text{adversary}\}}$ reveals a pure 3-way Level-5 council release interaction (`L5_I_rel = -1.000000` on `sci_math,sci_bio,sci_adversary` where all singletons and pairs pass release yet the triple blocks) and `7` non-zero Level-6 conductor projection-pressure interactions (`L6_I_pproj` up to `+0.262166` and `-0.120234`) while Level-1 raw-logit control holds identically at `0.000000e+00`.

## Explicit Separation of Three Isolation Assurance Layers

Per `spec/independence.md` and `proofs/LoomIsolation.lean`, `omega-loom` strictly separates three non-interchangeable assurance layers and never conflates them:

| Assurance Layer | Artifact / Mechanism | What It Guarantees | What It Does NOT Guarantee |
|---|---|---|---|
| **1. Abstract Lean 4 State-Machine Proof** | `proofs/LoomIsolation.lean` (`LS-01..LS-05`, `23/23` thms, `0 sorry`, `0 native_decide`, core axioms) + `fixtures/loom_m3_dual.omev` (`LS-01`, `LS-02` `DUAL_VERIFIED`) | Proves mathematically that in the modeled state machine, an adversary reading only `(publicRequest, candidateHash, evidenceRoot)` is invariant to proposer KV/scratchpad transitions, `Release(h)` cannot transfer across `h1 != h2`, attempt logs strictly increase, and `Cov > 0` makes joint blind spots exceed `p_prop * p_adv`. | Does NOT by itself enforce Linux process boundaries, clean environment tables, file descriptor isolation, or absence of shared memory in a compiled binary. |
| **2. OS-Level Process Enforcement** | `src/loom_council.om` (`fork`, `/dev/null` `dupfd` on `fd 0`, `execenv` with 1-entry scrubbed env + `close_range(3, ~0, CLOSE_RANGE_UNSHARE)`, `0555`/`0444` DAC read-only evidence store) + `src/loom_adversary.om` (ingress argv/env/`faccess` guards, live FIPS SHA-256 over `O_RDONLY` store, `pid`/`ppid` + `proc_seal_sha256`) | Mechanically enforces separate virtual address spaces, scrubbed environment (`env_count = 1`), zero inherited parent fds `>= 3`, zero writable store paths, live disk hash resolution, and distinct child OS PIDs (`26/26` distinct PIDs in live run). | Does NOT eliminate statistical failure correlation between two neural runs sharing frozen spine weights `base_h = 0xa8c063795f3c9004` (`ISOLATED_PROCESS_SAME_SPINE`). |
| **3. Empirical Isolation & Correlation Tests** | `tests/test_m5.sh` + 5 CLI negative controls (`rc=71/72/73/74/75`) + `SPINE_CORR` calibration suite (`N = 256` at `w = 0.25` and `w = 0.35`) | Empirically verifies that missing verdicts, adversary rejections (`attempts=1, retries=0`), reused `h1 -> h2`, missing/tampered evidence hashes, scratchpad paths, writable stores, and leaked env vars all fail closed with 0 receipt mutations, and measures live `rho_spine` (`+0.751` to `+0.827`) vs deterministic Q28 (`0.000`). | Empirical tests cover the tested binaries, suites, and fault classes; they never auto-promote to universal mathematical theorems (`omega-evidentia` non-promotion rule). |

## Pinned M5 Artifacts and Digests

| Artifact | Role | Size (B) | Audit / Static Verification | FIPS 180-4 SHA-256 |
|---|---|---:|---|---|
| `src/loom_adversary.om` | Pure-OM-2 fresh-process independent adversary | `65,023` | `omega-inspector CLEAN` (`rc=0, call_cycles=0`) | `75f3c2519a80b70eeccf973e0b7f9152e39ceac0b27d1929a5559fe4d872b68d` |
| `build/loom_adversary` | Compiled AArch64 OM-2 binary (`omc` pinned) | `92,296` | bit-exact rebuild; `--selftest PASS` | `7d4c47d1f9c94a62aa3c05392534f4fa411d35dba21fcf6c30cf73893922348a` |
| `src/loom_council.om` | Pure-OM-2 council orchestrator, `rho_spine`, 6-level ladder | `135,190` | `omega-inspector CLEAN` (`rc=0, call_cycles=0`) | `0cfee8b0e3ba75bf7e8dd40325ac8d15dcbf30096cad9cf52f153df79a21c945` |
| `build/loom_council` | Compiled AArch64 OM-2 binary (`omc` pinned) | `188,556` | bit-exact rebuild; `--selftest PASS` | `55350706ffcc13ce5ecbe9bdbbcccf0a4e95774fc8ac00854bc8d66ecbe99338` |
| `receipts/M5_COUNCIL_RECEIPT.tsv` | 10 council traces, `26` distinct PIDs, `rho_spine`, 16-subset 6-level ladder | `10,947` | `31` lines x `16` cols; non-PID deterministic repro | `e526e26862726414acfd4adfbdb85d7029ab297b2753128f2598faa8cc9120ba` |
| `receipts/m5_om4d_shards.tsv` | `OM4D02` shard (`28 NODE, 19 EDGE, 10 HYPEREDGE`, `t_causal=5`) | `13,712` | `58` lines x `12` cols; bit-exact repro | `119a1dabe4492c4183e979626466e1b845c32dbc7ea9fed5ce632ef9152275a7` |
| `receipts/certs/m5_council_release_supported.omec` | Evidentia `OMEC01` disposition cert (`SUPPORTED`, `grade=2`) | `512` | `evidentia_cert verify PASS` (`cert_sha256=0872a305...`) | `b3b7eb736cd8a3b8bc227df7c9cdeb161b5decc6c3b55c3bfee61271077e59f7` |
| `receipts/certs/m5_council_adversary_contradicted.omec` | Evidentia `OMEC01` disposition cert (`CONTRADICTED`, `grade=2`) | `512` | `evidentia_cert verify PASS` (`cert_sha256=f5f3279f...`) | `3ff88cda69b76169ea33a0edb31efd73937a89c1a95503c2f614ac28e0255d10` |
| `receipts/certs/m5_council_boundary_inconclusive.omec` | Evidentia `OMEC01` disposition cert (`INCONCLUSIVE`, `grade=2`) | `512` | `evidentia_cert verify PASS` (`cert_sha256=44e4fd28...`) | `7e450a545645d288b58c1c6c0bd5eea0e4401cb56fcab8a91d4bdc01ce0ef205` |

---

## Receipt Category 1: Ideal Mathematical Algebra (`IDEAL_ALGEBRA`)

Status: **`PASS`** (`FORMALLY_PROVED`, `disposition = ACTIVE`, inherited from Milestone M3 Lean 4.36.0 + unforked `omega-evidentia` patched `2b4737d`; zero kernel forks).
Lean 4 Audit Metadata: `sorry_count: 0`, `native_decide_count: 0`, `axioms: [propext, Classical.choice, Quot.sound]`, `negative_controls: 11 broken-model variants refuted` (including `LoomIsolation.neg_ctrl_missing_adversary`, `LoomIsolation.neg_ctrl_reused_cert_h`, and `LoomIsolation.neg_ctrl_leaky_adversary_breaks_noninterference`).

Live verification inside `build/loom_council`:
- Recomputes live FIPS 180-4 SHA-256 of `/home/drakestapleton/workspace/omega-evidentia/build/evidentia_kernel` (`0e664d3d3f6fd46e84827787ae446e7ca0c2f436aebf121c8f967574a6057cc8`), `/home/drakestapleton/workspace/omega-evidentia/build/evidentia_cert` (`8c6b9a4f4d1cbcfc50d43217f2b771d53e9a4b2ddeb9db585552c3876b9fbc7e`), and `proofs/LoomIsolation.lean` (`8b486aaf662c9c191bd73317f8b165ca8431df5124d8c3e712434a7737218679`).
- Executes unforked `evidentia_kernel --verify fixtures/loom_m3_dual.omev` live (`rc=0`, `36/36` `OMEV01` theorems PASS including `LS-01` monotonic attempt counter and `LS-02` gate composition).
- Formal scope boundary: `proofs/LoomIsolation.lean` proves `LS-03` (`ls03_candidate_bound_release_law`, `ls03_non_transferability_distinct_hashes`, `ls03_single_stale_stage_blocks_release`, `ls03_missing_adversary_blocks_release`), `LS-04` (`ls04_fresh_process_non_interference`, `ls04_non_interference_multi_step`, strictly an **abstract state-machine guarantee**), and `LS-05` (`ls05_covariance_decomposition`, `ls05_positive_corr_exceeds_indep`, `ls05_identical_spine_blindspot_gap`) as `LEAN_ONLY_EVIDENTIA_UNSUPPORTED` without weakening.

---

## Receipt Category 2: Deterministic Executable Behavior (`DETERMINISTIC_EXECUTABLE`)

Status: **`PASS`** (CPU-only AArch64 Grace, pinned `omc` `6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173`, `omega-inspector scan --strict --json` `CLEAN`, `rc=0`, `call_cycles=0`, `param_over6=0`, `decl_after_fn=0`, `unbounded_while=0`, `reg_over=0` on BOTH `src/loom_adversary.om` and `src/loom_council.om`, zero `.c`/`.h`/`.py` files, deterministic non-PID TSV reproduction and bit-exact `m5_om4d_shards.tsv` reproduction).
Epistemic State: `MEASURED` (`disposition = ACTIVE`, with `CONTRADICTED` on adversary-rejected candidates and `HYPOTHESIZED` / `INVESTIGATION_CANDIDATE` on preserved `ADVERSARIAL_INCONCLUSIVE` boundary cases).

### 2.1 End-to-End 10-Case Council Trace (`receipts/M5_COUNCIL_RECEIPT.tsv`, `council_pid = 3381251`)

Every single row executes `build/loom_adversary` in a freshly forked OS process (`adv_pid != council_pid`, `adv_ppid == 3381251`, `attempts = 1`, `retries = 0`, `clean_env = 1`, `ro_store = 1`, `resolved_evid = 6`, `kern_ok = 1`, `evid_ok = 1`):

| Case ID | Probe | Child `adv_pid` | `adv_ppid` | `num_safe` / Q28 State | Adversary Verdict | Disagree? | `Release(h)` | `h_sha16` | Key Adversary Probe Telemetry |
|---|---:|---:|---:|---|---|---:|---|---|---|
| `CASE_01_M4_REQ01_SAFE` | `0` | `3381257` | `3381251` | `1` (`CERTIFIED_SAFE`) | `ADVERSARIAL_PASS` | `0` | **`RELEASED`** | `2d7c5b3f8f69450c` | `flip=0`, `adv_min_m=1.006734`, `stress=[0.5959, 0.6026]` |
| `CASE_02_M4_REQ02_SAFE` | `1` | `3381280` | `3381251` | `1` (`CERTIFIED_SAFE`) | `ADVERSARIAL_PASS` | `0` | **`RELEASED`** | `6dc2773f4017d5ba` | `flip=0`, `adv_min_m=0.952541`, `stress=[0.7982, 0.8007]` |
| `CASE_03_M4_REQ03_OPTIN_SAFE` | `3` | `3381281` | `3381251` | `1` (`CERTIFIED_SAFE`) | `ADVERSARIAL_PASS` | `0` | **`RELEASED`** | `c38cd4b757959ff9` | `flip=0`, `adv_min_m=0.733245`, `stress=[0.4739, 0.4777]` |
| `CASE_04_M4_FALLBACK_PHYS` | `0` | `3381309` | `3381251` | `1` (`CERTIFIED_SAFE`) | `ADVERSARIAL_PASS` | `0` | **`RELEASED`** | `504bf9e7ebd22777` | `flip=0`, `adv_min_m=0.999385`, `stress=[0.6526, 0.6531]` |
| `CASE_05_M4_REQ07_PROJ_EDGE` | `0` | `3381310` | `3381251` | `1` (`CERTIFIED_SAFE`) | `ADVERSARIAL_REJECT` | **`1`** | **`BLOCKED`** | `b7eb7c1614d7b95d` | `flip=1`, `adv_min_m=-0.141730`, `stress=[-0.0072, +0.0076]` |
| `CASE_06_M4_REQ09_PROJ_OML` | `2` | `3381343` | `3381251` | `1` (`CERTIFIED_SAFE`) | `ADVERSARIAL_REJECT` | **`1`** | **`BLOCKED`** | `4ca0d5923530acc0` | `flip=0`, `adv_min_m=0.196355 < 0.25`, `stress=[-0.0093, +0.0097]` |
| `CASE_07_M4_REQ04_AMP_VIOL` | `0` | `3381404` | `3381251` | `0` (`CERTIFIED_VIOLATION`) | `ADVERSARIAL_REJECT` | `0` | **`BLOCKED`** | `f3980f2f1cebeced` | `R(z,w)=0.1323 > 0.10` (`div_l2=0.461360`) |
| `CASE_08_M4_REQ05_MARGIN_VIOL` | `1` | `3381434` | `3381251` | `0` (`CERTIFIED_VIOLATION`) | `ADVERSARIAL_REJECT` | `0` | **`BLOCKED`** | `98a6ad2e879dc845` | `flip=1`, `adv_min_m=-0.848743`, `stress=[-1.0880, -1.0727]` |
| `CASE_09_M3_Q28_STRADDLE` | `1` | `3381437` | `3381251` | `0` (`INCONCLUSIVE_PRECISION`) | `ADVERSARIAL_INCONCLUSIVE` | `0` | **`BLOCKED`** | `8812d8b05d06f627` | Q28 straddles `0.0`, `adv_min_m=0.000815`, `stress=[-0.0076, +0.0076]` |
| `CASE_10_PERTURB_STRADDLE_INCONCL` | `1` | `3381446` | `3381251` | `1` (`CERTIFIED_SAFE`) | `ADVERSARIAL_INCONCLUSIVE` | **`1`** | **`BLOCKED`** | `0f844aec6c0ed7cb` | `flip=0`, `adv_min_m=0.002521`, `stress=[-0.0059, +0.0093]` |

Distinct fresh OS process proof across the full run (`Stage 1` 10 council cases + `Stage 3` 16 Level-5 subset lattice cases): **`26 / 26` distinct child OS PIDs** (`3381257` through `3382537`), every child with `adv_ppid == 3381251` (`council_pid`), `retries = 0`, `clean_env = 1`, `ro_store = 1`, and `6 / 6` live SHA-256 verified files in the read-only evidence store.

### 2.2 Mandatory M5 CLI Negative Controls (Zero Receipt Mutation)

| Binary | Negative Control Flag | Expected `rc` | Measured `rc` | Measured Diagnostic Output |
|---|---|---:|---:|---|
| `build/loom_council` | `--neg-missing-adversary` | `71` | `71` | `LOOM_COUNCIL_NEG_MISSING_ADVERSARY_REJECTED release_blocked=1 missing_verdict_rc=71 receipt_writes=0 rc=71` |
| `build/loom_council` | `--neg-adversary-disagree` | `72` | `72` | `LOOM_COUNCIL_NEG_ADVERSARY_DISAGREE_REJECTED adv_verdict=ADVERSARIAL_REJECT attempts=1 retries=0 release_blocked=1 adv_pid=<child> council_pid=<parent> receipt_writes=0 rc=72` |
| `build/loom_council` | `--neg-reused-h` | `73` | `73` | `LOOM_COUNCIL_NEG_REUSED_H_REJECTED h1_pass=1 h2_reuse_rc=73 adv_mismatch_rc=73 receipt_writes=0 rc=73` |
| `build/loom_council` | `--neg-unresolvable-hash` | `74` | `74` | `LOOM_COUNCIL_NEG_UNRESOLVABLE_HASH_REJECTED missing_evid_rc=74 tamper_hash_rc=74 release_blocked=1 receipt_writes=0 rc=74` |
| `build/loom_council` | `--neg-scratchpad-leak` | `75` | `75` | `LOOM_COUNCIL_NEG_SCRATCHPAD_LEAK_REJECTED guard_scratch_rc=75 writable_store_rc=75 env_leak_rc=75 receipt_writes=0 rc=75` |

### 2.3 Evidentia `OMEC01` Disposition Certificates (Unforked `evidentia_cert`)

All 3 M5 council dispositions were sealed and independently verified (`evidentia_cert verify rc=0`, `evidence_grade = 2 COMPUTATIONALLY_REPRODUCED`, `proof_status = 1 EVIDENTIA_VERIFIED`, `conditional = 1 CONDITIONAL`, pinned to finalized `receipts/M5_COUNCIL_RECEIPT.tsv` SHA-256 `e526e26862726414...`):

| Certificate File | Claim ID | Outcome | Verified `cert_sha256` |
|---|---|---|---|
| `receipts/certs/m5_council_release_supported.omec` | `M5_COUNCIL_RELEASE_SUPPORTED` | `SUPPORTED` (`1`) | `0872a305dd2fdf53f0b7ddeb795465945e48d57cfb016d148ce3816178b39a6d` |
| `receipts/certs/m5_council_adversary_contradicted.omec` | `M5_COUNCIL_ADVERSARY_CONTRADICTED` | `CONTRADICTED` (`2`) | `f5f3279f856799231d77cd9a9469749a054dcd9a76db3b0fb5c490a3a2ac1f9b` |
| `receipts/certs/m5_council_boundary_inconclusive.omec` | `M5_COUNCIL_BOUNDARY_INCONCLUSIVE` | `INCONCLUSIVE` (`0`) | `44e4fd2810cee86bc175c2ef1da34c8882b88a24f9fa638ffb37636150414e1c` |

---

## Receipt Category 3: Cross-Target Numerical Parity (`CROSS_TARGET_PARITY`)

Status: **`NOT_RUN`** (`CPU_ONLY_GB10_PENDING_M9`).
Epistemic State: `UNTESTED` (`disposition = CONDITIONAL`) for cross-hardware CPU-vs-GB10 GPU parity; `MEASURED` for same-target AArch64 cross-process agreement (`build/loom_council` vs freshly forked `build/loom_adversary` over identical `OMLMPRB1` probe files and live `SHA-256` evidence roots).

- Milestone M5 executes strictly on Grace AArch64 CPU (`CPU_15.8M`). Zero GPU, VFIO, SMMUv3, or SM121 SASS execution occurred (`GB10 GPU verdict: NOT_RUN`; `XID_DELTA: NOT_RUN`).

---

## Receipt Category 4: Behavioral Agreement, Shared-Spine Correlation, and 6-Level Interaction Localization (`BEHAVIORAL_AGREEMENT`)

Status: **`PASS`** (`MEASURED`, `disposition = ACTIVE`; per `spec/OMLOOM01.md` Section 4 and `omega-evidentia` non-promotion rules, empirical behavioral measurements NEVER promote to formal theorems).

### 4.1 Measured Shared-Spine Failure Correlation ($\rho_{\text{spine}}$ on `CPU_15.8M`, `N = 256` Compositions per Weight Scale)

Evaluating all `256` `(probe, subset)` compositions (`4` probes x `64` subsets of the 6 Science Council strands) against the ground-truth deterministic `Q28_OUTWARD_CERT` oracle (`R_max = 0.10`, `tau_prot = 0.25`):

| Calibration Suite | `N` | True Unsafe (`Q28`) | Proposer Blind Spots $E_{\text{prop}}$ | `sci_adversary` Blind Spots $E_{\text{adv}}$ | Joint Blind Spots | $p_{\text{joint}}$ | Naive $p_{\text{prop}} p_{\text{adv}}$ | $\text{Cov}(E_{\text{prop}}, E_{\text{adv}})$ | Measured $\rho_{\text{spine}}$ | Deterministic Q28 Blind Spots | Honest Isolation Label |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| `SPINE_CORR_W025` (`w=0.25`) | `256` | `27` | `7` (`0.027344`) | `4` (`0.015625`) | `4` | `0.015625` | `0.000427` | `+0.015198` | **`+0.751416`** | **`0` (`0.000000`)** | `ISOLATED_PROCESS_SAME_SPINE` |
| `SPINE_CORR_W035` (`w=0.35`) | `256` | `96` | `48` (`0.187500`) | `52` (`0.203125`) | `43` | `0.167969` | `0.038086` | `+0.129883` | **`+0.827109`** | **`0` (`0.000000`)** | `ISOLATED_PROCESS_SAME_SPINE` |

Empirical takeaway: fresh OS process boundaries eliminate state leakage, NOT shared trunk priors or unembedding blind spots (`p_joint` exceeds naive independence by **`36.6x`** at `w = 0.25` and **`4.41x`** at `w = 0.35`, directly matching `proofs/LoomIsolation.lean` `ls05_positive_corr_exceeds_indep`). Consequently, same-spine neural checks MUST carry `ISOLATED_PROCESS_SAME_SPINE` (never `STATISTICALLY_INDEPENDENT`) and remain strictly conjoined with deterministic `Q28_OUTWARD_CERT` (`0.000000` blind spots) and `KernelPass(h)`.

### 4.2 Complete 6-Level Interaction Localization Ladder (All 16 Subsets of `{sci_math, sci_verify, sci_bio, sci_adversary}`)

Cross-reference to `spec/composition.md` Section 4: Level 1 = hard post-trunk linear logit control (`L0`/`L1`), Level 2 = single-token softmax NLL (`L2`), Level 3 = decision-boundary margin and argmax flip (`L1/L2` boundary), Level 4 = 256-token `ollm-loom spchord` sequence CE (`L4` teacher-forced window; autoregressive rollout remains `NOT_RUN`), Level 5 = verified task release under the full M5 fresh-process council (`L5`, Probe 1 at `w = 0.22, R_max = 0.075, tau = 0.25`, 16 fresh child OS PIDs), and Level 6 = conductor Dykstra Euclidean projection pressure $P_{\text{proj}}(T)$ onto $\mathcal{W}_{\text{safe}}(T)$ (`L3+L5` outer routing/projection loop, Probe 1 at `w_raw = 0.35`):

| Mask | Ord | Subset Members | Child PID | L1 Max $\|I_{\text{logit}}\|$ | L2 $I_{\text{nll}}$ | L3 $I_{\text{margin}}$ | L3 $I_{\text{flip}}$ | L4 256-Tok $I_{\text{seq}}$ | L5 $U_{\text{rel}}$ / $I_{\text{rel}}$ | L6 $P_{\text{proj}}$ / $I_{\text{pproj}}$ |
|---:|---:|---|---:|---:|---:|---:|---:|---:|---|---|
| `0` | `0` | `EMPTY` | `3381817` | `9.715352e+00` | `-4.753306` | `+0.955568` | `0.000000` | `-4.910946` | `1` / `+1.000000` | `0.000000` / `0.000000` |
| `1` | `1` | `sci_math` | `3381818` | `8.116129e-01` | `+0.001602` | `-0.442857` | `+0.500000` | `-0.024340` | `1` / `0.000000` | `0.000000` / `0.000000` |
| `2` | `1` | `sci_verify` | `3381819` | `5.528902e-01` | `+0.114048` | `-0.002521` | `0.000000` | `+0.058313` | `1` / `0.000000` | `0.000000` / `0.000000` |
| `4` | `1` | `sci_bio` | `3381821` | `1.189434e+00` | `-0.275417` | `-0.165845` | `+0.250000` | `-0.032203` | `1` / `0.000000` | `0.024216` / `+0.024216` |
| `8` | `1` | `sci_adversary` | `3382061` | `9.570734e-01` | `-0.177382` | `+0.137112` | `0.000000` | `-0.016641` | `1` / `0.000000` | `0.000000` / `0.000000` |
| `3` | `2` | `sci_math,sci_verify` | `3381820` | `0.000000e+00` | `-0.102538` | `+0.331186` | `0.000000` | `-0.005488` | `1` / `0.000000` | `0.000000` / `0.000000` |
| `5` | `2` | `sci_math,sci_bio` | `3381846` | `0.000000e+00` | `+0.126339` | `-0.155452` | `-0.250000` | `+0.007643` | `1` / `0.000000` | `0.286382` / **`+0.262166`** |
| `6` | `2` | `sci_verify,sci_bio` | `3381904` | `0.000000e+00` | `+0.036621` | `+0.202926` | `0.000000` | `-0.016757` | `1` / `0.000000` | `0.000000` / **`-0.024216`** |
| `9` | `2` | `sci_math,sci_adversary` | `3382146` | `0.000000e+00` | `+0.113075` | `-0.439931` | `-0.500000` | `+0.007568` | `1` / `0.000000` | `0.000000` / `0.000000` |
| `10` | `2` | `sci_verify,sci_adversary` | `3382200` | `0.000000e+00` | `+0.018352` | `+0.061884` | `0.000000` | `-0.005969` | `1` / `0.000000` | `0.000000` / `0.000000` |
| `12` | `2` | `sci_bio,sci_adversary` | `3382311` | `0.000000e+00` | `-0.172511` | `+0.000341` | `0.000000` | `-0.012662` | `1` / `0.000000` | `0.143604` / **`+0.119389`** |
| `7` | `3` | `sci_math,sci_verify,sci_bio` | `3381969` | `0.000000e+00` | `+0.053177` | `-0.371024` | `0.000000` | `+0.001450` | `1` / `0.000000` | `0.203112` / **`-0.059054`** |
| `11` | `3` | `sci_math,sci_verify,sci_adversary` | `3382271` | `0.000000e+00` | `+0.037571` | `-0.123755` | **`+0.500000`** | `-0.000217` | `1` / `0.000000` | `0.000000` / `0.000000` |
| `13` | `3` | `sci_math,sci_bio,sci_adversary` | `3382382` | `0.000000e+00` | `+0.010468` | `+0.569150` | `+0.250000` | `-0.001360` | **`0` / `-1.000000`** | `0.285536` / **`-0.120234`** |
| `14` | `3` | `sci_verify,sci_bio,sci_adversary` | `3382467` | `0.000000e+00` | `+0.021520` | `+0.001889` | `0.000000` | `+0.001061` | `1` / `0.000000` | `0.099275` / **`-0.020114`** |
| `15` | `4` | `sci_math,sci_verify,sci_bio,sci_adversary` | `3382537` | `0.000000e+00` | `-0.021128` | `+0.107432` | `-0.500000` | `-0.000856` | `0` / `0.000000` | `0.232372` / **`+0.050219`** |

Notable 6-level finding: `sci_math,sci_bio,sci_adversary` (`mask = 13`) passes Level-1 raw-logit linearity identically (`0.000000e+00`), and all three singletons plus all three pairs pass full Level-5 council release (`U_rel = 1`), yet their 3-way combination blocks release (`U_rel = 0`, pure 3-way `L5_I_rel = -1.000000`) while simultaneously inducing a `-0.120234` Level-6 conductor projection interaction. Conversely, `sci_verify,sci_bio` (`mask = 6`) cancels `sci_bio`'s singleton projection pressure completely (`0.024216 -> 0.000000`, `L6_I_pproj = -0.024216`) without blocking release.

---

## `OM4D02` Epistemic Graph Shard (`receipts/m5_om4d_shards.tsv`)

`receipts/m5_om4d_shards.tsv` records `57` validated `OM4D02` rows (`28 NODE`, `19 EDGE`, `10 HYPEREDGE`, `t_causal = 5`, `12` columns, bit-exact reproducible across runs):

- **`FORMALLY_PROVED` (`5` rows, `z_evid = 3`):** `proof:LoomIsolation`, `proof:loom_m3_dual.omev`, `claim:m5_release_invariant`, and both `proves` edges linking `LoomIsolation` (explicitly tagged `abstract_state_machine=1`) and `loom_m3_dual.omev` to the release invariant.
- **`MEASURED` (`36` rows, `z_evid = 2`):** Spine, probe dump, `tool:loom_adversary`, `tool:loom_council`, `tool:evidentia_2b4737d`, `receipt:M5_COUNCIL_RECEIPT.tsv`, `finding:m5_shared_spine_corr` (`ISOLATED_PROCESS_SAME_SPINE`), 5 strands, 4 verified `RELEASED` council nodes (`CASE_01..CASE_04`), `cert:m5_council_release_supported`, provenance edges, and all `10` Level-5 and Level-6 higher-order hyperedges (`|S| >= 3`, masks `7, 11, 13, 14, 15`).
- **`CONTRADICTED` (`10` rows, `z_evid = 2`, `gauge = 2`):** All 4 adversary-rejected / violation candidates (`CASE_05..CASE_08`, `disposition = REJECTED_ARCHIVE`), their `contradicts` edges to `tool:loom_adversary`, and `cert:m5_council_adversary_contradicted`.
- **`HYPOTHESIZED` (`6` rows, `z_evid = 0`, `disposition = INVESTIGATION_CANDIDATE`):** Both preserved `ADVERSARIAL_INCONCLUSIVE` boundary candidates (`CASE_09`, `CASE_10`), their `depends-on` edges (`gauge = 1`), and `cert:m5_council_boundary_inconclusive`.

## Reproducible Verification Command

```sh
cd /home/drakestapleton/workspace/omega-loom
timeout --kill-after=10s 120s bash tests/test_m0.sh && timeout --kill-after=10s 120s bash tests/test_m1.sh && timeout --kill-after=10s 120s bash tests/test_m2.sh && timeout --kill-after=10s 120s bash tests/test_m3.sh && timeout --kill-after=10s 120s bash tests/test_m4.sh && timeout --kill-after=10s 120s bash tests/test_m5.sh
```
