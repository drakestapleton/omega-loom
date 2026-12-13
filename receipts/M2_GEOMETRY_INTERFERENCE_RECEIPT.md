# Milestone M2 Strand Geometry and Higher-Order Mobius Interference Receipt

Date: 2026-12-13
Repository: `omega-loom` (Pure Seeded OM-2)
Pinned Reference Binary: `omega-helix/build/ollm-loom` (commit `95663fb015495029cb2039731d8e8eab2e0d41d6`, SHA-256 `3bbd80e7f101ebcd77bc397aafa52acfad163cd365df96a601037dc61d571a85`)
Execution Scope: CPU-only live AArch64 Grace execution against frozen `CPU_15.8M` (`D=384, V=4096`), `fixtures/m1_cpu15m_probes.bin` (4 probes x 8 canonical `OLLMSP02` strands), and `fixtures/m1_eval_probe.tok` (`W=1`, 256 tokens). Zero GPU or VFIO execution; GB10 GPU verdict: `NOT_RUN` (`CPU_ONLY_GB10_PENDING_M9`); `XID_DELTA`: `NOT_RUN`; M4+ Lean 4 proofs: `NOT_RUN`.

## What This Unlocks

Milestone M2 gives `omega-loom` a fast, exact, Pure Seeded OM-2 diagnostic engine that separates **where strands point geometrically** from **how they actually interfere during prediction**, across pairwise and 3-way (and up to 6-way) compositions:

1. **Three Verified Strand Geometries (`src/loom_geometry.om`):** Measures Hidden-Space ($G^H$), shift-invariant Centered-Logit ($G^C$), and Local Fisher ($G^F$) Gram matrices across all 8 canonical `CPU_15.8M` strands. Precomputing the trunk metric $M_{\text{centered}} = W_{TE}^T P W_{TE}$ once per spine matches direct 4096-dimensional logit centering within `7.28e-12` while delivering a **`10.98x` query speedup** on Grace CPU (amortizing precompute in ~27 probes), and the Local Fisher Gram predicts exact finite-difference KL divergence within `1.28e-4` relative error across all 8 test checks.
2. **Hard Level-1 Algebraic Control and Exact 64-Subset Mobius Calculus (`src/loom_interference.om`):** Evaluates all $2^6 = 64$ subsets of the 6 distinct Science Council strands (`sci_physics`, `sci_math`, `sci_verify`, `sci_bio`, `sci_evidentia`, `sci_adversary` at fixed `w_i = 0.5`) in `58 ms`. Across **933,888** `(probe, subset, vocab)` raw-logit Mobius controls (`4 probes x 57 subsets x 4096 tokens`), $\max |I_{\text{logit}}(S)| = 1.51 \times 10^{-14} \le 10^{-11}$ (`RAW_LOGIT_MOBIUS_ZERO_PASS`), ruling out Level-0 implementation defects before isolating genuine Level-2 softmax curvature, Level-3 decision-boundary margin/argmax-flip nonlinearities (`81/256` total flips), and real Level-4 256-token sequence interactions.
3. **Strict Anti-Conflation of Geometry vs Behavior:** Direct Pure-OM-2 correlation over all 15 Science Council pairs reveals a sharp, counter-intuitive law: pairwise geometric alignment ($\cos^C, G^F$) correlates **strongly negatively** with Level-2 negative cross-entropy interference ($r = -0.954$ for $\cos^C$, $r = -0.941$ for $G^F$, driven by second-order concavity of $-\operatorname{LSE}(\ell_w)$: positively aligned strands inflate the softmax partition function and interfere *destructively* on NLL). Yet geometry still **never** substitutes for behavioral Mobius measurement: finite-weight higher cumulants flip the sign on `sci_physics + sci_evidentia`, pairwise geometry explains only `10% to 21%` of variance on Level-3 margin/argmax-flip nonlinearities, and pairwise Gram matrices cannot even represent pure 3-way interactions such as `sci_math + sci_verify + sci_adversary` (`I_flip = +0.500`) or 256-token sequence triples (`I_seq = +0.005001` on `sci_math + sci_bio + sci_evidentia`).

## Pinned M2 Artifacts and Digests

| Artifact | Role | Size (B) | Static Scan (`omega-inspector`) | FIPS 180-4 SHA-256 |
|---|---|---:|---|---|
| `src/loom_geometry.om` | Pure-OM-2 3-geometry Gram & Fisher analyzer | `64,720` | `CLEAN` (`rc=0, call_cycles=0`) | `8f41be37194df55127f0b4198adb3fc4d618841c18d94bab49d1c9a692b8f5c9` |
| `build/loom_geometry` | Compiled AArch64 OM-2 binary (`omc` pinned) | `76,672` | built from `CLEAN` source | `e86e1745b0c37238a9b3378b835c9f386b0086928a7115ae6122ddd1f5a8d9f5` |
| `src/loom_interference.om` | Pure-OM-2 64-subset Mobius & OM4D02 analyzer | `69,899` | `CLEAN` (`rc=0, call_cycles=0`) | `fc5055c3b12afd689d68ad20a03420729c8f3054c86b72fd14fae87fea4af4cd` |
| `build/loom_interference` | Compiled AArch64 OM-2 binary (`omc` pinned) | `76,752` | built from `CLEAN` source | `06fb1884342d3a68b6be6fa538f13f9642fd8f4886b8fbb75d7e4b54fca53f76` |
| `receipts/M2_GRAM_GEOMETRY.tsv` | Full 3-geometry Gram, Path A/B, Shift, Fisher-KL TSV | `153,332` | `1,003` lines x `10` cols | `19de136689d5638b9f87805924397ed74de957b637a9b93b972f3c459d30eb68` |
| `receipts/M2_INTERFERENCE_MOBIUS.tsv` | Full 64-subset Mobius table (`|S|=0..6`, Levels 1-3) | `18,900` | `65` lines x `26` cols | `7b2f7dffcb968b2cabf0d4493fbb2a78f7939962e20d282898e94afc70cf1b39` |
| `receipts/m2_om4d_shards.tsv` | `OM4D02` graph shard (`30 NODE, 17 EDGE, 28 HYPEREDGE`) | `19,351` | `76` lines x `12` cols (`100% MEASURED`) | `8752911746c16c58b8a51fdd04a77861394e38de032c8e6616080df7db886912` |
| `fixtures/m1_cpu15m_probes.bin` | `OMLMPRB1` 4-probe x 8-strand reference dump | `1,290,760` | header + payload FNV-64 verified | `4c13c21f7599b2adc53a57753448adeab58620be23d4c55b2ce0d6c1cfe9feed` |
| `fixtures/m1_eval_probe.tok` | Pinned `omega4096.bin` BPE eval token stream | `11,826` | Level-4 `spchord` eval window | `b3f74a33aa9a92d7572a5d201ff2edbb599771fbe97022e7d3981bf84e0278b1` |

---

## Receipt Category 1: Ideal Mathematical Algebra (`IDEAL_ALGEBRA`)

Status: `SPECIFIED_AND_TESTED_IN_EXECUTABLE_MODEL; FORMAL_LEAN4_M4_NOT_RUN`
Epistemic State: `UNTESTED` for Lean 4 formal mechanization (`NOT_RUN` in M2; scheduled for Milestone M4 with zero theorem weakening, `0 sorry`, `0 native_decide`, `axioms: [propext, Classical.choice, Quot.sound]`, and broken-model `negative_controls` refuted).

Normative mathematical identities from `spec/composition.md` Sections 2-4 that M2 implements and tests numerically on live data (without claiming formal proof before M4):
- **Positive Semi-Definiteness of All Three Gram Matrices:** $G^H(z) = H^T H \succeq 0$, $G^C(z) = D^T P D = H^T (W_{TE}^T P W_{TE}) H \succeq 0$, and $G^F(z) = D^T (\operatorname{diag}(p) - p p^T) D \succeq 0$, with exact zero row/column for `zero_id`.
- **Constant-Shift Invariance of Centered-Logit Gram:** Shifting any strand delta $d_i \mapsto d_i + c \mathbf{1}_V$ leaves $P d_i$ and $G^C(z)$ invariant because $P \mathbf{1}_V = 0$.
- **Second-Order Local Fisher Curvature of KL Divergence and NLL:** $D_{KL}(p_0 \| p_w) = \frac{1}{2} w^T G^F(z) w + O(\|D w\|_\infty^3)$, and for $U_{\text{nll}}(w) = \ell_w(y) - \operatorname{LSE}(\ell_w)$, the pairwise Mobius interaction obeys $I_{\text{nll}}(\{i,j\}) = -w_i w_j G^F_{ij}(z) + O(\|w\|^3)$.
- **Hard Linear Raw-Logit Mobius Control & Inversion:** For any linear functional of post-trunk logits $\ell_T(z) = \ell_0(z) + \sum_{i \in T} w_i d_i(z)$, $I_{\text{logit}}(S) = \sum_{T \subseteq S} (-1)^{|S|-|T|} \ell_T(z)_v = 0$ identically for all $|S| \ge 2$, and for every observable $U : 2^{[K]} \to \mathbb{R}$, $U(S) = \sum_{T \subseteq S} I(T)$.

---

## Receipt Category 2: Deterministic Executable Behavior (`DETERMINISTIC_EXECUTABLE`)

Status: **`PASS`** (CPU-only AArch64 Grace, pinned `omc` `6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173`, `omega-inspector scan --strict --json` `CLEAN`, `rc=0`, `call_cycles=0`, `param_over6=0`, `unbounded_while=0`, `0` `.c`/`.h`/`.py` files).
Epistemic State: `MEASURED` (`disposition = ACTIVE`).

### 2.1 Three Strand Geometries (`build/loom_geometry`, `receipts/M2_GRAM_GEOMETRY.tsv`)

Evaluated across all 4 probes (`pos=15, 63, 127, 255`) and corpus mean over all 8 canonical `CPU_15.8M` strands (`sci_physics`, `sci_math`, `sci_math_alt`, `sci_verify`, `sci_bio`, `sci_evidentia`, `sci_adversary`, `zero_id`):

| Geometry | Scope | `d_eff` | `min_eig7` | `max_eig7` | `sym_err` | PSD / PD (`7x7`) | `zero_id` Max Abs | Strongest Positive Pair (`cos`) | Strongest Negative Pair (`cos`) |
|---|---|---:|---:|---:|---:|---|---:|---|---|
| `HIDDEN` ($G^H$) | `corpus_mean` | `6.119674` | `3.797046` | `12.393613` | `0.0` | `PASS` (Cholesky + Jacobi) | `0.0` | `sci_physics,sci_bio` (`+0.273698`) | `sci_math,sci_adversary` (`-0.203171`) |
| `CENTERED_LOGIT` ($G^C$) | `corpus_mean` | `2.549436` | `500.082000` | `8209.640940` | `0.0` | `PASS` (Cholesky + Jacobi) | `0.0` | `sci_bio,sci_adversary` (`+0.688224`) | `sci_math,sci_adversary` (`-0.673684`) |
| `FISHER` ($G^F$) | `corpus_mean` | `3.409073` | `0.108466` | `1.671499` | `0.0` | `PASS` (Cholesky + Jacobi) | `0.0` | `sci_physics,sci_bio` (`+0.714214`) | `sci_math,sci_adversary` (`-0.398380`) |
| `HIDDEN` ($G^H$) | `probe_2` (`pos=127`) | `3.923027` | `2.779405` | `33.977309` | `0.0` | `PASS` | `0.0` | `sci_physics,sci_bio` (`+0.505507`) | `sci_math,sci_adversary` (`-0.371146`) |
| `CENTERED_LOGIT` ($G^C$) | `probe_2` (`pos=127`) | `1.377435` | `209.516756` | `29571.17105` | `0.0` | `PASS` | `0.0` | `sci_bio,sci_adversary` (`+0.871924`) | `sci_math,sci_bio` (`-0.867966`) |
| `FISHER` ($G^F$) | `probe_2` (`pos=127`) | `2.017571` | `0.008213` | `5.528630` | `0.0` | `PASS` | `0.0` | `sci_bio,sci_adversary` (`+0.966848`) | `sci_verify,sci_evidentia` (`-0.672364`) |

Additional geometric findings verified in `receipts/M2_GRAM_GEOMETRY.tsv`:
- All `15/15` Gram matrices (`3 geometries x (4 probes + corpus_mean)`) pass symmetry (`sym_err = 0.0`), Cholesky/Sylvester strict PD on the 7 non-zero strands, Jacobi `min_eig7 > 0`, and exact `0.000000000e+00` on `zero_id` row/column.
- Effective dimensionality drops sharply from hidden space (`d_eff = 6.12`) to centered logit space (`d_eff = 2.55`, collapsing to `1.38` on Probe 2) and Fisher space (`d_eff = 3.41`, `2.02` on Probe 2), showing that the frozen unembedding $W_{TE}$ and base softmax distribution concentrate strand perturbations into a low-dimensional active subspace.
- Same-`sid=102` tie pair `(sci_math, sci_math_alt)` corpus-mean cosines: `HIDDEN = +0.200363`, `CENTERED_LOGIT = +0.528821`, `FISHER = +0.585296` (reflecting their shared `sp2_feat_oa(sid=102)` feature projection basis).

### 2.2 Path A vs Path B Centered-Logit Equivalence, Shift Invariance, and Fisher-vs-KL Verification

| Verification Check | Measured Value | Threshold | Status |
|---|---|---|---|
| Path A vs Path B Centered-Logit max abs diff (`4` probes) | `7.275957614e-12` (`pathB_sym_err = 9.09e-12`) | `<= 1.0e-9` | `PASS` |
| Path A Cached `d_i` vs Full `W_TE r_i` max abs diff | `3.274180926e-11` | `<= 1.0e-9` | `PASS` |
| Path A wall time (4 probes, cached `d_i` -> center -> `D_c^T D_c`) | `7,101 us` | measured | `MEASURED` |
| Path A wall time (4 probes, full from `r_i`: `W_TE r_i` + center + Gram) | `159,063 us` | measured | `MEASURED` |
| Path B one-time precompute (`W_c = P W_TE`, `M_centered = W_c^T W_c`) | `944,133 us` | measured | `MEASURED` |
| Path B query wall time (4 probes via `r_i^T M_centered r_j`) | `14,482 us` (**`10.98x` speedup** vs Path A full; amortizes in ~27 probes) | `> 1.0x` | `PASS` |
| Constant-Shift Invariance (`+10.0 * 1` on `d_i`): Centered Gram diff | `5.911537527e-13` (single-f64 1-ULP `1.82e-12`, rel `3.02e-14`) | `<= 1.0e-12` | `PASS` |
| Constant-Shift Invariance (`+10.0 * 1` on `d_i`): Uncentered Gram leak | `4.549555928e+05` to `5.850457947e+05` | `> 1.0e+5` | `PASS` |
| Local Fisher vs Exact Finite-Difference KL (`dw = 1e-4`, `8/8` checks) | `max rel_err = 1.278615467e-04` (range `1.099e-5` .. `1.279e-4`) | `< 1.0e-3` | `PASS` |

### 2.3 Exact 64-Subset Mobius Interference Calculus (`build/loom_interference`, `receipts/M2_INTERFERENCE_MOBIUS.tsv`)

Executed in `58 ms` on Grace CPU over all $2^6 = 64$ subsets of the 6 canonical Science Council strands (`sid 101..106`, fixed weight `w_i = 0.5` when active, `0.0` when inactive, canonical `(sid, sha256)` order):

#### Level 1 Hard Algebraic Control (`RAW_LOGIT_MOBIUS_ZERO_PASS`)

| Control Scope | Checks Executed | Max Observed `|I_logit(S)|` (`|S| >= 2`) | Threshold | Verdict |
|---|---:|---:|---:|---|
| Target-token raw logit `ell_T[target_y]` (`4` probes + mean) | `285` | `3.552714e-15` | `<= 1.0e-11` | `RAW_LOGIT_MOBIUS_ZERO_PASS` |
| Base max-logit token `ell_T[top1_0]` (`4` probes + mean) | `285` | `7.105427e-15` | `<= 1.0e-11` | `RAW_LOGIT_MOBIUS_ZERO_PASS` |
| Full vocabulary `ell_T[v]` (`4 probes x 57 subsets x 4096 tokens`) | `933,888` | `1.509903e-14` | `<= 1.0e-11` | `RAW_LOGIT_MOBIUS_ZERO_PASS` |
| Mobius inversion identity `max |U(S) - sum_{T<=S} I(T)|` (`7` observables) | `2,240` | `2.664535e-15` | `<= 1.0e-11` | `PASS` |
| Outward-rounded Q28 Mobius interval enclosure (`I_nll`, all `64` subsets) | `64` | `64 / 64` enclosed (`100.0%`) | `64 / 64` | `PASS` |

#### Strongest Measured Level-2 & Level-3 Pairwise (`|S|=2`) and Triple (`|S|=3`) Interactions (4-Probe Mean, `w = 0.5`)

Across all `256` `(probe, subset)` evaluations, `81` produce genuine argmax token flips (`U_flip = 1.0`). Selected extremes from the full 64-row table (`receipts/M2_INTERFERENCE_MOBIUS.tsv`):

| Category | Mask | Members (Canonical Order) | `I_nll` (`-CE`) | Q28 Enclosure `[lo, hi]` | `I_prob` | `I_margin` (Top1-Top2) | `I_flip` | Localized Level |
|---|---:|---|---:|---|---:|---:|---:|---|
| Top Constructive Pair | `10` | `sci_math,sci_bio` | `+0.126339164` | `[+0.126339152, +0.126339179]` | `+0.017549535` | `-0.155452487` | `-0.250` | `L2_SOFTMAX+L3_ARGMAX_FLIP` |
| 2nd Constructive Pair | `34` | `sci_math,sci_adversary` | `+0.113075339` | `[+0.113075327, +0.113075353]` | `+0.012720585` | `-0.439931230` | `-0.500` | `L2_SOFTMAX+L3_ARGMAX_FLIP` |
| Top Destructive Pair | `40` | `sci_bio,sci_adversary` | `-0.172511231` | `[-0.172511242, -0.172511216]` | `-0.005498927` | `+0.000340772` | `0.000` | `L2_SOFTMAX+L3_MARGIN_KINK` |
| 2nd Destructive Pair | `9` | `sci_physics,sci_bio` | `-0.164085124` | `[-0.164085139, -0.164085109]` | `-0.017586126` | `+0.193320264` | `0.000` | `L2_SOFTMAX+L3_MARGIN_KINK` |
| Top Constructive Triple | `14` | `sci_math,sci_verify,sci_bio` | `+0.053176770` | `[+0.053176742, +0.053176798]` | `-0.002102172` | `-0.371024307` | `0.000` | `L2_SOFTMAX+L3_MARGIN_KINK` |
| 2nd Constructive Triple | `22` | `sci_math,sci_verify,sci_evidentia` | `+0.040656018` | `[+0.040655989, +0.040656045]` | `-0.000829972` | `-0.040989622` | `0.000` | `L2_SOFTMAX+L3_MARGIN_KINK` |
| Top Argmax-Flip Triple | `38` | `sci_math,sci_verify,sci_adversary` | `+0.037571075` | `[+0.037571050, +0.037571102]` | `-0.001894407` | `-0.123754633` | `+0.500` | `L2_SOFTMAX+L3_ARGMAX_FLIP` |
| Top Destructive Triple | `26` | `sci_math,sci_bio,sci_evidentia` | `-0.042833885` | `[-0.042833909, -0.042833861]` | `-0.008014284` | `+0.210615337` | `-0.250` | `L2_SOFTMAX+L3_ARGMAX_FLIP` |
| 2nd Destructive Triple | `50` | `sci_math,sci_evidentia,sci_adversary` | `-0.030245630` | `[-0.030245654, -0.030245602]` | `-0.005527063` | `+0.188285906` | `0.000` | `L2_SOFTMAX+L3_MARGIN_KINK` |
| Highest-Order 6-Tuple | `63` | all 6 Science Council strands | `+0.016138539` | `[+0.016138330, +0.016138744]` | `+0.002156321` | `-0.525232468` | `+0.250` | `L2_SOFTMAX+L3_ARGMAX_FLIP` |

Notable pure 3-way decision-boundary phenomenon on `sci_math + sci_verify + sci_adversary` (`mask = 38`): `sci_math` alone flips 2/4 probes (`0.50`), `sci_adversary` suppresses those flips completely in the pair `sci_math + sci_adversary` (`0/4` flips, `I_flip = -0.50`), and adding `sci_verify` restores `2/4` flips (`0.50`) despite `sci_verify` and `sci_verify + sci_adversary` flipping `0/4` (`I_flip(M,V,A) = +0.500`). No pairwise graph or pairwise Gram matrix can represent this 3-way transition.

### 2.4 Mandatory M2 Negative Controls (Zero Receipt Mutation)

All 3 M2 negative controls reject their broken variants cleanly with exact fail-closed exit codes and zero bytes modified in `receipts/M2_*.tsv`:

| Binary | Negative Control Flag | Expected `rc` | Measured `rc` | Measured Diagnostic Output |
|---|---|---:|---:|---|
| `build/loom_geometry` | `--neg-nonpsd` | `64` | `64` | `clean_psd_ok=1 offdiag_psd_ok=0 offdiag_min_piv=-3.000e+01 offdiag_min_eig=-7.184e+00 negdiag_psd_ok=0 negdiag_min_piv=-4.747e+00` |
| `build/loom_geometry` | `--neg-shift-leak` | `65` | `65` | `shift_c=10.0 cent_diff=5.912e-13 uncent_diff=4.550e+05 cent_pass=1 uncent_fail=1` |
| `build/loom_interference` | `--neg-logit-coupling` (`NC-05`) | `68` | `68` | `alarm=L0_RAW_LOGIT_COUPLING alpha=0.01 max_abs_I_logit_y=1.036e-02 max_abs_I_logit_max0=2.457e-02 max_abs_I_logit_vocab=3.071e-01 pair01_I_logit_y=-1.556e-03 receipt_writes=0` |

---

## Receipt Category 3: Cross-Target Numerical Agreement (`CROSS_TARGET_PARITY`)

Hardware Cross-Target Status: **`CPU_ONLY_GB10_PENDING_M9`** (GB10 GPU verdict: `NOT_RUN`; zero GPU or VFIO execution in M2; `XID_DELTA`: `NOT_RUN`).
Epistemic State: `UNTESTED` for CPU-vs-GB10 GPU parity; `MEASURED` for same-target AArch64 dual-path agreement (`Path A` direct logit Gram vs `Path B` precomputed hidden metric $M_{\text{centered}}$, `max_abs_diff = 7.275957614e-12 <= 1e-9`; Local Fisher quadratic form vs finite-difference KL, `max_rel_err = 1.278615467e-04 < 1e-3`; direct 64-subset Mobius vs Yates FMT across `933,888` vocab checks).

---

## Receipt Category 4: Behavioral Agreement and Geometry-vs-Interference Separation (`BEHAVIORAL_AGREEMENT`)

Status: `MEASURED` (empirical behavioral evaluation on pinned `CPU_15.8M` probes and 256-token window; per `spec/OMLOOM01.md` Section 4 and `omega-evidentia` non-promotion rules, empirical correlations and cross-entropy results NEVER promote to mathematical theorems).
Epistemic State: `MEASURED` (`disposition = ACTIVE`).

### 4.1 Explicit Separation: Pairwise Geometric Alignment vs Task-Level Mobius Interference (All 15 Science Council Pairs)

Geometric metrics (corpus-mean `HIDDEN`, `CENTERED_LOGIT`, `FISHER` from `receipts/M2_GRAM_GEOMETRY.tsv`) and task-level Mobius interference (`I_nll`, `I_prob`, `I_margin`, `I_flip` at `w = 0.5` from `receipts/M2_INTERFERENCE_MOBIUS.tsv`) are reported side by side without conflation:

| Strand Pair (Canonical Order) | $\cos^H_{ij}$ | $\cos^C_{ij}$ | $\cos^F_{ij}$ | $G^F_{ij}$ | $I_{\text{nll}}$ (`-CE`) | $I_{\text{prob}}$ | $I_{\text{margin}}$ | $I_{\text{flip}}$ |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `sci_physics,sci_math` | `-0.151611` | `-0.492585` | `-0.036585` | `-0.027552` | `+0.049858` | `+0.017129` | `+0.262334` | `+0.250` |
| `sci_physics,sci_verify` | `+0.026125` | `+0.007541` | `-0.156378` | `-0.063228` | `+0.019619` | `-0.001145` | `+0.104595` | `+0.250` |
| `sci_math,sci_verify` | `+0.022692` | `+0.243720` | `+0.048281` | `+0.024662` | `-0.102538` | `-0.010335` | `+0.331186` | `0.000` |
| `sci_physics,sci_bio` | `+0.273698` | `+0.671267` | `+0.714214` | `+0.504774` | `-0.164085` | `-0.017586` | `+0.193320` | `0.000` |
| `sci_math,sci_bio` | `-0.182784` | `-0.619240` | `-0.310380` | `-0.277136` | `+0.126339` | `+0.017550` | `-0.155452` | `-0.250` |
| `sci_verify,sci_bio` | `-0.077447` | `-0.192882` | `-0.202390` | `-0.097024` | `+0.036621` | `+0.003170` | `+0.202926` | `0.000` |
| `sci_physics,sci_evidentia` | `+0.069204` | `+0.148950` | `-0.030429` | `-0.010460` | `-0.001449` | `-0.002630` | `+0.020592` | `0.000` |
| `sci_math,sci_evidentia` | `-0.027219` | `-0.223691` | `-0.197636` | `-0.085834` | `+0.065941` | `+0.008744` | `-0.173977` | `0.000` |
| `sci_verify,sci_evidentia` | `-0.065510` | `-0.098455` | `-0.240617` | `-0.056106` | `+0.017115` | `+0.001136` | `+0.045784` | `0.000` |
| `sci_bio,sci_evidentia` | `+0.094746` | `+0.173007` | `+0.096145` | `+0.039187` | `-0.017820` | `-0.000850` | `-0.008051` | `0.000` |
| `sci_physics,sci_adversary` | `+0.114728` | `+0.582635` | `+0.447705` | `+0.229852` | `-0.102115` | `-0.014431` | `-0.060945` | `+0.250` |
| `sci_math,sci_adversary` | `-0.203171` | `-0.673684` | `-0.398380` | `-0.258395` | `+0.113075` | `+0.012721` | `-0.439931` | `-0.500` |
| `sci_verify,sci_adversary` | `-0.007727` | `-0.146627` | `-0.089452` | `-0.031151` | `+0.018352` | `+0.002704` | `+0.061884` | `0.000` |
| `sci_bio,sci_adversary` | `+0.229066` | `+0.688224` | `+0.670922` | `+0.408402` | `-0.172511` | `-0.005499` | `+0.000341` | `0.000` |
| `sci_evidentia,sci_adversary` | `+0.014333` | `+0.165834` | `+0.117316` | `+0.034735` | `-0.008022` | `-0.000352` | `+0.095845` | `0.000` |

#### Measured Pure-OM-2 Correlations (`build/loom_interference correlate-pairs`)

| Geometric Metric | vs Behavioral Observable | Pairs (`n`) | Pearson `r` | `R^2` | Same Sign | Opposite Sign | Interpretation |
|---|---|---:|---:|---:|---:|---:|---|
| $\cos^H_{ij}$ | Level-2 `I_nll` | `15` | `-0.909943` | `0.8280` | `1` | `14` | Strong inverse correlation via softmax concavity |
| $\cos^C_{ij}$ | Level-2 `I_nll` | `15` | `-0.953604` | `0.9094` | `1` | `14` | Tightest pairwise predictor of NLL interaction (still 1 sign flip) |
| $\cos^F_{ij}$ | Level-2 `I_nll` | `15` | `-0.927788` | `0.8608` | `1` | `14` | Matches second-order law $I_{\text{nll}} \approx -0.25 G^F_{ij}$ |
| $G^F_{ij}$ | Level-2 `I_nll` | `15` | `-0.940803` | `0.8851` | `1` | `14` | Underestimates finite-weight `w=0.5` magnitude by `1.3x-1.8x` |
| $\cos^C_{ij}$ | Level-2 `I_prob` | `15` | `-0.928341` | `0.8618` | `0` | `15` | `15/15` opposite sign on target probability |
| $\cos^F_{ij}$ | Level-2 `I_prob` | `15` | `-0.759322` | `0.5766` | `2` | `13` | Weaker than NLL due to probability saturation |
| $\cos^C_{ij}$ | Level-3 `I_margin` | `15` | `+0.374916` | `0.1406` | `9` | `6` | Geometry explains only `14%` of winning-margin kinks |
| $G^F_{ij}$ | Level-3 `I_margin` | `15` | `+0.377380` | `0.1424` | `7` | `8` | Decision-boundary behavior decouples from smooth curvature |
| $\cos^C_{ij}$ | Level-3 `I_flip` | `15` | `+0.452821` | `0.2050` | `4` | `1` | `80%` of argmax-flip nonlinearity unexplained by geometry |
| $\cos^C_{ij}$ | Level-4 `I_seq` (256-tok) | `9` | `-0.780443` | `0.6091` | `2` | `7` | Holds inverse sign on `7/9` measured sequence pairs |
| $G^F_{ij}$ | Level-4 `I_seq` (256-tok) | `9` | `-0.730156` | `0.5331` | `2` | `7` | `2/9` sequence sign reversals prove full evaluation is mandatory |
| Level-2 `I_nll` (4 probes) | Level-4 `I_seq` (256-tok) | `9` | `+0.708596` | `0.5021` | `7` | `2` | `7/9` sign match; `sci_verify+sci_bio` & `sci_verify+sci_adversary` flip on full window |

Key scientific takeaway: in post-trunk composition, positive geometric alignment ($\cos^C > 0, G^F > 0$) means two strands push the same high-probability tokens upward, inflating $\operatorname{LSE}(\ell_w)$ super-linearly and producing **destructive** NLL interference ($I_{\text{nll}} < 0$), whereas negative geometric alignment partially cancels partition inflation and produces **constructive** NLL interference ($I_{\text{nll}} > 0$). Treating high cosine similarity as "synergy" is empirically backwards here, and even Fisher curvature misses finite-step sign reversals (`sci_physics, sci_evidentia`), decision-boundary argmax flips, and all $|S| \ge 3$ triple interactions.

### 4.2 Level 4 Real Sequence-Window Interference (`omega-helix/build/ollm-loom spchord`, 256 Tokens, `w = 0.5`)

Evaluated directly on `fixtures/m1_eval_probe.tok` (`W=1`, `256` tokens, fixed active weight `w_i = 0.5`) via `omega-helix/build/ollm-loom spchord` and reduced via Pure-OM-2 `build/loom_interference mobius-pair-hex` / `mobius-triple-hex`:

Note on Level-4 Scope: `ollm-loom spchord` evaluates **teacher-forced** 256-token sequence cross-entropy across all 256 trunk prefixes of window 0. Free-running autoregressive rollout feedback (where a step-`t` sampled token alters subsequent trunk states $z_{t+1}$) is a distinct autoregressive Level-4 mechanism not executed here (`NOT_RUN` in M2).

#### Measured Singletons and Base (`w = 0.5`, 256 Tokens)

| Subset | Active Strands | CE Loss (nats) | `bpb` | Mean $R(z,w)$ | Max $R(z,w)$ | `ce_hex` (IEEE-754) | Main Effect $I(\{i\}) = -\Delta\text{CE}$ |
|---|---:|---:|---:|---:|---:|---|---:|
| `EMPTY` (base trunk) | `0` | `4.910946` | `7.084997` | `0.000000` | `0.000000` | `4013a4cefcc4a7c0` | `0.000000` (`U0 = -4.910946`) |
| `sci_physics` | `1` | `4.163445` | `6.006582` | `0.058542` | `0.103606` | `4010a75e2a41c485` | `+0.747501` |
| `sci_verify` | `1` | `4.852633` | `7.000870` | `0.066028` | `0.098493` | `401369189d96978e` | `+0.058313` |
| `sci_adversary` | `1` | `4.927587` | `7.109005` | `0.064929` | `0.093627` | `4013b5d94fb820c0` | `-0.016641` |
| `sci_math` | `1` | `4.935286` | `7.120112` | `0.070150` | `0.124052` | `4013bdbb88cc2468` | `-0.024340` |
| `sci_bio` | `1` | `4.943148` | `7.131456` | `0.064819` | `0.105828` | `4013c5c8af60ecc6` | `-0.032203` |
| `sci_evidentia` | `1` | `4.985469` | `7.192512` | `0.070493` | `0.119656` | `4013f11ed5b1880c` | `-0.074523` |

#### Measured Pairwise (`|S|=2`) and Triple (`|S|=3`) 256-Token Sequence Mobius Interactions (`U = -CE`, `w = 0.5`)

| Order | Subset | CE Loss (nats) | `ce_hex` (IEEE-754) | Exact 256-Tok $I^{\text{seq}}(S)$ | Q28 Enclosure `[lo, hi]` | 4-Probe $I_{\text{nll}}$ Sign Match? |
|---:|---|---:|---|---:|---|---|
| `2` | `sci_math + sci_bio` | `4.959846` | `4013d6e1c32ea612` | `+0.007642630` | `[+0.007642623, +0.007642638]` | Yes (`CONSTRUCTIVE`) |
| `2` | `sci_math + sci_adversary` | `4.944359` | `4013c705eeb074d4` | `+0.007568077` | `[+0.007568069, +0.007568084]` | Yes (`CONSTRUCTIVE`) |
| `2` | `sci_math + sci_evidentia` | `5.008619` | `401408d364c6d0ec` | `+0.001190140` | `[+0.001190130, +0.001190145]` | Yes (`CONSTRUCTIVE`) |
| `2` | `sci_physics + sci_bio` | `4.215710` | `4010dce32cb3badc` | `-0.020062683` | `[-0.020062689, -0.020062674]` | Yes (`DESTRUCTIVE`) |
| `2` | `sci_bio + sci_evidentia` | `5.036206` | `401425133f032f9b` | `-0.018534522` | `[-0.018534534, -0.018534519]` | Yes (`DESTRUCTIVE`) |
| `2` | `sci_verify + sci_bio` | `4.901593` | `40139b3b2e0aafa3` | `-0.016757456` | `[-0.016757466, -0.016757451]` | Reversed (`+0.0366` on 4 probes) |
| `2` | `sci_bio + sci_adversary` | `4.972451` | `4013e3ca277580a5` | `-0.012661533` | `[-0.012661543, -0.012661528]` | Yes (`DESTRUCTIVE`) |
| `2` | `sci_verify + sci_adversary` | `4.875243` | `4013803f970b879c` | `-0.005968668` | `[-0.005968679, -0.005968664]` | Reversed (`+0.0184` on 4 probes) |
| `2` | `sci_math + sci_verify` | `4.882461` | `401387a3d792740b` | `-0.005488127` | `[-0.005488135, -0.005488120]` | Yes (`DESTRUCTIVE`) |
| `3` | `sci_math + sci_bio + sci_evidentia` | `5.046712` | `40142fd542fb8860` | `+0.005001350` | `[+0.005001340, +0.005001370]` | Non-zero 3-way (`>160,000x` Q28 width) |
| `3` | `sci_math + sci_verify + sci_bio` | `4.922328` | `4013b076d0308020` | `+0.001450056` | `[+0.001450043, +0.001450073]` | Yes (`CONSTRUCTIVE` triple) |
| `3` | `sci_math + sci_verify + sci_adversary` | `4.897719` | `40139743bce574e7` | `-0.000216856` | `[-0.000216868, -0.000216838]` | Non-zero 3-way (`>7,000x` Q28 width) |

All three tested triples exhibit strictly non-zero 3-way Mobius interactions on the full 256-token window whose outward-rounded Q28 enclosures exclude `0` by more than three to five orders of magnitude, confirming real higher-order sequence-level interference.

---

## `OM4D02` M2 Graph Shard (`receipts/m2_om4d_shards.tsv`)

Source: `receipts/m2_om4d_shards.tsv` (`t_causal = 2`, 12-column `OM4D02` schema matching `spec/epistemic-contract.md` Section 5, `75` data rows, `75/75` tagged `epistemic_state = MEASURED`, `z_evid = 2`):
- `30 NODE` rows: `spine:CPU_15.8M`, `fixture:m1_cpu15m_probes.bin`, `tool:loom_interference`, `receipt:M2_INTERFERENCE_MOBIUS.tsv`, all `6` canonical Science Council strands (`strand:cpu15m_sci_*.sp2`), and `20` explicit triple composition nodes (`comp:m2_triple_001..020`).
- `17 EDGE` rows: `2` provenance edges (`supports`, `depends-on`) and `15` pairwise `interferes-with` edges (`gauge = 1`, destructive pairs `< -0.001` tagged `INVESTIGATION_CANDIDATE`).
- `28 HYPEREDGE` rows: all `20` $|S|=3$ cross-entropy triple interactions (`he:m2_triple_001..020`, `mobius-interaction:cross_entropy:L2`, carrying exact `I=...;lo=...;hi=...;ctrl_logit=3.552714e-15`) plus all `8` $|S|=3$ triples with non-zero argmax-flip interaction (`he:m2_flip_triple_*`, `mobius-interaction:argmax_flip:L3`, including `he:m2_flip_triple_013` with `I=+0.500000000`). Zero 3-strand interactions are misrepresented as 3 independent pairwise edges.
