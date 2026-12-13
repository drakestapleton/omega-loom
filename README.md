# omega-loom

`omega-loom` is a Pure Seeded Omega (OM-2) composition, compatibility, numerical safety certification, and isolated adversarial verification engine for frozen `OLLMCK` transformer spines and Merkle-signed `OLLMSP02` razor strands.

## What This Unlocks

Instead of blindly summing specialist adapters and hoping nothing silently breaks, `omega-loom` turns multi-strand model composition into an auditable, fail-closed engineering discipline:

- **Exact Spine-Bound Compatibility:** Every checkpoint (`OLLMCK01`/`02`/`03`), tokenizer, and `OLLMSP02` strand is decoded and verified directly on disk (`base_h`, `L`, `D`, `f_exp`, `qbits`, Merkle FNV-64, FIPS SHA-256) so cross-spine mismatches and 1-bit tampers fail closed immediately.
- **Exact Post-Trunk Composition Algebra:** Because `OLLMSP02` strands inject after the frozen trunk, composed logits obey exact linear superposition $\ell_w(z) = \ell_0(z) + D(z) w$, enabling exact Hidden/Centered-Logit/Fisher Gram matrices, Mobius higher-order interaction detection ($I_{logit}(S) = 0$ hard control for $|S| \ge 2$), closed-form weight-box safety bounds, and convex safe weight regions with verifiable Farkas infeasibility witnesses.
- **Outward-Rounded Numerical Honesty:** Dual contracts (`F64_CANONICAL` + integer `Q28_OUTWARD_CERT`) classify every safety query into five explicit states (`CERTIFIED_SAFE`, `CERTIFIED_VIOLATION`, `INCONCLUSIVE_PRECISION`, `INCONCLUSIVE_RANGE`, `INVALID_INPUT`), refusing to coerce straddling intervals into fake pass badges.
- **Hard Fresh-Process Adversary Isolation & Release Binding:** Adversaries run in clean OS processes with zero shared KV cache, zero proposer scratchpad, zero hidden retries, explicit shared-spine failure correlation tracking, and single-digest candidate release gating.
- **Honest Formal Proof Boundaries:** All 31 planned obligations audited against unforked `omega-evidentia` (`2b4737d`, live re-validated from `v1.0.0` `f85e148` after `EVID-SOUNDNESS-002`) are mechanized in Lean 4.36.0 (`227/227` theorems with 100% `#print axioms`, `sorry_count: 0`, `native_decide_count: 0`, `axioms: [propext, Classical.choice, Quot.sound]`, `negative_controls: 11 broken-model variants refuted`), strictly separating genuinely dual-checked obligations (`11` `EVIDENTIA_SUPPORTED_DUAL`, `36` theorems `DUAL_VERIFIED`, `--neg-flip-ge-gt rc=81`) from `20` `LEAN_ONLY_EVIDENTIA_UNSUPPORTED` obligations with zero theorem weakening.

## Current Milestone Status

**Status:** Milestones M0, M1, M2, M3, M4, M5, M6, M7, and M8 complete and verified on live CPU hardware (M9+ GB10 GPU cross-target parity remains `NOT_RUN`).

**Effect: 75% (9 of 12)** (M0, M1, M2, M3, M4, M5, M6, M7, and M8 PASS; M9-M11 `NOT_RUN`).

| Track | Scope | Current State |
|---|---|---|
| M0 Repository Bootstrap & `PIN` | Repo layout, Apache-2.0+LLVM `LICENSE`/`NOTICE`, exact toolchain and sibling repo SHA-256s | Verified (`PIN`) |
| M0 Foundational Specifications | 5 normative specs (`spec/*.md`) + `AGENTS.md` passing `receipt-lint-cli.js` | Verified (`spec/`) |
| M0 `omega-evidentia v1.0.0` Audit | Live kernel `--selftest` + honest 31-obligation audit across 5 proof modules | Verified (`receipts/M0_EVIDENTIA_AUDIT.tsv`) |
| M0 Pure-OM-2 Binary Inventory & Gate | `src/loom_inventory.om`, compatibility matrix, `OM4D02` shard, negative controls `rc=60/61/62`, `tests/test_m0.sh` | Verified (`PASS`, `receipts/M0_INVENTORY_RECEIPT.md`) |
| M1 `OMLOOM01` Manifest & Dual Composition Core | `src/loom_manifest.om`, `src/loom_core.om` (`F64_CANONICAL` + `Q28_OUTWARD_CERT`), 8 unified `CPU_15.8M` strands, 0-bit parity vs `omega-helix/build/ollm-loom` (`131,072/131,072`, 4/4 `spchord` probes), 100% Q28 vocab enclosure (`4096/4096`), 8 negative controls (`rc=71/71/72/62/67/66/67/61`), `tests/test_m1.sh` | Verified (`PASS`, `receipts/M1_COMPOSITION_RECEIPT.md`; GB10 parity `CPU_ONLY_GB10_PENDING_M9`) |
| M2 Strand Geometry & Higher-Order Mobius Interference | `src/loom_geometry.om` (`G^H`, `G^C` Path A vs Path B `7.28e-12` / `10.98x` speedup, `G^F` vs KL `1.28e-4`, `15/15` PD), `src/loom_interference.om` (`64`-subset Mobius, `933,888` raw-logit checks `RAW_LOGIT_MOBIUS_ZERO_PASS`, Level 2-4 interactions + `20` triple hyperedges in `OM4D02`), 3 negative controls (`rc=64/65/68`), `tests/test_m2.sh` | Verified (`PASS`, `receipts/M2_GEOMETRY_INTERFERENCE_RECEIPT.md`; GB10 parity `CPU_ONLY_GB10_PENDING_M9`) |
| M3 Decision-Boundary Certificates, Farkas Witnesses & 5 Dual-Verified Proof Modules | `src/loom_witness.om` (`u_max8_all=0.181645174`, `0/20,992` safe-box flips, `Q16/Q28->Q44` retry, all 5 states, 3 equal-standing outcomes + Q28 Farkas witness `y^T b_lo=+0.4008 > 0`, 36-pair witnesses, 5 CLI neg controls `rc=71/72/66/73/74`), 3 sealed Evidentia `OMEC01` outcome certs (`SUPPORTED`/`CONTRADICTED`/`INCONCLUSIVE`, `--neg-emp-to-thm rc=73`), 6 Lean 4.36.0 files (`227/227` `#print axioms`, `0 sorry`, `0 native_decide`, `11` dual `36` thms `DUAL_VERIFIED` `--neg-flip-ge-gt rc=81` + `20` Lean-only, `11/11` broken variants refuted), `tests/test_m3.sh` | Verified (`PASS`, `receipts/M3_DECISION_CERTIFICATES_RECEIPT.md`; GB10 parity `CPU_ONLY_GB10_PENDING_M9`) |
| M4 Deterministic Conductor, Convex Safe Region & Logged Projection | `src/loom_conductor.om` (Tier-0 non-softmax router `router_sha256=e8a0a8ee...`, 5 pinned policies, all 5 live execution paths across 12 `CPU_15.8M` requests: `3` `EXEC_REQUESTED`, `3` `FAIL_CLOSED_REJECT->FALLBACK`, `3` `LOGGED_PROJECTION->RECERT_PASS->EXEC_PROJECTED` via Dykstra + exact 8x8 ellipsoid projection `mean_p_proj=0.4694 / max_p_proj=0.6826`, `1` `P_max`-ceiling fallback, `1` `EMPTY_SAFE_REGION->Q28_FARKAS->FALLBACK`, `1` `NO_ELIGIBLE_FALLBACK->RECORDED_ABSTENTION`, `0` protected flips), `fixtures/m4_projected_chord.oml` verified by `loom_manifest` + `loom_core` (`4/4` probes `4096/4096` Q28 enclosure), 4 CLI negative controls (`rc=71/72/73/74`), `OM4D02` shard, `tests/test_m4.sh` | Verified (`PASS`, `receipts/M4_CONDUCTOR_RECEIPT.md`; GB10 parity `CPU_ONLY_GB10_PENDING_M9`) |
| M5 Independent Fresh-Process Council, Candidate-Bound `Release(h)` & 6-Level Localization | `src/loom_adversary.om` + `src/loom_council.om` (`26/26` distinct fresh OS child PIDs via `fork`+`/dev/null`+`execenv` clean env + `0555`/`0444` RO evidence store live SHA-256, `retries=0`, 10 real `CPU_15.8M` council cases: `4` `RELEASED`, `6` `BLOCKED`, `3` preserved disagreements, `2` preserved `ADVERSARIAL_INCONCLUSIVE`, unforked Evidentia `2b4737d` kernel + `3/3` sealed `OMEC01` disposition certs, shared-spine `rho_spine=+0.7514` at `w=0.25` / `+0.8271` at `w=0.35` vs `0.0000` Q28 blind spots `ISOLATED_PROCESS_SAME_SPINE`, complete 16-subset 6-level ladder with pure 3-way Level-5 `L5_I_rel=-1.0` & `7` Level-6 projection interactions), 5 CLI negative controls (`rc=71/72/73/74/75`), `OM4D02` shard, `tests/test_m5.sh` | Verified (`PASS`, `receipts/M5_COUNCIL_RECEIPT.md`; GB10 parity `CPU_ONLY_GB10_PENDING_M9`) |
| M6 Frozen A-G Protocol, CPU Baselines A-F, 4-Way Retention & `C_verified` | Preregistered 8-partition disjoint BPE suite (`benchmarks/M6_PROTOCOL_A_TO_G.md`, `08_final_sealed.tok` SHA-256 committed untouched for M8, `final_sealed_queries=0`), equal-training-budget `monolith_combined.sp2` (`sid=199, f_exp=384, 6144 tok`, tamper `rc=61`), Pure-OM-2 `src/loom_retention.om` (`omega-inspector CLEAN`, `call_cycles=0`) running live Baselines `A..F` (`1,792` tok across `01..07`, `F` best mean CE `4.020788` / `T_ideal=+223.88` winning `5/7` partitions while honestly preserving Monolith `B` wins on `04_heldout_families` `-0.0615` and `07_composition` `-0.3013`, `N_verified=6/7`, `C_verified=28.63 s` for `F` vs `38.76 s` for `E` vs `INF_UNDEFINED` for `A..D`, `14/14` distinct fresh OS child PIDs, `gpu_wakes=0`), 4 independent retention axes (`Artifact=1.000`, `Routing=0.833 [10/12]`, `Behavioral=0.9996`, `Compositional=1.000`, `20/20` Mobius `I_logit=0.000000`), `4/4` sealed Evidentia `OMEC01` certs (incl. `m6_monolith_b_honest_win.omec` & `m6_final_sealed_m8_reserve.omec`), 3 CLI neg controls (`rc=71/72/73`), `OM4D02` shard, `tests/test_m6.sh` | Verified (`PASS`, `receipts/M6_CPU_CAMPAIGN_RECEIPT.md`; GB10 parity `CPU_ONLY_GB10_PENDING_M9`) |
| M7 Unified `OM4D02` Strand Observatory | `src/loom_observatory.om` (`omega-inspector CLEAN`, `call_cycles=0`), unified causally ordered `OM4D02` shard `receipts/loom_m7_unified_shards.tsv` & CRC-32C binary slab `fixtures/loom_m7_observatory.om4d2` sealed via `omega-mind4d` (`445f6d1a...`; `170` nodes, `245` edges incl. `33` Hidden/Centered-Logit/Fisher 3-geometry edges, `53` explicit `\|S\| >= 3` hyperedges, all `6/6` epistemic states orthogonal to claim disposition, `1,475` nonzero $\mathbb{Z}_4$ holonomy loops strictly tagged `INVESTIGATION_CANDIDATE` separated from `52` `contradicts` edges, `dag_acyclic=1`), `--trace-chain` 5-stage proof (`2` chains x `6` hops), `3` CLI neg controls (`rc=71/72/73`) + 1-bit tamper (`rc=65`) + `OM4D01` backward compat, live HTTP `200` on `:18147`, `tests/test_m7.sh` | Verified (`PASS`, `receipts/M7_OBSERVATORY_RECEIPT.md`; GB10 parity `CPU_ONLY_GB10_PENDING_M9`) |
| M8 Learned Conductor Baseline G vs Sealed Baseline F (`selection_count=1`) | `src/loom_learned_conductor.om` (`omega-inspector CLEAN`, `call_cycles=0`), immutable `fixtures/m8_learned_router.omr` (`router_sha256=6035c797...`, trained strictly on `01_dev + 02_calibration`, `sealed_train_accessed=0`, `j: -0.3474 -> +0.2049`), single-shot sealed A-G evaluation (`08_final_sealed.tok`, `768` tok, `0` retunes): honest **`CONTRADICTED`** (`G=4.8732` vs `F=4.7869` vs `B=4.7258`, 95% CI `[-0.2533, -0.0416]`, sealed `OMEC01` cert `42edbaf0...`), while `G` eliminated projection pressure (`P_proj: 0.2464 -> 0.0000`, raw `W_safe` rej `100% -> 0%`), `19/19` distinct fresh OS child PIDs, `gpu_wakes=0`, `4`-way retention (`Routing 12/12`, `|I_logit|=0.000000`), `3` CLI neg controls (`rc=71/72/73`), `OM4D02` shard, `tests/test_m8.sh` | Verified (`PASS`, `receipts/M8_LEARNED_CONDUCTOR_RECEIPT.md`; GB10 parity `CPU_ONLY_GB10_PENDING_M9`) |
| M9+ GPU Acceleration / Parity | 48-SM GB10 cross-target parity (deferred until CPU M0-M8 closes) | `NOT_RUN` |

## Architecture & Normative Specifications

| File | Contract Locked |
|---|---|
| `spec/OMLOOM01.md` | Immutable 10-field composition manifest, canonical `(sid, strand_sha256)` sorting, dual numerical contracts (`F64_CANONICAL` + `Q28_OUTWARD_CERT`), 4 receipt categories, 5 certificate states. |
| `spec/composition.md` | Post-trunk residual algebra, Hidden/Centered-Logit/Fisher Gram matrices, Mobius higher-order interactions (`I_logit(S) = 0` control), 6-level localization ladder, closed-form weight-box bound, convex $\mathcal{W}_{safe}$ (polyhedron + amplitude cone), `FAIL_CLOSED_REJECT` default, opt-in `LOGGED_PROJECTION` + $P_{proj}$, Farkas infeasibility witness. |
| `spec/compatibility.md` | 11-dimension spine-binding rules, physical vs looped-effective parameter reporting, portable logical capability tree (`capability.spec` -> `cpu/` + `gb10/`), 4-way retention metrics, rejected-strand experimental archive. |
| `spec/independence.md` | 8 hard fresh-process adversary isolation invariants, separate shared-spine failure correlation $\rho_{spine}$, canonical candidate-bound release digest $h$ and 5-conjunct release gate law. |
| `spec/epistemic-contract.md` | `OM4D02`-compatible shard schema, 6 epistemic states orthogonal to claim disposition, $\mathbb{Z}_4$ holonomy cycles as `INVESTIGATION_CANDIDATE`, hyperedges for $|S| \ge 3$, and 11 mandatory broken-variant negative controls. |
| `receipts/M0_EVIDENTIA_AUDIT.tsv` | Independent capability audit of unforked `omega-evidentia` (`v1.0.0` `f85e148`, re-validated on patched `2b4737d`) across all 31 planned obligations in `LoomComposition`, `LoomIdentity`, `LoomIsolation`, `LoomInterference`, and `LoomWitness` (`11` `EVIDENTIA_SUPPORTED_DUAL`, `20` `LEAN_ONLY_EVIDENTIA_UNSUPPORTED`). |
| `PIN` | Exact SHA-256 digests and git commits of `omc`, `omega-inspector`, `lean`, `omega-evidentia`, `omega-helix`, `omega-mind4d`, and `omega-droids`. |
| `AGENTS.md` | Strict Pure Seeded OM-2 rules, CPU-first M0-M8 discipline, zero kernel forks, hardware safety boundaries. |

## Repository Layout

```text
omega-loom/
  AGENTS.md           # Engineering, safety, and Pure-OM-2 discipline
  LICENSE             # Apache-2.0 WITH LLVM-exception
  NOTICE              # Copyright and reserved trademark notice
  PIN                 # Pinned compiler, verifier, and sibling repo hashes
  README.md           # Project overview and milestone status
  benchmarks/         # Pinned CPU composition and retention benchmarks (M1+)
  fixtures/           # Deterministic test manifests and negative-control fixtures
  proofs/             # Lean 4.36.0 modules and dual-checked .espec specs (M3+)
  receipts/           # Machine-readable TSV/Markdown receipts, OMEC01 certs, OM4D02 shards
  spec/               # Five normative architectural specifications
  src/                # Pure Seeded OM-2 (.om) sources
  tests/              # Milestone gate scripts (M0+)
```

## Licensing

Licensed under `Apache-2.0 WITH LLVM-exception`. See `LICENSE` and `NOTICE` for full terms and reserved marks.
