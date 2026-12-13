# Milestone A4 Receipt: Multidimensional Composition Landscapes (`OMLS01` and `OMAR01` `ALLOY`)

Date: 2026-12-13
Repository: `omega-loom` (Pure Seeded OM-2, zero C/Python/Node/Lean compute)
Pinned Toolchain: `omc` (`6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173`), `omega-inspector` (`2b996a2f142ce66b74a3db24dfce50fe9047c922f028a19dae220ad8c14bf655`)
Static Verification: `omega-inspector scan --strict --json src/loom_landscape.om` -> `static_status=CLEAN`, `rc=0`, `functions=82`, `edges=155`, `max_regs=41`, `reg_over=0`, `param_over6=0`, `decl_after_fn=0`, `unbounded_while=0`, `nested_new=0`, `eager_bounds=0`, `call_cycles=0`, `err16_syntax=0`
Execution Scope:
- `GB10_156M` (`P_phys=155,476,992`, `D=1024`, `L=12`, `V=4096`) 75-point composition landscape: **`CPU_ONLY`** (live AArch64 Grace CPU execution of frozen `sft_best.ck` hidden states + real `gb156m/*.sp2` strands, `wall_ms=5259`).
- `CPU_15.8M` (`P_phys=15,833,472`, `D=384`, `L=8`, `V=4096`) 75-point composition landscape: **`CPU_ONLY`** (live AArch64 Grace CPU execution of frozen `omega-llm-15.8m-om2.ck` hidden states + real `cpu15m/*.sp2` strands, `wall_ms=2051`, 2-run bit-exact `.omls` parity).
- GB10 GPU verdict: `NOT_RUN` (`BLOCKED_HARDWARE` / `BLOCKED_EXTERNAL_VFIO_RING`; `gb10-vfio-guard --status` returned `BLOCKED reason=pre_tv_nonzero rc=77` during `BOARD.md` `CLAIM`/`RELEASE`; resident VFIO holder PID `198589` untouched; `PID_PRE=198589`; `PID_POST=198589`; `NVIDIA_MODS=0`; `DMESG_BASE=3251`; `XID0=0`; `XID1=0`; `XID_DELTA=0`; `gpu_wakes=0`; port `18091` `0/0`).

## What This Unlocks

Milestone A4 replaces single-point neural weaving measurements with a full, machine-verifiable **multidimensional composition phase map** `Q(w_1..w_n, order | x)` stored in the binary **`OMLS01`** surface format (ready for A10 Mind4D / Omega Studio visualization) and bound to canonical 128-byte **`OMAR01`** (`opcode=7` `ALLOY`) recipe capsules:

1. **Scale-Dependent Cooperative Islands vs. Tradeoff Seas:** Sweeping 75 distinct composition coordinates (weight tuples across `{0.00, 0.125, 0.25, 0.375, 0.50}`, 4-strand council blends at `{0.125, 0.25, 0.375}`, all 3 weaving orders `T_par`, `T_AB`, `T_BA`, and 6 adversarial boundary probes) reveals that at `GB10_156M`, strict 4/4 `COOPERATIVE` compositions form a razor-sharp localized island (**3/75** points, all at `(w_phys=0.25, w_verify=0.125)` across `T_par`/`T_AB`/`T_BA`, best `T_par` `delta_verify=-0.050813`, `worst_prot_delta_ce=-0.001251`), while stepping `0.125` in either weight crosses immediately into `MIXED_TRADEOFF` (**50/75**) and heavier 4-strand or adversarial blends cross into `INTERFERENCE` (**21/75**, up to `+0.649357` nats). At `CPU_15.8M`, the cooperative basin is 4x wider (**12/75** `COOPERATIVE`, **48/75** `MIXED_TRADEOFF`, **14/75** `INTERFERENCE`), led by the 3-strand alloy `(w_phys=0.25, w_verify=0.125, w_bio=0.25)` (`delta_all4=-0.123310`, `worst_prot_delta_ce=-0.086076`).
2. **All 8 Composition Dimensions Measured Without Aggregate Masking:** Every point records target CE and delta, strict individual 4-domain retention (`indiv_pass_4`, `worst_prot_delta_ce`, plus all 4 individual domain deltas), 4-channel Witness decomposition (`wit_pos`, `wit_neg`, `wit_cancel`, `wit_trunc`), per-probe CE dispersion (`ce_spread`), numerical stability (`nan_inf_count=0`, `max_abs_act`), deterministic compute cost (`strand_evals`, `cost_units`), exact order sensitivity (`k_l2_norm`, `ce_order_gap_abs`), and honest phase classification (`BASELINE`, `COOPERATIVE`, `MIXED_TRADEOFF`, `INTERFERENCE`).
3. **Fail-Closed Binary `OMLS01` and Cross-Repo `OMAR01` (`op=7` `ALLOY`) Integrity:** Both `gb156m_landscape.omls` and `cpu15m_landscape.omls` (`15,664` bytes each: 64-byte header + 75 x 208-byte records) verify via `--verify-omls` (`rc=0`), reject 1-byte tampering fail-closed (`rc=73`), and reject forged `COOPERATIVE` phase labels even after checksum re-signing (`--neg-fake-coop`, `rc=75`). Both 128-byte `OMAR01` (`opcode=7` `ALLOY`) capsules pass cross-repo `omega-mv` `artisan_spec_check --verify-omar` (`OMAR01_VERIFY_OK bytes=128 op=7 obs=255 wit=63 ret=15`), and 1-byte tampering is refused (`rc=73`).

---

## Binary `OMLS01` Surface Format Specification

- **Header (64 bytes, little-endian):**
  - `0..7`: Magic `OMLS01\0\0` (8 bytes)
  - `8..11`: `version` = `1` (`u32`)
  - `12..15`: `scale_id` (`1=cpu15m`, `2=gb156m`, `u32`)
  - `16..19`: `record_count` = `75` (`u32`)
  - `20..23`: `record_stride` = `208` (`u32`)
  - `24..35`: `cooperative_count`, `mixed_count`, `interference_count` (`3 x u32`)
  - `36..39`: `scope_flags` = `15` (`CPU_ONLY | GPU_NOT_RUN_BLOCKED_VFIO | REAL_SP2 | REAL_CK_WTE`, `u32`)
  - `40..55`: `reserved` (16 zero bytes, enforced zero by `--verify-omls`)
  - `56..63`: `payload_fnv64` (FNV-1a 64-bit checksum over `header[0..55] || payload[64..end]`)
- **Fixed-Stride Record (208 bytes):**
  - Metadata & 5-strand weight vector (`0..55`): `point_id`, `family_id`, `order_id`, `target_dom` (`4 x u32`), `(w_phys, w_math, w_verify, w_bio, w_adv)` (`5 x f64`).
  - Dim 1 (`56..71`): `ce_target`, `delta_ce_target` (`2 x f64`).
  - Dim 2 (`72..87`): `indiv_pass_4`, `indiv_probes_pass` (`2 x u32`), `worst_prot_delta_ce` (`f64`).
  - Dim 3 (`88..119`): `wit_pos`, `wit_neg`, `wit_cancel`, `wit_trunc` (`4 x f64`).
  - Dim 4 (`120..127`): `ce_spread` (`f64`).
  - Dim 5 (`128..143`): `nan_inf_count`, `phase_code` (`2 x u32`), `max_abs_act` (`f64`).
  - Dim 6 (`144..151`): `strand_evals`, `cost_units` (`2 x u32`).
  - Dim 7 (`152..167`): `k_l2_norm`, `ce_order_gap_abs` (`2 x f64`).
  - Dim 8 (`168..207`): `scope_flags`, `active_strands` (`2 x u32`), `(delta_phys, delta_math, delta_verify, delta_bio)` (`4 x f64`).

---

## Results Summary 1: `GB10_156M` (`155.5M`, `D=1024`, `L=12`, `CPU_ONLY` Execution)

Source: `docs/evidence/artisan-a4/gb156m_landscape.omls` (`15,664` bytes, `fnv64=0x3a996ac80161e446`, SHA-256 `f43cfd57b5992e3195507b94469195416b9e4cd5428733a21f5ecb5b19b95fa7`), `gb156m_landscape.tsv`, `gb156m_best_alloy.omar` (`128` bytes, `fnv64=0xe4d931aa604fec7f`, `wall_ms=5259`).

### Family Phase Distribution (`GB10_156M`, 75 points: 1 baseline, 3 coop, 50 mixed, 21 interference)

| Family | Points | `COOP` | `MIXED` | `INTERF` | Min `delta_target` | Max `delta_target` | Max `k_l2_norm` | Max `ce_order_gap` | Max `wit_cancel` |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `baseline` | 1 | 0 | 0 | 0 | `0.000000` | `0.000000` | `0.000000` | `0.000000` | `0.000000` |
| `pair_phys_math` | 13 | 0 | 4 | 9 | `-0.032900` | `+0.025041` | `0.140722` | `0.004817` | `0.010559` |
| `pair_math_verify` | 12 | 0 | 12 | 0 | `-0.209524` | `-0.006300` | `0.150876` | `0.011367` | `0.013680` |
| `pair_phys_verify` | 14 | 3 | 11 | 0 | `-0.119987` | `-0.035351` | `0.140333` | `0.003206` | `0.012580` |
| `pair_bio_adv` | 12 | 0 | 11 | 1 | `-0.094095` | `+0.054570` | `0.239870` | `0.019497` | `0.014530` |
| `pair_phys_bio` | 6 | 0 | 6 | 0 | `-0.088888` | `-0.054717` | `0.047794` | `0.003491` | `0.006349` |
| `council_4strand` | 11 | 0 | 6 | 5 | `-0.012620` | `+0.041848` | `0.265680` | `0.004616` | `0.032368` |
| `adv_interference` | 6 | 0 | 0 | 6 | `+0.045392` | `+0.649357` | `0.361637` | `0.068628` | `0.024050` |

### Landmark Coordinates (`GB10_156M`)

| `id` | Family | Order | Weights `(p,m,v,b,a)` | `delta_target` | `pass_4` | `worst_prot` | `wit_cancel` | `wit_trunc` | `k_l2_norm` | `ce_gap` | Phase |
|---:|---|---|---|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | `baseline` | `T_par` | `(0,0,0,0,0)` | `0.000000` | `4` | `0.000000` | `0.000000` | `0.000000` | `0.000000000` | `0.000000000` | `BASELINE` |
| 31 | `pair_phys_verify` | `T_par` | `(0.25,0,0.125,0,0)` | `-0.050813` | `4` | `-0.001251` | `0.004021` | `0.000000` | `0.017292012` | `0.000327007` | `COOPERATIVE` |
| 28 | `pair_phys_verify` | `T_AB` | `(0.25,0,0.125,0,0)` | `-0.050677` | `4` | `-0.000778` | `0.004021` | `0.000295` | `0.017292012` | `0.000327007` | `COOPERATIVE` |
| 29 | `pair_phys_verify` | `T_BA` | `(0.25,0,0.125,0,0)` | `-0.050350` | `4` | `-0.001000` | `0.004021` | `0.000301` | `0.017292012` | `0.000327007` | `COOPERATIVE` |
| 30 | `pair_phys_verify` | `T_par` | `(0.125,0,0.125,0,0)` | `-0.035351` | `3` | `+0.002032` | `0.003145` | `0.000000` | `0.008652742` | `0.000143324` | `MIXED_TRADEOFF` |
| 33 | `pair_phys_verify` | `T_par` | `(0.25,0,0.25,0,0)` | `-0.067244` | `3` | `+0.014699` | `0.006290` | `0.000000` | `0.034547841` | `0.000580898` | `MIXED_TRADEOFF` |
| 58 | `council_4strand` | `T_par` | `(0.125,0.125,0.125,0.125,0)` | `-0.012141` | `3` | `+0.036685` | `0.010789` | `0.000000` | `0.028844056` | `0.001055692` | `MIXED_TRADEOFF` |
| 61 | `council_4strand` | `T_par` | `(0.25,0.25,0.25,0.25,0)` | `+0.001723` | `2` | `+0.077382` | `0.021579` | `0.000000` | `0.116899041` | `0.003211941` | `INTERFERENCE` |
| 69 | `adv_interference` | `T_par` | `(0,0,0,0,0.75)` | `+0.325820` | `1` | `+0.325820` | `0.000000` | `0.000000` | `0.000000000` | `0.000000000` | `INTERFERENCE` |
| 74 | `adv_interference` | `T_par` | `(0,0,0,-0.50,0.75)` | `+0.649357` | `1` | `+0.649357` | `0.024050` | `0.000000` | `0.361636902` | `0.068628337` | `INTERFERENCE` |

---

## Results Summary 2: `CPU_15.8M` (`15.8M`, `D=384`, `L=8`, `CPU_ONLY` Execution)

Source: `docs/evidence/artisan-a4/cpu15m_landscape.omls` (`15,664` bytes, `fnv64=0x1e8e75a60e0bf4f8`, SHA-256 `d315e1a98aafcf1b8ed4fc3fb43e59e3e4662682f4182655cb1a325788933e84`), `cpu15m_landscape.tsv`, `cpu15m_best_alloy.omar` (`128` bytes, `fnv64=0xd77b957bca457ed4`, `wall_ms=2051`).

### Family Phase Distribution (`CPU_15.8M`, 75 points: 1 baseline, 12 coop, 48 mixed, 14 interference)

| Family | Points | `COOP` | `MIXED` | `INTERF` | Min `delta_target` | Max `delta_target` | Max `k_l2_norm` | Max `ce_order_gap` | Max `wit_cancel` |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `baseline` | 1 | 0 | 0 | 0 | `0.000000` | `0.000000` | `0.000000` | `0.000000` | `0.000000` |
| `pair_phys_math` | 13 | 2 | 11 | 0 | `-0.075113` | `-0.015023` | `0.203751` | `0.004239` | `0.020269` |
| `pair_math_verify` | 12 | 0 | 5 | 7 | `-0.022502` | `+0.057643` | `0.185388` | `0.024390` | `0.020208` |
| `pair_phys_verify` | 14 | 0 | 14 | 0 | `-0.225160` | `-0.055673` | `0.192082` | `0.020889` | `0.017061` |
| `pair_bio_adv` | 12 | 1 | 10 | 1 | `-0.109709` | `+0.045849` | `0.194565` | `0.014250` | `0.019069` |
| `pair_phys_bio` | 6 | 6 | 0 | 0 | `-0.118779` | `-0.059590` | `0.044266` | `0.003166` | `0.008244` |
| `council_4strand` | 11 | 3 | 8 | 0 | `-0.123310` | `-0.011313` | `0.258772` | `0.007587` | `0.047404` |
| `adv_interference` | 6 | 0 | 0 | 6 | `+0.070477` | `+0.393817` | `0.288893` | `0.019673` | `0.021902` |

### Landmark Coordinates (`CPU_15.8M`)

| `id` | Family | Order | Weights `(p,m,v,b,a)` | `delta_target` | `pass_4` | `worst_prot` | `wit_cancel` | `wit_trunc` | `k_l2_norm` | `ce_gap` | Phase |
|---:|---|---|---|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | `baseline` | `T_par` | `(0,0,0,0,0)` | `0.000000` | `4` | `0.000000` | `0.000000` | `0.000000` | `0.000000000` | `0.000000000` | `BASELINE` |
| 68 | `council_4strand` | `T_par` | `(0.25,0,0.125,0.25,0)` | `-0.123310` | `4` | `-0.086076` | `0.014594` | `0.000000` | `0.059396733` | `0.003288549` | `COOPERATIVE` |
| 56 | `pair_phys_bio` | `T_AB` | `(0.25,0,0,0.25,0)` | `-0.118779` | `4` | `-0.085606` | `0.008244` | `0.001250` | `0.044265688` | `0.003165634` | `COOPERATIVE` |
| 55 | `pair_phys_bio` | `T_par` | `(0.25,0,0,0.25,0)` | `-0.118082` | `4` | `-0.086779` | `0.008244` | `0.000000` | `0.044265688` | `0.003165634` | `COOPERATIVE` |
| 57 | `pair_phys_bio` | `T_BA` | `(0.25,0,0,0.25,0)` | `-0.115613` | `4` | `-0.085393` | `0.008244` | `0.001273` | `0.044265688` | `0.003165634` | `COOPERATIVE` |
| 65 | `council_4strand` | `T_par` | `(0.25,0,0.25,0.25,0)` | `-0.118064` | `4` | `-0.050338` | `0.018588` | `0.000000` | `0.086924391` | `0.004257026` | `COOPERATIVE` |
| 66 | `council_4strand` | `T_par` | `(0.25,0.125,0.25,0.25,0)` | `-0.076951` | `4` | `-0.006390` | `0.026220` | `0.000000` | `0.093503840` | `0.003358719` | `COOPERATIVE` |
| 69 | `adv_interference` | `T_par` | `(0,0,0,0,0.75)` | `+0.133594` | `1` | `+0.837776` | `0.000000` | `0.000000` | `0.000000000` | `0.000000000` | `INTERFERENCE` |
| 74 | `adv_interference` | `T_par` | `(0,0,0,-0.50,0.75)` | `+0.393817` | `0` | `+0.947708` | `0.021902` | `0.000000` | `0.288893040` | `0.019673255` | `INTERFERENCE` |

---

## Negative Controls, Cross-Repo Parity, and Regression Checks

| Control / Check | Target | Expected | Measured | Status |
|---|---|---|---|---|
| 2-run bit-exact determinism | `cpu15m` `.omls`, `.tsv`, `.omar` | Bit-exact identical across 2 runs | `cmp` exit 0 on all 3 outputs | `PASS` |
| `OMLS01` integrity + phase honesty | `--verify-omls` on `cpu15m` + `gb156m` | `rc=0`, `stride=208`, `points=75` | `OMLS01_VERIFY_OK` on both scales | `PASS` |
| Control 1: 1-byte tampered `.omls` (`cpu15m` + `gb156m`, byte 120) | `--verify-omls` | `rc=73` | `rc=73` (`OMLS01_VERIFY_REJECT rc=73`) on both | `PASS` |
| Control 2: Forged `COOPERATIVE` label with re-signed FNV-64 (`cpu15m` + `gb156m`) | `--neg-fake-coop` | `rc=75` | `rc=75` (`NEG_CTRL_FAKE_COOP_CAUGHT point_id=74 rc=75`) on both | `PASS` |
| Control 3: Adversarial high-weight / inverted probes (6/6 per scale) | `adv_interference` rows in TSV | All 12/12 `INTERFERENCE` | 12/12 empirically `INTERFERENCE` (never `COOPERATIVE`) | `PASS` |
| Cross-repo `OMAR01` (`op=7` `ALLOY`) verify (`cpu15m` + `gb156m`) | `omega-mv` `artisan_spec_check --verify-omar` | `rc=0`, `op=7 obs=255 wit=63 ret=15` | `OMAR01_VERIFY_OK bytes=128 op=7 obs=255 wit=63 ret=15` | `PASS` |
| Control 4: 1-byte tampered `OMAR01` (`op=7`, byte 60 flipped) | `omega-mv` `artisan_spec_check --verify-omar` | `rc=73` | `rc=73` (`OMAR01_VERIFY_REJECT rc=73`) | `PASS` |
| Milestone A3 zero-regression gate | `sh tests/gate_a3.sh` | `rc=0` | `OMEGA_LOOM_A3_GATE_PASS` (`rc=0`) | `PASS` |

---

## Live GB10 GPU Hardware Guard Audit

During the `BOARD.md` `CLAIM`/`RELEASE` window (`2026-12-13`, lane `artisan-a4-loom`):
- `gb10-vfio-guard --status` returned `GB10_VFIO_GUARD: BLOCKED reason=pre_tv_nonzero rc=77`.
- Resident root VFIO holder PID `198589` (`omega-vfio-compute-32g-v6`) remained untouched (`PID_PRE=198589`, `PID_POST=198589`).
- Kernel telemetry: `NVIDIA_MODS=0`, `DMESG_BASE=3251`, `XID0=0`, `XID1=0`, `XID_DELTA=0`, `gpu_wakes=0`, port `18091` `0/0`.
- Honest GPU verdict: **`NOT_RUN`** (`BLOCKED_HARDWARE` / `BLOCKED_EXTERNAL_VFIO_RING`). All `GB10_156M` (`155.5M`) and `CPU_15.8M` (`15.8M`) landscape sweeps above were executed live on AArch64 Grace CPU (`CPU_ONLY`).

## Reproducible Verification Command

```sh
cd /home/drakestapleton/workspace/omega-loom
sh tests/gate_a4.sh
sh tests/gate_a4.sh --gpu
sha256sum -c docs/evidence/artisan-a4/SHA256SUMS.txt
```
