# Milestone A5 Receipt: Constrained Forging and Localized Repair (`FORGE` op=5 and `DARN` op=11)

Date: 2026-12-13
Repository: `omega-loom` (Pure Seeded OM-2, zero C/Python/Node/Lean compute)
Pinned Toolchain: `omc` (`6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173`), `omega-inspector` (`2b996a2f142ce66b74a3db24dfce50fe9047c922f028a19dae220ad8c14bf655`)
Static Verification: `omega-inspector scan --strict --json src/loom_artisan_forge.om` -> `static_status=CLEAN`, `rc=0`, `functions=65`, `edges=123`, `max_regs=33`, `reg_over=0`, `param_over6=0`, `decl_after_fn=0`, `unbounded_while=0`, `nested_new=0`, `eager_bounds=0`, `call_cycles=0`, `err16_syntax=0`
Execution Scope:
- `GB10_156M` (`P_phys=155,476,992`, `D=1024`, `L=12`, `V=4096`) `FORGE` + `DARN` evaluation: **`CPU_ONLY`** (live AArch64 Grace CPU execution of frozen `sft_best.ck` hidden states and real `gb156m/*.sp2` strands, `wall_ms=473`).
- `CPU_15.8M` (`P_phys=15,833,472`, `D=384`, `L=8`, `V=4096`) `FORGE` + `DARN` evaluation: **`CPU_ONLY`** (live AArch64 Grace CPU execution of frozen `omega-llm-15.8m-om2.ck` hidden states and real `cpu15m/*.sp2` strands, `wall_ms=187`, 2-run bit-exact TSV and `OMAR01` parity).
- GB10 GPU verdict: `NOT_RUN` (`BLOCKED_HARDWARE` / `BLOCKED_EXTERNAL_VFIO_RING`; `gb10-vfio-guard --status` returned `BLOCKED reason=pre_tv_nonzero rc=77` during `BOARD.md` `CLAIM`/`RELEASE`; resident VFIO holder PID `198589` untouched; `PID_PRE=198589`; `PID_POST=198589`; `NVIDIA_MODS=0`; `DMESG_BASE=3250`; `XID0=0`; `XID1=0`; `XID_DELTA=0`; `gpu_wakes=0`; port `18091` `0/0`).

## What This Unlocks

Milestone A5 turns a real regressing specialist repair into a provably safe, zero-regression neural update on both `GB10_156M` (`155.5M`) and `CPU_15.8M` (`15.8M`) using two Pure Seeded OM-2 Artisan operators bound to canonical 128-byte `OMAR01` capsules:

1. **Catching Aggregate-Cheating Unconstrained Repairs (`REJECTED`, `rc=75`):** Applying the real specialist pair `sci_physics(0.25) + sci_verify(0.25)` directly improves the target `Verify` domain (`-0.067244` on `GB10_156M`, `-0.111582` on `CPU_15.8M`) and even improves the aggregate 4-domain mean CE (`-0.047959` on `GB10_156M`, `-0.041195` on `CPU_15.8M`), yet silently breaks the protected `Bio` domain (`+0.014699` on `GB10_156M`, `+0.072143` on `CPU_15.8M`). Strict individual retention refuses it fail-closed (`indiv_pass_4=3/4`, `rc=75`).
2. **Constrained Forging (`FORGE`, `opcode=5`, `ADMITTED 4/4`):** Computing exact first-order CE sensitivity vectors `g_d = (1/4) sum W_TE^T (p - one_hot(y))` directly in Pure OM-2 and projecting the repair direction onto the strict interior of the protected non-increasing cone `{ v : <v, g_d> <= -margin_d }` eliminates all regressions on exact nonlinear CE (`GB10_156M`: `Verify -0.163139`, `worst_prot -0.027748`, `4/4`; `CPU_15.8M`: `Verify -0.189965`, `worst_prot -0.000229`, `4/4`).
3. **Localized Input-Gated Repair (`DARN`, `opcode=11`, `ADMITTED 4/4`, `0.000000` Off-Target Perturbation):** Gating `v_forged` through a rank-1 activation patch `ReLU(u^T h - tau) * s * v_forged` isolates repair strictly to `Verify` probes while driving off-target perturbation L2 norm to `0.000000` on both scales (`GB10_156M`: `1.246187 -> 0.923762 -> 0.000000`, `Verify -0.087683`, `4/4`; `CPU_15.8M`: `1.102160 -> 0.341557 -> 0.000000`, `Verify -0.269132`, `4/4`).

---

## Results Summary 1: `GB10_156M` (`155.5M`, `D=1024`, `L=12`, `CPU_ONLY` Execution)

Source: `docs/evidence/artisan-a5/gb156m_forge_darn.tsv` (SHA-256 `d654289c20442920c16c6262b07177705f5cbd3b7d4d670a4a96830b0d149d93`), `gb156m_forge.omar` (`128` bytes, `op=5`, `fnv64=0x8c5eec5ffc330b46`, SHA-256 `8098c6efffca3f8c6aab9ed46bc6af652b3f35bdb1151720083de70f0b4fd96d`), `gb156m_darn.omar` (`128` bytes, `op=11`, `fnv64=0x9439915a0105fa96`, SHA-256 `cdbfc004bd34a7c23885c403993c61b8a79591fb85972fb6b7126a6ced96183c`).

| Stage | Opcode | `ce_phys` | `ce_math` | `ce_verify` | `ce_bio` | `delta_target` (`Verify`) | `mean_delta` | `worst_prot_delta` | `indiv_pass_4` | `off_target_l2` | Verdict |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| `base` | 0 | `3.107105` | `1.606835` | `3.169073` | `3.166508` | `0.000000` | `0.000000` | `0.000000` | `4` | `0.000000` | `BASELINE` |
| `unconstrained_repair` | 0 | `3.054925` | `1.519724` | `3.101829` | `3.181207` | `-0.067244` | `-0.047959` | `+0.014699` | `3` | `1.246187` | `REJECTED` |
| `forged_projection` | 5 | `3.042201` | `1.579086` | `3.005933` | `3.116386` | `-0.163139` | `-0.076478` | `-0.027748` | `4` | `0.923762` | `ADMITTED` |
| `darned_patch` | 11 | `3.107105` | `1.606835` | `3.081390` | `3.166508` | `-0.087683` | `-0.021921` | `0.000000` | `4` | `0.000000` | `ADMITTED` |

Per-domain CE deltas (`GB10_156M`):
- `unconstrained_repair`: `Physics -0.052180`, `Math -0.087110`, `Verify -0.067244`, `Bio +0.014699` (Bio breaks).
- `forged_projection` (`FORGE op=5`): `Physics -0.064904`, `Math -0.027748`, `Verify -0.163139`, `Bio -0.050122` (all 4 improve).
- `darned_patch` (`DARN op=11`): `Physics 0.000000`, `Math 0.000000`, `Verify -0.087683`, `Bio 0.000000` (all 3 protected domains untouched).

---

## Results Summary 2: `CPU_15.8M` (`15.8M`, `D=384`, `L=8`, `CPU_ONLY` Execution)

Source: `docs/evidence/artisan-a5/cpu15m_forge_darn.tsv` (SHA-256 `a48fd3a83534906b3176f7365a379e9761024938cc25d9d249494301e1c7962e`), `cpu15m_forge.omar` (`128` bytes, `op=5`, `fnv64=0xcda79b5163dbc0fe`, SHA-256 `15bc2db29b7d06a12dc2c60c2d19060ce1579dd72e6a83fa3ec03432de8ced93`), `cpu15m_darn.omar` (`128` bytes, `op=11`, `fnv64=0x8017442444b0e4b3`, SHA-256 `c7596931b17c78004369099c19c35b2c254da3c13959260a28adaddea8f537b9`).

| Stage | Opcode | `ce_phys` | `ce_math` | `ce_verify` | `ce_bio` | `delta_target` (`Verify`) | `mean_delta` | `worst_prot_delta` | `indiv_pass_4` | `off_target_l2` | Verdict |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| `base` | 0 | `4.942568` | `2.126332` | `5.676718` | `3.002835` | `0.000000` | `0.000000` | `0.000000` | `4` | `0.000000` | `BASELINE` |
| `unconstrained_repair` | 0 | `4.860520` | `2.083038` | `5.565135` | `3.074978` | `-0.111582` | `-0.041195` | `+0.072143` | `3` | `1.102160` | `REJECTED` |
| `forged_projection` | 5 | `4.942339` | `2.124082` | `5.486752` | `2.994885` | `-0.189965` | `-0.050099` | `-0.000229` | `4` | `0.341557` | `ADMITTED` |
| `darned_patch` | 11 | `4.942568` | `2.126332` | `5.407585` | `3.002835` | `-0.269132` | `-0.067283` | `0.000000` | `4` | `0.000000` | `ADMITTED` |

Per-domain CE deltas (`CPU_15.8M`):
- `unconstrained_repair`: `Physics -0.082048`, `Math -0.043294`, `Verify -0.111582`, `Bio +0.072143` (Bio breaks).
- `forged_projection` (`FORGE op=5`): `Physics -0.000229`, `Math -0.002250`, `Verify -0.189965`, `Bio -0.007950` (all 4 improve).
- `darned_patch` (`DARN op=11`): `Physics 0.000000`, `Math 0.000000`, `Verify -0.269132`, `Bio 0.000000` (all 3 protected domains untouched).

---

## Negative Controls, Cross-Repo `OMAR01` Parity, and Regression Checks

| Control / Check | Target | Expected | Measured | Status |
|---|---|---|---|---|
| 2-run bit-exact determinism | `cpu15m` TSV, `op=5` `.omar`, `op=11` `.omar` | Bit-exact identical across 2 runs | `cmp` exit 0 on all 3 files | `PASS` |
| Cross-repo `OMAR01` `FORGE` (`op=5`) verify | `omega-mv` `artisan_spec_check --verify-omar` (`cpu15m` + `gb156m`) | `rc=0`, `op=5 obs=245 wit=47 ret=15` | `OMAR01_VERIFY_OK bytes=128 op=5 obs=245 wit=47 ret=15` on both | `PASS` |
| Cross-repo `OMAR01` `DARN` (`op=11`) verify | `omega-mv` `artisan_spec_check --verify-omar` (`cpu15m` + `gb156m`) | `rc=0`, `op=11 obs=255 wit=63 ret=15` | `OMAR01_VERIFY_OK bytes=128 op=11 obs=255 wit=63 ret=15` on both | `PASS` |
| Control 1: Unconstrained repair on real scales | `--neg-unconstrained` (`cpu15m` + `gb156m`) | `rc=75` | `rc=75` (`mean_delta=-0.041195/-0.047959`, `worst_prot=+0.072143/+0.014699`, `indiv_pass_4=3`) | `PASS` |
| Control 2: Aggregate-mean-only cheat | `--neg-aggregate-cheat` (`cpu15m` + `gb156m`) | `rc=75` | `rc=75` (`mean_delta=-0.100000`, `worst_prot=+0.050000`, `indiv_pass_4=3`) | `PASS` |
| Control 3: 1-byte tampered `OMAR01` (`op=5` and `op=11`, byte 60) | `omega-mv` `artisan_spec_check --verify-omar` | `rc=73` | `rc=73` (`OMAR01_VERIFY_REJECT rc=73`) on both | `PASS` |
| Control 4: Missing, 1-byte tampered, and cross-spine `.sp2` | `--neg-corrupt-sp2` (`cpu15m` + `gb156m`) | `rc=70`, `rc=61`, `rc=62` | `rc=70` missing, `rc=61` tampered (both scales), `rc=62` cross-spine | `PASS` |
| Milestone A4 (+ A3) zero-regression gate | `sh tests/gate_a4.sh` | `rc=0` | `OMEGA_LOOM_A4_GATE_PASS` (`rc=0`) | `PASS` |

---

## Live GB10 GPU Hardware Guard Audit

During the `BOARD.md` `CLAIM`/`RELEASE` window (`2026-12-13`, lane `artisan-a5-loom`):
- `gb10-vfio-guard --status` returned `GB10_VFIO_GUARD: BLOCKED reason=pre_tv_nonzero rc=77`.
- Resident root VFIO holder PID `198589` (`omega-vfio-compute-32g-v6`) remained untouched (`PID_PRE=198589`, `PID_POST=198589`).
- Kernel telemetry: `NVIDIA_MODS=0`, `DMESG_BASE=3250`, `XID0=0`, `XID1=0`, `XID_DELTA=0`, `gpu_wakes=0`, port `18091` `0/0`.
- Honest GPU verdict: **`NOT_RUN`** (`BLOCKED_HARDWARE` / `BLOCKED_EXTERNAL_VFIO_RING`). All `GB10_156M` (`155.5M`) and `CPU_15.8M` (`15.8M`) `FORGE` + `DARN` evaluations above ran live on AArch64 Grace CPU (`CPU_ONLY`).

## Reproducible Verification Command

```sh
cd /home/drakestapleton/workspace/omega-loom
sh tests/gate_a5.sh
sh tests/gate_a5.sh --gpu
sha256sum -c docs/evidence/artisan-a5/SHA256SUMS.txt
```
