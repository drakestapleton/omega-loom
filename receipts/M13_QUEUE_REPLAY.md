# M13 local W4 replay and individual retention

**Both copies passed selection and failed transfer. No copy was installed.**
The two private W4 copies lowered mean cross-entropy (CE) in each of 32
selection windows and preserved every frozen success there. Neither added
a correct top-1 prediction on its own named target. The later blocks
revealed losses for both copies. GPU_VERDICT=NOT_RUN.

| Local copy at blend 0.25 | Original CE change | Frozen CE | Copy CE | Change | Retained on target | Added on target |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Physics YM, council of seven | +0.026980 | 5.003590 | 5.002631 | -0.000959 | 59/59 | 0 |
| Math NT, primary only | +0.003199 | 4.696492 | 4.695874 | -0.000618 | 81/81 | 0 |

## BEHAVIORAL_AGREEMENT

[Physics](M13_PHYSICS_REPLAY.tsv) preserved 3,138/3,138 successes and gained
4. [Math](M13_MATH_REPLAY.tsv) preserved 3,138/3,138 and gained 5. The two
runs share the same 8,192 scored positions. Scores are mean next-token CE
in nats. The TSV uses rounded micro-nats per 256-position window. The last
line averages window scores and window reductions separately, so displayed
differences can differ by one micro-nat. Exact position alignment, strict
improvement in each window and zero individual losses are required.

Each of the eight M12 pillars and first seven partitions contributes two
consecutive windows. The named examples and retention partitions contribute
one more each. Those windows informed selection, including ones named
heldout. The final sealed partition was excluded.

### Transfer to later parts of the same files

The two fixed copies were scored separately on every complete block
after the M12 prefix of each of the two target source files. Each route
saw the same 54,272 labels. The [totals](M13_TRANSFER.tsv) give separate
source and route counts. The [block table](M13_TRANSFER_BLOCKS.tsv) and
[changes](M13_TRANSFER_CHANGES.tsv) retain every loss and gain.

| Route | Retained out of 29,175 | Lost | Gained | Lower CE | Lower CE with a loss | Passed both checks | Mean CE change in micro-nats |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Physics | 29,170 | 5 | 6 | 158/212 | 3 | 155/212 | -395 |
| Math | 29,162 | 13 | 13 | 115/212 | 9 | 106/212 | 0 |

The physics mean improved even though the route lost five predictions.
The math top-1 total stayed at 29,175 while the identities of 13 correct
predictions changed. Its mean CE delta rounds to zero. On their own
source suffixes, physics lost two of 23,415 hits and math lost six of
5,760 hits. Any one loss blocks promotion.

Run `bash tests/test_m13_queue.sh --suffix` for a fresh CPU reproduction.
The runner round-trips both entire sources, including comments, with
the 4,096-token vocabulary at the M12 source revision of Principia,
`049c1a96eb7188500604d7dac7347e8e7f05ce4b`. The files are
`src/omsci_su3_mm_osrp_gap_m6.om` and
`src/omsci_mertens_chebyshev_prime.om`. It checks the encoded prefix
against M12 and skips 514 tokens. Each following disjoint block uses
one initial token and 256 next-token labels. This leaves 152 physics
and 48 math tokens unused. Positions and label indices start at zero.
The recorded label index is the absolute token offset in the source.
The default gate audits the [complete trace](../fixtures/m13_queue_suffix.trace)
and recomputes the selection runs. The longer run regenerates the trace
and margin measurements before comparing the same receipts.

This is a diagnostic within two source files. Checkpoint exposure is
unknown. The 32 selection windows, these suffixes, and the four inspected
sites all belong to development. There was no sealed evaluation or GPU run.

### Wilson volume

The original [overlay](m13_om4_weave_overlay.tsv) and
[queue](M13_CRYSTALLIZATION_QUEUE.tsv) preserve the original inputs.
The current scan binds `paper:ym-volume-25136494` to
`paper597_ym_volume` in Principia at
`5279e5fbe8d0668412964a0db42d4964be073a1a`.
The 672 bytes of `paper/ym_volume.omp` have SHA-256
`70203b16a17869489070cb60cfa77e70f78263b5294f28ef7637f24a89eb33ca`.
Inspector returned `x0=0x7da50fca8faee0d9` and
`root=0xda3af53bf31c55b1`. This checks provenance. The historical scan
keeps its external gap. A missing local file leaves that gap open and
a substituted, short, long or corrupted file fails with code 61.

## DETERMINISTIC_EXECUTABLE

Run `bash tests/test_m13_om4_weave.sh` in a full checkout with the pinned
Spark inputs. The builder sees two read-only Principia snapshots in
isolated runs. It checks the 592-entry input against Loom at
`e365a51ce09344969a5c82d7682ef43c4d6a36a6` and the 603-entry input against
the current tree. The historical overlay must match byte for byte.
The current scan must reproduce its results twice. The old 593-paper
graph counts the external paper separately. Each executable has a bounded run.

The [runner](../tests/test_m13_queue.sh) pins the [original W4 files](../fixtures/m13_queue_source.sha256),
[panel inputs](../fixtures/m13_queue_panels.sha256), CK03 checkpoint and
evaluator. It copies values into new OLLMSP02 artifacts. It preserves
signed W4 digits and changes normal binary32 scale exponents, then rebuilds
the payload and header checksums. Row indices start at zero.

* Physics uses [seven copies](../fixtures/m13_queue_physics.sha256), each
  with all scales divided by 128, in registry order.
* Math uses SID 102 with scales divided by 32. Rows 8, 16, 56, 62 and 63
  receive a further factor of 1/8 after the uniform copy raised CE on
  `06_retention.w1`. Halving row 52 again addressed a remaining increase
  on `03_heldout_examples.w2`. The final file SHA-256 is
  `bc9e431d54e791f09e08f9b0a376f689c752fad4994e326978312337b9cf4c57`.

The external OM-4 M9 breaker must reproduce all six
[decisions](M13_EXTERNAL_BREAKER.txt). Cycles 1 and 2 each retained 6/6.
The transcript includes two rejected attempts, a missing dependency
and a self-acceptance control. The separate queue breaker reads fresh
fcache inputs, recomputes the residuals, all 4,096 logits, CE and top-1s,
and checks both vector hashes and CE against pinned Helix spchord outputs.
The scalar CE uses max-shifted binary64 exponentials and logarithms,
checked against the evaluator at micro-nat resolution. This is a bounded
numerical comparison. The two accepted initial runs use the frozen
checkpoint as parent.

For each successor use `bash tests/test_m13_queue.sh --proposal DIR`.
Supply the seven named files under `DIR/physics` and `sci_math.sp2` under
`DIR/math`. The runner recreates the published parent, pins its receipts,
copies proposals to private scratch, prints their hashes and compares
each route to both the parent and the frozen checkpoint on the suffixes
first, then the selection windows. Any missing
success in their union fails. The gate also rejects a CE tie, SID change,
omitted parent, incorrect panel or mismatched report. It cannot install
weights. A later accepted parent must be pinned and replayed before the
next cycle can advance.

Two concrete controls exercise individual retention. The old math
fallback lowered CE and kept 81 hits by losing 12 and gaining 12. The
breaker returned 73. Treating a rejected uniform prototype as a
hypothetical parent also returned 73. At position 168 of
`01_physics_ym.w1`, that prototype solved label 10. The frozen model
and the final math copy both chose 307. This checks the parent-only
case separately from the frozen comparison.

## CROSS_TARGET_PARITY

The replay summaries from Linux AArch64 and signed Apple Silicon runs
compare byte for byte. Mac runs consume the same cached windows and
oracle reports. See SHA256SUMS.txt for individual sources and result
files. The exact assembled queue breaker has these SHA-256 values.

| Target | Compiler | Breaker binary |
| --- | --- | --- |
| Linux AArch64, Loom | `6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173` | `7d670e86953752300a068ba1b1f2e65ce4ead14f0ecedbcfac51fa37552dceea` |
| Linux AArch64, Harness | `34d611ca0415eab1728d3234911d90e74af17ba9ab0c581d559f48274d7ca6d3` | `14305f949d6bf2b66c7c00bcfb3fd6b4fbeb3cd7afcdaa00df00b9563bbc330c` |
| a64macos | `31e72871859828e19493d7395b9c70ff52e6f318bf1a8739863536d1897e2a72` | `6b2e45725a7c8e9ce0cc901b257b5e2d99b6b337bb6d4282b33643ee05796725` |

The source before the Mac target directive hashes to
`424c08dcd37d4dd14774171314a4173a0e61cb1e390f4b2ed4b409f21b4c3e9c`.

## IDEAL_ALGEBRA

[The imports](../proofs/bridges/LoomWeightBridges.lean) use the integer
Welch bound for equal-norm rows (paper 64), signed CRT uniqueness with
the 17-modulus bank, range and positivity assumptions (paper 300), and
a solved target shift with an exact cancellation premise (paper 588).
They connect to Loom's Gram matrix, Q28 margin gate and Conductor's
rank-one result. [QueuePolicy](../proofs/bridges/QueuePolicy.lean) proves
the implication from zero missed sites to preserving each frozen or
parent success, plus the integer scaling identity. These theorems do
not prove the parser, floating-point execution or measured margins.

Run `bash tests/test_weight_bridges.sh` using Lean 4.36.0 with
`PRINCIPIA_REPO` containing `049c1a96eb7188500604d7dac7347e8e7f05ce4b`
and `CONDUCTOR_REPO` containing `3d73e43e2443d7a644edde1d3d12c4c39ad3654c`.
The test builds clean imports and checks [14 direct references](M13_PROOF_LINKS.txt)
in elaborated proof terms. It rejects a spurious dependency and three
false statements. The new list, CRT and vector obligations are
LEAN_ONLY_EVIDENTIA_UNSUPPORTED and LEAN_VERIFIED. The existing M3
Evidentia dual result applies only to its original obligations.

### Why one gain per copy is insufficient

In the number theory suffix, both copies lost token 34 (a double quote)
to space at label index 1224. Math gained token 112 at index 3577.
Physics gained token 290 at index 3875. In each case a proposal must
keep both the old hit and its own new hit, even across blocks.
[The four measured margins](M13_SCALAR_PAIR.tsv) compare each target
with one specific rival. A negative gap alone rules out a win.
The replay also ranks all 4,096 tokens at each site.

| Copy and absolute label index | Rival | Frozen gap | Gap at half strength | Local copy gap |
| --- | ---: | ---: | ---: | ---: |
| Math 1224 | 32 | +0.004033288 | -0.000891641 | -0.005816569 |
| Math 3577 | 2568 | -0.007650798 | -0.003187704 | +0.001275391 |
| Physics 1224 | 32 | +0.004033288 | -0.004457917 | -0.012949121 |
| Physics 3875 | 264 | -0.005708282 | -0.002635204 | +0.000437873 |

The model fixes the context, trunk and activations. Multiply the entire
post-trunk residual addition of **one** route by a rational `p/q`, with
`q > 0`. At zero we obtain the frozen model. At one we obtain the local
copy at quarter blend. With endpoint gaps `a,b` in nanologits, assume
the gap times `q` is at most `a*(q-p) + b*p + 100000*q`. The allowance
is 0.0001 logit in the favorable direction at the queried multiplier.
This assumption separates the exact algebra from floating-point behavior.

At half strength the upper bounds for both gaps are already negative.
At and above half, the quote gap can only decrease in that bound.
At and below half, the gained token's gap can only decrease. Thus no
single multiplier meets individual retention for either copy under
these assumptions. The result leaves changes to individual rows, routing
and other contexts open. The midpoint replay checks the affine estimate
to 1e-10 logit before rounding. It supplies no global rounding guarantee.

[QueuePair](../proofs/bridges/QueuePair.lean) connects the four bounds
to the requirement to preserve both hits. The [integer inequalities](../spec/loom_m13_pair.espec)
are EVIDENTIA_SUPPORTED_DUAL and DUAL_VERIFIED. The test regenerates the
[OMEV01 file](../fixtures/loom_m13_pair.omev) and Lean module, runs the
native kernel with zero opted-in axioms, requires `verify-dual` success
and rejects `--neg-flip-ge-gt` with code 81. The variable multiplier
and list argument are LEAN_ONLY_EVIDENTIA_UNSUPPORTED and LEAN_VERIFIED.
[Seven checked references](M13_PAIR_LINKS.txt) include each imported
inequality. A deliberately crossed route fails dependency inspection.

```text
sorry_count: 0
native_decide_count: 0
axioms: [propext, Classical.choice, Quot.sound]
broken_model_controls: 6/6 refuted (REFUTED_AS_EXPECTED)
refuted: true
```
