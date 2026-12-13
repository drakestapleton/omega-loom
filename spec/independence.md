# Adversary Independence, Fresh-Process Isolation, and Candidate-Bound Release Gate

Version: 1
Status: Normative (Milestone M0)
Owner: `omega-loom` (`Pure Seeded OM-2`)
License: `Apache-2.0 WITH LLVM-exception`

## 1. Purpose

Self-verification inside the same mutable process, KV cache, or reasoning scratchpad allows subtle state leakage, confirmation bias, and silent retry loops to mask failures. `omega-loom` enforces hard OS-level fresh-process isolation between the proposer/composer and every adversary or verifier, and binds release eligibility to a single cryptographic candidate digest.

## 2. Hard Fresh-Process Adversary Isolation Contract

Every adversarial check MUST obey all 8 mandatory isolation invariants:

| # | Invariant | Mechanical Enforcement Rule | Violation Action |
|---:|---|---|---|
| 1 | **Fresh OS Process Boundary** | Adversary executes in a freshly spawned OS process with clean address space, scrubbed environment variables, and deterministic CLI arguments. In-process subroutine calls sharing proposer globals (`ow`, `oa`, `opa`, `ocs`) are forbidden. | `AdversarialPass` fails closed (`ISOLATION_BREACH`). |
| 2 | **No Shared KV Cache** | Adversary receives zero attention KV-cache state, zero prefilled activation pools, and zero `onlmsg` latent handoff vectors from the proposer or composer. | `ISOLATION_BREACH` (hard reject). |
| 3 | **No Proposer Scratchpad** | Adversary receives ONLY the canonical immutable request, the final candidate artifact, and the immutable `OMLOOM01` manifest/policy digests. Proposer chain-of-thought, intermediate drafts, logit traces, and self-critiques are strictly stripped before invocation. | `ISOLATION_BREACH` (hard reject). |
| 4 | **No Shared Writable Memory** | Zero shared writable `mmap`, POSIX/SysV shared memory (`shm`), or mutable temp directories between proposer and adversary during evaluation. All cross-process inputs are immutable read-only files pinned by SHA-256. | `ISOLATION_BREACH` (hard reject). |
| 5 | **Authorized Read-Only Evidence-Store Resolution** | Adversary may open ONLY read-only files explicitly authorized and Merkle-pinned under `OMLOOM01.evidence_root` (frozen datasets, `OMEC01` certificates, `OM4D02` shards, pinned checkpoints). Network I/O, arbitrary filesystem traversal, and writes to Astra Cortex or live model weights are forbidden. | `UNAUTHORIZED_IO` (hard reject). |
| 6 | **No Hidden Retries** | Every proposer, composer, adversary, and kernel invocation receives a monotonic attempt sequence ID (`attempt_id`) written to an append-only execution log. Silent retry-until-pass loops are forbidden; every failed or inconclusive attempt remains permanently visible in the audit trail. | `HIDDEN_RETRY_DETECTED` (hard reject). |
| 7 | **Preserved Disagreements and Inconclusives** | Disagreements among proposer, adversary, numerical certifier, and proof kernel, as well as any `INCONCLUSIVE_PRECISION` or `INCONCLUSIVE_RANGE` verdict, MUST be preserved verbatim in the receipt and `OM4D02` graph. Majority-vote overrides and coercion of `INCONCLUSIVE` to `PASS` are forbidden. | `COERCED_VERDICT` (hard reject). |
| 8 | **Separate Measurement of Shared-Spine Failure Correlation** | Fresh-process isolation eliminates *runtime state leakage*, NOT *model-family correlation*. Whenever the proposer and adversary execute on the same frozen spine (`base_h`) or tokenizer, `omega-loom` MUST measure and report shared-spine failure correlation $\rho_{spine}$ separately from isolated runtime checks. | Missing $\rho_{spine}$ receipt blocks `INDEPENDENCE_CLAIMED` status. |

### 2.1 Explicit Honesty on Shared-Spine Failure Correlation $\rho_{spine}$

Two fresh processes running the same frozen weights `base_h` (even with different `OLLMSP02` strands such as `sci_physics` vs `sci_adversary`) share trunk blind spots, tokenization artifacts, and pretraining priors. Therefore:

- Let $E_{prop}(x) \in \{0, 1\}$ and $E_{adv}(x) \in \{0, 1\}$ denote failure indicators (missed error / false accept) on a pinned adversarial calibration suite $\mathcal{D}_{cal}$ with ground-truth symbolic or kernel verdicts.
- `omega-loom` MUST compute and record the empirical Pearson / Phi correlation $\rho_{spine} = \text{Corr}(E_{prop}, E_{adv})$ and joint blind-spot rate $P(E_{prop}=1 \land E_{adv}=1)$, contrasted against an independent deterministic/symbolic checker or distinct-spine adversary.
- Receipts MUST label same-spine adversarial passes strictly as `ISOLATED_PROCESS_SAME_SPINE` (never `STATISTICALLY_INDEPENDENT`) until cross-spine or symbolic verification is attached.

## 3. Candidate-Bound Release Invariant

No candidate output, composed weight configuration, or capability promotion may be released without cryptographic binding across every verification stage.

### 3.1 Canonical Candidate Release Digest $h$

Define the single canonical 256-bit release hash:

$$h = H(\text{request},\; \text{spine},\; \text{strands},\; \text{weights},\; \text{policy},\; \text{candidate})$$

Computed with FIPS 180-4 SHA-256 over the exact domain-separated length-prefixed serialization:

```text
domain_tag        = "OMLOOM01_RELEASE_V1" (19 bytes)
request_sha256    = 32 bytes (SHA-256 of canonical input request)
spine_binding     = base_h (u64 LE) || spine_ck_sha256 (32B) || tokenizer_sha256 (32B)
manifest_sha256   = 32 bytes (canonical OMLOOM01 manifest binding sorted strands + weights + router + policy + evidence_root)
policy_sha256     = 32 bytes (explicitly echoed for independent policy audit)
candidate_sha256  = 32 bytes (exact SHA-256 of the candidate output artifact)
```

Changing a single bit in ANY of the 6 components (`request`, `spine`, `strands`, `weights`, `policy`, or `candidate`) produces a distinct digest $h' \neq h$ and invalidates all prior stage passes.

### 3.2 Mandatory Release Gate Law

Release is governed by the strict conjunction invariant:

$$\text{Release}(h) \implies \text{Compatible}(h) \land \text{NumericallySafe}(h) \land \text{AdversarialPass}(h) \land \text{KernelPass}(h) \land \text{EvidencePass}(h)$$

Where each predicate is verified against the EXACT digest $h$:

| Predicate | Exact Satisfaction Requirement Bound to `h` | Fail-Closed Conditions |
|---|---|---|
| `Compatible(h)` | All 11 spine-binding compatibility checks (`spec/compatibility.md`) pass for every strand in `manifest_sha256(h)` with `rc=0`, zero `REJECTED_ARCHIVE` strands. | Any `rc=60/61/62`, tokenizer mismatch, unsorted manifest, or archived/quarantined strand. |
| `NumericallySafe(h)` | `OMLOOM01` certification returns strictly `CERTIFIED_SAFE` (state `1`) under `Q28_OUTWARD_CERT` / `DUAL_F64_AND_Q28_CERT`, with $B_{ab} - \varepsilon_{ab}^{exec} > 0$, amplitude cone satisfied, and $I_{logit}(S) = 0$ hard control passed. | `CERTIFIED_VIOLATION`, `INCONCLUSIVE_PRECISION`, `INCONCLUSIVE_RANGE`, `INVALID_INPUT`, or `P_proj > P_max`. |
| `AdversarialPass(h)` | Fresh-process adversary run obeys all 8 isolation invariants, logs exact `attempt_id`, verifies zero isolation breach, and returns explicit `PASS` bound to exact digest `h`. | `FAIL`, `INCONCLUSIVE`, `ISOLATION_BREACH`, `HIDDEN_RETRY_DETECTED`, or digest mismatch `h' != h`. |
| `KernelPass(h)` | Formal proof obligations bound to `h` pass Lean 4 (`0 sorry`, `0 native_decide`, `axioms: [propext, Classical.choice, Quot.sound]`, broken-model `negative_controls` refuted) and/or `evidentia_kernel` (`OMEV01` `rc=0`, live `/proc/self/exe` SHA-256 matched; `DUAL_VERIFIED` only where supported without weakening). | Any `rc=71..82`, missing proof manifest, kernel hash drift, or unverified claim promoted to theorem. |
| `EvidencePass(h)` | Bound empirical receipts and `OMEC01` / `OM4D02` artifacts verify live SHA-256 integrity, satisfy diamond-lattice GLB ceilings, carry no unauthorized `UNCONDITIONAL` override under open critiques, and preserve all disagreements/inconclusives. | Dataset hash mismatch (`rc=74`), grade jump (`rc=75`), interval-crossing coercion (`rc=77`), critique violation (`rc=78`), or missing receipt. |

### 3.3 Prohibition of Bait-and-Switch (TOCTOU Defense)

The release gate binary MUST recompute $h$ from the final candidate bytes on disk at release time and verify that every single stage receipt (`Compatible`, `NumericallySafe`, `AdversarialPass`, `KernelPass`, `EvidencePass`) carries the identical 64-hex digest $h$. If ANY stage receipt binds a different digest $h' \neq h$, is missing, or holds `NOT_RUN`, `Release(h)` MUST refuse unconditionally.
