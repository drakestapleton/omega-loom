# Milestone M9 Tier-2 GB10_156M Cross-Register Qualification, Systems Telemetry, and SM121 Parity Receipt

Date: 2026-12-13
Repository: `omega-loom` (Pure Seeded OM-2)
Pinned Toolchain: `omc` (`6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173`), `omega-inspector` (`2b996a2f142ce66b74a3db24dfce50fe9047c922f028a19dae220ad8c14bf655`), `omega-helix/build/ollm-loom` (`3bbd80e7f101ebcd77bc397aafa52acfad163cd365df96a601037dc61d571a85`), unforked `omega-evidentia` (`2b4737d`, kernel `0e664d3d3f6fd46e84827787ae446e7ca0c2f436aebf121c8f967574a6057cc8`, cert `8c6b9a4f4d1cbcfc50d43217f2b771d53e9a4b2ddeb9db585552c3876b9fbc7e`)
Execution Scope: Live AArch64 Grace CPU execution of Tier-2 `GB10_156M` (`P_phys=155,476,992`, `P_eff=256,156,672`, `D=1024, L=12, V=4096`) qualification, cross-register behavioral comparison (`CPU_15.8M` vs `GB10_156M`), latency/RSS/sensor telemetry, and `M_centered` vs direct contraction. GB10 GPU verdict: `NOT_RUN` (`BLOCKED_HARDWARE` / `BLOCKED_EXTERNAL_VFIO_RING`, `gb10-vfio-guard --status` returned `pre_tv_nonzero rc=77`; resident VFIO holder PID `198589` untouched; `NVIDIA_MODS=0`; `XID_DELTA=0`; `gpu_wakes=0`).

## What This Unlocks

Milestone M9 scales `omega-loom` from the Tier-1 `CPU_15.8M` spine (`D=384, L=8`) to the frozen Tier-2 `GB10_156M` spine (`P_phys=155.5M`, `P_eff=256.2M`, `D=1024, L=12`) with strict cross-register honesty:

1. **Clean Tier-2 `GB10_156M` Strand Library (`7` External `OLLMSP02` Strands, `49,232 B` each, W4):** All 6 Science Council specialists (`sci_physics`..`sci_adversary`, `sid=101..106`) plus exact identity `zero_id.sp2` (`sid=107`) crystallized cleanly onto frozen `GB10_156M` (`base_h=0xa75f3d5e245dc449`), bound to `TOK_GB10_156M` (`merges4096.bin`), verified with 1-bit tamper rejection (`rc=61`), and locked in immutable `fixtures/m9_gb156m_6strand.oml` (`576 B`, permutation-identical).
2. **Fail-Closed Cross-Register Portability Refusals:** Copying `.sp2` strands or tokenizers across spines fails closed in both directions (`cpu15m` on `GB10_156M` `rc=62`, `gb156m` on `CPU_15.8M` `rc=62`, `TOK_CPU_15.8M` vs `TOK_GB10_156M` `rc=73` in `loom_gb10_qual` and `rc=72` in `loom_manifest`).
3. **Empirically Measured Cross-Register Behavioral Divergence:** Rather than assuming `CPU_15.8M` and `GB10_156M` agree behaviorally, M9 evaluates both spines on identical disjoint tail benchmarks (`7` tasks x `256` tokens). `GB10_156M` improves on **7/7** tasks (mean CE reduction `+0.853990` nats, 95% CI `[+0.678416, +1.029564]`, sealed Evidentia `OMEC01` cert `a21fbe45...`), whereas `CPU_15.8M` improves on only **2/7** and regresses on **5/7**, demonstrating **71.4% (5/7) cross-register sign divergence**.
4. **Systems Telemetry, `M_centered` Speedup, and Honest VFIO Gate:** Precomputed $M_{\text{centered}} \in \mathbb{R}^{1024 \times 1024}$ delivers **`3.970x` speedup** (`19,441 us` vs `77,184 us` direct contraction, `max_abs_diff = 0.000000000`), 6-strand post-trunk composition runs at **`P50=29 us / P95=29 us / P99=32 us`**, cold strand load at **`P50=129 us`**, warm switch at **`P50=1 us`**, peak RSS **`45,856 KiB`**, hardware power/energy sensors honestly reported as **`NOT_AVAILABLE_SENSOR`**, and live 48-SM GB10 parity honestly gated as **`BLOCKED_EXTERNAL_VFIO_RING (NOT_RUN)`** without disturbing PID `198589`.

## Pinned Artifacts and Tier-2 `GB10_156M` Strand Library

Zero `.ck`, `.sp`, or `.sp2` binary weight files are committed to git; external `GB10_156M` strands under `/home/drakestapleton/.local/share/omega-loom/strands/gb156m/` are verified strictly by path, byte size (`49,232 B`), `base_h=0xa75f3d5e245dc449`, Merkle FNV-64, 1-bit tamper `rc=61`, and FIPS 180-4 SHA-256.

| Artifact / Strand | Role | `sid` | Size (B) | `base_h` (`hex`) | FIPS 180-4 SHA-256 |
|---|---|---:|---:|---|---|
| `src/loom_gb10_qual.om` | Pure-OM-2 M9 qualification & parity guard engine | - | `27,263` | - | See `SHA256SUMS.txt` |
| `fixtures/m9_gb156m_6strand.oml` | Immutable `OMLOOM01` manifest (`K=6`, `GB10_156M`) | - | `576` | `0xa75f3d5e245dc449` | `2a91d9767022cb32288426dca7e7052b3a88dda6edcde97f5a6f7cf57977b4da` |
| `fixtures/m9_gb156m_probes.bin` | `OMLMPRB1` 4-probe x 7-strand `GB10_156M` dump | - | `1,311,192` | `0xa75f3d5e245dc449` | See `SHA256SUMS.txt` |
| `receipts/certs/m9_cross_register.omec` | Unforked Evidentia `OMEC01` cert (`SUPPORTED`, grade 2) | - | `512` | - | `4c4d342629694bcee456ccc7a8b8a2b2045a2c0ccc84e88683ccdd7d130dab82` |
| `gb156m/sci_physics.sp2` | Tier-2 Science Council strand (`f_exp=64, W4`) | `101` | `49,232` | `0xa75f3d5e245dc449` | `964533489ef293c4cb0d4ab5c45acf445621c70ac3ced654555e8149d8d56367` |
| `gb156m/sci_math.sp2` | Tier-2 Science Council strand (`f_exp=64, W4`) | `102` | `49,232` | `0xa75f3d5e245dc449` | `05ec9529ccf4cc518283e79ee804b027090e243a4b91193e7861f2bb44de881f` |
| `gb156m/sci_verify.sp2` | Tier-2 Science Council strand (`f_exp=64, W4`) | `103` | `49,232` | `0xa75f3d5e245dc449` | `73dfd6aae01d60df563f46d3d22f33f91965ec53616f9b71f11c6bc9fef9385f` |
| `gb156m/sci_bio.sp2` | Tier-2 Science Council strand (`f_exp=64, W4`) | `104` | `49,232` | `0xa75f3d5e245dc449` | `9c69ced90aeb285810b8182eeb3c9848fe23ef9ec6fd75c76d9ebbc9abe407a1` |
| `gb156m/sci_evidentia.sp2` | Tier-2 Science Council strand (`f_exp=64, W4`) | `105` | `49,232` | `0xa75f3d5e245dc449` | `1d904138d5f29fd5669638a8e4153abb1d72c0019fac211b46de65981c08d956` |
| `gb156m/sci_adversary.sp2` | Tier-2 Science Council strand (`f_exp=64, W4`) | `106` | `49,232` | `0xa75f3d5e245dc449` | `55b283c862fea59a1a4a2afb68094596ea52bbcd8be4beecf0d04e478365262a` |
| `gb156m/zero_id.sp2` | Exact all-zero `W_down` identity strand (`W4`) | `107` | `49,232` | `0xa75f3d5e245dc449` | `1b6e821715205770f9c73517e1aba02112275b1d2b6577a0914a4d71fb72626f` |

---

## Receipt Category 1: Ideal Mathematical Algebra (`IDEAL_ALGEBRA`)

Status: **`PASS`** (inherited from M3 Lean 4.36.0 mechanization: `227/227` theorems, `0 sorry`, `0 native_decide`, `axioms: [propext, Classical.choice, Quot.sound]`, `11/11` broken-model negative controls refuted; plus M9 executable verification of the Alternating Specialist Schedule Lower Bound $L_{\min} = 1 + (S - 1)\lceil P / C \rceil$ and $M_{\text{centered}} = W_{TE}^T P W_{TE}$ equivalence).
Epistemic State: `PROVED` (M3 Lean 4 core algebra) / `MEASURED` (M9 `GB10_156M` dimensional instantiation `D=1024, V=4096`).

- **Exact Post-Trunk Identity & Canonical Permutation Invariance:** For any frozen spine `(L, D, V)` including `GB10_156M` (`D=1024, V=4096`), sorting active strands by `(sid, strand_sha256)` makes multiset composition permutation-invariant and $A \oplus 0 = A$ exact.
- **Precomputed Centered-Logit Gram Equivalence:** $G^C(z) = D(z)^T P D(z) = H(z)^T (W_{TE}^T P W_{TE}) H(z) = H(z)^T M_{\text{centered}} H(z)$ reduces per-query complexity from $O(V D K + V K^2)$ to $O(D^2 K + D K^2)$, yielding a theoretical $V/D = 4096/1024 = 4.0\times$ FLOP reduction on `GB10_156M`.
- **Alternating Specialist Schedule Lower Bound:** Across $S$ alternating phases touching $P$ distinct specialists with cache capacity $C$ strands, any schedule incurs at least $L_{\min} = 1 + (S - 1)\lceil P/C \rceil$ cache-load epochs when $P > C$, and $L_{\min} = 1$ when $P \le C$.

---

## Receipt Category 2: Deterministic Executable Behavior (`DETERMINISTIC_EXECUTABLE`)

Status: **`PASS`** (AArch64 Grace CPU, pinned `omc`, `omega-inspector scan --strict --json src/loom_gb10_qual.om` -> `static_status=CLEAN`, `rc=0`, `call_cycles=0`, `param_over6=0`, `decl_after_fn=0`, `unbounded_while=0`, `reg_over=0`, `0` `.c`/`.h`/`.py` files).
Epistemic State: `MEASURED` (`disposition = ACTIVE`).

### 2.1 `GB10_156M` Algebra, Q28 Enclosure, `M_centered`, and Schedule Lower Bound

| Check | Measured Result | Status |
|---|---|---|
| 7 `GB10_156M` strands (`49,232 B`, W4, `base_h=0xa75f3d5e245dc449`) | `7/7` valid Merkle + SHA-256 + 1-bit tamper `rc=61` | `PASS` |
| `fixtures/m9_gb156m_6strand.oml` (`K=6`) | `576 B`, `manifest_sha256=33223c4c...`, fwd==rev `cmp` exit `0` | `PASS` |
| Exact Identity ($A \oplus \text{zero\_id}(w=1) = A$) on `GB10_156M` | `zero_id_0bit=1` (`0` differing bits across `4096` logits) | `PASS` |
| Permutation Invariance (6 strands fwd vs rev) on `GB10_156M` | `perm_0bit=1` (`0` differing bits across `4096` logits) | `PASS` |
| `Q28_OUTWARD_CERT` Vocab Enclosure on `GB10_156M` (`D=1024, V=4096`) | `4096 / 4096` (`100.0%` enclosed, zero float ops) | `PASS` |
| Precomputed `M_centered` vs Direct Contraction (`D=1024, V=4096, K=6`) | `Path A = 77,184 us`, `Path B = 19,441 us`, **`3.970009x`** speedup, `max_abs_diff = 0.000000000` (1-time precomp `8.661 s`) | `PASS` |
| Alternating Schedule Lower Bound (`S=4,P=6,C=1`; `S=4,P=6,C=2`; `S=5,P=7,C=3`; `S=4,P=6,C=20`) | `L_min = 19, 10, 13, 1` exact | `PASS` |

### 2.2 Actual Systems Measurements vs Design Targets (Strictly Separated)

| Metric | Actual Measured Value (Grace AArch64 CPU) | Design Target (Unclaimed on GPU) | Status |
|---|---|---|---|
| 6-Strand Post-Trunk Composition (`V=4096`, 64 trials) | `P50 = 29 us`, `P95 = 29 us`, `P99 = 32 us` (`34,483 ops/s`) | `< 5 ms` interactive budget | `MEASURED` |
| Cold Strand Disk Load + Merkle + W4 Unpack (`49,232 B`, 64 trials) | `P50 = 129 us`, `P95 = 137 us`, `P99 = 162 us` | `< 5 ms` cold switch | `MEASURED` |
| Warm In-Memory Strand Switch (`D=1024`, 64 trials) | `P50 = 1 us`, `P95 = 2 us`, `P99 = 4 us` | `< 50 us` warm switch | `MEASURED` |
| Peak Process RSS (`/proc/self/status` `VmHWM`) | `45,856 KiB` (`44.78 MiB`, incl. 32 MiB `W_TE` + 8 MiB `M_centered`) | `< 256 MiB` host qual budget | `MEASURED` |
| Sustained `GB10_156M` CPU `spchord` Throughput (`256` tok / `105 s`) | `2.438 tok/s` (single-threaded scalar CPU fallback) | Live 48-SM GB10 GPU throughput (`NOT_RUN`) | `MEASURED` |
| Hardware Power / Energy Sensors (`/sys/class/powercap`, `/sys/class/hwmon`) | **`NOT_AVAILABLE_SENSOR`** (`hwmon0/temp1_input = 66,300 mC` thermal only) | Watt/Joule telemetry (`NOT_AVAILABLE_SENSOR`) | `NOT_AVAILABLE_SENSOR` |
| Cache Residency (`6 x 49,232 B = 295.4 KiB`) | Fits Grace `1 MiB` L2 (`C=20`, `L_min=1`); overflows `64 KiB` L1D (`C=1`, `L_min=19`) | GB10 GPU `24 MiB` L2 residency (`NOT_RUN`, design target only) | `MEASURED` (CPU) / `NOT_RUN` (GPU) |
| GPU Wake Count | `gpu_wakes = 0` (`NVIDIA_MODS = 0`, `XID_DELTA = 0`) | Live 48-SM parity wake (`BLOCKED_EXTERNAL_VFIO_RING`) | `MEASURED` |

### 2.3 Mandatory M9 CLI Negative Controls (`0` Receipt Mutations)

| Binary | Flag / Check | Expected `rc` | Measured `rc` | Output / State |
|---|---|---:|---:|---|
| `build/loom_gb10_qual` | `--neg-cross-spine` | `62` | `62` | `cpu_on_gb10_rc=62 gb10_on_cpu_rc=62 state=INVALID_INPUT` |
| `build/loom_gb10_qual` | `--neg-bitflip` | `72` | `72` | `idx=32768 bit_mismatches=1 rc=72` |
| `build/loom_gb10_qual` | `--neg-tok-mismatch` | `73` | `73` | `cpu_on_gb10_rc=73 gb10_on_cpu_rc=73 state=INVALID_INPUT` |
| `build/loom_manifest` | `verify` with `TOK_CPU_15.8M` on `m9_gb156m_6strand.oml` | `72` | `72` | `LOOM_MANIFEST_FAIL rc=72` |

---

## Receipt Category 3: Cross-Target Numerical Agreement (`CROSS_TARGET_PARITY`)

Hardware Cross-Target Status: `NOT_RUN` (`BLOCKED_HARDWARE` / `BLOCKED_EXTERNAL_VFIO_RING`; GB10 GPU verdict: `NOT_RUN`, `XID_DELTA=0`)
Epistemic State: `UNTESTED` (`z_evid = 0`).

- **Live Safety Audit (under `BOARD.md` `CLAIM`/`RELEASE`, PID `198589` untouched):**
  - `gb10-vfio-guard --status` returned `GB10_VFIO_GUARD: BLOCKED reason=pre_tv_nonzero rc=77`.
  - `build/loom_gb10_qual gpu-parity` checked `/tmp/omega_vfio_kern.shm` (slice `0x08800000`, `< 256 MiB`) and exited fail-closed with `LOOM_GB10_GPU_PARITY BLOCKED_EXTERNAL_VFIO_RING reason=pre_tv_nonzero_or_shm_busy slice=0x08800000 rc=77`.
  - `NVIDIA_MODS = 0` (`lsmod | grep -c '^nvidia'`), `XID_DELTA = 0` (`0` NVRM Xid entries), `gpu_wakes = 0`.
- Per the M9 Honesty Rule, resident VFIO holder PID `198589` was NOT killed and zero GPU pass is claimed; 48-SM SM121 parity remains `BLOCKED_EXTERNAL_VFIO_RING (NOT_RUN)` until the external VFIO ring clears `pre_tv`.

---

## Receipt Category 4: Behavioral Agreement (`BEHAVIORAL_AGREEMENT`)

Status: **`MEASURED`** (empirical only; `promote_empirical_to_theorem = 0` in sealed Evidentia `OMEC01` certificate `receipts/certs/m9_cross_register.omec`, `cert_sha256 = a21fbe454961597481d3feedc5d40b77995c340f6efd56776fe5d8102225807d`, `evidence_grade = 2`, `proof_status = 1`, `outcome = SUPPORTED`).
Epistemic State: `MEASURED` (`disposition = ACTIVE`).

Evaluated on identical disjoint tail texts (`256` tokens each, encoded with each spine's own pinned tokenizer `TOK_CPU_15.8M` vs `TOK_GB10_156M`):

| Shared Benchmark (`256` tok tail) | `CPU_15.8M` Base CE | `CPU_15.8M` Delta | `GB10_156M` Base CE | `GB10_156M` Delta | Cross-Register Direction |
|---|---:|---:|---:|---:|---|
| `sci_physics_tail` | `9.781564` | `-0.468347` | `6.939342` | `-1.187592` | `SIGN_AGREE` (both improved) |
| `sci_math_tail` | `10.460152` | `+0.745966` | `7.398751` | `-0.888967` | `SIGN_DIVERGE` (CPU regressed, GB10 improved) |
| `sci_verify_tail` | `10.323575` | `-0.379466` | `6.655811` | `-0.854706` | `SIGN_AGREE` (both improved) |
| `sci_bio_tail` | `10.320504` | `+0.123565` | `7.369489` | `-0.893473` | `SIGN_DIVERGE` (CPU regressed, GB10 improved) |
| `sci_evidentia_tail` | `10.553470` | `+0.289689` | `7.733371` | `-0.416624` | `SIGN_DIVERGE` (CPU regressed, GB10 improved) |
| `sci_adversary_tail` | `8.612142` | `+0.005460` | `5.906627` | `-0.743283` | `SIGN_DIVERGE` (CPU regressed, GB10 improved) |
| `mixed6_chord_6s` (`0.5/0.4/0.35/0.25/0.2/0.15`) | `8.612142` | `+0.498181` | `5.906627` | `-0.993286` | `SIGN_DIVERGE` (CPU regressed, GB10 improved) |

Summary: `GB10_156M` improved on `7/7` tasks (`mean improvement = +0.853990` nats, 95% CI `[+0.678416, +1.029564]`), while `CPU_15.8M` improved on `2/7` and regressed on `5/7` (`mean delta = +0.116435` nats). Cross-register sign agreement is **`2/7 (28.6%)`**, empirically confirming that behavioral qualification MUST be re-measured per spine and never assumed across registers.

## `OM4D02` M9 Graph Shard

Source: `receipts/m9_om4d_shards.tsv` (`t_causal = 9`, `10` nodes, `9` edges, strict 12-column `OM4D02` schema). All 7 `GB10_156M` strands and `qual:m9_mcentered_d1024` are tagged `MEASURED` (`z_evid = 2`), while `qual:m9_sm121_vfio_parity` is strictly tagged `UNTESTED` (`z_evid = 0`, `BLOCKED_EXTERNAL_VFIO_RING`).
