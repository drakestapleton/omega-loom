# Post-Trunk Composition Algebra, Interference Calculus, and Convex Safe Weight Regions

Version: 1
Status: Normative (Milestone M0)
Owner: `omega-loom` (`Pure Seeded OM-2`)
License: `Apache-2.0 WITH LLVM-exception`

## 1. Exact Post-Trunk Residual Algebra

Let a frozen `OLLMCK01`/`OLLMCK02`/`OLLMCK03` transformer trunk map a token prefix to its final post-trunk hidden activation $z \in \mathbb{R}^D$, with tied/final unembedding matrix $W_{TE} \in \mathbb{R}^{V \times D}$ producing base logits:

$$\ell_0(z) = W_{TE} z \in \mathbb{R}^V$$

Each Merkle-verified `OLLMSP02` razor strand $i \in \{1, \dots, K\}$ bound to the same spine (`base_h`, `L`, `D`, `tokenizer_sha256`) defines a deterministic 4-sparse signed hash-orthogonal feature map (`sp2_feat_oa` in `omega-helix/native/spiral.om`) parameterized by `(sid_i, f_exp_i, D)` with ReLU activation and unit bias feature $\phi_i(z)_{f_{exp,i}-1} = 1.0$, together with its learned down-projection matrix $W_{down,i} \in \mathbb{R}^{D \times f_{exp,i}}$.

The strand's post-trunk hidden residual and corresponding logit delta are:

$$r_i(z) = W_{down,i} \phi_i(z) \in \mathbb{R}^D$$

$$d_i(z) = W_{TE} r_i(z) \in \mathbb{R}^V$$

Stack the $K$ residuals and logit deltas column-wise into matrices:

$$H(z) = \begin{bmatrix} r_1(z) & \cdots & r_K(z) \end{bmatrix} \in \mathbb{R}^{D \times K}, \qquad D(z) = \begin{bmatrix} d_1(z) & \cdots & d_K(z) \end{bmatrix} = W_{TE} H(z) \in \mathbb{R}^{V \times K}$$

Under composition weight vector $w = (w_1, \dots, w_K)^T \in \mathbb{R}^K$, the composed hidden state and composed logits satisfy the exact post-trunk linear identity:

$$z_w = z + H(z) w = z + \sum_{i=1}^K w_i r_i(z)$$

$$\ell_w(z) = W_{TE} z_w = \ell_0(z) + D(z) w = \ell_0(z) + \sum_{i=1}^K w_i d_i(z)$$

### 1.1 Scope Boundary of Exact Linearity

Exact logit linearity holds strictly because all `OLLMSP02` strands inject AFTER the frozen trunk's final layer norm and attention/MLP stack (directly before the linear unembedding $W_{TE}$). Any mid-trunk, KV-cache, or looped-core injection violates post-trunk linearity and MUST NOT invoke post-trunk linear safety bounds.

## 2. Three Interference Gram Matrices

At every probe state $z$, pairwise geometric coupling among the $K$ active strands is measured by three distinct symmetric positive semi-definite ($K \times K$) Gram matrices:

### 2.1 Hidden-Space Gram Matrix $G^H(z)$

$$G^H(z) = H(z)^T H(z), \qquad G^H_{ij}(z) = \langle r_i(z), r_j(z) \rangle$$

Captures raw Euclidean overlap and cancellation in hidden space $\mathbb{R}^D$ and governs the second-order amplitude cone norm $\|H(z) w\|_2^2 = w^T G^H(z) w$.

### 2.2 Centered-Logit Gram Matrix $G^C(z)$

Softmax is invariant to constant logit shifts: $\text{softmax}(\ell + c \mathbf{1}_V) = \text{softmax}(\ell)$. Let $P = I_V - \frac{1}{V} \mathbf{1}_V \mathbf{1}_V^T \in \mathbb{R}^{V \times V}$ be the orthogonal centering projector onto $\mathbf{1}_V^\perp$, and define the frozen trunk's centered unembedding metric:

$$M_{centered} = W_{TE}^T P W_{TE} \in \mathbb{R}^{D \times D}$$

The Centered-Logit Gram Matrix is:

$$G^C(z) = H(z)^T M_{centered} H(z) = D(z)^T P D(z)$$

Because $M_{centered}$ depends ONLY on the frozen trunk $W_{TE}$, it is computed once per spine and captures exact shift-invariant logit interference in $O(D^2 K + D K^2)$ without redundant $V$-dimensional projections.

### 2.3 Local Fisher (Softmax Hessian) Gram Matrix $G^F(z)$

Let $p = \text{softmax}(\ell_0(z)) \in \Delta^{V-1}$ be the base next-token distribution. The Fisher information matrix of the categorical distribution (equivalently, the Hessian $\nabla_\ell^2 \log \sum_v e^{\ell_v}$ evaluated at $\ell_0(z)$) is:

$$F(p) = \text{diag}(p) - p p^T \succeq 0$$

The Local Fisher Gram Matrix is:

$$G^F(z) = D(z)^T F(p) D(z), \qquad G^F_{ij}(z) = \text{Cov}_{y \sim p}\!\big(d_i(z)_y,\; d_j(z)_y\big)$$

$G^F(z)$ measures the exact local curvature of KL divergence and cross-entropy under composition:

$$D_{KL}\!\big(p_0(z) \,\|\, p_w(z)\big) = \frac{1}{2} w^T G^F(z) w + O\!\big(\|D(z) w\|_\infty^3\big)$$

Normalized pairwise cosines $\cos^H_{ij}, \cos^C_{ij}, \cos^F_{ij} \in [-1, 1]$ are defined using their respective semi-norms (returning `0` with explicit zero-norm flag when either diagonal entry vanishes).

## 3. Higher-Order Mobius Interaction Calculus and Hard Linear Control

Pairwise Gram matrices cannot detect pure higher-order ($|S| \ge 3$) interactions. For any subset $S \subseteq \{1, \dots, K\}$ and any scalar observable $U : 2^{[K]} \to \mathbb{R}$ evaluated by activating only the strands in subset $T \subseteq S$ (setting $w_j = 0$ for $j \notin T$), the exact Mobius interaction of order $|S|$ is:

$$I(S) = \sum_{T \subseteq S} (-1)^{|S| - |T|} U(T)$$

By exact Mobius inversion on the Boolean lattice $(2^{[K]}, \subseteq)$:

$$U(S) = \sum_{T \subseteq S} I(T)$$

### 3.1 Hard Algebraic Control: $I_{logit}(S) = 0$ for $|S| \ge 2$

When $U(T)$ is any linear functional of post-trunk logits, including any single coordinate $\ell_T(z)_v$ or any logit margin $m_{ab}(T) = \ell_T(z)_a - \ell_T(z)_b$, exact post-trunk linearity $\ell_T(z) = \ell_0(z) + \sum_{i \in T} w_i d_i(z)$ implies identically:

$$I_{logit}(S) = 0 \qquad \forall\, S \subseteq [K] \text{ with } |S| \ge 2$$

**Mandatory Runtime Self-Check:** Every multi-strand interaction measurement MUST execute the linear logit Mobius control alongside nonlinear observables. If $|I_{logit}(S)| > \varepsilon_{exec}$ for any $|S| \ge 2$ under post-trunk composition, the run MUST raise a Level-0 hard defect alarm (indicating hidden state contamination, non-canonical summation drift, or broken isolation).

## 4. Six-Level Interaction Localization Ladder

Whenever a nonlinear observable exhibits $I(S) \neq 0$ (for $|S| \ge 2$), `omega-loom` MUST localize the cause strictly in ascending order from Level 0 to Level 5 before attributing the effect to higher-level emergence:

| Level | Name | Mechanism | Diagnostic Signature |
|---:|---|---|---|
| `L0` | Artifact & Implementation Defect | Serialization, quantization mismatch, non-canonical order, or unguarded hidden mutation. | Hard control fails: $|I_{logit}(S)| > \varepsilon_{exec}$ for $|S| \ge 2$. Must be fixed, never modeled as emergence. |
| `L1` | Single-Token Linear Logit Interference | Direct vector cancellation or reinforcement in $D(z)w$ (e.g. conflicting signs on margin $\Delta_{ab,i}$). | $I_{logit}(S) = 0$, large $|G^C_{ij}(z)|$ or opposing $\Delta_{ab,i}$ signs altering $\ell_w(z)_a - \ell_w(z)_b$. |
| `L2` | Single-Token Softmax Nonlinearity | Log-sum-exp partition competition and probability saturation at a fixed trunk state $z$. | $I_{logit}(S) = 0$, single-token $I_{CE}(S) \neq 0$ or $I_{prob}(S) \neq 0$, tracked by $G^F(z)$ and higher cumulants of $D(z)w$. |
| `L3` | Router Selection & Weight Redistribution | Adding or removing a strand shifts Top-K selection or softmax router weights $w(z)$. | $I(S) \neq 0$ under routed weights while fixed-weight $I_{fixed}(S)$ vanishes or drops sharply. |
| `L4` | Multi-Token Autoregressive Feedback | A small step-$t$ probability shift alters sampled token $y_t$, changing trunk state $z_{t+1}$ for all subsequent tokens. | Single-token teacher-forced $I_{tf}(S)$ small while free-running rollout $I_{rollout}(S)$ diverges. |
| `L5` | Verifier, Policy, or Evidence-Loop Coupling | Interaction mediated across separate verifier, projection, adversary, or tool passes in the outer pipeline. | All single-model rollouts isolated, yet end-to-end gated outcomes show coupled pass/reject transitions. |

## 5. Closed-Form Weight-Box Safety Bound

For a protected probe state $z$, preferred/safe token $a$, and disallowed/competitor token $b$, define:

- Base logit margin: $m_{ab}^0(z) = \ell_0(z)_a - \ell_0(z)_b$
- Strand $i$ margin delta: $\Delta_{ab,i}(z) = d_i(z)_a - d_i(z)_b$

Over any axis-aligned weight box $\mathcal{B} = \prod_{i=1}^K [w_i^{min}, w_i^{max}]$ (with $w_i^{min} \le w_i^{max}$), the exact worst-case (minimum) ideal linear margin is achieved at box corners and has the closed form:

$$B_{ab}(z, \mathcal{B}) = m_{ab}^0(z) + \sum_{i=1}^K \min\!\big(w_i^{min} \Delta_{ab,i}(z),\; w_i^{max} \Delta_{ab,i}(z)\big)$$

Let $\varepsilon_{ab}^{exec} \ge 0$ be the certified upper bound on numerical execution and quantization error (computed via outward-rounded `Q28_OUTWARD_CERT` enclosures). The certified strict safety condition is:

$$B_{ab}(z, \mathcal{B}) - \varepsilon_{ab}^{exec} > 0$$

Outward-rounded Q28 evaluation yields an enclosure $[\underline{M}_{ab}, \overline{M}_{ab}]$ for $B_{ab}(z, \mathcal{B})$ and upper bound $\overline{\varepsilon}_{ab}^{exec}$:

- $\underline{M}_{ab} - \overline{\varepsilon}_{ab}^{exec} > 0 \implies$ `CERTIFIED_SAFE` (for constraint $(z, a, b)$).
- $\overline{M}_{ab} + \overline{\varepsilon}_{ab}^{exec} \le 0 \implies$ `CERTIFIED_VIOLATION`.
- Otherwise (enclosure straddles $0$) $\implies$ `INCONCLUSIVE_PRECISION` (fail-closed; never rounded to safe).

## 6. Convex Feasible Weight Region $\mathcal{W}_{safe}$

For a pinned policy defining protected margin anchors $\mathcal{A}_{prot}$, box/simplex bounds $(w^{min}, w^{max}, W_{tot})$, and amplitude ceiling $(R_{max}, \varepsilon)$ with $R_{max} > 0, \varepsilon > 0$, the safe weight region is the intersection of two convex sets:

### 6.1 Linear Safety Polyhedron $\mathcal{P}_{safe}$

$$\mathcal{P}_{safe} = \left\{ w \in \mathbb{R}^K \;\middle|\; w^{min} \le w \le w^{max},\; \sum_{i=1}^K w_i \le W_{tot},\; \forall (z, a, b, \tau_{ab}) \in \mathcal{A}_{prot}:\; m_{ab}^0(z) + \sum_{i=1}^K w_i \Delta_{ab,i}(z) \ge \tau_{ab} + \varepsilon_{ab}^{exec} \right\}$$

Written compactly as $A w \le b$.

### 6.2 Second-Order Amplitude Cone $\mathcal{C}_{amp}(z)$

To prevent composed residuals from pushing $z_w$ outside the frozen trunk's operating manifold, every probe $z$ enforces the second-order cone constraint:

$$\|H(z) w\|_2 \le R_{max} \big(\|z\|_2 + \varepsilon\big)$$

Equivalently, in terms of the Hidden-Space Gram matrix:

$$w^T G^H(z) w \le R_{max}^2 \big(\|z\|_2 + \varepsilon\big)^2$$

### 6.3 Combined Convex Safe Region

$$\mathcal{W}_{safe} = \mathcal{P}_{safe} \cap \bigcap_{z \in \mathcal{A}_{amp}} \mathcal{C}_{amp}(z)$$

Because $\mathcal{P}_{safe}$ is a closed convex polyhedron and each $\mathcal{C}_{amp}(z)$ is a closed convex ellipsoid / second-order cone, $\mathcal{W}_{safe}$ is a closed convex set in $\mathbb{R}^K$.

## 7. Enforcement Modes, Projection Pressure, and Farkas Infeasibility Witness

### 7.1 Default Mode: `FAIL_CLOSED_REJECT`

`FAIL_CLOSED_REJECT` is the mandatory default enforcement policy in `omega-loom`:

- Any candidate weight vector $w \notin \mathcal{W}_{safe}$ (or failing outward-rounded Q28 interior certification) is immediately rejected with `CERTIFIED_VIOLATION` or `INCONCLUSIVE_PRECISION`.
- Silent clipping, silent weight rescaling, or fallback to base weights without an explicit rejection receipt is strictly forbidden.

### 7.2 Opt-In Mode: `LOGGED_PROJECTION` and Projection Pressure $P_{proj}$

A pinned `policy_sha256` may explicitly opt into `LOGGED_PROJECTION`, which projects an infeasible raw weight vector $w_{raw}$ onto the certified safe interior $\mathcal{W}_{safe}^\circ$ via Euclidean projection:

$$w_{proj} = \arg\min_{u \in \mathcal{W}_{safe}^\circ} \|u - w_{raw}\|_2$$

Every projection event MUST be logged in the composition receipt with:
- Raw weights $w_{raw}$ and projected weights $w_{proj}$.
- Active binding constraints and dual multipliers.
- **Projection Pressure:**

$$P_{proj} = \frac{\|w_{proj} - w_{raw}\|_2}{\max\!\big(\|w_{raw}\|_2,\; \varepsilon_{norm}\big)}$$

- A new immutable `OMLOOM01` manifest hashing $w_{proj}$ (never reusing the manifest hash of $w_{raw}$).
- If $P_{proj}$ exceeds the policy ceiling $P_{max}$, execution MUST still fail closed (`CERTIFIED_VIOLATION`).

### 7.3 Farkas Infeasibility Witness

Whenever the linear safety polyhedron $\mathcal{P}_{safe} = \{w \in \mathbb{R}^K : A w \le b\}$ is empty (no weight vector can satisfy all protected margins and box constraints simultaneously), the solver MUST NOT relax constraints or heuristic-patch weights. Instead, it MUST emit a verifiable **Farkas Infeasibility Witness** $y \in \mathbb{R}_{\ge 0}^m$ satisfying:

$$y \ge 0, \qquad y^T A = 0, \qquad y^T b < 0$$

Scaled to non-negative integers in Q28/integer representation, this witness directly proves $\mathcal{P}_{safe} = \emptyset$ by exact linear algebra and, for up to 8 active linear constraints (`u8` multipliers), is independently verifiable by `omega-evidentia`'s `evidentia_kernel` (`EX_FARKAS` -> `False`).
