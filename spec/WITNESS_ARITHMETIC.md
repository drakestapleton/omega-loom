# Omega Witness Arithmetic Specification (`W_6` Exterior, Sedenion Witness, and Compiler-Declared Algebraic Contracts)

Date: 2026-12-13
Repository: `omega-loom` (`Pure Seeded OM-2`)
Status: Normative (Milestone W1, Track A)
License: `Apache-2.0 WITH LLVM-exception` (see `LICENSE` and `NOTICE`)

## What This Unlocks

Standard floating-point and signed-integer arithmetic destroys information whenever opposite-sign paths cancel (`+1 + (-1) = 0`) or whenever an algebraic rule discards a repeated generator (`g_i * g_i = 0`). Once cancelled, a compiler or runtime cannot tell whether zero meant "nothing happened" or "two opposing contributions collided and annihilated."

Omega Witness Numbers (`W = <P, N, R>`) preserve all three channels simultaneously in exact integer arithmetic:

1. **Simultaneous 3-Algebra Readout in One Register:** Every 64-component `W_6` register carries Grassmann (`P - N`), Zeon (`P + N`), and Unrestricted Idempotent (`P + N + R`) values at the same time with exact conservation (`T = P + N + R`).
2. **Exact Annihilation Localization in Sedenions:** Zero-divisor cancellations such as `(e_3 + e_10)(e_6 - e_15)` no longer vanish silently into `0`; they record exact balanced cancellation (`e_5 = <1, 1, 0>`, `e_12 = <1, 1, 0>`) while preserving `Net = 0`.
3. **Compiler-Declared Algebraic Contracts:** Every algebraic type declares its exact laws (`associative`, `commutative`, `reversible`, `cancellation_preserving`, `overflow_checked`) so compiler optimization passes cannot silently re-parenthesize a non-associative algebra (`SEDENION_WITNESS`) or drop checked overflow guards on packed 32-bit registers.

---

## 1. Omega Witness Coefficient `W = <P, N, R>`

An Omega Witness coefficient is a triple of non-negative integers:

```text
W = <P, N, R> in N^3
```

where:
- `P` (Positive): count or weight of surviving positive-parity paths.
- `N` (Negative): count or weight of surviving negative-parity paths.
- `R` (Rejected): count or weight of collision-rejected paths (paths whose product hit a zero orientation `sigma = 0` or inherited rejection from an operand).

### 1.1 Canonical Readout Projections

For any Witness coefficient `X = <P, N, R>`:

| Readout | Formula | Domain | Algebraic Projection |
|---|---|---|---|
| `Net(X)` | `P - N` | `Z` | Signed / Grassmann exterior value |
| `Surviving(X)` | `P + N` | `N` | Unsigned surviving / Zeon value |
| `Total(X)` | `P + N + R` | `N` | Unrestricted Idempotent / total conserved path count |

### 1.2 Exact Componentwise Addition

Given `X = <a, b, c>` and `Y = <d, e, f>`:

```text
X + Y = <a + d, b + e, c + f>
```

Additive identity is `0_W = <0, 0, 0>`. Addition is associative, commutative, and preserves `Net`, `Surviving`, and `Total` linearly.

### 1.3 Exact Signed-Orientation Multiplication (`star_sigma`)

Given `X = <a, b, c>`, `Y = <d, e, f>`, and an algebraic orientation `sigma in {-1, 0, +1}`:

```text
T = (a + b + c) * (d + e + f)
L = |sigma| * (a + b) * (d + e)
D = sigma * (a - b) * (d - e)
X star_sigma Y = <(L + D) / 2, (L - D) / 2, T - L>
```

#### Exactness and Conservation Invariants

1. **Integrality:** For all `a, b, d, e in N` and `sigma in {-1, 0, +1}`, `L` and `D` have identical parity, so `(L + D) / 2` and `(L - D) / 2` are exact non-negative integers with zero rounding or remainder.
2. **Closed-form expansion:**
   - If `sigma = +1`: `X star_{+1} Y = <a*d + b*e, a*e + b*d, T - (a + b)*(d + e)>`.
   - If `sigma = -1`: `X star_{-1} Y = <a*e + b*d, a*d + b*e, T - (a + b)*(d + e)>`.
   - If `sigma = 0`: `X star_0 Y = <0, 0, (a + b + c)*(d + e + f)>`.
3. **Multiplicative Conservation:**
   - `Total(X star_sigma Y) = (L + D)/2 + (L - D)/2 + (T - L) = T = Total(X) * Total(Y)`.
   - `Surviving(X star_sigma Y) = L = |sigma| * Surviving(X) * Surviving(Y)`.
   - `Net(X star_sigma Y) = D = sigma * Net(X) * Net(Y)`.
4. **Multiplicative Identity:** `1_W = <1, 0, 0>` satisfies `1_W star_{+1} X = X star_{+1} 1_W = X`.

---

## 2. 64-Component 6-Generator Exterior Algebra `W_6`

The 6-generator Witness Exterior Algebra `W_6` has 64 basis subsets indexed by 6-bit bitmasks `m in {0, 1, ..., 63}`, corresponding to ordered subsets of generators `{g_1, g_2, g_3, g_4, g_5, g_6}` where generator `g_k` (`k in {1..6}`) has bitmask `1 << (k - 1)`.

### 2.1 Basis Product Rule

For basis masks `m1, m2 in {0..63}`:

- **Target subset address:** `m_out = m1 | m2` (bitwise OR).
- **Overlap rejection:** If `(m1 & m2) != 0`, then `sigma(m1, m2) = 0`. All weight is routed to the `R` channel of `m_out = m1 | m2`.
- **Canonical exchange-parity sign:** If `(m1 & m2) == 0`, let `inv(m1, m2) = |{(i, j) : bit i in m1, bit j in m2, i > j}|`. Then:
  ```text
  sigma(m1, m2) = +1  if inv(m1, m2) is even
  sigma(m1, m2) = -1  if inv(m1, m2) is odd
  ```
- **Algebraic product of registers `A, B in W_6`:**
  ```text
  (A * B)[m] = sum_{m1 | m2 = m} (A[m1] star_{sigma(m1, m2)} B[m2])
  ```

### 2.2 Simultaneous 3-Algebra Readouts

For any register `W in W_6`, reading each coordinate `m in {0..63}` yields:
- **Grassmann exterior algebra `Lambda(6)`:** `G[m] = P[m] - N[m]`.
- **Zeon algebra `Z(6)`:** `Z[m] = P[m] + N[m]`.
- **Unrestricted idempotent subset algebra:** `U[m] = P[m] + N[m] + R[m]`.

### 2.3 Exact Associativity over Elementary Labelled States

`W_6` has `64 * 3 = 192` elementary labelled states `(mask in {0..63}, slot in {P, N, R})`. Because bitwise OR is associative, pairwise disjointness is associative, and `inv(m1, m2) + inv(m1 | m2, m3) = inv(m2, m3) + inv(m1, m2 | m3)` on disjoint masks, `W_6` is strictly associative across all `192^3 = 7,077,888` triples:

```text
(x * y) * z == x * (y * z)   for all x, y, z in {0..191}
```

### 2.4 Benchmark Reference: 6th Power `(g_1 + g_2 + g_3 + g_4 + g_5 + g_6)^6`

Let `S = g_1 + g_2 + g_3 + g_4 + g_5 + g_6` (each generator mask `1, 2, 4, 8, 16, 32` initialized to `<1, 0, 0>`).
Then `W = S^6` matches the exact enumeration of all `6^6 = 46,656` 6-position words coordinate-by-coordinate across all 64 subsets:
- Mask `63` (`|m| = 6`): `<360, 360, 0>` (`720 = 6!` surviving permutations, `Net = 0`).
- Masks with `|m| = 5` (6 coords): `<0, 0, 1800>` (`max R = 1800`).
- Masks with `|m| = 4` (15 coords): `<0, 0, 1560>`.
- Masks with `|m| = 3` (20 coords): `<0, 0, 540>`.
- Masks with `|m| = 2` (15 coords): `<0, 0, 62>`.
- Masks with `|m| = 1` (6 coords): `<0, 0, 1>`.
- Mask `0` (`|m| = 0`): `<0, 0, 0>`.
- Total sum across all 64 coordinates: `<360, 360, 45936>`, with `360 + 360 + 45936 = 46,656` (`46,656 / 46,656` paths conserved).

---

## 3. Sedenion 16-Component Witness Algebra (`SEDENION_WITNESS`)

The 16-component Sedenion Witness algebra equips the standard Cayley-Dickson sedenion basis `{e_0, e_1, ..., e_15}` with Omega Witness coefficients `W = <P, N, R>`.

### 3.1 Cayley-Dickson Basis Multiplication Table

Doubling from dimension `n` to `2n` follows the standard Cayley-Dickson product:

```text
(a, b) * (c, d) = (a * c - d^* * b, d * a + b * c^*)
(a, b)^* = (a^*, -b),   e_0^* = e_0,   e_k^* = -e_k (k > 0)
```

For basis elements `e_i, e_j` (`i, j in {0..15}`):
- Target basis index: `k = i ^ j` (bitwise XOR).
- Orientation sign: `s(i, j) in {-1, +1}` computed iteratively across doubling levels `n = 8, 4, 2, 1` (zero recursion, zero call cycles).
- Register product:
  ```text
  (A * B)[k] = sum_{i ^ j = k} (A[i] star_{s(i, j)} B[j])
  ```

### 3.2 Zero-Divisor Annihilation Localization and Non-Associativity

1. **Zero-divisor pair `(e_3 + e_10) * (e_6 - e_15)`:**
   - Standard sedenion arithmetic collapses this product to `0`.
   - In `SEDENION_WITNESS`, `e_3 * e_6 = +e_5`, `e_10 * (-e_15) = -e_5`, `e_3 * (-e_15) = -e_12`, and `e_10 * e_6 = +e_12`, yielding:
     - `e_5 = <1, 1, 0>` (`Net = 0`, `Surviving = 2`, exact annihilation witness)
     - `e_12 = <1, 1, 0>` (`Net = 0`, `Surviving = 2`, exact annihilation witness)
     - All other 14 components `<0, 0, 0>`.
2. **Constructive counterpart `(e_3 + e_10) * (e_6 + e_15)`:**
   - Yields `e_5 = <2, 0, 0>` and `e_12 = <2, 0, 0>` (`Net = +2`, `Surviving = 2`), all other 14 components `<0, 0, 0>`.
3. **Explicit Non-Associativity (`associative = FALSE`):**
   - `SEDENION_WITNESS` is strictly non-associative. For example, `(e_1 * e_2) * e_4 = +e_7 = <1, 0, 0>` whereas `e_1 * (e_2 * e_4) = -e_7 = <0, 1, 0>`, and `(e_1 * e_2) * e_8 = +e_11 = <1, 0, 0>` whereas `e_1 * (e_2 * e_8) = -e_11 = <0, 1, 0>`.

---

## 4. Packed 32-Bit Bounded Word Layout and Checked Overflow Escalation

For compact register-file storage of `W_6`, each coordinate `<P, N, R>` packs into one 32-bit unsigned word (`4` bytes), giving a `256`-byte register for all 64 coordinates:

| Bit Range | Width | Field | Max Value | Purpose |
|---|---:|---|---:|---|
| `bits [0..8]` | `9` | `P` | `511` | Positive surviving count |
| `bits [9..17]` | `9` | `N` | `511` | Negative surviving count |
| `bits [18..28]` | `11` | `R` | `2047` | Rejected collision count |
| `bits [29..31]` | `3` | `rsvd` | `0` | Reserved (must be `0` in valid packed words) |

### 4.1 Packing Formula and Mandatory Checked Overflow Escalation

```text
word32 = (P & 0x1ff) | ((N & 0x1ff) << 9) | ((R & 0x7ff) << 18)
```

Before committing any packed 32-bit word, the runtime MUST verify:

```text
P <= 511  AND  N <= 511  AND  R <= 2047
```

- **Silent wrap-around is forbidden.** If any coordinate exceeds its bounded bit width, the checked packer MUST flag overflow (`trap_free = 1`, zero silent truncation) and escalate to widened 64-bit-per-channel representation (`u64 P, u64 N, u64 R`, 24 bytes per coordinate, 1,536 bytes per 64-component register).
- **Exact Boundary Verification:**
  - `S^6` fits inside the 32-bit packed register (`max P = 360 <= 511`, `max N = 360 <= 511`, `max R = 1800 <= 2047`; `0` overflowing coordinates).
  - `S^7` exceeds the 11-bit `R` cap (`2047`) on exactly `22` coordinates: all `15` subsets of size 4 (`R = 8400`), all `6` subsets of size 5 (`R = 16800`), and the `1` subset of size 6 (`R = 15120`), while the `20` subsets of size 3 (`R = 1806`), `15` subsets of size 2 (`R = 126`), `6` subsets of size 1 (`R = 1`), and `1` empty subset (`R = 0`) remain within bounds. Checked packed mode MUST reject `S^7` cleanly (`rc = 66`, `overflow_coords = 22`) before widening.

---

## 5. Compiler-Declared Algebraic Contract Registry

Compiler passes (re-association, common-subexpression folding, strength reduction, dead-cancellation elimination, and register narrowing) MUST consult the declared algebraic contract of each numeric type before rewriting any expression.

| Type ID | `associative` | `commutative` | `reversible` | `cancellation_preserving` | `overflow_checked` | Forbidden Rewrites |
|---|---|---|---|---|---|---|
| `W6_EXTERIOR` | `TRUE` | `FALSE` | `FALSE` | `TRUE` | `TRUE` | Swapping operand order (`a*b -> b*a`), eliding balanced `P/N` pairs, silent 32-bit wrap |
| `SEDENION_WITNESS` | `FALSE` | `FALSE` | `FALSE` | `TRUE` | `TRUE` | Re-parenthesizing `(a*b)*c <-> a*(b*c)`, swapping operands, eliding zero-divisor pairs |
| `DUAL_F64` | `TRUE` | `TRUE` | `FALSE` | `FALSE` | `FALSE` | Dropping nilpotent `eps` terms when first-order derivative is live |
| `Q28_NEURAL_WITNESS` | `FALSE` | `FALSE` | `FALSE` | `TRUE` | `TRUE` | Re-parenthesizing fixed-point rounding chains, silent Q28 saturation/wrap |
| `MOBIUS_64` | `TRUE` | `TRUE` | `TRUE` | `TRUE` | `TRUE` | Dropping subset-inversion parity signs, unchecked 64-bit accumulation |

### 5.1 Fail-Closed Enforcement Rules

1. **Non-associative re-parenthesization refusal (`rc = 67`):** Any optimization pass attempting `(a * b) * c -> a * (b * c)` on a type with `associative = FALSE` (such as `SEDENION_WITNESS`) MUST fail closed and emit the concrete counterexample triple.
2. **Packed overflow refusal (`rc = 66`):** Any packed 32-bit store where `P > 511`, `N > 511`, or `R > 2047` on a type with `overflow_checked = TRUE` MUST fail closed with exact overflow coordinate count before escalating to widened 64-bit channels.
3. **Conservation tamper refusal (`rc = 68`):** Any Witness triple claiming a `Total` value `T != P + N + R` MUST fail closed with zero receipt mutation.
