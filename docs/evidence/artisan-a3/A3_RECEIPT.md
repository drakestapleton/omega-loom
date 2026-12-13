# Milestone A3 Receipt: Neural Weaving on Real `.sp2` Specialists (`GB10_156M` and `CPU_15.8M`)

Date: 2026-12-13
Repository: `omega-loom` (Pure Seeded OM-2, zero C/Python/Node/Lean compute)
Pinned Toolchain: `omc` (`6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173`), `omega-inspector` (`2b996a2f142ce66b74a3db24dfce50fe9047c922f028a19dae220ad8c14bf655`), `omega-helix/build/ollm-loom` (`3bbd80e7f101ebcd77bc397aafa52acfad163cd365df96a601037dc61d571a85`)
Static Verification: `omega-inspector scan --strict --json src/loom_artisan_weave.om` -> `static_status=CLEAN`, `rc=0`, `call_cycles=0`, `reg_over=0`, `param_over6=0`, `decl_after_fn=0`, `unbounded_while=0`, `nested_new=0`
Execution Scope:
- `GB10_156M` (`P_phys=155,476,992`, `D=1024`, `L=12`, `V=4096`) neural weaving: **`CPU_ONLY`** (live AArch64 Grace CPU execution of frozen `sft_best.ck` hidden states + real `gb156m/*.sp2` strands, `wall_ms=5581`).
- `CPU_15.8M` (`P_phys=15,833,472`, `D=384`, `L=8`, `V=4096`) neural weaving: **`CPU_ONLY`** (live AArch64 Grace CPU execution of frozen `omega-llm-15.8m-om2.ck` hidden states + real `cpu15m/*.sp2` strands, `wall_ms=2090`).
- GB10 GPU verdict: `NOT_RUN` (`BLOCKED_HARDWARE` / `BLOCKED_EXTERNAL_VFIO_RING`; `gb10-vfio-guard --status` returned `BLOCKED reason=pre_tv_nonzero rc=77` during `BOARD.md` `CLAIM`/`RELEASE`; resident VFIO holder PID `198589` untouched; `PID_PRE=198589`; `PID_POST=198589`; `NVIDIA_MODS=0`; `DMESG_BASE=3251`; `XID0=0`; `XID1=0`; `XID_DELTA=0`; `gpu_wakes=0`; `:18091` `DOWN_BEFORE_AND_AFTER`).

## What This Unlocks

Milestone A3 moves Omega Artisan weaving from synthetic 4D integer grids (A1/A2) directly onto real trained `OLLMSP02` (`.sp2`) neural specialist strands at both the `155.5M` (`GB10_156M`) and `15.8M` (`CPU_15.8M`) model scales, with zero gradient steps and zero retraining:

1. **Order of Specialist Application Measurably Matters on Real Neural Weights:** Because each `.sp2` strand evaluates a genuine nonlinear projection `Delta_S(h) = W_down_S^T * [ReLU(W_up(sid_S) * h), 1]`, feeding `A`'s modified activation `h_A = h + alpha * Delta_A(h)` into `B` (`T_AB`) produces a strictly non-zero crossing commutator `K_{A,B} = h_AB - h_BA` across **16/16** real `(pair, domain)` cells on `GB10_156M` (`||K||_2` up to `0.064074964`, logit commutator up to `0.836863750`, CE order gap up to `0.009667489` nats) and **16/16** real cells on `CPU_15.8M` (`||K||_2` up to `0.064605703`, logit commutator up to `1.888411058`, CE order gap up to `0.011995147` nats).
2. **Sequential Crossing Beats Simultaneous Addition on Most Real Cells:** On `GB10_156M`, sequential crossing (`T_AB` or `T_BA`) outperforms simultaneous addition (`T_par`) on **13/16 (`81.25%`)** real cells (`T_AB`: 7 wins, `T_BA`: 6 wins, `T_par`: 3 wins). The strongest strict individual-retention weave is `sci_math+sci_verify` on `Math` (`ce_base=1.606835` -> `ce_ab=1.497236`, `-0.109599` nats, `INDIV_PASS_4/4`, beating `T_par=1.497949` and `T_BA=1.500303`). On `CPU_15.8M`, sequential crossing beats `T_par` on **15/16 (`93.75%`)** real cells (`T_AB`: 7, `T_BA`: 8, `T_par`: 1).
3. **Exact Zero-Bias Negative Controls Prove the Effect Is Real:** Pairing any specialist with `zero_id.sp2` yields exact bit-for-bit `0.000000000` commutator and exact `ce_par == ce_ab == ce_ba` across 4/4 domains on both scales. Self-crossing (`sci_physics+sci_physics`, `alpha=beta=0.25`) yields exact `0.000000000` commutator and exact `ce_ab == ce_ba` across 4/4 domains on both scales, ruling out any accidental order bias in the weaver.
4. **Cross-Repo `OMAR01` 128-Byte Capsule Parity:** Both scales emit deterministic 128-byte `OMAR01` capsules (`opcode=1` `WEAVE`, `obs=183`, `wit=63`, `ret=7`) bound to strict `INDIV_PASS_4/4` winning weaves and verified byte-for-byte by `omega-mv/seed/ng/om4/artisan_spec_check.om --verify-omar` (`rc=0`), while a 1-byte tamper is refused fail-closed (`rc=73`).

---

## Experimental Setup

- **Weaving Patterns (`alpha = 0.25`, `beta = 0.25`):**
  - `T_par(h) = h + alpha * Delta_A(h) + beta * Delta_B(h)` (both read frozen post-trunk activation `h`).
  - `T_AB(h) = h_A + beta * Delta_B(h_A)` where `h_A = h + alpha * Delta_A(h)` (`B` reads post-`A` activation `h_A`).
  - `T_BA(h) = h_B + alpha * Delta_A(h_B)` where `h_B = h + beta * Delta_B(h)` (`A` reads post-`B` activation `h_B`).
- **Held-Out Domain Corpora (4 real `omega-principia/src/omsci_*.om` files, 4 frozen-trunk probes `t=15, 63, 127, 255` per domain via `ollm-loom spdumpz`, `V=4096` exact softmax CE):**
  - `Physics`: `omsci_su3_mm_osrp_gap_m6.om` (`fixtures/artisan_a3/{gb156m,cpu15m}_physics.prb`)
  - `Math`: `omsci_mertens_chebyshev_prime.om` (`fixtures/artisan_a3/{gb156m,cpu15m}_math.prb`)
  - `Verify`: `omsci_datacenter_gpu_h2h_moe_122b_om2.om` (`fixtures/artisan_a3/{gb156m,cpu15m}_verify.prb`)
  - `Bio`: `omsci_accelerated_cure_oncology_gb10.om` (`fixtures/artisan_a3/{gb156m,cpu15m}_bio.prb`)
  - Note: Probe 0 (`t=15`) falls inside the shared SPDX file header across the 4 `.om` sources; Probes 1..3 (`t=63, 127, 255`) are completely distinct domain code.
- **Strict Individual Retention (`protected_retention_status`):** Every individual probe `p in {0, 1, 2, 3}` is checked for `ce_best(p) <= ce_base(p)`. Any cell where even one probe regresses is honestly flagged `INDIV_REGRESS_k/4` even if aggregate mean CE improves.

---

## Results Table 1: `GB10_156M` (`155.5M`, `D=1024`, `L=12`, `CPU_ONLY` Execution)

Source: `docs/evidence/artisan-a3/gb156m_weave_results.tsv` (`wall_ms=5581`, `max_logit_k_l2=0.836863750`, emitted capsule `docs/evidence/artisan-a3/gb156m_best_weave.omar`, `omar_fnv64=0x3a68e114a5fdb8d3` bound to `sci_math+sci_verify` on `Math`).

| Pair | Domain | `ce_base` | `ce_par` | `ce_ab` | `ce_ba` | Best | `k_l2_norm` | `k_max_abs` | `ce_order_gap_abs` | Retention Status |
|---|---|---:|---:|---:|---:|---|---:|---:|---:|---|
| `sci_physics+sci_math` | `Physics` | `3.107105` | `3.113938` | `3.114472` | `3.113348` | `T_BA` | `0.035870305` | `0.005576726` | `0.001124565` | `INDIV_REGRESS_3/4` |
| `sci_physics+sci_verify` | `Physics` | `3.107105` | `3.054925` | `3.054602` | `3.055414` | `T_AB` | `0.033325418` | `0.004334266` | `0.000812547` | `INDIV_PASS_4/4` |
| `sci_math+sci_verify` | `Physics` | `3.107105` | `3.092685` | `3.092443` | `3.094053` | `T_AB` | `0.042671017` | `0.006708433` | `0.001609402` | `INDIV_PASS_4/4` |
| `sci_bio+sci_adversary` | `Physics` | `3.107105` | `3.073856` | `3.072438` | `3.073358` | `T_AB` | `0.054656237` | `0.010501832` | `0.000920128` | `INDIV_REGRESS_3/4` |
| `ctrl_zero_id(sci_physics+zero_id)` | `Physics` | `3.107105` | `3.089707` | `3.089707` | `3.089707` | `EXACT_TIE` | `0.000000000` | `0.000000000` | `0.000000000` | `CTRL_ZERO_ID_EXACT_0` |
| `ctrl_self_sym(sci_physics+sci_physics)` | `Physics` | `3.107105` | `3.074205` | `3.074395` | `3.074395` | `T_par` | `0.000000000` | `0.000000000` | `0.000000000` | `CTRL_SELF_SYM_EXACT_0` |
| `sci_physics+sci_math` | `Math` | `1.606835` | `1.615994` | `1.615574` | `1.617239` | `T_AB` | `0.032013741` | `0.004573308` | `0.001664911` | `INDIV_REGRESS_2/4` |
| `sci_physics+sci_verify` | `Math` | `1.606835` | `1.519724` | `1.520528` | `1.522376` | `T_par` | `0.038492962` | `0.006239930` | `0.001848565` | `INDIV_PASS_4/4` |
| `sci_math+sci_verify` | `Math` | `1.606835` | `1.497949` | `1.497236` | `1.500303` | `T_AB` | `0.029790330` | `0.003544018` | `0.003066230` | `INDIV_PASS_4/4` |
| `sci_bio+sci_adversary` | `Math` | `1.606835` | `1.885747` | `1.876717` | `1.886385` | `T_AB` | `0.057882907` | `0.009545069` | `0.009667489` | `INDIV_REGRESS_2/4` |
| `ctrl_zero_id(sci_physics+zero_id)` | `Math` | `1.606835` | `1.622121` | `1.622121` | `1.622121` | `EXACT_TIE` | `0.000000000` | `0.000000000` | `0.000000000` | `CTRL_ZERO_ID_EXACT_0` |
| `ctrl_self_sym(sci_physics+sci_physics)` | `Math` | `1.606835` | `1.638182` | `1.638556` | `1.638556` | `T_par` | `0.000000000` | `0.000000000` | `0.000000000` | `CTRL_SELF_SYM_EXACT_0` |
| `sci_physics+sci_math` | `Verify` | `3.169073` | `3.124685` | `3.124424` | `3.124673` | `T_AB` | `0.033938964` | `0.005573652` | `0.000249257` | `INDIV_REGRESS_2/4` |
| `sci_physics+sci_verify` | `Verify` | `3.169073` | `3.101829` | `3.102109` | `3.102690` | `T_par` | `0.029200563` | `0.003844194` | `0.000580898` | `INDIV_REGRESS_2/4` |
| `sci_math+sci_verify` | `Verify` | `3.169073` | `3.119798` | `3.121300` | `3.119259` | `T_BA` | `0.033747009` | `0.004481731` | `0.002040907` | `INDIV_REGRESS_2/4` |
| `sci_bio+sci_adversary` | `Verify` | `3.169073` | `3.269939` | `3.266762` | `3.266670` | `T_BA` | `0.064074964` | `0.012466709` | `0.000091227` | `INDIV_REGRESS_2/4` |
| `ctrl_zero_id(sci_physics+zero_id)` | `Verify` | `3.169073` | `3.135970` | `3.135970` | `3.135970` | `EXACT_TIE` | `0.000000000` | `0.000000000` | `0.000000000` | `CTRL_ZERO_ID_EXACT_0` |
| `ctrl_self_sym(sci_physics+sci_physics)` | `Verify` | `3.169073` | `3.106160` | `3.106420` | `3.106420` | `T_par` | `0.000000000` | `0.000000000` | `0.000000000` | `CTRL_SELF_SYM_EXACT_0` |
| `sci_physics+sci_math` | `Bio` | `3.166508` | `3.190114` | `3.190218` | `3.189751` | `T_BA` | `0.040563955` | `0.005816134` | `0.000466960` | `INDIV_REGRESS_2/4` |
| `sci_physics+sci_verify` | `Bio` | `3.166508` | `3.181207` | `3.182227` | `3.181714` | `T_par` | `0.037172422` | `0.005087383` | `0.000513181` | `INDIV_REGRESS_3/4` |
| `sci_math+sci_verify` | `Bio` | `3.166508` | `3.219683` | `3.222297` | `3.217980` | `T_BA` | `0.043811414` | `0.008287582` | `0.004317732` | `INDIV_REGRESS_2/4` |
| `sci_bio+sci_adversary` | `Bio` | `3.166508` | `3.115281` | `3.117239` | `3.112594` | `T_BA` | `0.062304893` | `0.007813094` | `0.004645265` | `INDIV_REGRESS_2/4` |
| `ctrl_zero_id(sci_physics+zero_id)` | `Bio` | `3.166508` | `3.152350` | `3.152350` | `3.152350` | `EXACT_TIE` | `0.000000000` | `0.000000000` | `0.000000000` | `CTRL_ZERO_ID_EXACT_0` |
| `ctrl_self_sym(sci_physics+sci_physics)` | `Bio` | `3.166508` | `3.159397` | `3.160346` | `3.160346` | `T_par` | `0.000000000` | `0.000000000` | `0.000000000` | `CTRL_SELF_SYM_EXACT_0` |

---

## Results Table 2: `CPU_15.8M` (`15.8M`, `D=384`, `L=8`, `CPU_ONLY` Regression)

Source: `docs/evidence/artisan-a3/cpu15m_weave_results.tsv` (`wall_ms=2090`, `max_logit_k_l2=1.888411058`, emitted capsule `docs/evidence/artisan-a3/cpu15m_best_weave.omar`, `omar_fnv64=0xe15cf013c6ca24c3` bound to `sci_bio+sci_adversary` on `Bio`).

| Pair | Domain | `ce_base` | `ce_par` | `ce_ab` | `ce_ba` | Best | `k_l2_norm` | `k_max_abs` | `ce_order_gap_abs` | Retention Status |
|---|---|---:|---:|---:|---:|---|---:|---:|---:|---|
| `sci_physics+sci_math` | `Physics` | `4.942568` | `4.903629` | `4.903668` | `4.904302` | `T_par` | `0.040881482` | `0.010017834` | `0.000634532` | `INDIV_REGRESS_2/4` |
| `sci_physics+sci_verify` | `Physics` | `4.942568` | `4.860520` | `4.860373` | `4.860290` | `T_BA` | `0.039320404` | `0.015493304` | `0.000082716` | `INDIV_REGRESS_2/4` |
| `sci_math+sci_verify` | `Physics` | `4.942568` | `4.911036` | `4.910363` | `4.908692` | `T_BA` | `0.038419556` | `0.010619860` | `0.001671364` | `INDIV_REGRESS_2/4` |
| `sci_bio+sci_adversary` | `Physics` | `4.942568` | `4.764482` | `4.764265` | `4.765656` | `T_AB` | `0.041584143` | `0.012563663` | `0.001391204` | `INDIV_REGRESS_3/4` |
| `ctrl_zero_id(sci_physics+zero_id)` | `Physics` | `4.942568` | `4.894355` | `4.894355` | `4.894355` | `EXACT_TIE` | `0.000000000` | `0.000000000` | `0.000000000` | `CTRL_ZERO_ID_EXACT_0` |
| `ctrl_self_sym(sci_physics+sci_physics)` | `Physics` | `4.942568` | `4.867455` | `4.867769` | `4.867769` | `T_par` | `0.000000000` | `0.000000000` | `0.000000000` | `CTRL_SELF_SYM_EXACT_0` |
| `sci_physics+sci_math` | `Math` | `2.126332` | `2.110336` | `2.109257` | `2.113842` | `T_AB` | `0.045179006` | `0.010017834` | `0.004584916` | `INDIV_REGRESS_3/4` |
| `sci_physics+sci_verify` | `Math` | `2.126332` | `2.083038` | `2.082258` | `2.084054` | `T_AB` | `0.045462332` | `0.015493304` | `0.001795438` | `INDIV_REGRESS_1/4` |
| `sci_math+sci_verify` | `Math` | `2.126332` | `2.123520` | `2.128868` | `2.123114` | `T_BA` | `0.042918751` | `0.010619860` | `0.005754125` | `INDIV_REGRESS_1/4` |
| `sci_bio+sci_adversary` | `Math` | `2.126332` | `2.118654` | `2.125631` | `2.116749` | `T_BA` | `0.047205978` | `0.012563663` | `0.008882416` | `INDIV_REGRESS_3/4` |
| `ctrl_zero_id(sci_physics+zero_id)` | `Math` | `2.126332` | `2.108632` | `2.108632` | `2.108632` | `EXACT_TIE` | `0.000000000` | `0.000000000` | `0.000000000` | `CTRL_ZERO_ID_EXACT_0` |
| `ctrl_self_sym(sci_physics+sci_physics)` | `Math` | `2.126332` | `2.107843` | `2.111809` | `2.111809` | `T_par` | `0.000000000` | `0.000000000` | `0.000000000` | `CTRL_SELF_SYM_EXACT_0` |
| `sci_physics+sci_math` | `Verify` | `5.676718` | `5.858785` | `5.848024` | `5.854969` | `T_AB` | `0.064605703` | `0.011665118` | `0.006945230` | `INDIV_REGRESS_2/4` |
| `sci_physics+sci_verify` | `Verify` | `5.676718` | `5.565135` | `5.564686` | `5.558333` | `T_BA` | `0.055277749` | `0.015493304` | `0.006353031` | `INDIV_REGRESS_2/4` |
| `sci_math+sci_verify` | `Verify` | `5.676718` | `5.976201` | `5.986202` | `5.974206` | `T_BA` | `0.058008260` | `0.011598139` | `0.011995147` | `INDIV_REGRESS_1/4` |
| `sci_bio+sci_adversary` | `Verify` | `5.676718` | `5.894413` | `5.890361` | `5.898262` | `T_AB` | `0.057948149` | `0.012563663` | `0.007901318` | `INDIV_REGRESS_2/4` |
| `ctrl_zero_id(sci_physics+zero_id)` | `Verify` | `5.676718` | `5.571581` | `5.571581` | `5.571581` | `EXACT_TIE` | `0.000000000` | `0.000000000` | `0.000000000` | `CTRL_ZERO_ID_EXACT_0` |
| `ctrl_self_sym(sci_physics+sci_physics)` | `Verify` | `5.676718` | `5.479541` | `5.488657` | `5.488657` | `T_par` | `0.000000000` | `0.000000000` | `0.000000000` | `CTRL_SELF_SYM_EXACT_0` |
| `sci_physics+sci_math` | `Bio` | `3.002835` | `3.005110` | `3.004162` | `3.005764` | `T_AB` | `0.053397889` | `0.010017834` | `0.001601359` | `INDIV_REGRESS_2/4` |
| `sci_physics+sci_verify` | `Bio` | `3.002835` | `3.074978` | `3.068655` | `3.075032` | `T_AB` | `0.054468995` | `0.015493304` | `0.006377047` | `INDIV_REGRESS_0/4` |
| `sci_math+sci_verify` | `Bio` | `3.002835` | `3.074891` | `3.077077` | `3.074729` | `T_BA` | `0.046979260` | `0.010619860` | `0.002347268` | `INDIV_REGRESS_0/4` |
| `sci_bio+sci_adversary` | `Bio` | `3.002835` | `2.941971` | `2.944838` | `2.941673` | `T_BA` | `0.047826646` | `0.012563663` | `0.003165151` | `INDIV_PASS_4/4` |
| `ctrl_zero_id(sci_physics+zero_id)` | `Bio` | `3.002835` | `2.999784` | `2.999784` | `2.999784` | `EXACT_TIE` | `0.000000000` | `0.000000000` | `0.000000000` | `CTRL_ZERO_ID_EXACT_0` |
| `ctrl_self_sym(sci_physics+sci_physics)` | `Bio` | `3.002835` | `3.005032` | `3.003061` | `3.003061` | `T_AB_BA_TIE` | `0.000000000` | `0.000000000` | `0.000000000` | `CTRL_SELF_SYM_EXACT_0` |

---

## Negative Controls and Cross-Repo `OMAR01` Verification

| Control / Check | Target | Expected | Measured | Status |
|---|---|---|---|---|
| Control 1: `zero_id.sp2` identity crossing (4 domains x 2 scales) | `sci_physics+zero_id` | `k_l2 == 0.0`, `ce_par == ce_ab == ce_ba` | `0.000000000` exact IEEE-754 zero (8/8 cells) | `PASS` |
| Control 2: Self-crossing symmetry (4 domains x 2 scales) | `sci_physics+sci_physics` (`alpha=beta=0.25`) | `k_l2 == 0.0`, `ce_ab == ce_ba` | `0.000000000` exact IEEE-754 zero (8/8 cells) | `PASS` |
| Control 3a: Missing `.sp2` path | `--neg-corrupt-sp2 <missing>` | `rc=70` | `rc=70` (`NEG_CTRL_CORRUPT_SP2_CAUGHT rc=70`) | `PASS` |
| Control 3b: 1-byte tampered `.sp2` payload (`cpu15m` and `gb156m`) | `--neg-corrupt-sp2 <tamper.sp2>` | `rc=61` | `rc=61` on both scales | `PASS` |
| Control 3c: Cross-spine `.sp2` mismatch (both directions) | `gb156m` on `cpu15m`, `cpu15m` on `gb156m` | `rc=62` | `rc=62` in both directions | `PASS` |
| Cross-repo `OMAR01` 128-byte capsule verify (`cpu15m` + `gb156m`) | `omega-mv` `artisan_spec_check --verify-omar` | `rc=0`, `op=1 obs=183 wit=63 ret=7` | `OMAR01_VERIFY_OK bytes=128 op=1 obs=183 wit=63 ret=7` | `PASS` |
| Control 4: 1-byte tampered `OMAR01` capsule (byte 60 flipped) | `omega-mv` `artisan_spec_check --verify-omar` | `rc=73` | `rc=73` (`OMAR01_VERIFY_REJECT rc=73`) | `PASS` |

---

## Live GB10 GPU Hardware Guard Audit

During the `BOARD.md` `CLAIM`/`RELEASE` window (`2026-12-13`, lane `artisan-a3-loom`):
- `gb10-vfio-guard --status` returned `GB10_VFIO_GUARD: BLOCKED reason=pre_tv_nonzero rc=77`.
- Resident root VFIO holder PID `198589` (`omega-vfio-compute-32g-v6`) remained untouched (`PID_PRE=198589`, `PID_POST=198589`).
- Kernel telemetry: `NVIDIA_MODS=0`, `DMESG_BASE=3251`, `XID0=0`, `XID1=0`, `XID_DELTA=0`, `gpu_wakes=0`, port `18091` `DOWN_BEFORE_AND_AFTER`.
- Honest GPU verdict: **`NOT_RUN`** (`BLOCKED_HARDWARE` / `BLOCKED_EXTERNAL_VFIO_RING`). All `GB10_156M` (`155.5M`) and `CPU_15.8M` (`15.8M`) weaving results above were executed live on AArch64 Grace CPU (`CPU_ONLY`).

## Reproducible Verification Command

```sh
cd /home/drakestapleton/workspace/omega-loom
sh tests/gate_a3.sh
sh tests/gate_a3.sh --gpu
sha256sum -c docs/evidence/artisan-a3/SHA256SUMS.txt
```
