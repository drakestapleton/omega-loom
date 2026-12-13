# Milestone M10 Scientific Crystallization Pipeline, Zero-Gradient Rank-1 Synthesis, 4-Way Retention Gate, and Rejected Experimental Archive Receipt

Date: 2026-12-13
Repository: `omega-loom` (`Pure Seeded OM-2`)
Pinned Compiler: `~/omega-mv/seed/out/omc` (`6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173`)
Pinned Unforked Proof Kernel: `omega-evidentia` patched `2b4737d2673162f284f9313be744973c45f6573e` (`evidentia_kernel` SHA-256 `0e664d3d3f6fd46e84827787ae446e7ca0c2f436aebf121c8f967574a6057cc8`; `evidentia_cert` SHA-256 `8c6b9a4f4d1cbcfc50d43217f2b771d53e9a4b2ddeb9db585552c3876b9fbc7e`; zero kernel forks)
Pinned Reference Binary: `omega-helix/build/ollm-loom` (`3bbd80e7f101ebcd77bc397aafa52acfad163cd365df96a601037dc61d571a85`)
Execution Scope: CPU-only live AArch64 Grace execution on frozen `CPU_15.8M` (`base_h = 0xa8c063795f3c9004`, `TOK_CPU_15.8M` `omega4096.bin`). Zero GPU or VFIO touch (`gpu_wakes = 0`); GB10 GPU verdict: `NOT_RUN` (`CPU_ONLY_M10`); `XID_DELTA`: `NOT_RUN`; `08_final_sealed.tok` untouched.

## What This Unlocks

Milestone M10 turns capability addition on a frozen language spine into a strict, fail-closed, immutable scientific gate that either admits verified gains, synthesizes exact rank-1 local edits without gradients, or preserves failed candidates as first-class negative evidence:

1. **Admitted New Combinatorial/Graph Capability (`sci_comb.sp2`, `sid=108`):** Directly motivated by Milestone M6 (where Equal-Budget Monolith B outperformed Hybrid F on unseen combinatorics/graph partition `04_heldout_families`), `sci_comb.sp2` is crystallized from held-out-disjoint combinatorial and 4D-graph `.om` code. It cuts `04_heldout_families` cross-entropy by **`-0.403550` nats** standalone (`4.822164 -> 4.418614`, beating Monolith B's `4.885755` by `-0.467141` nats) and **`-0.122940` nats** when composed with the 6-strand Science Council (`4.738331 -> 4.615391`), while clearing all 4 retention axes (`Artifact 1.000000`, `Routing 0.800000`, `Behavioral 0.999954`, `Compositional 1.004376`) and low Mobius interference (`|I_2| <= 0.000606`, `|I_3| <= 0.000040`, `R_max = 0.160724 <= 0.25`). It is admitted to `fixtures/m10_strand_registry.tsv` (`conductor_access = YES`) and sealed in `receipts/certs/m10_admitted_capability.omec` (`SUPPORTED`).
2. **Zero-Gradient Rank-1 Feature Synthesis From Identity Substrate (`rank1_synth.sp2`, `sid=110`):** Starting from exact additive identity `zero_id.sp2` ($A \oplus 0 = A$, `0.000000` delta), `loom_crystallize synth-all` analytically computes a single rank-1 readout row `W_down[43, :] = v^T` with zero gradient updates. Because ReLU feature `f0 = 43` is strictly active on Probe `2` (`phi[43] = 1.879414`) and identically `0.0` on Probes `0, 1, 3`, `rank1_synth.sp2` flips Probe `2` top-1 token `41 -> 46` inside `W_safe` (`R = 0.023997 <= 0.25`) with **`0` protected flips**, **`0.000000` (0-bit) protected logit delta**, and **`0.000000` (0-bit) reversibility** back to `zero_id.sp2`. Unseen-partition generalization is reported honestly (`-0.001688` to `+0.000232` nats across M6 partitions `03, 04, 06, 07`), so it is registered strictly as `ADMITTED_LOCAL_SYNTH` (`conductor_access = LOCAL_PROBE_ONLY`).
3. **Rejected Regressing Candidate Preserved as First-Class Negative Result (`cand_regressing.sp2`, `sid=109`):** A valid Merkle-signed candidate that collides with `sci_physics`'s centroid and injects high-amplitude anti-aligned bias (`R = 0.665382 > 0.25`) degrades `04_heldout_families` by `+0.515967` nats and fails Behavioral (`0.893096 < 0.95`) and Compositional (`0.889440 < 0.90`) retention despite `1.000000` Artifact retention. The gate denies conductor access (omitted from `fixtures/m10_strand_registry.tsv`), archives the binary externally under `/home/drakestapleton/.local/share/omega-loom/archive/cand_regressing.sp2`, logs the complete failure vector in `receipts/M10_REJECTED_ARCHIVE.tsv` and `receipts/m10_om4d_shards.tsv` (`disposition = REJECTED_ARCHIVE`), and seals `receipts/certs/m10_rejected_archive.omec` (`CONTRADICTED`).

## Pinned M10 Artifacts and Digests

No `.ck`, `.sp`, or `.sp2` binary weight files are committed to git; external strands and archived rejected binaries are stored under `/home/drakestapleton/.local/share/omega-loom/` and pinned strictly by path and FIPS 180-4 SHA-256.

| Artifact | Role | Size (B) | Audit / Verification | FIPS 180-4 SHA-256 |
|---|---|---:|---|---|
| `src/loom_crystallize.om` | Pure-OM-2 M10 crystallization, rank-1 synthesis & archive engine | `29,436` | `omega-inspector CLEAN` (`rc=0, call_cycles=0`) | `6e466de5c8065c4bf124063fd2a6219e98eb0ed0ac24b0b8a555f303a0d2a0bd` |
| `build/loom_crystallize` | Compiled AArch64 OM-2 binary (`omc` pinned) | `74,392` | bit-exact rebuild; `--selftest PASS` | `55982efab4294a0f85a089871c786ea65a93dd073337d788f574e54d3c776728` |
| `cpu15m/sci_comb.sp2` (external) | Admitted combinatorial/graph strand (`sid=108, f_exp=64, W4`) | `18,512` | Merkle FNV-64 OK; 4-way retention PASS | `397d4db763baffb3718dc4290e23156f92b327bafcc407dc8180ebf13e767ef9` |
| `cpu15m/rank1_synth.sp2` (external) | Zero-gradient rank-1 synthesized strand (`sid=110, f_exp=64, W4`) | `18,512` | Merkle FNV-64 OK; `0` protected flips | `d2e27b882039d8556c6357f93269bc2f1ed609b01245ee6ab096ca540a3c9e3e` |
| `archive/cand_regressing.sp2` (external) | Rejected regressing candidate (`sid=109, f_exp=64, W4`) | `18,512` | Merkle FNV-64 OK; `conductor_access=DENIED` | `9d0b773ede30f6b3aa52f2c91f54b22d003e8448635583a022b750c4fbac534b` |
| `fixtures/m10_strand_registry.tsv` | Immutable M10 strand registry (`9` rows, `0` regressing entries) | `1,630` | `cand_regressing` strictly absent | `e51e510cee0ba1ec91de4264e89ba92988d93de5b4300ca3c088b1055337da57` |
| `receipts/M10_CRYSTALLIZATION.tsv` | Full 3-experiment gate metrics, retention, interference & rank-1 audit | `2,063` | `27` rows x `8` cols | `8702e690265fa2e249ec810fa8f729f3ccc188dffb3d0125ee3ae57afd9b9ed8` |
| `receipts/M10_REJECTED_ARCHIVE.tsv` | Full rejected candidate failure vector & archive pointer | `436` | `disposition=REJECTED_ARCHIVE` | `7dc2d1164fa968f102e9a63a2cfc07a97aaaebafed81e62344be2ec8d7e5bf76` |
| `receipts/m10_om4d_shards.tsv` | `OM4D02` shard (`9 NODE, 6 EDGE`, `t_causal=10`) | `2,996` | `16` lines x `12` cols | `3738076cb96ef4b8d04b3bb20b6c379352598aa8e08fb61c5dd4e98a9e9734ae` |
| `receipts/certs/m10_admitted_capability.omec` | Evidentia `OMEC01` cert: `sci_comb` admission (`SUPPORTED`) | `512` | `evidentia_cert verify PASS` (`cert_sha256=98f0647c...`) | `1eb2f88bfecf86115d28e7e7c593e838e2024de91685fca9984036b6a9aeee4d` |
| `receipts/certs/m10_rejected_archive.omec` | Evidentia `OMEC01` cert: `cand_regressing` rejection (`CONTRADICTED`) | `512` | `evidentia_cert verify PASS` (`cert_sha256=20e2b617...`) | `5ac8992b7f61d37794d415d3f5327ddbd5cbf346c35e7f40dd727627b0d90847` |

---

## Receipt Category 1: Ideal Mathematical Algebra (`IDEAL_ALGEBRA`)

Status: **`PASS`** (M3/M4 Lean 4.36.0 mechanization `227/227` theorems with `#print axioms`, `sorry_count: 0`, `native_decide_count: 0`, `axioms: [propext, Classical.choice, Quot.sound]`, `negative_controls: 11 broken-model variants refuted` + unforked `omega-evidentia 2b4737d` kernel `fixtures/loom_m3_dual.omev` bound into both `OMEC01` certificates; zero theorem weakening; empirical M10 crystallization outcomes remain strictly Grade 2 `MEASURED`/`CONTRADICTED` and NEVER auto-promote to mathematical theorems).
Epistemic State: `PROVED` for M4 algebraic laws (`A + 0 = A`, rank-1 linearity, lossless reversibility); `MEASURED` / `CONTRADICTED` for empirical gate evaluations.

- **Exact Zero-Gradient Rank-1 Isolation:** For any `OLLMSP02` strand with `W_down[f, :] = 0` for all `f != f0` and `W_down[f0, :] = v^T`, the residual map is $\Delta z(z) = \phi_{f_0}(z) v$. Whenever $\phi_{f_0}(z_p) = 0$ on protected probe $z_p$, $\Delta z(z_p) = 0$ identically over $\mathbb{R}$ and in IEEE-754 binary64, guaranteeing zero protected logit perturbation. Choosing $v = \alpha (W_{TE}[t_{\text{new}}] - W_{TE}[t_{\text{old}}]) / \|W_{TE}[t_{\text{new}}] - W_{TE}[t_{\text{old}}]\|_2$ maximizes the target logit margin change per unit residual norm without any gradient step.
- **Immutability Invariant:** Appending a new admitted strand to the registry never mutates any existing strand's bytes or frozen trunk weights, so Artifact Retention is identically `1.000000`, while Routing, Behavioral, and Compositional retention are independent empirical quantities that can fail even when Artifact Retention is `1.000000` (demonstrated directly by Experiment 3).

---

## Receipt Category 2: Deterministic Executable Behavior (`DETERMINISTIC_EXECUTABLE`)

Status: **`PASS`** (CPU-only AArch64 Grace, pinned `omc` `6ac2b1e7...`, `omega-inspector scan --strict --json src/loom_crystallize.om` verdict `CLEAN`, `rc=0`, `call_cycles=0`, `param_over6=0`, `decl_after_fn=0`, `unbounded_while=0`, `reg_over=0`, zero `.c`/`.h`/`.py` compute files, zero `.ck`/`.sp`/`.sp2` files committed to git).
Epistemic State: `MEASURED` (`disposition = ACTIVE`).

### 2.1 Mandatory Negative Controls (Zero Receipt or Registry Mutation)

| Negative Control Flag | Expected `rc` | Measured `rc` | Receipt / Registry Mutations | Fail-Closed Guard Detail |
|---|---:|---:|---:|---|
| `--neg-mutate-existing` | `71` | `71` | `0` | Refuses overwriting immutable `sid=101` (`sci_physics`) in registry |
| `--neg-admit-regressing` | `72` | `72` | `0` | Refuses conductor admission for `cand_regressing` (`R = 0.665382 > 0.25`) |
| `--neg-drop-rejected` | `73` | `73` | `0` | Refuses silently discarding rejected candidate without archive record |

### 2.2 Unforked Evidentia `OMEC01` 3-Axis Certificates (`omega-evidentia 2b4737d`)

| Certificate | Claim ID | Outcome | Grade | Proof Status | `cert_sha256` |
|---|---|---|---:|---:|---|
| `receipts/certs/m10_admitted_capability.omec` | `M10_ADMITTED_CAPABILITY_SCI_COMB` | `1` (`SUPPORTED`) | `2` | `1` (`EVIDENTIA_VERIFIED`) | `98f0647c867974e37d7d572d2ba2ca6a8e4b35ae9e44e89caba966597a0bca49` |
| `receipts/certs/m10_rejected_archive.omec` | `M10_REJECTED_ARCHIVE_CAND_REGRESSING` | `2` (`CONTRADICTED`) | `2` | `1` (`EVIDENTIA_VERIFIED`) | `20e2b61714f5485b3fbb928bb81dfd346bd158ab8d7825099953a7584505c00b` |

---

## Receipt Category 3: Cross-Target Hardware Parity (`CROSS_TARGET_PARITY`)

Status: `NOT_RUN` (`CPU_ONLY_M10`; zero GPU or VFIO execution; `gpu_wakes = 0`; `XID_DELTA = NOT_RUN`).
Epistemic State: `UNTESTED` for GB10 SM121 GPU execution of M10 candidates; `MEASURED` for same-target AArch64 CPU parity between `loom_crystallize` W4 `OLLMSP02` serialization and `omega-helix/build/ollm-loom spchord` ingestion (all 3 candidates pass `ollm-loom` Merkle FNV-64 verification and execute live across 20 parallel `spchord` jobs with `0` errors).

---

## Receipt Category 4: Behavioral Agreement, 4-Way Retention, Rank-1 Synthesis, and Rejected Archive (`BEHAVIORAL_AGREEMENT`)

Status: **`PASS`** (`MEASURED` / `CONTRADICTED`; empirical results NEVER auto-promote to mathematical theorems).

### 4.1 Experiment 1 vs Experiment 3: Complete Crystallization Gate Summary (`CPU_15.8M`)

| Candidate | `sid` | `04_heldout_families` CE (`w=1.0`, Base `4.822164`) | `Pool_6 + Cand` on `04` (Pool_6 `4.738331`) | Artifact Ret (`>=1.00`) | Routing Ret (`>=0.70`) | Behavioral Ret (`>=0.95`, `06`) | Compositional Ret (`>=0.90`, `07`) | Max Pair `\|I_2\|` (`<=0.05`) | Max Triple `\|I_3\|` (`<=0.01`) | Max Amp `R` (`<=0.25`) | Gate Verdict / Access |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| `sci_comb.sp2` | `108` | **`4.418614`** (`-0.403550`) | **`4.615391`** (`-0.122940`) | `1.000000` | `0.800000` | `0.999954` | `1.004376` | `0.000606` | `0.000040` | `0.160724` | **`ADMITTED`** / `YES` |
| `cand_regressing.sp2` | `109` | **`5.338131`** (`+0.515967`) | `FAIL` | `1.000000` | `0.700000` (collision) | **`0.893096`** (`FAIL`) | **`0.889440`** (`FAIL`) | **`0.204533`** (`FAIL`) | **`0.035783`** (`FAIL`) | **`0.665382`** (`FAIL`) | **`REJECTED_ARCHIVE`** / `DENIED` |

### 4.2 Experiment 2: Zero-Gradient Rank-1 Feature Synthesis (`rank1_synth.sp2`, `sid=110`)

- **Identity Substrate Check (`zero_id.sp2`, `sid=107`):** `max_residual_norm = 0.000000`, `0` flips across all 4 probes ($A \oplus 0 = A$).
- **Analytical Synthesis Parameters (Zero Gradient Steps):** Isolated ReLU feature `f0 = 43`, target Probe `2` (`phi[43] = 1.879414`, `phi[43] = 0.0` on Probes `0, 1, 3`), base top-1 token `41`, runner-up token `46` (`gap = 1.175071` logits).
- **Live Verification on `fixtures/m1_cpu15m_probes.bin`:**
  - Target Probe `2`: exact top-1 behavioral flip **`41 -> 46`**, amplitude **`R = 0.023997 <= 0.25`** (strictly inside `W_safe`).
  - Protected Probes `0, 1, 3`: **`0` protected flips**, **`0.000000` (0-bit) max logit delta**.
  - Reversibility back to `zero_id.sp2`: **`0.000000` (0-bit exact)**.
- **Honest Generalization on Unseen M6 Partitions (`ollm-loom spchord`, `w=1.0`, `08_final_sealed.tok` untouched):**

| Unseen Partition | Frozen Base `A` CE (nats) | `rank1_synth.sp2` (`w=1.0`) CE (nats) | Delta CE (nats) | Honest Interpretation |
|---|---:|---:|---:|---|
| `03_heldout_examples` | `4.097027` | `4.096224` | `-0.000803` | Near-zero bounded spillover |
| `04_heldout_families` | `4.822164` | `4.820476` | `-0.001688` | Near-zero bounded spillover |
| `06_retention` | `3.606489` | `3.606107` | `-0.000382` | Near-zero bounded spillover |
| `07_composition` | `4.206968` | `4.207200` | `+0.000232` | Near-zero bounded spillover |

Because a single-probe analytical rank-1 readout provides surgical local control rather than broad domain generalization, `rank1_synth.sp2` is registered honestly as `ADMITTED_LOCAL_SYNTH` with `conductor_access = LOCAL_PROBE_ONLY`.
