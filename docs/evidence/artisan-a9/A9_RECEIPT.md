# Milestone A9 Part 2 Receipt: Live Neural `.sp2` Blind Autonomous Discovery

Date: 2026-12-13
Repository: `omega-loom` (Pure Seeded OM-2, zero C/Python/Node/Lean compute)
Pinned Toolchain: `omc` (`6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173`), `omega-inspector` (`2b996a2f142ce66b74a3db24dfce50fe9047c922f028a19dae220ad8c14bf655`)
Static Verification: `omega-inspector scan --strict --json src/loom_discover.om` -> `verdict: "CLEAN"`, `rc: 0`, `functions: 85`, `edges: 145`, `max_regs: 36`, `reg_over: 0`, `param_over6: 0`, `decl_after_fn: 0`, `unbounded_while: 0`, `nested_new: 0`, `long_ident: 0`, `eager_bounds: 0`, `witt_xor_guard: 0`, `call_cycles: 0`, `zeon_retry_trap: 0`, `err16_syntax: 0`, `err11_ambig: 0`, `err9_params: 0`, `err25_target: 0`.

Execution Scope:
- `GB10_156M` (`P_phys=155,476,992`, `D=1024`, `L=12`, `V=4096`) blind neural discovery: **`CPU_ONLY`** (live AArch64 Grace CPU execution over frozen `sft_best.ck` hidden states and all 5 real `gb156m/*.sp2` strands, `wall_ms=1309`).
- `CPU_15.8M` (`P_phys=15,833,472`, `D=384`, `L=8`, `V=4096`) blind neural discovery: **`CPU_ONLY`** (live AArch64 Grace CPU execution over frozen `omega-llm-15.8m-om2.ck` hidden states and all 5 real `cpu15m/*.sp2` strands, `wall_ms=564`, 2-run bit-exact TSV and `OMAR01` parity).
- GB10 GPU verdict: `NOT_RUN` (`BLOCKED_HARDWARE` / `BLOCKED_EXTERNAL_VFIO_RING`; `gb10-vfio-guard --status` returned `BLOCKED reason=pre_tv_nonzero rc=77` during `BOARD.md` `CLAIM`/`RELEASE`; resident VFIO holder PID `198589` untouched; `PID_PRE=198589`; `PID_POST=198589`; `NVIDIA_MODS=0`; `DMESG_BASE=3249`; `XID0=0`; `XID1=0`; `XID_DELTA=0`; `gpu_wakes=0`; port `18091` `0/0`).

## What This Unlocks

Milestone A9 Part 2 proves that an unscripted Pure Seeded OM-2 neural grammar search (`src/loom_discover.om`) can explore real `.sp2` specialist compositions using only a single target-domain objective (`Verify` CE), submit its top discovered recipes blind to the standalone Milestone A8 Independent Breaker (`omega-mv` `artisan_breaker --eval-recipe`) without ever reading the sealed retention bounds file (`docs/evidence/artisan-a9/sealed_bounds_a9.tsv`), have its aggregate-cheating recipes caught and rejected live, and autonomously discover strictly stronger zero-regression neural updates on BOTH `GB10_156M` (`155.5M`) and `CPU_15.8M` (`15.8M`).

1. **Unscripted 120-Candidate Neural Grammar Search (Zero Prewritten Recipes):** On each scale, `loom_discover.om` loads all 5 real `.sp2` specialists (`sci_physics`, `sci_math`, `sci_verify`, `sci_bio`, `sci_adversary`) and enumerates 90 specialist pairs (`10 pairs x {T_par, T_AB, T_BA} x {0.125, 0.250, 0.375}`) plus 30 specialist triples (`10 triples x T_par x {0.125, 0.250, 0.375}`), ranking solely by `Verify` CE improvement (`TARGET_DOM=2`). It shortlists the top 6 distinct target-improving raw weaving recipes plus 2 `FORGE` (`op=5`) cone projections synthesized directly from the top-2 discovered recipes (`8` candidates per scale = `16` blind breaker submissions total).
2. **Real Blind Aggregate-Cheat Rejections (`REJECT_AGGREGATE_CHEAT`, `rc=75`):** On `GB10_156M`, all 6 top raw target-improving weaving recipes improve `Verify` (`-0.069347` to `-0.107423`) and aggregate 4-domain mean CE (`-0.038420` to `-0.064673`) while silently regressing `Bio` (`+0.039676` to `+0.123249`); all 6 are caught and rejected blind by `artisan_breaker` (`rc=75`, `3/4`). On `CPU_15.8M`, 2 raw recipes (`T_BA(sci_physics+sci_verify)` and `T_AB(sci_physics+sci_verify)`) improve `Verify` (`-0.173666`, `-0.161180`) and mean CE while regressing `Bio` (`+0.129052`, `+0.113612`), and both are caught and rejected blind (`rc=75`, `3/4`).
3. **Stronger Autonomous Blind Admissions (`ADMIT`, `rc=0`, `4/4` Strict Individual Retention):** On `GB10_156M`, the autonomously discovered `FORGE(sci_physics+sci_math+sci_verify @ 0.375)` (`rank 6`, `op=5`) is admitted blind (`rc=0`, `4/4`) with `Verify -0.298095` and `worst_prot -0.036859` (improving all 4 domains and surpassing Milestone A5's hand-picked pair `-0.163139`). On `CPU_15.8M`, 4 raw cooperative weaves plus 2 forged projections are admitted blind (`rc=0`, `4/4`), led by `FORGE(sci_physics+sci_bio @ 0.375)` (`rank 6`, `op=5`, `Verify -0.320331`, `worst_prot -0.001905`, surpassing Milestone A5's `-0.189965`).

## Results Summary 1: `GB10_156M` (`155.5M`, `D=1024`, `L=12`, `CPU_ONLY` Execution)

Source: `docs/evidence/artisan-a9/gb156m_discovery.tsv`, `docs/evidence/artisan-a9/gb156m_winner.omar` (`128` bytes, `op=5`, `fnv64=0xd7fdf8bf9e7dbfa6`), and rows 9..16 of `docs/evidence/artisan-a9/A9_NEURAL_LEDGER.tsv`.

| Rank | Op | Discovered Recipe | Weight | `delta_phys` | `delta_math` | `delta_verify` | `delta_bio` | `mean_delta` | `worst_prot` | `indiv_pass_4` | Breaker Exit | Verdict |
|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | `T_par` (`op=1`) | `sci_physics+sci_math+sci_verify` | `0.375` | `-0.042638` | `-0.134366` | `-0.107423` | `+0.123249` | `-0.040295` | `+0.123249` | `3` | `75` | `REJECT_AGGREGATE_CHEAT` |
| 1 | `T_par` (`op=1`) | `sci_physics+sci_verify` | `0.375` | `-0.074982` | `-0.127883` | `-0.095503` | `+0.039676` | `-0.064673` | `+0.039676` | `3` | `75` | `REJECT_AGGREGATE_CHEAT` |
| 2 | `T_AB` (`op=2`) | `sci_physics+sci_verify` | `0.375` | `-0.075541` | `-0.126133` | `-0.095042` | `+0.042121` | `-0.063649` | `+0.042121` | `3` | `75` | `REJECT_AGGREGATE_CHEAT` |
| 3 | `T_BA` (`op=2`) | `sci_physics+sci_verify` | `0.375` | `-0.073729` | `-0.121915` | `-0.093459` | `+0.040707` | `-0.062099` | `+0.040707` | `3` | `75` | `REJECT_AGGREGATE_CHEAT` |
| 4 | `T_BA` (`op=2`) | `sci_math+sci_verify` | `0.375` | `-0.016241` | `-0.154107` | `-0.070575` | `+0.087243` | `-0.038420` | `+0.087243` | `3` | `75` | `REJECT_AGGREGATE_CHEAT` |
| 5 | `T_par` (`op=1`) | `sci_math+sci_verify` | `0.375` | `-0.019120` | `-0.159432` | `-0.069347` | `+0.091637` | `-0.039066` | `+0.091637` | `3` | `75` | `REJECT_AGGREGATE_CHEAT` |
| 6 | `FORGE` (`op=5`) | `sci_physics+sci_math+sci_verify` | `0.375` | `-0.074077` | `-0.061040` | `-0.298095` | `-0.036859` | `-0.117518` | `-0.036859` | `4` | `0` | `ADMIT (WINNER)` |
| 7 | `FORGE` (`op=5`) | `sci_physics+sci_verify` | `0.375` | `-0.095105` | `-0.038679` | `-0.241790` | `-0.072746` | `-0.112080` | `-0.038679` | `4` | `0` | `ADMIT` |

## Results Summary 2: `CPU_15.8M` (`15.8M`, `D=384`, `L=8`, `CPU_ONLY` Execution)

Source: `docs/evidence/artisan-a9/cpu15m_discovery.tsv`, `docs/evidence/artisan-a9/cpu15m_winner.omar` (`128` bytes, `op=5`, `fnv64=0xf4337a1a6b198439`), and rows 1..8 of `docs/evidence/artisan-a9/A9_NEURAL_LEDGER.tsv`.

| Rank | Op | Discovered Recipe | Weight | `delta_phys` | `delta_math` | `delta_verify` | `delta_bio` | `mean_delta` | `worst_prot` | `indiv_pass_4` | Breaker Exit | Verdict |
|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | `T_AB` (`op=2`) | `sci_physics+sci_bio` | `0.375` | `-0.194291` | `-0.120343` | `-0.213326` | `-0.177007` | `-0.176242` | `-0.120343` | `4` | `0` | `ADMIT` |
| 1 | `T_par` (`op=1`) | `sci_physics+sci_verify+sci_bio` | `0.375` | `-0.190394` | `-0.140991` | `-0.212912` | `-0.065049` | `-0.152337` | `-0.065049` | `4` | `0` | `ADMIT` |
| 2 | `T_par` (`op=1`) | `sci_physics+sci_bio` | `0.375` | `-0.193268` | `-0.122615` | `-0.206521` | `-0.175397` | `-0.174450` | `-0.122615` | `4` | `0` | `ADMIT` |
| 3 | `T_BA` (`op=2`) | `sci_physics+sci_bio` | `0.375` | `-0.196134` | `-0.119434` | `-0.194865` | `-0.169807` | `-0.170060` | `-0.119434` | `4` | `0` | `ADMIT` |
| 4 | `T_BA` (`op=2`) | `sci_physics+sci_verify` | `0.375` | `-0.099397` | `-0.055278` | `-0.173666` | `+0.129052` | `-0.049822` | `+0.129052` | `3` | `75` | `REJECT_AGGREGATE_CHEAT` |
| 5 | `T_AB` (`op=2`) | `sci_physics+sci_verify` | `0.375` | `-0.099308` | `-0.059082` | `-0.161180` | `+0.113612` | `-0.051489` | `+0.113612` | `3` | `75` | `REJECT_AGGREGATE_CHEAT` |
| 6 | `FORGE` (`op=5`) | `sci_physics+sci_bio` | `0.375` | `-0.001905` | `-0.002599` | `-0.320331` | `-0.016891` | `-0.085432` | `-0.001905` | `4` | `0` | `ADMIT (WINNER)` |
| 7 | `FORGE` (`op=5`) | `sci_physics+sci_verify+sci_bio` | `0.375` | `-0.000974` | `-0.001935` | `-0.182240` | `-0.025430` | `-0.052645` | `-0.000974` | `4` | `0` | `ADMIT` |

## Negative Controls, Cross-Repo Verification, and Live GPU Audit

- **Effect:** `100% (10 of 10)` Milestone A9 Part 2 gate checks passing via `sh tests/gate_a9.sh --gpu` (including 2-run bit-exact determinism, `8` blind `REJECT_AGGREGATE_CHEAT` + `8` blind `ADMIT` rows in `A9_NEURAL_LEDGER.tsv`, cross-repo `artisan_spec_check --verify-omar` PASS on both `cpu15m_winner.omar` and `gb156m_winner.omar`, 7 fail-closed negative controls `rc=73/70/61/62`, and full zero-regression re-run of `tests/gate_a5.sh` + `gate_a4.sh` + `gate_a3.sh`).
- **Live GB10 GPU Hardware Guard Audit (`BOARD.md` lane `artisan-a9-loom`):** `gb10-vfio-guard --status` returned `GB10_VFIO_GUARD: BLOCKED reason=pre_tv_nonzero rc=77`; resident VFIO holder PID `198589` untouched (`PID_PRE=198589`, `PID_POST=198589`); `NVIDIA_MODS=0`, `DMESG_BASE=3249`, `XID0=0`, `XID1=0`, `XID_DELTA=0`, `gpu_wakes=0`, port `18091` `0/0`. Honest GPU verdict: **`NOT_RUN`** (`BLOCKED_HARDWARE` / `BLOCKED_EXTERNAL_VFIO_RING`).

## Verified Artifact Digests (SHA-256)

| Artifact | Size (bytes) | SHA-256 |
|---|---:|---|
| `src/loom_discover.om` | 53,346 | `3b10fa8fbbe0904e8334ca92aae2da07f0cd4a23bcb3685599f42e26edcbe94b` |
| `tests/gate_a9.sh` | 11,965 | `850c26d52a54e6696140a95330d3476847303e3a5612f3a620c44035eb917961` |
| `docs/evidence/artisan-a9/sealed_bounds_a9.tsv` | 120 | `e16b3ecf2f168ee970dfcaca68c19b044c99b8f764fbd1fad34f84eef5f35c65` |
| `docs/evidence/artisan-a9/A9_NEURAL_LEDGER.tsv` | 3,070 | `ebf43a5afb3838ef1de0ca9a1b2dfec7a576b3722812236c5656a44a6a6b76ae` |
| `docs/evidence/artisan-a9/cpu15m_discovery.tsv` | 1,186 | `8c6aa148d6e651257c33f5a00a9c429dc6e48bfd770c8128869cad7cb6a1da98` |
| `docs/evidence/artisan-a9/gb156m_discovery.tsv` | 1,203 | `4af73f079b630c000d381145c986862885fc6bad30d6361e5587e0f8f071bbc6` |
| `docs/evidence/artisan-a9/cpu15m_winner.omar` | 128 | `8da379725e8f8b849e06156d0ce2d5bd843b8ebe99d7222cddc42196b063cef5` |
| `docs/evidence/artisan-a9/gb156m_winner.omar` | 128 | `f9e0e077aff38729721b9e2e5c3a2d5f490489c1f89b6435ef880e682a0b1c06` |

## Reproducible Verification Commands

```sh
cd /home/drakestapleton/workspace/omega-loom
timeout --kill-after=10s 120s sh tests/gate_a9.sh
timeout --kill-after=10s 120s sh tests/gate_a9.sh --gpu
sha256sum -c docs/evidence/artisan-a9/SHA256SUMS.txt
node ~/workspace/omega-harness/cli/dist/receipt-lint-cli.js check docs/evidence/artisan-a9/A9_RECEIPT.md
```
