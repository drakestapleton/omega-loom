# OM4D02-Compatible Epistemic Contract and Mandatory Negative Controls

Version: 1
Status: Normative (Milestone M0)
Owner: `omega-loom` (`Pure Seeded OM-2`)
License: `Apache-2.0 WITH LLVM-exception`

## 1. Purpose

From Milestone M0 onward, `omega-loom` emits machine-readable `OM4D02`-compatible epistemic receipts and graph shards. `OM4D02` extends the `omega-mind4d` `OM4D01` 4D Causal Cone + Discrete $\mathbb{Z}_4$ Gauge Holonomy schema with:

1. Six explicit epistemic states strictly separated from operational claim dispositions.
2. First-class investigation-candidate semantics for non-zero $\mathbb{Z}_4$ holonomy cycles.
3. First-class hyperedges for higher-order ($|S| \ge 3$) Mobius composition interactions.
4. Direct alignment with `omega-evidentia` (`v1.0.0`) non-promotion and diamond-lattice honesty rules.

## 2. Six Epistemic States vs Claim Disposition

Every claim, compatibility verdict, proof obligation, or experimental finding recorded in `omega-loom` carries TWO strictly orthogonal fields: **`epistemic_state`** (how the claim is known) and **`disposition`** (its operational governance status).

### 2.1 Epistemic States (6-State Enum)

| Code | `epistemic_state` | Exact Evidence Requirement | Mapping to `OM4D01` `z_evid` |
|---:|---|---|---:|
| `1` | `FORMALLY_PROVED` | Verified by Lean 4 (`0 sorry`, `0 native_decide`, `axioms: [propext, Classical.choice, Quot.sound]`, executed broken-model `negative_controls`) and/or `evidentia_kernel` (`OMEV01` `rc=0`, dual-checked only where supported without weakening). | `3` |
| `2` | `MEASURED` | Directly measured/decoded from pinned live files, binaries, or hardware via reproducible commands with SHA-256 receipts (e.g. M0 checkpoint header/tensor decoding, Merkle `.sp2` compatibility matrix, empirical Gram/Mobius values). | `2` |
| `3` | `INFERRED` | Derived explicitly from `MEASURED` or `FORMALLY_PROVED` premises via declared inference steps, bounded by `omega-evidentia` diamond-lattice GLB propagation (`dep_glb = meet(g_1, ..., g_k)`). | `1` |
| `4` | `HYPOTHESIZED` | Proposed mechanism, architecture conjecture, or unexecuted prediction awaiting empirical measurement or formal proof. | `0` |
| `5` | `CONTRADICTED` | Directly refuted by a verified measurement, negative control, empirical counterexample, or formal disproof. Treated as first-class scientific knowledge; never deleted or hidden. | `2` (or `3` if formally disproved) |
| `6` | `UNTESTED` | Declared gate, obligation, or hardware lane that has not yet been executed (`NOT_RUN`, e.g. future GB10 GPU milestones during CPU-only M0-M8). | `0` |

### 2.2 Claim Dispositions (Operational Governance Enum)

| Code | `disposition` | Operational Meaning |
|---:|---|---|
| `1` | `ACTIVE` | Current normative fact, active artifact, or active negative finding in the live graph. |
| `2` | `CONDITIONAL` | Valid subject to explicit open critiques or scoped assumptions (aligned with `evidentia_cert` `CONDITIONAL` flag, `rc=78` if overridden to `UNCONDITIONAL`). |
| `3` | `INVESTIGATION_CANDIDATE` | Flagged tension, disagreement, or non-zero $\mathbb{Z}_4$ holonomy cycle requiring disambiguation before promotion or contradiction. |
| `4` | `QUARANTINED` | Suspended pending re-validation after a kernel, compiler, or upstream artifact defect. |
| `5` | `SUPERSEDED` | Replaced cleanly by a strictly newer causal tip (`supersedes` edge, outdegree `<= 1`, `t_src < t_dst`). |
| `6` | `REJECTED_ARCHIVE` | Permanently refused for active composition (e.g. incompatible spine, Merkle tamper, safety violation) and preserved immutably for experimental audit. |

### 2.3 Hard Non-Promotion Invariants

1. `MEASURED` or `INFERRED` can NEVER auto-promote to `FORMALLY_PROVED` (mirrors `omega-evidentia` `rc=73`).
2. `UNTESTED` can NEVER carry a `PASS` or `CERTIFIED_SAFE` disposition.
3. `CONTRADICTED` retains full archival permanence (`disposition = ACTIVE` for the refutation fact or `REJECTED_ARCHIVE` for a rejected candidate strand); it is NEVER erased to clean up charts.

## 3. Discrete $\mathbb{Z}_4$ Holonomy Cycles as Investigation Candidates

`OM4D02` preserves `OM4D01`'s discrete gauge transport $g(e) \in \mathbb{Z}_4 = \{0, 1, 2, 3\}$ on edges (`supports=0`, `depends-on=0`, `proves=0`, `supersedes=1`, `interferes-with=1`, `contradicts=2`) and loop holonomy:

$$H(C) = \left(\sum_{i=1}^k s_i \, g(e_i)\right) \bmod 4$$

where $s_i = +1$ along stored edge orientation and $s_i = -1$ against it (invariant under vertex gauge transforms $\phi : V \to \mathbb{Z}_4$).

**Normative Interpretation Rule:**
- Any closed 2-cycle, 3-cycle (triangle), or 4-cycle (quad) with $H(C) \neq 0$ MUST be emitted with `disposition = INVESTIGATION_CANDIDATE` and `epistemic_state = MEASURED` (the topological non-zero holonomy itself is measured), NOT automatically classified as `CONTRADICTED`.
- Rationale: Non-zero holonomy can arise from legitimate scope differences, active `supersedes` (`gauge=1`) transitions, or context-dependent `interferes-with` (`gauge=1`) links. Only explicit formal disproof or empirical falsification promotes a claim's epistemic state to `CONTRADICTED`.

## 4. Hyperedges for $|S| \ge 3$ Higher-Order Interactions

Standard binary edges (`src_slug -> dst_slug`) cannot represent pure higher-order Mobius interactions $I(S)$ for $|S| \ge 3$ where pairwise interactions vanish yet the joint subset exhibits non-zero coupling. `OM4D02` introduces first-class **hyperedge** records:

- Canonical sorted member set `members`: comma-separated canonical slugs `s_1,s_2,...,s_k` (`k >= 3`), sorted ascending by `(sid, strand_sha256)` (or slug for non-strand nodes).
- `observable`: exact scalar functional evaluated (`logit_margin`, `cross_entropy`, `argmax_acc`, `routed_acc`, `adversarial_pass`).
- `mobius_val`, `interval_lo`, `interval_hi`: measured Mobius interaction $I(S)$ and certified Q28 outward interval.
- `linear_control_max_abs`: exact observed $\max |I_{logit}(S)|$ hard control value (must satisfy $\le \varepsilon_{exec}$ for `L1..L5`).
- `loc_level`: localized level on the 6-level ladder (`L0..L5`).
- `epistemic_state` and `disposition`: explicitly tagged (`MEASURED`, `ACTIVE` or `INVESTIGATION_CANDIDATE`).

## 5. `OM4D02` TSV Shard Schema (Emitted from M0 Onward)

All `omega-loom` milestone shards (`receipts/m*_om4d_shards.tsv`) use single ASCII TAB (`0x09`) separators, Unix LF (`0x0A`) line endings, and `#` comment headers. Each row starts with `record_type` (`NODE`, `EDGE`, or `HYPEREDGE`) so a single shard file cleanly projects into `OM4D01`-compatible `nodes_*.tsv` / `edges_*.tsv` tables while carrying full `OM4D02` epistemic metadata:

```text
record_type	slug_or_src	kind_or_dst	rel_or_title	x_or_weight	y_or_gauge	z_evid	t_causal	epistemic_state	disposition	sha256_or_metric	provenance
```

Field mapping by `record_type`:

- **`NODE` row:**
  - `slug_or_src`: unique canonical node slug (e.g. `spine:cpu_15.8m`, `tok:omega4096`, `strand:sci_physics`, `tool:evidentia_v1.0.0`).
  - `kind_or_dst`: `OM4D01` node kind (`idea`, `note`, `paper`, `repo`, `cortex-circuit`, `receipt`, `discovery`).
  - `rel_or_title`: concise human title (no tabs/newlines, `1..256` bytes).
  - `x_or_weight`: `x_topic` (`i32`, `-1000..1000`).
  - `y_or_gauge`: `y_mech` (`i32`, `-1000..1000`).
  - `z_evid`: `0..3` matching `epistemic_state`.
  - `t_causal`: monotonic non-negative causal epoch (`0` for M0 inventory baseline, incremented per milestone).
  - `epistemic_state`: one of the 6 normative states (`MEASURED`, `FORMALLY_PROVED`, `INFERRED`, `HYPOTHESIZED`, `CONTRADICTED`, `UNTESTED`).
  - `disposition`: one of the 6 normative dispositions (`ACTIVE`, `CONDITIONAL`, `INVESTIGATION_CANDIDATE`, `QUARANTINED`, `SUPERSEDED`, `REJECTED_ARCHIVE`).
  - `sha256_or_metric`: exact 64-hex SHA-256 of the artifact (or `NONE` if abstract concept).
  - `provenance`: real provenance URI (`file:...`, `git:...`, `receipt:...`).
- **`EDGE` row:**
  - `slug_or_src`: `src_slug` (must exist as a `NODE`, `src_slug != dst_slug`).
  - `kind_or_dst`: `dst_slug` (must exist as a `NODE`).
  - `rel_or_title`: `OM4D01` relation (`supports`, `contradicts`, `depends-on`, `supersedes`, `proves`, `interferes-with`) or Loom compatibility specialization tagged in provenance (`COMPATIBLE`, `INCOMPATIBLE_BASE_H`, `INCOMPATIBLE_SHAPE`).
  - `x_or_weight`: `weight_milli` (`1..1000`).
  - `y_or_gauge`: `gauge` (`0..3` in $\mathbb{Z}_4$).
  - `z_evid`: `0..3`.
  - `t_causal`: causal epoch satisfying `OM4D01` lightcone rules.
  - `epistemic_state`, `disposition`: orthogonal epistemic state and disposition.
  - `sha256_or_metric`: measured metric or verdict token (e.g. `COMPATIBLE`, `INCOMPATIBLE_BASE_H`, `cos_C=0.142`).
  - `provenance`: exact receipt/command provenance.
- **`HYPEREDGE` row (`|S| >= 3`):**
  - `slug_or_src`: unique hyperedge ID (e.g. `he:m3_triple_001`).
  - `kind_or_dst`: comma-separated canonically sorted member slugs (`k >= 3`).
  - `rel_or_title`: `mobius-interaction:<observable>:<L0..L5>`.
  - `x_or_weight`: `weight_milli` (`1..1000`).
  - `y_or_gauge`: `gauge` (`1` for non-zero interaction, `0` for verified null interaction).
  - `z_evid`, `t_causal`, `epistemic_state`, `disposition`: as above.
  - `sha256_or_metric`: `I=<val>;lo=<lo>;hi=<hi>;ctrl_logit=<val>`.
  - `provenance`: exact receipt SHA-256 and command provenance.

## 6. Eleven Mandatory Broken-Variant Negative Controls

Every milestone gate adds and re-runs its assigned controls from the following canonical 11-control suite. A milestone cannot close if any active negative control fails to reject its broken variant cleanly or silently mutates valid receipts:

| Control ID | Target Milestone | CLI / Gate Flag | Broken Variant Injected | Expected Fail-Closed Behavior | Verification Layer |
|---|---|---|---|---|---|
| `NC-01` | M0+ | `--neg-bad-ck` | Truncated or invalid-magic `OLLMCK*` checkpoint file. | Refused with `rc=60`; zero receipt mutation. | `DETERMINISTIC_EXECUTABLE` (`loom_inventory`) |
| `NC-02` | M0+ | `--neg-corrupt-sp2` | Single-bit flip in `OLLMSP02` header or payload bytes. | Refused with `rc=61` (FNV-64 header/payload Merkle check); zero receipt mutation. | `DETERMINISTIC_EXECUTABLE` (`loom_inventory`) |
| `NC-03` | M0+ | `--neg-base-mismatch` | Cross-spine binding (`15.8M` strand against `156M` anchor, or mismatched `L`/`D`/`tokenizer_sha256`). | Refused with `rc=62` (`INCOMPATIBLE_BASE_H` / `INCOMPATIBLE_SHAPE`). | `DETERMINISTIC_EXECUTABLE` (`loom_inventory`) |
| `NC-04` | M1+ | `--neg-unsorted-manifest` | Unsorted or duplicate `(sid, strand_sha256)` tuple or 1-bit tampered `manifest_sha256`. | Refused with `INVALID_INPUT` before accumulation. | `DETERMINISTIC_EXECUTABLE` (`OMLOOM01`) |
| `NC-05` | M2+ | `--neg-nonlinear-logit-leak` | Synthetic $|S| \ge 2$ perturbation causing $|I_{logit}(S)| > \varepsilon_{exec}$ in post-trunk mode. | Triggers hard `L0` algebraic-control alarm (non-zero exit). | `DETERMINISTIC_EXECUTABLE` + `IDEAL_ALGEBRA` |
| `NC-06` | M3+ | `--neg-unsafe-weights` | Weight vector violating box margin $B_{ab} - \varepsilon_{ab}^{exec} > 0$ or amplitude cone $\|H(z)w\|_2 \le R_{max}(\|z\|_2 + \varepsilon)$. | Emits `CERTIFIED_VIOLATION` and blocks under `FAIL_CLOSED_REJECT`. | `DETERMINISTIC_EXECUTABLE` + `IDEAL_ALGEBRA` |
| `NC-07` | M3+ | `--neg-interval-cross` | Point estimate on passing side while Q28 outward interval straddles threshold (`lo <= T <= hi`), requesting `CERTIFIED_SAFE`. | Refused; forces `INCONCLUSIVE_PRECISION` (aligns with `evidentia_cert` `rc=77`). | `DETERMINISTIC_EXECUTABLE` + `evidentia_cert` |
| `NC-08` | M4+ | `--neg-flip-ge-gt` | Semantic mutation flipping `>=` to `>` between `.espec`/`.omev` and `.lean` while requesting `DUAL_VERIFIED`. | `evidentia_frontend verify-dual` refuses with `rc=81` (`ERR_SEMANTIC_MISMATCH`). | `IDEAL_ALGEBRA` (dual-check semantic parity) |
| `NC-09` | M4+ | `--neg-broken-proof` | Inverted safety hypothesis / broken model, or injection of banned incomplete-proof axiom (CID 90), `Lean.ofReduceBool` (`native_decide`, CID 91), `Lean.trustCompiler` (CID 93), or unopted custom axiom (CID 92). | Rejected by `evidentia_kernel` (`rc=71/72/73/76/77`) AND Lean 4 (`-DwarningAsError=true` + `#print axioms` audit). | `IDEAL_ALGEBRA` (dual-check / Lean 4) |
| `NC-10` | M5+ | `--neg-isolation-breach` | Adversary invoked with proposer scratchpad leak, shared writable shm/file, or hidden silent retry. | Refused fail-closed (`ISOLATION_BREACH` / `HIDDEN_RETRY_DETECTED`). | `DETERMINISTIC_EXECUTABLE` (process isolation) |
| `NC-11` | M6+ | `--neg-candidate-swap` | 1-bit mutation of candidate, weights, policy, or evidence after verification so $h' \neq h$. | Release gate rejects unconditionally (`Release(h')` refused). | `DETERMINISTIC_EXECUTABLE` (candidate binding) |
