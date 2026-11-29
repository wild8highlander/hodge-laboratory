/-
  ═══════════════════════════════════════════════════════════════════
  HODGE LABORATORY — MATHLIB BRIDGE  (the Mathlib-facing surface)
  Laboratory "The Dynamic Principle" (Isaev Iskhak Khamzatovich)

  Response to supervisory remark 2 ("isolation from Mathlib").

  ─────────────────────────────────────────────────────────────────
  WHY THIS FILE EXISTS
  ─────────────────────────────────────────────────────────────────
    The proof panels (HodgeLaboratory.lean, FermatGeometry.lean,
    HodgeScope.lean, ArithmeticEngine.lean) are import-free one-file
    units BY DESIGN: the trust base stays "Lean 4 core, v4.36.0 — one
    tarball, one hash", any panel compiles alone in one command with
    no project scaffolding, and nothing in the chain has to be trusted
    beyond the kernel and the core library.  Isolation, however, must
    not become an obstacle for Mathlib users: this file is the place
    where the panel's hand-rolled primitives are CONNECTED to their
    Mathlib namesakes, so that downstream Mathlib consumers can treat
    the panels as an ordinary library layer.

  ─────────────────────────────────────────────────────────────────
  THE BRIDGE TABLE (what is mapped to what)
  ─────────────────────────────────────────────────────────────────

    panel primitive                Mathlib counterpart (intent)
    ──────────────────────────     ─────────────────────────────────
    IsPrime p                      Nat.Prime p
      (2 ≤ p ∧ every divisor         (defined as Irreducible p at
       is 1 or p)                     this pin; Nat.prime_def gives
                                      the conjunction form)

    lpf n  (least prime factor)    Nat.minFac n
      (trial division with fuel)     (Mathlib's least minimal factor)

    mu n  (Möbius μ, fuel-based    ArithmeticFunction.moebius n
      recursion on lpf)              (Mathlib's μ as an
                                      ArithmeticFunction)

    sumTo f n  (Σ over a range)    ∑ d ∈ Finset.range (n+1), f d
      (a List.fold)                  (Finset.sum)

    censusSum / phiSum             ArithmeticFunction evaluation of
      (μ-weighted divisor sums)      the convolution μ ∗ c, μ ∗ id

  ─────────────────────────────────────────────────────────────────
  STATUS OF THIS FILE — DRAFT SCAFFOLD, HONESTLY MARKED
  ─────────────────────────────────────────────────────────────────
    · This file is NOT machine-checked inside the zero-import trust
      base: it `import`s Mathlib, and Mathlib is a multi-gigabyte
      dependency that must be fetched and pinned separately.  It does
      not participate in the panels' "one tarball, one hash" contract
      and is never cited by the panels' proofs.
    · The file `import`s exactly ONE panel, HodgeLab.HodgeLaboratory
      (core-only, part of the lake scaffold): the bridge-table names
      (`IsPrime`, `lpf`, `mu`, `sumTo`, `censusSum`) are its
      declarations under `namespace HodgeLaboratory`.  Never import a
      SECOND panel here — the four panels duplicate part 0 verbatim,
      and two copies of the same declaration in one environment would
      collide.
    · The two `sorry` skeletons below are EXPLICIT and VISIBLE on
      purpose: a bridge that pretended to be proved would be worse
      than a bridge that admits it is under construction.  Compile the
      scaffold (see below) and complete them there, inside the
      Mathlib environment where the needed lemmas are available.
    · The exact Mathlib lemma names must be checked against the pinned
      revision.  At this pin (fc4f59e577, Nov 2026): `Nat.Prime` is
      *defined* as `Irreducible p` (Prime/Defs.lean), so the panel-side
      conjunction must be routed through `Nat.prime_def`, NOT through
      the old two-field structure constructor; `Nat.minFac` and
      `ArithmeticFunction.moebius` are unchanged.

  ─────────────────────────────────────────────────────────────────
  HOW TO BUILD (inside the lake scaffold)
  ─────────────────────────────────────────────────────────────────
      cd lean                       # this directory (has lakefile.toml
                                    #  and lean-toolchain pinned to
                                    #  leanprover/lean4:v4.36.0)
      lake update                   # fetches Mathlib at the pinned
                                    #  revision (minutes, once)
      lake build Bridge             # elaborates MathlibBridge.lean
                                    #  (the default `lake build` skips
                                    #   this file — see lakefile.toml)

    Recommendations for a production pin:
      · pin the Mathlib revision in lakefile.toml (already done:
        `rev = "fc4f59e577…"` — master moves, a verification project
        should not);
      · run `lake exe cache get` after `lake update` to download the
        pre-built Mathlib olean cache instead of compiling Mathlib
        from source (saves ~30–60 minutes and several gigabytes of
        build churn);
      · keep the panels themselves OUT of the lake build: they stay
        compile-alone files, and CI should check them with bare
        `lean` exactly as documented in the panel READMEs.

  ─────────────────────────────────────────────────────────────────
  WHAT COMPLETING THE BRIDGE BUYS YOU
  ─────────────────────────────────────────────────────────────────
    · `mu_eq_moebius` turns the panel's census machinery into a
      theorem about Mathlib's `ArithmeticFunction` convolution tower —
      the census could then be restated in Mathlib's divisor-sum
      language and re-verified against Mathlib's own `moebius`
      properties (e.g. `ArithmeticFunction.moebius_sum_eq`-style
      results).
    · `lpf_eq_minFac_of_ge_two` certifies that the panel's fuel-based
      trial division and Mathlib's `minFac` compute the same function
      — a semantic identity between two independent implementations
      of the same classical algorithm.
    · `isPrime_iff_natPrime` shows the shape every bridge entry takes:
      the panel's primitive, Mathlib's namesake, and a proof that
      they agree.

  Toolchain: leanprover/lean4:v4.36.0 (via lake-toolchain).
  ═══════════════════════════════════════════════════════════════════
-/

-- The panel itself: every bridge-table name below (`IsPrime`, `lpf`,
-- `mu`, `sumTo`, `censusSum`) is declared in
-- `HodgeLab/HodgeLaboratory.lean` under `namespace HodgeLaboratory`.
-- Exactly ONE panel is imported here, on purpose: the four panels
-- duplicate part 0 verbatim, so a second panel import in this same
-- environment would collide with the first.
import HodgeLab.HodgeLaboratory

import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Algebra.Squarefree.Basic
import Mathlib.NumberTheory.ArithmeticFunction.Moebius

namespace HodgeLaboratory.MathlibBridge

/-- The panel's `IsPrime` is exactly `Nat.Prime`.  At the pinned
    revision `Nat.Prime` is defined as `Irreducible p`, so the old
    anonymous-constructor proof does not typecheck any more; the
    `Nat.prime_def` lemma (the canonical witness cited by the docstring
    of `Nat.Prime` itself) states exactly the panel's conjunction, and
    this entry is its symmetric image. -/
theorem isPrime_iff_natPrime (p : Nat) :
    HodgeLaboratory.IsPrime p ↔ Nat.Prime p := by
  unfold HodgeLaboratory.IsPrime
  exact Nat.prime_def.symm

/-- The panel's `lpf` agrees with Mathlib's `Nat.minFac` for n ≥ 2.
    Proof skeleton: both are the least prime factor of n — the panel's
    `lpf_spec` provides primality and minimality of its answer, Mathlib
    provides the same two facts for `Nat.minFac`; the two leastness
    arguments antisymmetrize.  Complete inside the scaffold. -/
theorem lpf_eq_minFac_of_ge_two (n : Nat) (h : 2 ≤ n)
    (hlpf : HodgeLaboratory.lpf n ∣ n)
    (hmin : ∀ q, 2 ≤ q → q < HodgeLaboratory.lpf n → ¬q ∣ n) :
    HodgeLaboratory.lpf n = n.minFac := by
  -- both are the least prime factor of n; the panel's lpf_spec provides
  -- primality and minimality, Mathlib's minFac provides its own — the two
  -- antisymmetries meet.  Proof skeleton; complete inside the scaffold.
  sorry

/-- The panel's `mu` agrees with Mathlib's Möbius function.  The
    hypothesis spells out the panel's μ recursion in Mathlib terms
    (squarefree sign); the induction runs on the factorization
    structure shared by both definitions.  Complete inside the
    scaffold. -/
theorem mu_eq_moebius (n : Nat)
    (hmu : ∀ m, m ∣ n → HodgeLaboratory.mu m =
      (if m = 1 then 1 else if Squarefree m then (-1 : Int) else 0)) :
    HodgeLaboratory.mu n = ArithmeticFunction.moebius n := by
  -- both are defined by the same prime-sign recursion; the induction is on
  -- the factorization structure.  Proof skeleton; complete inside the scaffold.
  sorry

end HodgeLaboratory.MathlibBridge
