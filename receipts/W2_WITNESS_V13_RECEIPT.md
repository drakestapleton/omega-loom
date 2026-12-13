# Milestone W2 OM-3 4-Channel Witness v1.3 and 8-Bit ObserverMask Receipt

Date: 2026-12-13
Repository: `omega-loom` (`Pure Seeded OM-2`)
Pinned Compiler: `~/omega-mv/seed/out/omc` (`6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173`)
Pinned Static Inspector: `~/.local/bin/omega-inspector` (`2b996a2f142ce66b74a3db24dfce50fe9047c922f028a19dae220ad8c14bf655`)
Normative Wire Spec: `omega-mv/spec/OMWN01_WITNESS.md` (`897f0adc1e998dd816d9a5c202a017e95575952ee49742bcfa58baa79621cb5e`)
Execution Scope: `CPU_ONLY` (live AArch64 Grace CPU execution of `build/loom_witness_v13`). GPU verdict: `NOT_RUN` (`CPU_ONLY`, zero GPU or VFIO touch, `gpu_wakes=0`, `XID_DELTA=0`).

## What This Unlocks

Milestone W2 upgrades Omega Loom from W1's 3-channel Witness arithmetic to the unified OM-3 v1.3 4-channel Witness format (`OMWN01`/`OMWD01`) without breaking a single W1 or M0..M12 invariant:

1. **Byte-Exact Cross-Repo Wire Parity (`OMWN01` / `OMWD01`):** `build/loom_witness_v13` and `omega-mv`'s `witness` binary emit the exact same 144-byte canonical `OMWN01` + embedded 48-byte `OMWD01` record (`SHA-256 5b937cd5421fe2824d0c00526f64a6028646ddb05bb0da647514ec37c0cb9be1`, FNV-1a 64-bit `0xf4f8dbc2edde2c28` = `17652100369739557928`), verify each other cleanly (`rc=0`), and reject any 1-bit tamper with `rc=61`.
2. **8-Bit `ObserverMask` Prevents Silent Sign Conflation:** Observing `OBS_REJECTION` (`0x10`), `OBS_UNCERTAINTY` (`0x20`), and `OBS_BOUNDS` (`0x80`) strictly separates `A=(1,0,2,0)` (sign-certain `[+1,+1]`) from `B=(1,0,0,2)` (sign-uncertain `[-1,+3]`), refusing v1.2 mask conflation with `rc=76` while keeping overflow checks strictly non-bypassable.
3. **Coordinate-Basis vs Causal Cancellation Separation (`Cell`):** `Cell=(W_causal, Gamma_gauge, H_morphism)` separates coordinate-basis cancellation across `HIDDEN_BASIS` (`Tension_coord=2`), `CENTERED_LOGIT` (`Tension_coord=0`), and `FISHER_BASIS` (`Tension_coord=1`) from the gauge-invariant interventional causal witness `W_causal=(7,3,2,0)` (`Tension_causal=3`).
4. **Versioned Adapter Compatibility (`ADAPTER_LOOM_V1`) + Lean 4 Proofs:** Preserves W1's overflow exit code (`rc=66`) alongside OM-3 canonical codes (`76` observer, `77` RNS bound, `78` illegal interval reassociation, `61` wire tamper), backed by `22` standalone Lean 4.36.0 theorems (`6` `neg_ctrl_*` broken-model negative controls, `0 sorry`, `0 native_decide`).

## Pinned W2 Artifacts and Digests

| Artifact | Role | Size (bytes) | Verification | FIPS 180-4 SHA-256 |
|---|---|---:|---|---|
| `src/loom_witness_v13.om` | Pure-OM-2 W2 Witness v1.3, ObserverMask, Cell, and OMWN01 engine | `36,272` | `omega-inspector CLEAN` (`rc=0, call_cycles=0, reg_over=0`) | `862902fb36477ae2c8cbadeb4d5ccdcfade4847f7c5cd629c658a4586adc80d3` |
| `build/loom_witness_v13` | Compiled AArch64 OM-2 binary (`omc` pinned, untracked in `build/`) | `32,032` | bit-exact rebuild; `--selftest PASS` | `db8dc7eb0bf8ef73d5448b7f9040f972b93d5e6221c6a57ed2e82e1a681a5cf9` |
| `proofs/LoomWitnessV13.lean` | Standalone Lean 4.36.0 formal proofs (`22` theorems, `6` `neg_ctrl_*`) | `16,263` | `lean -DwarningAsError=true` PASS (`0 sorry`, `0 native_decide`) | `687c603987ac34ebc5821462ed08d5fc475dc48fd74f1f188e52fd5dd9a91faa` |
| `receipts/w2_om4d_shards.tsv` | `OM4D02`-compatible shard (`7 NODE, 6 EDGE`, `t_causal=12`) | `2,498` | `om4d init2` + `ingest2` + `verify OK` (`nodes=7 edges=6`) | `314b961f70efc4e219f9a9ab9604fd9950dc99a1486b90874435cf44a9b1bfbc` |
| `tests/test_w2.sh` | Executable 10-point W2 verification gate | `8,598` | `bash tests/test_w2.sh` PASS (`10/10`) | `2c5d0a64fa5f5c309fdd64c4bccfd27c0b1b3f4690965effcddcdea6967aa8f8` |

---

## Receipt Category 1: Executable Verification & Cross-Repo Parity (`DETERMINISTIC_EXECUTABLE`)

Status: **`PASS`** (`CPU_ONLY`, pinned `omc`, `omega-inspector scan --strict --json src/loom_witness_v13.om`: `inspector_status=CLEAN`, `rc=0`, `call_cycles=0`, `param_over6=0`, `decl_after_fn=0`, `unbounded_while=0`, `reg_over=0`, `nested_new=0`).

| Check / CLI Mode | Expected `rc` | Measured `rc` | Observed Output / Detail | Status |
|---|---:|---:|---|---|
| `--selftest` | `0` | `0` | `SELFTEST_PASS w4_compat=1 observer_sep=1 adapter_loom=66/76/77/78/61 cell_gauge=3/3 interval_assoc_rep=0 omwn_96=1 omwn_144=1 tamper_rc=61` | `PASS` |
| `--emit-omwn` / `--verify-omwn` | `0` | `0` | 144-byte canonical `OMWN01` + 48-byte `OMWD01`, `fnv64=17652100369739557928`, byte-identical to `omega-mv` `witness` (`SHA-256 5b937cd5...`) | `PASS` |
| `--neg-overflow` | `66` | `66` | `ADAPTER_LOOM_V1` packed 32-bit overflow guard (`P=512 > 511`, `trap_free=1`, 0 mutations) | `PASS` |
| `--neg-observer` | `76` | `76` | Rejects v1.2 mask (`0x0f`) sign conflation of `A=(1,0,2,0)` vs `B=(1,0,0,2)` (0 mutations) | `PASS` |
| `--neg-rns-bound` | `77` | `77` | Rejects `2^62 * 2^62 = 2^124 >= M_17` pre-op magnitude bound (0 mutations) | `PASS` |
| `--neg-interval-assoc` | `78` | `78` | Refuses reassociation on `WITNESS_INTERVAL` (`ASSOC_REP=0`, witness `[4,6] != [5,5]`, 0 mutations) | `PASS` |
| `--neg-tamper-omwn` | `61` | `61` | Rejects 1-bit flip at byte `20` of 144-byte `OMWN01` wire record (0 mutations) | `PASS` |
| `om4d init2` + `ingest2` + `verify` | `0` | `0` | `VERIFY OK nodes=7 edges=6 hyperedges=0 version=2` on `receipts/w2_om4d_shards.tsv` | `PASS` |

---

## Receipt Category 2: Lean 4 Formal Verification (`FORMAL_PROOF`)

Status: **`PASS`** (`lean --version`: Lean 4.36.0; command: `timeout --kill-after=10s 120s lean -DwarningAsError=true proofs/LoomWitnessV13.lean`).
Audit metrics:
- `sorry_count: 0`
- `native_decide_count: 0`
- `axioms: [propext, Quot.sound]` (`#print axioms` verified on all `22/22` theorems; `5` theorems axiom-free `[]`, `0` `Classical.choice`, `0` custom axioms)
- `theorem_count: 22` (`16` positive soundness theorems + `6` broken-model negative controls)
- `broken_model_controls` (`6/6` refuted):
  - `neg_ctrl_w4_total_drop_rtrunc`: broken 3-channel accounting dropping `rtrunc` violates 4-channel total conservation
  - `neg_ctrl_observer_sign_conflation`: v1.2 mask `0x0f` conflates `A=(1,0,2,0)` and `B=(1,0,0,2)` despite opposite sign certifiability
  - `neg_ctrl_interval_assoc_refuted`: outward-rounded interval multiplication is non-associative (`[4,6] != [5,5]`)
  - `neg_ctrl_adapter_loom_cortex_collision`: broken adapter colliding Loom overflow (`66`) and observer onto `66` violates injectivity
  - `neg_ctrl_gauge_cancellation_conflation`: equating coordinate-basis tension with causal tension fails across Hidden vs Centered-Logit gauge frames
  - `neg_ctrl_overflow_mask_bypass`: mask-gated overflow check allows silent 32-bit wrap when `obsBounds = false`

---

## Receipt Category 3: GPU Silicon Scope (`CROSS_TARGET_PARITY`)

GPU verdict: `NOT_RUN` (`CPU_ONLY`; zero GB10 GPU or VFIO execution; `gpu_wakes=0`; `XID_DELTA=0`).
Epistemic State: `UNTESTED` for GB10 GPU execution; `MEASURED` for AArch64 Grace CPU deterministic rebuild, `OMWN01` cross-repo parity with `omega-mv`, and `OM4D02` ingestion; `FORMALLY_PROVED` for `proofs/LoomWitnessV13.lean`.
