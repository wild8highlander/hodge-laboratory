# COMMENTARY — the guided tour of `verification/lean/`

> **What this file is.** A prose commentary, section by section, on the five
> Lean files of this folder — the thing you read *alongside* the code. The
> [README](README.md) is the front door (what is proved, how it fits
> together, the gallery, the audit); this file is the slow walk: what to
> look at, why each trick is there, what breaks if you touch it, and what
> to try yourself. Everything stated here about compilation and axioms was
> re-verified on `leanprover/lean4:v4.36.0`.

## 📋 Contents

| § | Section | File |
|:--|:---|:---|
| 0 | [How to read this folder (and in what order)](#0-how-to-read-this-folder-and-in-what-order) | all |
| 1 | [The three tricks to understand first](#1-the-three-tricks-to-understand-first) | all |
| 2 | [HodgeLaboratory.lean — the kernel chapter](#2-hodgelaboratorylean--the-kernel-chapter) | 2 188 lines |
| 3 | [FermatGeometry.lean — the geometric foundation](#3-fermatgeometrylean--the-geometric-foundation) | 845 lines |
| 4 | [HodgeScope.lean — the conjecture boundary](#4-hodgescopelean--the-conjecture-boundary) | 412 lines |
| 5 | [ArithmeticEngine.lean — the enriched engine](#5-arithmeticenginelean--the-enriched-engine) | 1 301 lines |
| 6 | [MathlibBridge.lean — the bridge scaffold](#6-mathlibbridgelean--the-bridge-scaffold) | 148 lines |
| 7 | [What breaks if you touch what](#7-what-breaks-if-you-touch-what) | all |
| 8 | [Exercises for the reader](#8-exercises-for-the-reader) | all |
| 9 | [The asset map — what to watch, file by file](#9-the-asset-map--what-to-watch-file-by-file) | all 29 assets |

---

## 0. How to read this folder (and in what order)

The folder is five self-contained files. None imports another; each
compiles alone:

```bash
lean HodgeLaboratory.lean   # ≈ 30–60 s — the kernel chapter (Part II of the README)
lean FermatGeometry.lean    # ≈ 20–40 s
lean HodgeScope.lean        # ≈ 10–20 s — the fastest
lean ArithmeticEngine.lean  # ≈ 30–60 s
# MathlibBridge.lean needs the lake scaffold (see §6 below)
```

The recommended reading order for a newcomer:

1. **`HodgeLaboratory.lean` §A** (lines ~60–200) — the genus staircase.
   The smallest complete story in the folder: a definition (`tri`), an
   induction (`tri_spec`), and a headline (`genus_eq_tri`). Read the
   README's §5 side by side.
2. **`ArithmeticEngine.lean` §C5–C6** — the finite-sum calculus and the
   key lemma Σ_{d∣k} μ(d) = [k = 1]. This is the technical heart of
   everything else.
3. **`HodgeLaboratory.lean` §B** — the character census as list
   combinatorics; watch how `char_cond` converts an analytic condition
   into a countable one.
4. **`FermatGeometry.lean` §G1→G6** — the geometry layer; the first time
   the folder leaves `Nat` for `Rat` and quotients.
5. **`HodgeScope.lean`** — short and conceptual; the scope table in the
   header is the deliverable, the theorems are the shadow.
6. **`ArithmeticEngine.lean` §E1→E3** — the enrichment; read §E2's
   `moebius_inversion` only after §C6 feels comfortable.
7. **`HodgeLaboratory.lean` §G** — the capstone protocol; everything meets
   here.

## 1. The three tricks to understand first

Three patterns recur across all files. Understanding them once makes every
proof readable.

### trick 1 — the fuel pattern (structural recursion where Lean demands it)

Lean's kernel accepts recursive definitions only when some argument
*structurally decreases*. A loop like "count d = 2, 3, 4… while d² ≤ n"
decreases nothing, so it is illegal. The folder's answer is fuel: an extra
counter argument that is decremented on every recursive call and never
inspected semantically.

```lean
def lpfF : Nat → Nat → Nat → Nat
  | 0, _, _ => 0            -- fuel exhausted (never happens in honest use)
  | f + 1, n, d =>
    if d * d > n then n
    else if d ∣ n then d
    else lpfF f n (d + 1)   -- the only recursive call: fuel drops f+1 → f
```

The *interface theorem* is what makes the pattern invisible to consumers:
`lpfF_spec` proves `n` units of fuel always suffice, and `muF_fuel` proves
the value does not depend on the fuel as long as both are ≥ n. Every
consumer says `lpf n := lpfF n n 2` and never thinks about fuel again.

**Why not `well-founded recursion`?** It would work, but it drags in
termination proofs and equation lemmas that the fuel version gets for
free — and on a no-import trust base, simpler machinery is safer machinery.

### trick 2 — pinned `ite` conditions (never let the kernel guess)

Every conditional in the folder is a `Decidable` proposition, and proofs
rewrite `if`-branches with explicit witnesses rather than letting `simp`
search:

```lean
rw [if_neg (show ¬(d ∣ n ∧ e ∣ d) from fun vcd => wed vcd.2)]
```

The `show` term pins *which* decidable instance and *which* proposition is
meant. Without it, `simp [if_neg]` either fails on instance mismatch or —
worse — succeeds by a different route than you intended, and the proof
becomes fragile under toolchain bumps. This is the single most reused
mechanical trick of the folder (grep `show ¬(` to see how often).

### trick 3 — the two quotient tickets (projective equality has one door)

`P2 := Quotient instProjSetoid` means a projective point is an equivalence
class. You may never compare representatives directly; you go through the
two tickets of §G1:

- `P2mk_eq_of_homo` — *to prove* two projective points equal, exhibit the
  scaling `c ≠ 0` between the representatives;
- `homo_of_P2mk_eq` — *from* an equality of projective points, extract the
  scaling.

Every statement about the Fermat curve as a subvariety is proved on
representatives and transported through these doors — and homogeneity of
`fermatF` (`fermatF_homo`) is what makes the curve itself well-defined at
all. Change one axiom of the `Setoid` instance and exactly these two
lemmas will tell you what downstream broke.

---

## 2. HodgeLaboratory.lean — the kernel chapter

*(the full spoiler-by-spoiler walkthrough lives in [README.md §1–§10](README.md#1-the-real-proofs-edition--what-changed-and-why); here only the reading notes that the walkthrough does not say.)*

**What to look at.**

- §A, `tri_spec` — the triangular identity's induction is the folder's
  Rosetta stone: base case definitional, step case one `omega`-closed
  arithmetic heart (`mul_step`). Every later induction in the folder is a
  variation on this shape.
- §B, `char_cond` — the "bridge" lemma. The census condition
  `(a + b) % N ≠ 0` is *analytic*; the counting lemmas want `b ≠ N − a`,
  which is *countable*. `char_cond` is the one-time conversion, and its
  proof (bounding `a + b ∈ [2, 2N−2]` so the only multiple of N is N) is a
  small lesson in making mod-arithmetic omega-friendly.
- §C6, `sum_mu_divisors` — the jewel. Note what the proof does **not** do:
  no induction on k, no multiplicativity of μ. It is a purely local
  computation at the least prime factor: the A-part (divisors coprime to
  p) and the B-part (divisors divisible by p) reindex onto each other with
  opposite signs and annihilate. This locality is *why* it is formalizable
  in ~200 lines with zero imports.
- §G, `protocol_30` — the whole stand in one `decide`. The kernel
  recomputes everything from the definitions; nothing in the statement is
  a stored literal. This is the file's "exit 0".

**What not to fear.** The `Nat` subtraction everywhere (`N - 1`, `N - 2`)
is truncated arithmetic, and the proofs never hide that — they *pay* the
bookkeeping with `omega` side goals instead of proving theorems only for
N ≥ 3. That is why `genus_eq_tri` is honest for all N including the
degenerate 0 and 1.

---

## 3. FermatGeometry.lean — the geometric foundation

**The one-sentence map.** §G0 arms the ℚ-toolkit → §G1 builds P²(ℚ) as a
quotient → §G2 puts the curve inside it → §G3 proves Euler's relation →
§G4 uses it for smoothness → §G5 identifies the affine chart → §G6 counts
the holomorphic differentials and lands `h10_eq_genus`.

**Section commentary.**

- **§G0 (the toolkit).** Deliberately boring: ~25 lemmas about powers,
  cancellation and quotients over `Rat`. Two are worth pausing on:
  `qpow_eq_zero` (a positive power vanishes only if the base does — the
  engine of the smoothness argument) and `qmul_left_cancel` (cancellation
  via inverses — the engine of chart injectivity). Everything else is
  one-line rewiring; skim it.
- **§G1 (P²(ℚ)).** The design decision is that projective equivalence
  `Homo` is a *relation proved by hand* (`homo_refl/symm/trans` — three
  tiny proofs), handed to `Setoid`, and only then quotiented. The two
  tickets (`P2mk_eq_of_homo`, `homo_of_P2mk_eq`) are the complete equality
  discipline; see trick 3 above. If you read one section of this file,
  read this one.
- **§G2 (the curve).** `fermatF` is the polynomial; `fermatF_homo` is
  homogeneity (`F(c·t) = c^N·F(t)`); `FermatCurve` is the image of the
  zero locus under the quotient map. The nontrivial point is
  `mk_inFermatCurve_iff`: membership in the image is decidable on
  representatives *because* of homogeneity. `fermat_curve_nonempty`
  exhibits `[1 : 0 : 1]` — X^N = Z^N always has that solution.
- **§G3 (Euler's relation).** `euler_identity : X·F_X + Y·F_Y + Z·F_Z =
  N·F`. Term-by-term computation; the sign of the Z-partial
  (−N·Z^{N−1}) is carried honestly. One identity, computed once, reused
  by §G4.
- **§G4 (smoothness).** The classical proof, exactly as in the textbooks:
  the three partials are homogeneous (`dfx_homo` etc.), so singularity of
  a representative is a projective property (`isSingularRep_homo`); the
  three vanish simultaneously only at the origin (`singular_rep_origin`,
  where §G0's `qpow_eq_zero` does the work); the origin is not a
  projective point. Conclusion: `no_singular_points` — for N ≥ 2 the
  curve is smooth over ℚ, which is what licenses the degree formula for
  the genus everywhere else in the folder.
- **§G5 (the chart).** Both directions are proved: `chartEmbed_injective`
  (cancel the third coordinate) and `chart_surjective` (the explicit
  `chartInverse` with its two round-trip lemmas). The payoff: statements
  about the projective curve can be moved to the affine picture x^N + y^N
  = 1 and back, at no logical cost.
- **§G6 (the genus).** `holList` — the holomorphic differential indices —
  is counted by the staircase (verbatim the §A machinery of the kernel
  chapter, duplicated by design), and `h10_eq_genus` closes:
  `(holList N).length = genus N`. The four stand `example`s at the bottom
  are `rfl` — the kernel literally counts the 91 pairs for N = 15.

**Axiom status.** The `#print axioms` block at the bottom prints the
audit: the geometry flagships carry the standard trio
(`[propext, Classical.choice, Quot.sound]`, inherited from core `Rat` and
the `rw` motive machinery), while `h10_eq_genus` stays at
`[propext, Quot.sound]`. Nothing beyond the trio, never `sorryAx`.

---

## 4. HodgeScope.lean — the conjecture boundary

**The deliverable is the table in the header.** The six components of the
general Hodge conjecture — Weil cohomology, the Hodge decomposition, Chow
groups, the cycle class map, Hodge classes, the conjectural statement —
with statuses. Five are declared out of scope *explicitly*; one (the
decomposition) is proved at the weight-one arithmetic level. The panel
exists so that the folder can say "we formalized THIS and not THAT" in
machine-readable form, with `#print axioms` receipts.

**Section commentary.**

- **§H0** duplicates the triangular machinery of the kernel chapter §A —
  verbatim, by design (import-free units). Nothing new; skip unless
  comparing proofs.
- **§H1** defines `holList` — the census population (a, b) with
  1 ≤ a, b, a + b ≤ N−1 — and proves `holList_mem_iff` (the membership
  contract) and `holList_length` (the row-by-row staircase count). This is
  the census of the kernel chapter §B, minus the forbidden partners: the
  holomorphic half.
- **§H2** is the core. `antiholList` is the σ-image of `holList` under
  conjugation σ(a, b) = (N−a, N−b). The lemma ladder:
  `conj_involutive` (σ² = id), `conj_injective`, `hol_antihol_disjoint`
  (the halves share no character — a+b < N and a+b > N cannot both hold),
  and the two transport lemmas `conj_maps_hol_to_antihol` /
  `conj_maps_antihol_to_hol`. Everything is elementary pair algebra closed
  by `omega` — the deliberate point is that *no group theory is needed*:
  σ being an involution is all the proof ever uses. The headline
  `hodge_numbers` assembles: both halves have length g(N), they are
  disjoint, so h^{1,0} = h^{0,1} = g(N) and the total is 2g(N) = (N−1)(N−2)
  — matching `chars_eq_two_genus` of the kernel chapter.
- **§H3** tags each character with its Hodge type via `hodgeType`,
  certifies the total weight is 1 (`hodge_type_weight`), and identifies
  the types with the halves (`hodge_type_hol_iff`,
  `hodge_type_antihol_iff`). The stand example N = 15: 91 + 91 = 182 =
  (14)(13), `decide`-checked through the general theorems.

**How to read the honesty.** The panel never claims Hodge theory: no ℂ, no
sheaf cohomology, no Hodge classes. The claim is that the *combinatorial
skeleton* of the weight-one decomposition for the Fermat curve — characters
split by the sign of a + b against N, halves exchanged by conjugation — is
proved for all N with audited axioms, and that the boundary is documented
rather than smuggled.

---

## 5. ArithmeticEngine.lean — the enriched engine

**The layout.** Part 0 (§C1–C6) is the kernel chapter's Möbius machine,
duplicated verbatim so the panel compiles alone; Part 1 (§E1–E3) is the
new enrichment. The duplication is the trust-base contract at work — see
[Part I FAQ Q1](README.md#u10-part-i-faq).

**Section commentary on Part 1.**

- **§E1.** `phiSum` defines φ as the Möbius convolution μ ∗ id — the
  totient *derived from the engine* rather than hardcoded as a coprime
  counter. The two divisibility-reduction lemmas (`dvd_div_iff`,
  `dvd_div_dvd`) are the micro-tools that let the Fubini transpose act
  across a quotient. The headline `gauss : Σ_{d ∣ n} φ(d) = n` runs the
  three-move recipe (expand → Fubini → collapse by the key lemma) — the
  same skeleton as `census_master`, on a different function. Watch how the
  collapse step here needs the guard lemma `ite_mul_distr` to pull `f e`
  out of the conditional — the census version did the same with
  `sumTo_smul`.
- **§E2.** The flagship. The statement is the classical pair: from
  `g(m) = Σ_{d ∣ m} f(d)` for all m, derive
  `Σ_{d ∣ n} μ(d)·g(n/d) = f(n)` for all n ≥ 1. The proof is ~140 lines
  and worth reading in four moves (the README's pipeline figure is drawn
  from exactly this):
  1. `sumTo_conv_comm` reindexes by the complement divisor, putting μ
     where the collapse will need it;
  2. `wstep` expands each g(d) into its divisor sum (row-wise), with
     `sumTo_head_zero` killing the rows whose d does not divide n;
  3. `sumTo_fubini` transposes the divisor triangle; `ite_guard_le`
     proves the transposed `e ≤ d` guard redundant pointwise;
  4. the column collapse (`wS`) is the heart: factoring `f e` out
     (`sumTo_smul`), the μ-sum over the column reindexes to
     Σ_{j ∣ n/e} μ(j), which the key lemma kills unless n/e = 1 — i.e.
     unless e = n; `wfin` and `sumTo_single` read off the survivor.
  The `ite` pinning (`show` terms, trick 2) appears roughly a dozen times;
  that is normal and intentional.
- **§E3.** `phi_eq_coprime` ties φ back to the kernel chapter's
  coprimality census through `sumTo_conv_comm`; `mertens` is defined (and
  explicitly *not* estimated); `coprime_expansion` applies the general
  inversion to φ — one theorem, two readings. The stand examples
  (`phiSum 15 = 8`, `Σ_{d∣30} φ(d) = 30`, `mertens 15 = -1`, …) are
  `decide`-corollaries.

**Axiom status.** `gauss`, `moebius_inversion`, `coprime_expansion` carry
the standard trio; `phi_eq_coprime` stays at `[propext, Quot.sound]`.
The audit block at the bottom prints it.

---

## 6. MathlibBridge.lean — the bridge scaffold

**Status first:** this file declares itself a draft in its title line. It
`import`s Mathlib, so it does *not* participate in the zero-import trust
base, and it contains **2 `sorry` skeletons** — each marked in its
docstring, the header table, and the README. Nothing else in the folder
cites it.

**What is real already.** `isPrime_iff_natPrime` is proved: the panel's
`IsPrime` (2 ≤ p ∧ every divisor is 1 or p) unfolds definitionally to
Mathlib's `Nat.Prime`. It is the template every bridge entry follows —
panel primitive on the left, Mathlib namesake on the right, a short proof
that they agree.

**How to finish it (the intended workflow).**

```bash
cd lean                       # the scaffold: lakefile.toml + lean-toolchain
lake update                   # fetch Mathlib (once; pin the rev in lakefile.toml)
lake exe cache get            # download the pre-built olean cache — save ~an hour
lake build                    # elaborate MathlibBridge.lean
```

Then complete the two skeletons inside the scaffold:

- `lpf_eq_minFac_of_ge_two` — both sides are the least prime factor of n.
  `lpf_spec` gives primality + minimality for the panel's `lpf`; Mathlib
  gives the same two facts for `Nat.minFac`; antisymmetrize. The hypothesis
  shape of the skeleton already carries exactly the facts needed.
- `mu_eq_moebius` — the hypothesis `hmu` spells the panel's μ recursion in
  Mathlib vocabulary (squarefree sign); induct on the shared factorization
  structure, or transport through Mathlib's own characterization of
  `ArithmeticFunction.moebius`.

The roadmap entries beyond that (`sumTo` → `Finset.sum`, then the census in
Mathlib's convolution language) are listed in
[README §7](README.md#u7-mathlibbridgelean--the-bridge-scaffold-remark-2).

---

## 7. What breaks if you touch what

| if you change … | what will break | why |
|:---|:---|:---|
| the fuel convention in `lpfF`/`muF` (e.g. start fuel at `n`) | `lpf_spec`, `muF_fuel`, then everything downstream | the specs encode the exact fuel hypothesis `d + f ≥ n + 2`; consumers instantiate it |
| one of the two quotient tickets in §G1 | every `FermatCurve` statement | they are the only equality transport for `P2` |
| `fermatF_homo` | `FermatCurve`'s well-definedness | homogeneity is what makes the image independent of the representative |
| the `Setoid` instance (e.g. allow c = 0) | `P2mk` collapses all points to one | the equivalence must be by *nonzero* scalars |
| `sum_mu_divisors` (the key lemma) | `gauss`, `moebius_inversion`, and (in the kernel chapter) `census_master` | every column collapse calls it |
| an `ite` condition without pinning (`show`) | likely a *different* decidable instance compiles fine but proves the wrong branch | the classic silent trap; always pin |
| `phiSum`'s definition | `gauss`, `phi_eq_coprime`, `coprime_expansion` | they all speak the μ ∗ id expansion |
| `holList`'s bound `a + b ≤ N−1` | `hodge_numbers`, `h10_eq_genus` | the two halves partition by the sign of a + b against N; move the boundary and the disjointness proof dies first |

## 8. Exercises for the reader

Each exercise is doable with the machinery already in the folder; none
needs Mathlib.

1. **A new stand.** Add `example : phiSum 60 = 16 := by decide` and the
   Gauss corollary at N = 60 to ArithmeticEngine.lean. Then add
   `example : (holList 60).length = 1711 := by rw [h10_eq_genus]; rfl` to
   FermatGeometry.lean and watch the kernel count 1 711 holomorphic
   differentials.
2. **μ at a prime.** Prove `mu_prime` in ArithmeticEngine.lean — the
   kernel chapter already contains a proof to compare against (its §G
   needs μ(p) = −1). Use `lpf_eq_of_min` and `mu_eq`.
3. **The σ fixed points.** Show that for N even, the conjugation σ has no
   fixed character in the census (a fixed point would need a = N−a, i.e.
   2a = N) — a one-line `omega`-flavored corollary of the disjointness
   lemma in HodgeScope.lean.
4. **Fubini, squared.** `sumTo_fubini_square` is stated for the square;
   use it to give a second proof of `sumTo_conv_comm`. (The panel proves
   the latter directly — diff the two proofs afterwards.)
5. **The Mertens horizon.** Add `#eval` lines printing `mertens n` for the
   first n where |M(n)| exceeds √n. (No theorem claims — the file
   deliberately defines M without estimates; this exercise is about
   seeing the walk the GIF animates.)
6. **The bridge's first new row.** After building the lake scaffold,
   prove `sumTo_eq_finset_sum : sumTo f n = ∑ d ∈ Finset.range (n+1), f d`
   by induction on n with `Finset.sum_range_succ`.

## 9. The asset map — what to watch, file by file

The gallery in [`assets/`](assets/) — eighteen GIFs, seven charts, four
SMIL-animated SVG banners — is not decoration: every animation dramatizes one
specific theorem of one specific file. Read the code with the matching GIF
running; the two tell the same story in two languages. (The full asset ×
theorem matrix lives in [README §U3.4](README.md#u34--the-asset--theorem-cross-reference-matrix).)

While reading **HodgeLaboratory.lean** (§2 above):

- `kernel_pipeline.gif` — what "compiles" means here: the kernel re-derives
  every step; the counters end at 52 + 29.
- `decide_trace.gif` — the inside of the `decide` in `censusTotalNat 30`:
  μ, h(d) and the running sum to 406, line by line.
- `census_staircase.gif` — the h(d) staircase for the two stands; the running
  sum lands exactly on 91 and 406.
- `mertens_walk.gif`, `mu_scatter.png` — the μ-machine of §C at work.

While reading **FermatGeometry.lean** (§3 above):

- `quotient_lines.gif` — why P²(ℚ) is a *quotient*: each line through 0
  collapses to one point (`Pt3` / `Homo` / `P2`).
- `chart_map.gif` — the chart Z ≠ 0 bijection (`chartEmbed_injective`,
  `chart_surjective`), with the point at infinity made explicit.
- `smoothness_scan.gif` — the gradient never vanishes on the curve; the
  only simultaneous zero of the partials is (0,0,0), not a projective point.
- `genus_race.gif`, `triangular_growth.gif` — `genus_eq_tri`, the arithmetic
  side the geometry lands on.

While reading **HodgeScope.lean** (§4 above):

- `char_filtration.gif` — the 196 pairs sorting themselves into 91 gold +
  91 violet + 14 forbidden; the census *is* the Hodge shadow.
- `conjugation_swap.gif` — κ flying every holomorphic dot across the
  diagonal: `conj_involutive`, `conj_maps_hol_to_antihol`.

While reading **ArithmeticEngine.lean** (§5 above):

- `moebius_machine.gif` — μ from the factorization, three stamps.
- `fubini_transpose.gif` — the transpose + the column collapse
  `Σ_{d∣k} μ(d) = [k=1]`: the two moves every hard theorem here reuses.
- `phi_divisors.gif`, `gauss_bars.png`, `phi_ratio.png` — `gauss` and
  `phi_eq_coprime`.

While reading **MathlibBridge.lean** (§6 above):

- `panel_boot.gif` — the five files against one toolchain; the bridge is
  the row that stays honest about needing the lake environment.
- `axiom_traffic.gif` / `axiom_trio.svg` — the audited trust base every
  panel shares; the bridge is what would widen it, deliberately and
  explicitly.

---

*This commentary was generated and verified alongside the README of
2026-11; every compile claim in it was re-run on
`leanprover/lean4:v4.36.0` before shipping.*
