# Milestone M0 Binary, Compatibility, and Evidentia Capability Inventory Receipt

Date: 2026-12-13
Repository: `omega-loom` (Pure Seeded OM-2)
Execution Scope: CPU-only live disk binary decode and audit (zero GPU or VFIO execution; GB10 GPU verdict: `NOT_RUN` in M0; Lean 4 M4+ proofs: `NOT_RUN` in M0)
Epistemic State: `MEASURED` (`disposition = ACTIVE`)

## What This Unlocks

Before writing any composition or routing kernel in `omega-loom`, Milestone M0 measured every real checkpoint, tokenizer, and `OLLMSP02` strand on disk directly using a Pure Seeded OM-2 binary auditor (`src/loom_inventory.om`) and independently audited `omega-evidentia v1.0.0` across all 31 planned proof obligations. This immediately caught four real compatibility facts that would have caused silent latent corruption if assumed instead of measured:

1. **Exact Resolution of the `156M` vs `256M` Tier-2 Parameter Count:** Decoding `sft_v2/ck/sft_best.ck` directly from binary headers proves it stores **`155,476,992` physical unique parameters (~155.5M)** across `L=12` physical layers (`D=1024, F=4096, V=4096, T=256, f64`) with looped core `LP=2, LC=8, NP=2`, which unrolls to `LV=20` layer applications and **`256,156,672` loop-unrolled effective parameters (~256.2M)**. Similarly, the Tier-1 CPU anchor (`omega-llm-15.8m-om2.ck` -> `synth_v2_promoted.ck`) stores **`15,833,472` physical parameters** (`L=8, LP=2, LC=4, NP=3`) and unrolls to `LV=16` applications and **`29,995,392` effective parameters**.
2. **Real Live Spine Drift Across the 18 On-Disk `.sp2` Strands:** All 18 `.sp2` strands pass header and payload FNV-1a 64 Merkle verification (`18/18`), yet ONLY **1 of 18** (`synth.sp2`) matches the current Tier-1 `CPU_15.8M` anchor's `base_h` (`0xa8c063795f3c9004`), and **0 of 18** match the Tier-2 `GB10_156M` anchor's `base_h` (`0xa75f3d5e245dc449`). The other 8 `8x384` strands belong to historical promoted trunks (`repair_v2_promoted.ck` and `champ_r17_p21_h2315347.ck`, with 6 legacy strands also sharing `sid=1`), and the 2 `12x1024` strands (`gen3_156m_om2_v1.sp2`, `gen3_156m_om2_v2.sp2`) belong to earlier pretrain and ORX phase-1 trunks rather than `sft_v2/ck/sft_best.ck`.
3. **Tokenizers Are NOT Byte-Identical:** Both `omega4096.bin` (Tier-1 CPU) and `merges4096.bin` (Tier-2 GB10) are valid `15,384`-byte `OLLMBPE1` (`V=4096`) files, but they have distinct merge tables and distinct SHA-256 digests (`889fe7f7...` vs `4fd61161...`, differing starting at byte offset 16). They cannot be interchanged.
4. **Honest `omega-evidentia v1.0.0` Proof Boundary:** Across 31 planned Loom obligations in 5 proof modules, `11` are genuinely dual-checkable (`EVIDENTIA_SUPPORTED_DUAL`) and `20` require full Lean 4 (`LEAN_ONLY_EVIDENTIA_UNSUPPORTED`) due to real/matrix/Finset/nonlinear/quantified syntax outside `v1.0.0`. Zero theorems will be weakened to chase fake dual badges.

## 1. Exact Decoded Checkpoint and Tokenizer Inventory

Source: `receipts/M0_CHECKPOINT_INVENTORY.tsv` (emitted directly by `build/loom_inventory`, verified bit-for-bit against independent `sha256sum` and `omega-helix` `osp_basehash`).

Parameter formulas decoded directly from `omega-helix/native/model.om` and `omega-helix/native/ckpt.om`:
- Layer stride: `LSTR = 4 * D^2 + 2 * D * F + 2 * D`
- Frozen trunk prefix hashed by `osp_basehash(L, GF)`: `GF = V * D + T * D + L * LSTR`
- Physical stored parameters: `P_phys = GF + D` (file size for `OLLMCK01`/`02`/`03` = `hl + 24 * P_phys`, storing `f64` pools `params, m, v`)
- Effective layer applications: `LV = L + LC * (NP - 1)` when `NP > 1`, else `L`
- Loop-unrolled effective parameters: `P_eff = V * D + T * D + LV * LSTR + D`

| Artifact ID | Tier | Magic / Layout | File Bytes | Geometry (`V/T/D/H/F/L`, `LP/LC/NP -> LV`) | `P_phys` | `P_eff` | `base_h` (`u64` / hex) | FIPS 180-4 SHA-256 (prefix) | FNV OK |
|---|---|---|---:|---|---:|---:|---|---|---:|
| `CPU_15.8M` | `TIER1_CPU_ANCHOR` | `OLLMCK03` / `f64` | `380,003,472` | `4096/256/384/12/1536/8`, `2/4/3 -> 16` | `15,833,472` | `29,995,392` | `12159828366840336388` (`0xa8c063795f3c9004`) | `4139c5fb673b936a...` | `1` |
| `GB10_156M` | `TIER2_GB10_ANCHOR` | `OLLMCK03` / `f64` | `3,731,447,952` | `4096/256/1024/16/4096/12`, `2/8/2 -> 20` | `155,476,992` | `256,156,672` | `12060425801667822665` (`0xa75f3d5e245dc449`) | `a34f66ec56f7db4b...` | `1` |
| `TIER0_SCI_PHYSICS` | `TIER0_OMG_CONTROL` | `OLLMCK02` / `f64` | `13,593,720` | `256/64/128/4/256/4`, `0/0/0 -> 4` | `566,400` | `566,400` | `11984654944503852314` (`0xa6520c2cb2c7ed1a`) | `c5c22a6b85483844...` | `1` |
| `TIER0_SCI_MATH` | `TIER0_OMG_CONTROL` | `OLLMCK02` / `f64` | `13,593,720` | `256/64/128/4/256/4`, `0/0/0 -> 4` | `566,400` | `566,400` | `625663163288419479` (`0x08aecd5504da7c97`) | `0b9e7683b492c606...` | `1` |
| `TIER0_SCI_VERIFY` | `TIER0_OMG_CONTROL` | `OLLMCK02` / `f64` | `13,593,720` | `256/64/128/4/256/4`, `0/0/0 -> 4` | `566,400` | `566,400` | `10864435149879439213` (`0x96c63a34e1d4ef6d`) | `5e0f1b5878b53d19...` | `1` |
| `TIER0_SCI_BIO` | `TIER0_OMG_CONTROL` | `OLLMCK02` / `f64` | `13,593,720` | `256/64/128/4/256/4`, `0/0/0 -> 4` | `566,400` | `566,400` | `7498406205920413194` (`0x680fb0b74d78860a`) | `e4d9414a35a7a84b...` | `1` |
| `TIER0_SCI_EVIDENTIA` | `TIER0_OMG_CONTROL` | `OLLMCK02` / `f64` | `13,593,720` | `256/64/128/4/256/4`, `0/0/0 -> 4` | `566,400` | `566,400` | `11547266660343655832` (`0xa04021d8f87ead98`) | `cdc8ea074e67bc3a...` | `1` |
| `TIER0_SCI_ADVERSARY` | `TIER0_OMG_CONTROL` | `OLLMCK02` / `f64` | `13,593,720` | `256/64/128/4/256/4`, `0/0/0 -> 4` | `566,400` | `566,400` | `7114014672053700984` (`0x62ba0ea70ead8978`) | `45c92116d7e17467...` | `1` |
| `AUX_15.8M_REPAIR_V2` | `AUX_TIER1_PROVENANCE` | `OLLMCK03` / `f64` | `380,003,472` | `4096/256/384/12/1536/8`, `2/4/3 -> 16` | `15,833,472` | `29,995,392` | `5701954885984073625` (`0x4f2169c230623799`) | `919021d671dd642c...` | `1` |
| `AUX_15.8M_CHAMP_R17` | `AUX_TIER1_PROVENANCE` | `OLLMCK03` / `f64` | `380,003,472` | `4096/256/384/12/1536/8`, `2/4/3 -> 16` | `15,833,472` | `29,995,392` | `1418063850150510039` (`0x13adf98ef90b3dd7`) | `9cf78df04100da06...` | `1` |
| `TOK_CPU_15.8M` | `TIER1_CPU_TOKENIZER` | `OLLMBPE1` / `u16_merges` | `15,384` | `V=4096` (3,840 merges) | `0` | `0` | `9247526734835554397` (`0x8055d091e0cd185d`) | `889fe7f7a44c737e...` | `1` |
| `TOK_GB10_156M` | `TIER2_GB10_TOKENIZER` | `OLLMBPE1` / `u16_merges` | `15,384` | `V=4096` (3,840 merges) | `0` | `0` | `16603937219792882854` (`0xe66d08ee12a44ca6`) | `4fd61161e6903eb7...` | `1` |

Resolved symlinks (via Pure-OM-2 `readlnk`):
- `/home/drakestapleton/.local/opt/ollm/omega-llm-15.8m-om2.ck` -> `/home/drakestapleton/work/omega-droids-train/ck/synth_v2_promoted.ck`
- `/home/drakestapleton/.local/opt/ollm/omega4096.bin` -> `/home/drakestapleton/work/ollm-loop-20261121/data/omega4096.bin`

Full 64-hex SHA-256 digests for all checkpoints, tokenizers, and strands are recorded verbatim in `receipts/M0_CHECKPOINT_INVENTORY.tsv`, `receipts/M0_COMPATIBILITY_MATRIX.tsv`, and `receipts/m0_om4d_shards.tsv`.

## 2. Live `.sp2` Strand Compatibility Matrix and `base_h` Groupings

Source: `receipts/M0_COMPATIBILITY_MATRIX.tsv` (18 live `.sp2` files dynamically discovered via `getdnts` across `/home/drakestapleton/.local/share/omega-droids/strands/` [16 files] and `/home/drakestapleton/work/omega_principia_1/rung1/gen3_156m/sp2/` [2 files]). All 18 strands passed header FNV-1a 64 (`hdr_fnv_ok=1`), payload FNV-1a 64 (`pay_fnv_ok=1`), and exact W4 block-32 byte-length checks (`merkle_ok=1`).

| `base_h` Group (`hex`) | Shape (`L x D`, `f_exp`, `qbits`) | Count | Strands (`sid`) | vs `CPU_15.8M` Anchor | vs `GB10_156M` Anchor | Matched Live Spine |
|---|---|---:|---|---|---|---|
| `0xa8c063795f3c9004` | `8 x 384`, `64`, `W4` | `1` | `synth.sp2` (`sid=2`) | **`COMPATIBLE`** | `INCOMPATIBLE_SHAPE` | `CPU_15.8M` |
| `0x4f2169c230623799` | `8 x 384`, `64`, `W4` | `1` | `repair.sp2` (`sid=1`) | `INCOMPATIBLE_BASE_H` | `INCOMPATIBLE_SHAPE` | `AUX_15.8M_REPAIR_V2` |
| `0x13adf98ef90b3dd7` | `8 x 384`, `64`, `W4` | `7` | `droid_cert_head` (`2`), `droid_mrmoe_router` (`1`), `droid_om2_pure` (`1`), `droid_omega_trace` (`1`), `om2_fullprog_rlvr2` (`1`), `refinery_math` (`1`), `worktree_omk_traces` (`1`) | `INCOMPATIBLE_BASE_H` | `INCOMPATIBLE_SHAPE` | `AUX_15.8M_CHAMP_R17` |
| `0x41dd37753eb7bf0a` | `16 x 384`, `32`, `W4` | `1` | `eng_omega.sp2` (`sid=1`) | `INCOMPATIBLE_SHAPE` | `INCOMPATIBLE_SHAPE` | `UNMATCHED_EXTERNAL_SPINE` |
| `6` distinct Tier-0 hashes | `4 x 128`, `32`, `W4` | `6` | `sci_physics` (`1`), `sci_math` (`1`), `sci_verify` (`1`), `sci_bio` (`4`), `sci_evidentia` (`5`), `sci_adversary` (`6`) | `INCOMPATIBLE_SHAPE` | `INCOMPATIBLE_SHAPE` | 1-to-1 match with `TIER0_SCI_*` (`566,400` params) |
| `0xaf67d3fa8e4b2a4c` | `12 x 1024`, `64`, `W4` | `1` | `gen3_156m_om2_v1.sp2` (`sid=1`) | `INCOMPATIBLE_SHAPE` | `INCOMPATIBLE_BASE_H` | `UNMATCHED_EXTERNAL_SPINE` (Dec 10 pretrain) |
| `0x0dbca472fa11c134` | `12 x 1024`, `64`, `W4` | `1` | `gen3_156m_om2_v2.sp2` (`sid=1`) | `INCOMPATIBLE_SHAPE` | `INCOMPATIBLE_BASE_H` | `UNMATCHED_EXTERNAL_SPINE` (Dec 11 ORX phase-1) |

Totals against canonical anchors:
- **`CPU_15.8M`:** `1` `COMPATIBLE`, `8` `INCOMPATIBLE_BASE_H`, `9` `INCOMPATIBLE_SHAPE`.
- **`GB10_156M`:** `0` `COMPATIBLE`, `2` `INCOMPATIBLE_BASE_H`, `16` `INCOMPATIBLE_SHAPE`.
- **SID Collision Finding:** Six of the seven `AUX_15.8M_CHAMP_R17` strands share identical `sid=1` (meaning identical deterministic `W_up` sparse projection features if naively composed together). `OMLOOM01` canonical `(sid, strand_sha256)` manifests and M1+ crystallization will assign distinct `sid` values per capability on a common frozen spine.

## 3. `OM4D02`-Compatible M0 Graph Shard

Source: `receipts/m0_om4d_shards.tsv` (12-column schema matching `spec/epistemic-contract.md` Section 5 verbatim).
- Total rows: `81` data rows (`30` `NODE` records: 10 spines, 2 tokenizers, 18 strands; `51` `EDGE` records: 1 tokenizer divergence edge, 36 canonical anchor compatibility edges, 14 matched-provenance spine edges).
- Epistemic hygiene: `81/81` rows tagged `epistemic_state = MEASURED`, `z_evid = 2`, `t_causal = 0`, with orthogonal operational dispositions (`ACTIVE` for verified live artifacts and compatible links, `REJECTED_ARCHIVE` for measured incompatible links).

## 4. Independent `omega-evidentia v1.0.0` Capability Audit

Source: `receipts/M0_EVIDENTIA_AUDIT.tsv` (originally authored against `omega-evidentia` tag `v1.0.0`, commit `f85e1488c0f7011689a54809b59e388c83d5ca3b`; re-validated against patched unforked commit `2b4737d2673162f284f9313be744973c45f6573e` after upstream `EVID-SOUNDNESS-002` quarantined `v1.0.0` `1d9c0f07c401fd31213cf76995fcfea2432c4aa24c2eb794eb6c4e1f16c80131` as `LEGACY_UNTRUSTED`).
- Pinned patched kernel binary (`2b4737d`, zero kernel forks): `evidentia_kernel` (`sha256 = 0e664d3d3f6fd46e84827787ae446e7ca0c2f436aebf121c8f967574a6057cc8`), live `--selftest` `PASS` (15/15 negative controls `rc=71..83`; supersedes quarantined `v1.0.0` digest `1d9c0f07...`).
- Pinned frontend binary: `evidentia_frontend` (`sha256 = dc80fa7a87c4ba9fb20fcedd9f04235959f599854483d174231689a037648701`), live `--neg-flip-ge-gt` `rc=81` `PASS`.
- Total planned Loom proof obligations audited: **`31`** across 5 modules -> **`11` `EVIDENTIA_SUPPORTED_DUAL`** and **`20` `LEAN_ONLY_EVIDENTIA_UNSUPPORTED`** (all M4+ Lean 4 proofs `NOT_RUN` in M0; M4+ policy mandates `0 sorry`, `0 native_decide`, `axioms: [propext, Classical.choice, Quot.sound]`, and broken-model `negative_controls` refuted, with zero theorem weakening):

| Module | Total Obligations | `EVIDENTIA_SUPPORTED_DUAL` | `LEAN_ONLY_EVIDENTIA_UNSUPPORTED` | Primary Blocker for Lean-Only Obligations |
|---|---:|---:|---:|---|
| `LoomComposition` | `7` | `2` (`LC-02`, `LC-04`) | `5` (`LC-01`, `LC-03`, `LC-05`, `LC-06`, `LC-07`) | Arbitrary-`K` sums, bilinear/nonlinear products, Real norms, convex projection |
| `LoomIdentity` | `7` | `3` (`LI-01`, `LI-02`, `LI-06`) | `4` (`LI-03`, `LI-04`, `LI-05`, `LI-07`) | `List`/`Perm`/`Nodup`, `ByteArray`, abstract hash `H`, cubic/quadratic polynomials |
| `LoomIsolation` | `5` | `2` (`LS-01`, `LS-02`) | `3` (`LS-03`, `LS-04`, `LS-05`) | Digest-indexed predicates, relational non-interference, Real probability correlation |
| `LoomInterference` | `6` | `2` (`LT-04`, `LT-05`) | `4` (`LT-01`, `LT-02`, `LT-03`, `LT-06`) | Real PSD matrices, `Finset` Mobius inversion, arbitrary `|S| >= 2`, Taylor calculus |
| `LoomWitness` | `6` | `2` (`LW-01`, `LW-03`) | `4` (`LW-02`, `LW-04`, `LW-05`, `LW-06`) | General-dim Farkas completeness, `ZMod 4` graph cycles, custom inductives, Real norms |
| **Total** | **`31`** | **`11`** | **`20`** | Strict zero-weakening policy enforced |

## 5. Toolchain, Static Analysis, and Negative-Control Verification

All commands executed CPU-only via `bash tests/test_m0.sh`:
- Pinned compiler `omc` SHA-256: `6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173` (`PASS`).
- Forbidden compute languages (`.c`, `.h`, `.py`) in repository: `0` (`PASS`).
- Static audit `~/.local/bin/omega-inspector scan --strict --json src/loom_inventory.om`: `rc=0`, `static_status=CLEAN`, `call_cycles=0`, `param_over6=0`, `unbounded_while=0` (`PASS`).
- FIPS 180-4 SHA-256 self-test (`"abc"` -> `ba7816bf...f20015ad`): `PASS` inside `loom_inventory` before auditing any file.
- Mandatory M0 negative controls (verified zero mutation of `receipts/*` via pre/post `sha256sum`):
  - `NC-01` (`./build/loom_inventory --neg-bad-ck`): rejects both truncated (`80 B < 112 B`) and 1-bit magic-corrupted headers with **`rc=60`** (`receipts_touched=0`).
  - `NC-02` (`./build/loom_inventory --neg-corrupt-sp2`): confirms clean `synth.sp2` passes (`rc=0`), then rejects both header 1-bit flip (byte 16) and payload 1-bit flip (byte 96) with **`rc=61`** (`receipts_touched=0`).
  - `NC-03` (`./build/loom_inventory --neg-base-mismatch`): confirms `synth.sp2` matches `CPU_15.8M`, then rejects cross-spine `synth.sp2` against `GB10_156M` (`INCOMPATIBLE_SHAPE`) and same-shape `repair.sp2` against `CPU_15.8M` (`INCOMPATIBLE_BASE_H`) with **`rc=62`** (`receipts_touched=0`; GB10 GPU kernel execution `NOT_RUN`).
- Receipt linter (`receipt-lint-cli.js check` across `README.md`, `AGENTS.md`, `spec/*.md`, `receipts/M0_INVENTORY_RECEIPT.md`): `0` errors, `0` warnings, `0` em/en dashes.
