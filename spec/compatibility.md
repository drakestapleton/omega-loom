# Spine-Binding Compatibility, Portable Capability Trees, and 4-Way Retention

Version: 1
Status: Normative (Milestone M0)
Owner: `omega-loom` (`Pure Seeded OM-2`)
License: `Apache-2.0 WITH LLVM-exception`

## 1. Strict Spine-Binding Rules

An `OLLMSP02` strand is mathematically meaningful ONLY on the exact frozen trunk (`OLLMCK01`/`OLLMCK02`/`OLLMCK03`) and tokenizer against which its $W_{down}$ weights were crystallized. Loading a strand onto a different spine, geometry, or tokenizer silently corrupts latent projections and is prohibited fail-closed.

Compatibility is evaluated across all 11 mandatory dimensions:

| # | Dimension | Binary / Artifact Source | Exact Compatibility Requirement | Failure Classification / Exit Code |
|---:|---|---|---|---|
| 1 | `base_h` | `OLLMSP02` header offset `8` (`u64`) vs spine `osp_basehash(bl, fz)` | Bitwise `u64` equality against FNV-1a 64-bit hash over `(V, T, D, H, F, L[, LP, LC, NP if NP > 1])` plus all frozen trunk parameters `ow[0..fz)`. | `INCOMPATIBLE_BASE_H` (`rc=62`) |
| 2 | `L` | `OLLMSP02` header offset `16` (`u64`) vs spine physical layers `og[5]` | Exact integer equality `strand.L == spine.L`. | `INCOMPATIBLE_SHAPE` (`rc=62`) |
| 3 | `D` | `OLLMSP02` header offset `24` (`u64`) vs spine hidden width `og[2]` | Exact integer equality `strand.D == spine.D`. | `INCOMPATIBLE_SHAPE` (`rc=62`) |
| 4 | `qbits` | `OLLMSP02` header offset `48` (`u64`) and `pbytes` offset `56` | `qbits` MUST be `64` (raw `f64`) or `4` (20-byte block-32 `W4`), and `pbytes` MUST equal `8*D + (8*f_exp*D if qbits==64 else 20*ceil(f_exp*D/32))`. | `INVALID_FORMAT` (`rc=60`) |
| 5 | `tokenizer_sha256` | Pinned tokenizer binary SHA-256 vs manifest / capability spec | Exact 64-hex FIPS 180-4 SHA-256 equality (guards against vocabulary permutation even when `V` matches, e.g. `V=4096`). | `INCOMPATIBLE_TOKENIZER` (`rc=62`) |
| 6 | `f_exp` | `OLLMSP02` header offset `32` (`u64`) | Must satisfy `1 <= f_exp <= OSP2_MAXF` (`640`), matching feature width of `sp2_feat_oa`. | `INVALID_FORMAT` (`rc=60`) |
| 7 | `sid` | `OLLMSP02` header offset `40` (`u64`) | Immutable strand ID seeding `seed = sid * 1000003 + (f + 1) * 65537` in `sp2_feat_oa`. Must match manifest `sid[]` and Merkle header digest. | `INVALID_MANIFEST` / `rc=61` |
| 8 | `composition_op` | Policy / manifest operator contract | Must match exact post-trunk residual operator `z' = z + sum_i w_i * W_down_i * ReLU(W_up(sid_i) * z)`. Mid-trunk or incompatible operators are never mixed silently. | `INCOMPATIBLE_OP` (`rc=62`) |
| 9 | `wire_format` | `OLLMSP02` magic offset `0`, header FNV-64 offset `72`, payload FNV-64 offset `64`, EOF | Magic MUST equal `3616478819487861839` (`"OLLMSP02"` LE), file length MUST equal `80 + pbytes`, header FNV-1a over `[0..72)` MUST match offset `72`, payload FNV-1a over `[80..EOF)` MUST match offset `64`, and file SHA-256 MUST match manifest. | `INVALID_FORMAT` (`rc=60`) or `MERKLE_TAMPER` (`rc=61`) |
| 10 | `behavioral_tests` | Pinned competence + safety probe receipt bound to `(base_h, tokenizer_sha256, strand_sha256)` | Standalone strand MUST pass its declared minimum behavioral competence and safety regression checks before admission to an active composition pool. | `BEHAVIORAL_REJECTED` |
| 11 | `interference_links` | `OM4D02` graph compatibility and interference edges | Compatibility status (`COMPATIBLE`, `INCOMPATIBLE_BASE_H`, `INCOMPATIBLE_SHAPE`) and measured Gram/Mobius interference links MUST be recorded explicitly in the epistemic graph. | `MISSING_GRAPH_LINK` / `INTERFERENCE_ALERT` |

### 1.1 Exact Spine Physical vs Loop-Unrolled Parameter Reporting

`OLLMCK01`/`02`/`03` checkpoints may use looped-core execution (`NP > 1`, applying `LC` core layers starting at `LP` for `NP` passes, giving effective layer applications `LV = L + LC * (NP - 1)`). Every compatibility inventory and manifest MUST report BOTH:

- **Physical parameter count $P_{phys}$:** Exact count of stored weight parameters decoded from `(V, T, D, H, F, L)`:
  $$P_{phys} = V D + T D + L (4 D^2 + 2 D F + 2 D) + D$$
- **Loop-unrolled effective parameter count $P_{eff}$:** Exact count of layer-application weights traversed during forward execution when `NP > 1`:
  $$P_{eff} = V D + T D + L_V (4 D^2 + 2 D F + 2 D) + D$$

When `NP <= 1`, $L_V = L$ and $P_{eff} = P_{phys}$. Conflating $P_{phys}$ and $P_{eff}$ is prohibited.

### 1.2 Exact `OLLMSP02` Header Layout (80 Bytes, Little-Endian)

Verified directly against `/home/drakestapleton/workspace/omega-helix/native/spiral.om`:

| Offset | Size | Type | Field | Semantics |
|---:|---:|---|---|---|
| `0` | 8 | `u64` | `magic` | `3616478819487861839` (`0x323050534d4c4c4f`, ASCII `"OLLMSP02"` LE) |
| `8` | 8 | `u64` | `base_h` | Frozen trunk `osp_basehash(L, fz)` |
| `16` | 8 | `u64` | `L` | Physical layer count of bound spine |
| `24` | 8 | `u64` | `D` | Hidden dimension of bound spine |
| `32` | 8 | `u64` | `f_exp` | Sparse feature expansion width (`1..640`) |
| `40` | 8 | `u64` | `sid` | Deterministic strand ID (`sp2_feat_oa` seed) |
| `48` | 8 | `u64` | `qbits` | Payload quantization (`64` = raw `f64`, `4` = 20B block-32 `W4`) |
| `56` | 8 | `u64` | `pbytes` | Exact byte length of payload following the 80-byte header (`centroid[D*8B] + W_down`) |
| `64` | 8 | `u64` | `payload_fnv64` | FNV-1a 64-bit hash over bytes `[80 .. 80 + pbytes)` |
| `72` | 8 | `u64` | `header_fnv64` | FNV-1a 64-bit hash over header bytes `[0 .. 72)` |

## 2. Portable Logical Capability Tree

Because `.sp2` weights are strictly spine-bound (`base_h` + `L` + `D`), long-lived capabilities MUST be organized as a **Portable Logical Capability Tree** that separates the spine-independent specification from spine-specific compiled artifacts:

```text
capabilities/
  <capability_id>/
    capability.spec          # Spine-independent capability contract (source of truth)
    probes/                  # Pinned behavioral competence + safety probes (SHA-256 locked)
    cpu/                     # Artifacts crystallized for Tier-1 CPU anchor spine (15.8M base_h)
      <capability_id>.sp2
      OMLOOM01.manifest
      receipt_cpu.tsv
    gb10/                    # Artifacts crystallized for Tier-2 GB10 anchor spine (156M base_h)
      <capability_id>.sp2
      OMLOOM01.manifest
      receipt_gb10.tsv
```

### 2.1 `capability.spec` Contract

`capability.spec` is the portable source of truth and MUST specify:
- `capability_id`: canonical lowercase slug (`[a-z0-9_-]+`).
- `domain_contract`: exact scope, expected inputs/outputs, and non-goals.
- `corpus_sha256[]`: pinned crystallization data digests.
- `probe_suite_sha256`: pinned behavioral evaluation & safety probe digest.
- `target_f_exp` and `allowed_qbits`: crystallization hyperparameters.
- `retention_thresholds`: minimum required scores across all 4 retention dimensions (Section 3).
- `spine_bindings`: explicit table mapping each supported anchor (`cpu`, `gb10`) to its verified `(base_h, tokenizer_sha256, strand_sha256, status)`.

### 2.2 Cross-Spine Migration Rule

Moving a capability from `cpu/` (`15.8M`) to `gb10/` (`156M`, live GB10 GPU execution `NOT_RUN` in CPU-only M0-M8) or to a future upgraded spine NEVER copies `.sp2` binaries across spines. Migration MUST re-crystallize a fresh `.sp2` from `capability.spec` on the target spine, pass all 11 compatibility checks, and report the full 4-way retention scorecard against the prior spine binding.

## 3. Four-Way Retention Metrics

Every spine migration, strand update, or multi-strand pool expansion MUST measure and publish all four orthogonal retention metrics independently (collapsing them into one composite score is prohibited):

| # | Metric | Exact Definition | Failure Mode Caught |
|---:|---|---|---|
| 1 | **Artifact Retention** | Fraction of capabilities whose target artifact passes 100% of structural/cryptographic checks (`OLLMSP02` Merkle FNV-64, FIPS SHA-256, `base_h`, `L`, `D`, `tokenizer_sha256`, `OMLOOM01` validity). | Silent corruption, stale `base_h`, tokenizer drift, missing files. |
| 2 | **Routing Retention** | Top-K selection recall and centroid cosine-margin preservation on canonical routing probes when the strand is evaluated inside the full pool (`sp2_route_apply`). | Level-3 router hijacking, centroid collapse, or strand starvation when new capabilities are added. |
| 3 | **Behavioral Retention** | Standalone task accuracy, calibration, and safety-probe pass rate on the pinned held-out suite (`probes/`) compared against the capability baseline. | Distillation/re-crystallization loss or regression on standalone domain competence. |
| 4 | **Compositional Retention** | Multi-strand joint competence, worst-case certified margin $B_{ab} - \varepsilon_{ab}^{exec}$, Gram/Mobius interference stability, and projection pressure $P_{proj}$ when composed with peer strands. | Pairwise or higher-order interference ($|S| \ge 2$) that only manifests during simultaneous strand composition. |

## 4. Rejected-Strand Experimental Archive

Rejected strands are high-value negative scientific evidence and MUST NEVER be silently deleted, overwritten, or omitted from manifests:

1. Any `.sp2` artifact rejected for incompatibility (`rc=60/61/62`), behavioral failure, certified safety violation, excessive interference, or adversarial failure is recorded in the immutable rejected-strand archive (`archive/rejected/` or immutable rejection TSV ledger).
2. Every archive entry MUST preserve:
   - `strand_sha256`, `sid`, `base_h`, `L`, `D`, `f_exp`, `qbits`, and `capability_id`.
   - Exact rejection code (`INCOMPATIBLE_BASE_H`, `INCOMPATIBLE_SHAPE`, `MERKLE_TAMPER`, `CERTIFIED_VIOLATION`, `ADVERSARIAL_FAIL`, `INTERFERENCE_COLLISION`).
   - Bound measured evidence (Gram entries, Mobius $I(S)$, margin violation, or adversarial counterexample SHA-256).
   - `OM4D02` epistemic state (`MEASURED` or `CONTRADICTED`) with explicit disposition `REJECTED_ARCHIVE`.
3. Active composition loaders MUST verify that no strand in `OMLOOM01.strand_sha256[]` carries an active `REJECTED_ARCHIVE` or `QUARANTINED` disposition unless explicitly executing a controlled negative-control test.
