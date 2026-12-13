# Milestone M1 Immutable OMLOOM01 Manifest and Dual-Contract Composition Receipt

Date: 2026-12-13
Repository: `omega-loom` (Pure Seeded OM-2)
Pinned Sibling Upgrade: `omega-helix` commit `95663fb015495029cb2039731d8e8eab2e0d41d6` (`build/ollm-loom`, SHA-256 `3bbd80e7f101ebcd77bc397aafa52acfad163cd365df96a601037dc61d571a85`)
Execution Scope: CPU-only live AArch64 execution against frozen `CPU_15.8M` spine and 8 unified `OLLMSP02` strands (zero GPU or VFIO execution; GB10 GPU verdict: `NOT_RUN` (`CPU_ONLY_GB10_PENDING_M9`); M4+ Lean 4 proofs: `NOT_RUN`)

## What This Unlocks

Milestone M1 turns post-trunk multi-strand composition into a bit-exact, tamper-evident, outward-rounded Pure Seeded OM-2 engine verified across a live unified 8-strand Science Council library on `CPU_15.8M`:

1. **Immutable, Order-Canonical `OMLOOM01` Manifests (`src/loom_manifest.om`):** Every composition locks its frozen spine (`base_h`), exact tokenizer digest (`TOK_CPU_15.8M`, rejecting `TOK_GB10_156M` fail-closed with `rc=72`), canonical `(sid, strand_sha256)`-sorted strand list (deterministically breaking same-`sid=102` ties), dual `f64` + Q28 weights, policy/evidence digests, and `manifest_sha256`. Permuting the input order produces byte-identical `.oml` manifests; any 1-bit tamper, unsorted order, duplicate entry, wrong tokenizer, wrong `base_h`, or NaN/Inf/negative weight fails closed immediately.
2. **Bit-Exact Dual-Contract Composition Engine (`src/loom_core.om`):** Executes both deterministic `F64_CANONICAL` post-trunk superposition and zero-float outward-rounded integer `Q28_OUTWARD_CERT` (`Q = 2^28`, 32x32->128-bit split multiply, checked overflow before every fixed-point operation, all 5 exact certificate states). Across all 4 real `CPU_15.8M` trunk probes and all 8 strands (`131,072` vocab logit deltas), `build/loom_core` matches `omega-helix/build/ollm-loom` with **0-bit difference** and encloses **100% (`4,096 / 4,096`)** of `F64_CANONICAL` vocab logits inside certified `Q28_OUTWARD_CERT` intervals.
3. **Strict Epistemic Separation:** Rather than collapsing mathematical theory, single-target binary execution, cross-hardware parity, and empirical cross-entropy into one pass badge, this receipt keeps all four normative categories from `spec/OMLOOM01.md` Section 4 strictly separated below.

## Pinned Artifacts and Unified CPU_15.8M Strand Library

No `.ck`, `.sp`, or `.sp2` binary weight files are committed to git; live external strands under `/home/drakestapleton/.local/share/omega-loom/strands/cpu15m/` are referenced strictly by path and FIPS 180-4 SHA-256.

| Artifact / Strand | Role | `sid` | Size (B) | `base_h` (`hex`) | FIPS 180-4 SHA-256 |
|---|---|---:|---:|---|---|
| `src/loom_manifest.om` | Pure-OM-2 `OMLOOM01` manifest engine | - | `49,239` | - | `1bee799425351bd2e108751a5a182b46c7439753e2dcfcaf984f23f138488046` |
| `src/loom_core.om` | Pure-OM-2 dual numerical composition engine | - | `80,971` | - | `e8456db8a24099ff6c4560c6f1ac13aad1aa4bbd6090ef738c14a0394f45a8d0` |
| `build/loom_manifest` | Compiled AArch64 OM-2 binary (`omc` pinned) | - | `77,640` | - | `c93308302625b23bdaf0550484d8ef9d12551eec12a78ea4b5877e8f1cdd17fd` |
| `build/loom_core` | Compiled AArch64 OM-2 binary (`omc` pinned) | - | `133,904` | - | `6491230cad12bc9595a89a9ff47db317aff8d8e2631b9051039809af1b9106d6` |
| `omega-helix/build/ollm-loom` | Reference `spchord` / `spdumpz` CPU binary | - | `1,118,988` | - | `3bbd80e7f101ebcd77bc397aafa52acfad163cd365df96a601037dc61d571a85` |
| `fixtures/m1_cpu15m_8strand.oml` | Immutable `OMLOOM01` manifest (`K=8`, `ties=1`) | - | `704` | `0xa8c063795f3c9004` | `7c18bd2c850ac00eac00732b7e98c580f0b78444ddd5adfa8d730afa2f35a6e4` |
| `fixtures/m1_cpu15m_probes.bin` | `OMLMPRB1` 4-probe x 8-strand reference dump | - | `1,290,760` | `0xa8c063795f3c9004` | `4c13c21f7599b2adc53a57753448adeab58620be23d4c55b2ce0d6c1cfe9feed` |
| `fixtures/m1_eval_probe.tok` | Pinned `omega4096.bin` BPE eval token stream | - | `11,826` | - | `b3f74a33aa9a92d7572a5d201ff2edbb599771fbe97022e7d3981bf84e0278b1` |
| `cpu15m/sci_physics.sp2` | Unified Science Council strand (`f_exp=64, W4`) | `101` | `18,512` | `0xa8c063795f3c9004` | `574a4996f1e0f0b2e92a38371490783770063ab361199f526bf1d48acd2b4d46` |
| `cpu15m/sci_math.sp2` | Unified Science Council strand (`f_exp=64, W4`) | `102` | `18,512` | `0xa8c063795f3c9004` | `18012bb404f76d4087e566a40082ad15e4426bd41693352e235bd005983c101a` |
| `cpu15m/sci_math_alt.sp2` | Same-`sid` tie-break partner (`f_exp=64, W4`) | `102` | `18,512` | `0xa8c063795f3c9004` | `e066a7d7cf91be059108c7a18ad5a3ffa3abbbfd54a0029187fe04e70bd713ba` |
| `cpu15m/sci_verify.sp2` | Unified Science Council strand (`f_exp=64, W4`) | `103` | `18,512` | `0xa8c063795f3c9004` | `b0be7633bdbb52b3a556af352dead6502cb280e2ddd04b470d6ea4ef8a8f9878` |
| `cpu15m/sci_bio.sp2` | Unified Science Council strand (`f_exp=64, W4`) | `104` | `18,512` | `0xa8c063795f3c9004` | `4c0db5bd1827b9015e133d0079b7d2467ea1187ef7da8317e6381d78419023c8` |
| `cpu15m/sci_evidentia.sp2` | Unified Science Council strand (`f_exp=64, W4`) | `105` | `18,512` | `0xa8c063795f3c9004` | `2cc9bf79103d738973ffb0f6197cb26d0fa71243b6e99e23bd27635641accf33` |
| `cpu15m/sci_adversary.sp2` | Unified Science Council strand (`f_exp=64, W4`) | `106` | `18,512` | `0xa8c063795f3c9004` | `3bbc4d454746a4da9d4d43efee2efdfc02f8c5020415f5169948a972fcc6f5ba` |
| `cpu15m/zero_id.sp2` | Exact all-zero `W_down` identity strand (`W4`) | `107` | `18,512` | `0xa8c063795f3c9004` | `421f1af79f78b7ddcdd5c384b28b19c1031e5cca150c647a3dfe01118ecaf8a0` |

Note: `fixtures/m1_cpu15m_8strand.oml` stores canonical `manifest_sha256 = 07f45427e544de2ab1a9af02a90a58ee3d1ffc6f43b0719a6c139e4d9feb9e2f` (verified bit-for-bit against independent `head -c 672 fixtures/m1_cpu15m_8strand.oml | sha256sum`).

---

## Receipt Category 1: Ideal Mathematical Algebra (`IDEAL_ALGEBRA`)

Status: `SPECIFIED_AND_TESTED_IN_EXECUTABLE_MODEL; FORMAL_LEAN4_M4_NOT_RUN`
Epistemic State: `UNTESTED` for Lean 4 mechanization (`NOT_RUN` in M1; scheduled for Milestone M4 with zero theorem weakening, `0 sorry`, `0 native_decide`, `axioms: [propext, Classical.choice, Quot.sound]`, and broken-model `negative_controls` refuted).

Exact algebraic properties specified in `spec/composition.md` and `spec/OMLOOM01.md` that M1 implements and tests numerically (without claiming formal proof before M4):
- **Canonical Ordering & Commutativity:** Sorting active strands strictly ascending by `(sid, strand_sha256)` makes multiset composition invariant under input permutation, including same-`sid` ties (`sci_math` `sid=102, sha=18012bb4...` strictly precedes `sci_math_alt` `sid=102, sha=e066a7d7...`).
- **Exact Additive Identity ($A \oplus 0 = A$):** Strictly skipping `w_i == 0` and preserving zero-weight `W_down == 0` (`zero_id.sp2`) leaves residuals and logits unchanged.
- **Lossless Runtime Reversibility:** Composing `{A, B}` never mutates frozen trunk parameters or stored strand weights, so re-evaluating `{A}` reproduces `{A}` identically.
- **Exact Post-Trunk Logit Superposition:** Over $\mathbb{R}$, $\ell_{A \oplus B}(z) = \ell_0(z) + w_A d_A(z) + w_B d_B(z) = \ell_A(z) + \ell_B(z) - \ell_0(z)$, bounded in binary64 by Higham forward error $\varepsilon_{\text{exec}}^{f64} = 4 \gamma_{D+K+64} \max_v \sum_j (|z_j| + |\Delta z_j|)|W_{TE,vj}|$.
- **Q28 Outward-Rounding Soundness:** For exact real inputs enclosed in signed Q28 intervals $[a_{lo}/2^{28}, a_{hi}/2^{28}]$ within $|x| \le 2^{44}-1$, outward-rounded floor/ceil addition, subtraction, halving, ReLU, and 32x32->128-bit split multiplication preserve containment and propagate `INCONCLUSIVE_RANGE` prior to overflow.

---

## Receipt Category 2: Deterministic Executable Behavior (`DETERMINISTIC_EXECUTABLE`)

Status: **`PASS`** (CPU-only AArch64 Grace, pinned `omc` `6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173`, `omega-inspector scan --strict --json` `static_status=CLEAN`, `rc=0`, `call_cycles=0`, `param_over6=0`, `unbounded_while=0`, `0` `.c`/`.h`/`.py` files).
Epistemic State: `MEASURED` (`disposition = ACTIVE`).

### 2.1 `OMLOOM01` Manifest Roundtrip and Permutation Determinism

- `build/loom_manifest --selftest`: `PASS` (`sha256_nist_abc=PASS f64_to_q28=PASS canon_sort_tie=PASS roundtrip_rc=0`).
- Forward vs reversed 8-strand build (`fixtures/m1_cpu15m_8strand.oml`): `cmp` exit `0` (**byte-identical**, `704 B`, `shared_sid_ties=1`, `manifest_sha256 = 07f45427e544de2ab1a9af02a90a58ee3d1ffc6f43b0719a6c139e4d9feb9e2f`).
- `build/loom_manifest verify` against scrambled `.sp2` CLI order: `PASS` (`sp2_checked=8`, exact `base_h=0xa8c063795f3c9004`, exact `TOK_CPU_15.8M` SHA-256 `889fe7f7a44c737ef2b475ac08abb9a7e735c3534d48eb54ef8a7f712c85e7a5`).

### 2.2 Algebraic Laws, Superposition Error, and 100% Vocab Q28 Enclosure

Executed by `build/loom_core algebra-suite` on live `CPU_15.8M` (`V=4096, D=384`) and Probe 0 (`pos=15`, `z_off=464` in `fixtures/m1_cpu15m_probes.bin`):

| Property Verified | Measured Outcome | Status |
|---|---|---|
| Commutativity / Arbitrary Permutation (6 Science Council strands, fwd vs rev) | `perm_0bit=1` (0-bit diff across `dz`, `ell_sup`, `ell_hid`, `ell_hlx`) | `PASS` |
| Same-`sid` Tie Order (`sci_math` + `sci_math_alt`, both `sid=102`, swapped) | `tie_0bit=1` (0-bit diff; `18012bb4...` ordered strictly before `e066a7d7...`) | `PASS` |
| Exact Identity ($A \oplus B(w=0) = A$) | `id_w0_0bit=1` (0-bit diff; strictly skipped) | `PASS` |
| Exact Identity ($A \oplus \text{zero\_id}(w=1) = A$) | `id_zero_sp2_0bit=1` (0-bit diff) | `PASS` |
| Lossless Runtime Reversibility (`{A}` -> `{A,B}` -> `{A}`) | `rev_0bit=1` (0-bit diff vs original `{A}`) | `PASS` |
| Exact Fixed-Weight Logit Superposition (`ell_sup`) | `sup_max_err = 3e-15` <= `eps_f64 = 9.670e-12` | `PASS` |
| Exact Fixed-Weight Logit Superposition (`ell_hid`) | `sup_hid_err = 2.0e-14` <= `eps_f64 = 9.670e-12` | `PASS` |
| `Q28_OUTWARD_CERT` Vocab Enclosure (`{A, B}`, 6-strand, tie pair) | `4096/4096`, `4096/4096`, `4096/4096` (`eps_q28 = 6.772e-6`) | `PASS` |
| All 5 Certificate States Exercised (`1..5`) | `states5=1,2,3,4,5` (`SAFE`, `VIOL`, `INC_PREC`, `INC_RNG`, `INVALID`) | `PASS` |
| 6-Strand Amplitude Ratio $R(z, w)$ | `0.106430` (`amp_6s_u6=106430`) | `MEASURED` |

### 2.3 Mandatory Negative Controls (Zero Receipt / Fixture Mutation)

All 8 mandatory M1 negative controls (plus M0 `rc=60/61/62`) execute cleanly with fail-closed exit codes and zero file mutation:

| Binary | Negative Control Flag | Expected `rc` | Measured `rc` | Measured State / Reject Detail |
|---|---|---:|---:|---|
| `build/loom_manifest` | `--neg-tamper-manifest` | `71` | `71` | `clean_rc=0 body_flip_rc=71 hash_flip_rc=71 state=INVALID_INPUT` |
| `build/loom_manifest` | `--neg-unsorted-manifest` (`NC-04`) | `71` | `71` | `rev_sid_rc=71 rev_tie_rc=71 dup_rc=71 state=INVALID_INPUT` |
| `build/loom_manifest` | `--neg-tok-mismatch` | `72` | `72` | `cpu_tok_rc=0 gb10_tok_on_cpu_rc=72 state=INVALID_INPUT` |
| `build/loom_manifest` | `--neg-base-mismatch` | `62` | `62` | `clean_rc=0 diff_baseh_rc=62 cross_spine_rc=62 state=INVALID_INPUT` |
| `build/loom_manifest` | `--neg-bad-weight` | `67` | `67` | `nan_rc=67 pinf_rc=67 ninf_rc=67 neg_rc=67 inv_iv_rc=67 state=INVALID_INPUT` |
| `build/loom_core` | `--neg-overflow` | `66` | `66` | `add/mul/cvt_state=INCONCLUSIVE_RANGE trap_free=1` |
| `build/loom_core` | `--neg-nan-inf` | `67` | `67` | `nan/pinf/ninf_w_rc=67 nan/inf_z_state=INVALID_INPUT` |
| `build/loom_core` | `--neg-sp2-tamper` | `61` | `61` | `clean_rc=0 hdr_flip_rc=61 pay_flip_rc=61 state=INVALID_INPUT` |

---

## Receipt Category 3: Cross-Target Numerical Agreement (`CROSS_TARGET_PARITY`)

Hardware Cross-Target Status: **`CPU_ONLY_GB10_PENDING_M9`** (GB10 GPU verdict: `NOT_RUN`; zero GPU/VFIO execution in M1; `XID_DELTA`: `NOT_RUN`).
Epistemic State: `UNTESTED` for CPU-vs-GB10 GPU parity; `MEASURED` for same-target AArch64 CPU dual-implementation parity (`omega-loom/build/loom_core` vs `omega-helix/build/ollm-loom`).

### 3.1 Same-Target Dual-Implementation Parity (`build/loom_core` vs `omega-helix/build/ollm-loom`, AArch64 CPU)

1. **Full 4-Probe x 8-Strand Reference Dump Parity (`build/loom_core verify-helix-probes` vs `fixtures/m1_cpu15m_probes.bin`):**
   - `probes=4` (`pos=15, 63, 127, 255`), `strands=8`:
   - `ell0_diff_bits=0` (`16,384` base logits, `1,048,576` bits compared -> `0` differing bits).
   - `ri_diff_bits=0` (`12,288` hidden residual elements -> `0` differing bits).
   - `di_diff_bits=0` (`131,072` vocab logit-delta elements -> `0` differing bits).
   - `q28_encl_di=131072/131072` (`100.0%` enclosed by zero-float `Q28_OUTWARD_CERT`).
2. **Live 8-Strand Chord Parity (`ollm-loom spchord` vs `loom_core eval-manifest fixtures/m1_cpu15m_8strand.oml` with scrambled CLI strand order):**

| Probe Position | `z_fnv64` (Both) | `logit_fnv64` (Both) | `argmax` (Both) | `max_logit_bits` (Both) | `ratio_bits` (Both) | Bit Diff | Q28 Vocab Enclosure |
|---:|---|---|---:|---|---|---:|---|
| `pos=15` | `106c6462773061bf` | `6652fea31dd099cd` | `695` | `4020a36b70e5f025` | `3fbc31df2a939f01` | `0` | `4096/4096` (`sup` & `hid`) |
| `pos=63` | `d48efce9d0a62434` | `c9ad47d436eeb6bd` | `458` | `402033e872505066` | `3fbc8efe4e21ecd9` | `0` | `4096/4096` (`sup` & `hid`) |
| `pos=127` | `7a1b7df6f774cab6` | `e75048f72ac5f505` | `95` | `4023897eeee8cabf` | `3fc0a6f5bf0b9614` | `0` | `4096/4096` (`sup` & `hid`) |
| `pos=255` | `dd6a8aa45d02f9d4` | `4e26da5af3b4bfa4` | `305` | `401e37a5d04969d4` | `3fbcf47ea2a4b489` | `0` | `4096/4096` (`sup` & `hid`) |

Cross-hardware GB10 GPU parity remains strictly `CPU_ONLY_GB10_PENDING_M9` (`NOT_RUN`).

---

## Receipt Category 4: Behavioral Agreement (`BEHAVIORAL_AGREEMENT`)

Status: `MEASURED` (empirical only; per `spec/OMLOOM01.md` Section 4 and `omega-evidentia` non-promotion rules, empirical cross-entropy improvements NEVER promote to mathematical theorems).
Epistemic State: `MEASURED` (`disposition = ACTIVE`).

Evaluated on `CPU_15.8M` with `omega-helix/build/ollm-loom spchord` over window 0 (`W=1`, `256` tokens) of `fixtures/m1_eval_probe.tok`:

| Configuration | Active Strands | CE Loss (nats) | Bits / Byte (`bpb`) | Delta vs Base (nats) | Mean $R(z,w)$ | Max $R(z,w)$ | `logit_fnv64` |
|---|---:|---:|---:|---:|---:|---:|---|
| `base` (`CPU_15.8M` frozen trunk) | `0` | `4.910946` | `7.084997` | `0.000000` | `0.000000` | `0.000000` | `31b37fd59f00de2c` |
| `zero_id` (`w=1.0`, exact all-zero `W_down`) | `1` | `4.910946` | `7.084997` | `0.000000` | `0.000000` | `0.000000` | `31b37fd59f00de2c` |
| `sci_physics` (`w=1.0`, in-domain) | `1` | `3.606076` | `5.202468` | `-1.304870` | `0.117084` | `0.207212` | `4b8d5ed2d0d40c08` |
| `sci_verify` (`w=1.0`) | `1` | `4.911013` | `7.085094` | `+0.000067` | `0.132055` | `0.196987` | `fb06a108829f26a8` |
| `sci_adversary` (`w=1.0`) | `1` | `5.055712` | `7.293851` | `+0.144766` | `0.129858` | `0.187254` | `2dd779477485ab97` |
| `sci_bio` (`w=1.0`) | `1` | `5.102465` | `7.361301` | `+0.191519` | `0.129637` | `0.211657` | `1acc0dae21739785` |
| `sci_math` (`w=1.0`) | `1` | `5.109969` | `7.372128` | `+0.199023` | `0.140301` | `0.248104` | `93dfff8a2c200ea3` |
| `sci_math_alt` (`w=1.0`) | `1` | `5.181407` | `7.475190` | `+0.270461` | `0.125622` | `0.220846` | `b23c5ebc66f85f2c` |
| `sci_evidentia` (`w=1.0`) | `1` | `5.231271` | `7.547129` | `+0.320325` | `0.140986` | `0.239311` | `4e16a4788eff1f7f` |
| `chord_6s` (`0.5/0.4/0.35/0.25/0.2/0.15`) | `6` | `4.171689` | `6.018475` | `-0.739257` | `0.109123` | `0.164742` | `472d3793da982cf9` |
| `chord_8s` (`fixtures/m1_cpu15m_8strand.oml`) | `8` | `4.214933` | `6.080862` | `-0.696013` | `0.117718` | `0.170614` | `5240dc0ac255218e` |
| `chord_8s_rev` (reversed CLI strand order) | `8` | `4.214933` | `6.080862` | `-0.696013` | `0.117718` | `0.170614` | `5240dc0ac255218e` |

Observation: On their own domain calibration corpora during crystallization (`loom-m1-helix`), all 7 trained strands lowered calibration CE loss substantially (`sci_physics` `5.892 -> 4.234`, `sci_math` `3.232 -> 1.861`, `sci_math_alt` `5.588 -> 3.954`, `sci_verify` `3.961 -> 2.755`, `sci_bio` `4.954 -> 3.647`, `sci_evidentia` `3.875 -> 2.274`, `sci_adversary` `4.043 -> 3.173`). On the mixed physics-weighted eval window above, applying an out-of-domain strand at full `w=1.0` modestly increases CE loss (`+0.14` to `+0.32` nats), whereas explicit-weight multi-strand chords (`chord_6s` `-0.739` nats, `chord_8s` `-0.696` nats) remain strictly below base loss and motivate M2 interference analysis and M3 convex safe-region certification.

## `OM4D02` M1 Graph Shard

Source: `receipts/m1_om4d_shards.tsv` (`t_causal = 1`, 12-column `OM4D02` schema matching `spec/epistemic-contract.md` Section 5). Every edge is explicitly tagged `epistemic_state = MEASURED` (`z_evid = 2`), recording all 8 compatible `CPU_15.8M` strand links (`supports`), the same-`sid=102` shared projection basis tie (`interferes-with`, `gauge=1`, `disposition=INVESTIGATION_CANDIDATE`), 0-bit parity between `loom_core` and `ollm-loom`, and negative-control refutation links (`REJECTED_ARCHIVE`).
