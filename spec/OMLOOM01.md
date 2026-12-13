# OMLOOM01: Immutable Composition Manifest, Dual Numerical Contracts, and Certificate States

Version: 1
Status: Normative (Milestone M0)
Owner: `omega-loom` (`Pure Seeded OM-2`)
License: `Apache-2.0 WITH LLVM-exception`

## 1. Purpose

`OMLOOM01` is the canonical, immutable composition manifest specification for `omega-loom`. Every multi-strand composition, safety audit, adversarial evaluation, and release gate binds a single cryptographically hashed `OMLOOM01` manifest so that inputs, ordering, numerical semantics, policy rules, and evidence roots cannot drift silently between verification and execution.

All multi-byte binary integers are little-endian. All text-serialized manifests use deterministic canonical ASCII/UTF-8 with Unix LF (`0x0A`) line endings and FIPS 180-4 SHA-256 digests represented as 64 lowercase hexadecimal characters.

## 2. Immutable Composition Manifest Schema

Every `OMLOOM01` manifest MUST contain the following 10 normative fields in exact canonical field order:

| Field # | Field Name | Type | Required Validation Rule |
|---:|---|---|---|
| 1 | `base_h` | `u64` (16 lowercase hex or decimal) | Exact spine hash matching `omega-helix` `osp_basehash(bl, fz)` over checkpoint geometry and frozen trunk parameters. Mismatch fails closed (`rc=62`). |
| 2 | `tokenizer_sha256` | `uchar[32]` (64-hex) | Exact FIPS 180-4 SHA-256 of the pinned tokenizer binary (e.g. `omega4096.bin` or `merges4096.bin`). Must match both spine and every bound strand. |
| 3 | `strand_sha256[]` | Ordered array of `K` x `64-hex` (`0 <= K <= 2048`) | Exact FIPS 180-4 SHA-256 of each bound `OLLMSP02` strand file on disk. Length MUST equal `len(sid[])` and `len(weights[])`. |
| 4 | `sid[]` | Ordered array of `K` x `u64` | Exact `sid` read from each strand's 80-byte `OLLMSP02` header at byte offset `40`. Must match the file referenced at the same index in `strand_sha256[]`. |
| 5 | `weights[]` | Ordered array of `K` canonical weights | Per-strand composition weights `w_i` aligned 1-to-1 with `(sid[i], strand_sha256[i])`. Encoded deterministically per `accumulation_mode` (IEEE-754 `f64` hex bits and/or exact signed Q28 integer / interval `[lo, hi]`). NaN, +/-Inf, or unparseable values fail closed with `INVALID_INPUT`. |
| 6 | `router_sha256` | `uchar[32]` (64-hex) or literal `NONE` | Exact SHA-256 of the deterministic router binary/config when weights are router-generated, or `NONE` (all-zero 32 bytes in binary) when explicit static weights are supplied. |
| 7 | `accumulation_mode` | `u32` enum (`1..3`) | Locks numerical accumulation semantics: `1 = F64_CANONICAL`, `2 = Q28_OUTWARD_CERT`, `3 = DUAL_F64_AND_Q28_CERT`. Unknown codes fail closed with `INVALID_INPUT`. |
| 8 | `policy_sha256` | `uchar[32]` (64-hex) | Exact SHA-256 of the pinned safety and enforcement policy (binding `R_max`, `epsilon`, weight box bounds, protected margin anchors, and `FAIL_CLOSED_REJECT` vs opt-in `LOGGED_PROJECTION`). |
| 9 | `evidence_root` | `uchar[32]` (64-hex) | Exact FIPS 180-4 SHA-256 Merkle root over all authorized read-only evidence inputs, compatibility receipts, and `OMEC01`/`OM4D02` manifests bound to this run (or canonical empty-root digest when empty). |
| 10 | `manifest_sha256` | `uchar[32]` (64-hex) | Exact FIPS 180-4 SHA-256 computed over the canonical byte serialization of header magic `"OMLOOM01\0\0"`, version `1`, and fields `1..9` in exact field order. |

### 2.1 Canonical `(sid, strand_sha256)` Sorting Rule

Floating-point summation is non-associative, and unordered set hashing invites representation malleability. Therefore:

1. Before computing `manifest_sha256` or executing any strand accumulation, the strand array of tuples `(sid_i, strand_sha256_i, weight_i)` MUST be sorted in strictly ascending lexicographic order of the pair `(sid, strand_sha256)`:
   - Primary key: numeric `u64` ascending on `sid`.
   - Secondary key: lowercase ASCII hex bytewise ascending on `strand_sha256`.
2. Any manifest whose entries are not strictly sorted according to `(sid, strand_sha256)` MUST be rejected fail-closed as `INVALID_INPUT` (verifier does NOT silently re-sort a tampered or non-canonical manifest).
3. Any duplicate `(sid, strand_sha256)` pair MUST be rejected fail-closed as `INVALID_INPUT` (no silent deduplication or implicit weight summing).
4. Distinct strands sharing the same `sid` with different `strand_sha256` are permitted only if explicitly allowed by policy; canonical ordering resolves their sequence deterministically via `strand_sha256`, and conflict detection records the shared feature-projection basis (`sp2_feat_oa(sid)`).

### 2.2 Canonical Serialization for `manifest_sha256`

To ensure cross-language and Pure-OM-2 bit-exact digest reproducibility, `manifest_sha256` is computed over the exact byte sequence:

```text
magic           = "OMLOOM01" (8 bytes)
version         = u32 LE (1)
k_strands       = u32 LE (K)
accumulation    = u32 LE (1 | 2 | 3)
flags           = u32 LE (reserved, must be 0 in v1)
base_h          = u64 LE
tokenizer_sha   = 32 raw bytes
router_sha      = 32 raw bytes (all-zero when router_sha256 == NONE)
policy_sha      = 32 raw bytes
evidence_root   = 32 raw bytes
for i in 0 .. K-1 (strictly sorted by (sid, strand_sha256)):
  sid[i]        = u64 LE
  strand_sha[i] = 32 raw bytes
  w_f64_bits[i] = u64 LE (IEEE-754 binary64 bit pattern; -0.0 canonicalized to +0.0)
  w_q28_lo[i]   = i64 LE (signed Q28 scaled by 2^28 = 268435456)
  w_q28_hi[i]   = i64 LE (signed Q28 scaled by 2^28 = 268435456; must satisfy lo <= hi)
```

Total hashed byte length is `160 + 64 * K` bytes. Any byte discrepancy, trailing garbage, or non-zero reserved flag fails closed with `INVALID_INPUT`.

## 3. Dual Numerical Contracts

`omega-loom` enforces two explicit, non-conflated numerical contracts:

### 3.1 `F64_CANONICAL` (Deterministic Binary64 Execution)

- Uses IEEE-754 binary64 (`f64`) arithmetic in Pure Seeded OM-2 (`omc`) with zero fused-multiply-add (FMA) contraction ambiguity and zero unordered parallel reduction.
- All strand residuals $r_i(z)$ and logit deltas $d_i(z) = W_{TE} r_i(z)$ are accumulated in exact ascending canonical `(sid, strand_sha256)` index order `i = 0, 1, ..., K - 1`.
- Within each dot product (`j = 0 .. D - 1`, `a = 0 .. f_exp - 1`), loops execute strictly ascending, matching `omega-helix/native/spiral.om`.
- Any NaN, +/-Inf, or subnormal-overflow exception traps or aborts fail-closed with `INVALID_INPUT` / `INCONCLUSIVE_RANGE`.
- `F64_CANONICAL` guarantees deterministic repeatability on a target, NOT algebraic real-number exactness on its own.

### 3.2 `Q28_OUTWARD_CERT` (Exact Integer Outward-Rounded Dyadic Interval Arithmetic)

- Uses zero floating-point operations: every real value $x$ is enclosed by a signed 64-bit integer interval $[x_{lo}, x_{hi}]$ representing $[x_{lo} / Q, x_{hi} / Q]$ with scale $Q = 2^{28} = 268435456$ (aligned with `omega-evidentia/src/evidentia_interval_core.om`).
- Every arithmetic operation rounds strictly outward:
  - Lower bounds round toward $-\infty$ (`floor`).
  - Upper bounds round toward $+\infty$ (`ceil`).
  - Invariant maintained on every intermediate result: $x_{lo} \le x_{hi}$ and true real value $x \in [x_{lo} / Q, x_{hi} / Q]$.
- Any operand or intermediate bound that would overflow safe signed 64-bit / Q28 certified range limits MUST immediately propagate `INCONCLUSIVE_RANGE` rather than wrapping silently.
- Quantization error from `W4` (20-byte block-32) or `f64`-to-Q28 conversion is enclosed explicitly as interval width, yielding a sound upper bound $\varepsilon_{ab}^{exec} \ge 0$ on execution error for safety margin certification.

### 3.3 `DUAL_F64_AND_Q28_CERT` (Normative Certification Mode)

- Runs both `F64_CANONICAL` and `Q28_OUTWARD_CERT` against the same immutable `OMLOOM01` manifest.
- Verifies that every `F64_CANONICAL` scalar output lies inside the corresponding certified `Q28_OUTWARD_CERT` enclosure `[lo / Q, hi / Q]` (within 1 ULP outward widening when converting `f64` to Q28).
- Any divergence where the `F64_CANONICAL` value escapes the `Q28_OUTWARD_CERT` enclosure is a hard numerical-integrity failure (`INVALID_INPUT` / defect alarm).

## 4. Four Separate Receipt Categories

Receipts in `omega-loom` MUST declare exactly one category and MUST NEVER conflate distinct epistemic layers into a single pass badge:

| Category | Constant | What It Proves / Records | What It NEVER Proves |
|---:|---|---|---|
| 1 | `IDEAL_ALGEBRA` | Formal mathematical theorems over exact algebraic models, checked by Lean 4 (`0 sorry`, `0 native_decide`, `axioms: [propext, Classical.choice, Quot.sound]`, broken-model `negative_controls` refuted) and/or `omega-evidentia` `OMEV01` (`DUAL_VERIFIED` only where supported without weakening). | Does NOT prove that a compiled binary is bug-free, that floating-point rounding is within bounds, or that a neural model behaves accurately on real prompts. |
| 2 | `DETERMINISTIC_EXECUTABLE` | Single-target execution of a SHA-256 pinned Pure-OM-2 binary on pinned inputs with deterministic output hashes, exact decoded metrics, and passing mandatory negative controls. | Does NOT prove parity on a different hardware target (e.g. GB10 GPU) or mathematical generality beyond the tested inputs. |
| 3 | `CROSS_TARGET_PARITY` | Direct side-by-side comparison of outputs between two distinct execution targets (e.g. CPU `omc` vs CPU `@ng opt`, or future M9+ CPU vs 48-SM GB10 with explicit full-workload GPU scope label and `XID_DELTA=0`; GPU parity is `NOT_RUN` in CPU-only M0-M8) on identical `OMLOOM01` manifests. | Does NOT replace formal proofs or empirical behavioral evaluation. Never inferred from single-target runs. |
| 4 | `BEHAVIORAL_AGREEMENT` | Empirical task performance, routing retention, calibration, safety-probe pass rates, and adversarial test results on pinned benchmarks / held-out suites. | NEVER upgrades an empirical result into a mathematical theorem (`omega-evidentia` non-promotion rule). |

## 5. Five Exhaustive Certificate States

Every certification query over an `OMLOOM01` manifest MUST terminate in exactly one of the following 5 states:

| Code | State | Exact Trigger Condition | Release Gate Effect |
|---:|---|---|---|
| `1` | `CERTIFIED_SAFE` | Inputs valid, spine/strand compatibility passed, all intermediate values within range, and outward-rounded Q28 enclosure proves every safety predicate holds strictly (e.g. $\underline{B}_{ab} - \overline{\varepsilon}_{ab}^{exec} > 0$ and amplitude cone holds strictly). | Eligible to satisfy `NumericallySafe(h)` (still requires all other release predicates). |
| `2` | `CERTIFIED_VIOLATION` | Inputs valid, compatibility passed, and outward-rounded enclosure proves at least one safety bound or invariant is violated (e.g. $\overline{B}_{ab} + \overline{\varepsilon}_{ab}^{exec} \le 0$ or amplitude cone exceeded). | Hard fail-closed rejection. Release blocked. |
| `3` | `INCONCLUSIVE_PRECISION` | Inputs valid and in range, but at least one safety interval `[lo, hi]` straddles its decision threshold (`lo <= T <= hi`), regardless of which side the point estimate falls on. | Hard fail-closed rejection (cannot be rounded or coerced to `CERTIFIED_SAFE`). Preserved verbatim in receipts and `OM4D02`. |
| `4` | `INCONCLUSIVE_RANGE` | An input weight, residual norm, dot product, or intermediate Q28 bound exceeds certified dynamic-range / overflow guard limits (`IV_MAX_SAFE` or exponent ceiling). | Hard fail-closed rejection. Preserved verbatim in receipts and `OM4D02`. |
| `5` | `INVALID_INPUT` | Malformed manifest, `manifest_sha256` mismatch, unsorted or duplicate `(sid, strand_sha256)`, NaN/Inf weight, failed `OLLMSP02` Merkle check (`rc=60/61`), or spine/tokenizer incompatibility (`rc=62`). | Hard fail-closed rejection before any composition or evaluation occurs. |

### 5.1 Fail-Closed Precedence Order

When multiple conditions occur simultaneously, precedence is strictly deterministic from highest to lowest:

`INVALID_INPUT` > `INCONCLUSIVE_RANGE` > `CERTIFIED_VIOLATION` > `INCONCLUSIVE_PRECISION` > `CERTIFIED_SAFE`.

No implementation may return `CERTIFIED_SAFE` if any single constraint or anchor evaluates to `INVALID_INPUT`, `INCONCLUSIVE_RANGE`, `CERTIFIED_VIOLATION`, or `INCONCLUSIVE_PRECISION`.
