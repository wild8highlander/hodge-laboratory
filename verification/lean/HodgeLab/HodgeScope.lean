/-
  ═══════════════════════════════════════════════════════════════════
  HODGE LABORATORY — HODGE SCOPE PANEL  (the Hodge conjecture boundary)
  Laboratory "The Dynamic Principle" (Isaev Iskhak Khamzatovich)

  Response to supervisory remark 3 ("connection with the Hodge
  conjecture").

  This panel states, once and explicitly, WHAT is formalized and WHAT
  is not, and proves the genuinely Hodge-theoretic content of the
  Fermat curve that IS expressible in Lean 4 core: the (p, q)-
  decomposition of the character census of H¹(X_N) and the conjugation
  symmetry between the two summands — the weight-one arithmetic shadow
  of a Hodge structure.

  ─────────────────────────────────────────────────────────────────
  THE SIX COMPONENTS OF THE GENERAL HODGE CONJECTURE AND THEIR STATUS
  ─────────────────────────────────────────────────────────────────

    #  component                                      status here
    1  Weil cohomology H*(X, ℚ) of smooth projective  NOT formalized.
       varieties (requires ℝ/ℂ; absent from Lean 4    (ℂ itself is a
       core without Mathlib)                          Mathlib build-out)

    2  Hodge decomposition  H^k(X, ℂ) ≅ ⊕_{p+q=k}     ARITHMETIC SHADOW,
       H^{p,q}, with complex conjugation acting by    PROVED BELOW:
       H^{p,q} ↔ H^{q,p}                              §H2 proves
                                                      h^{1,0} = h^{0,1}
                                                      = g(N) for the
                                                      Fermat curve, and
                                                      §H3 proves that the
                                                      involution
                                                      σ(a,b) = (N−a, N−b)
                                                      (complex conjugation
                                                      on the character
                                                      census) exchanges the
                                                      two summands.

    3  Chow groups CH^k(X) with rational              NOT formalized.
       coefficients and intersection theory

    4  cycle class map  cl: CH^k(X) ⊗ ℚ →             NOT formalized.
       H^{2k}(X, ℚ)

    5  Hodge classes  Hdg^{2k}(X) ⊂ H^{2k}(X, ℚ)      NOT formalized
       (= the (k,k)-summand of the decomposition)     (its weight-1
                                                      shadow is §H2–H3)

    6  the conjecture itself:                         NOT formalized.
       cl(CH^k(X)) ⊗ ℚ = Hdg^{2k}(X)                 For CURVES (weight
                                                      1) the conjecture is
                                                      trivially true — H²
                                                      is one-dimensional,
                                                      spanned by the class
                                                      of a point — but even
                                                      that triviality needs
                                                      components 1–5 first.

  ─────────────────────────────────────────────────────────────────
  SCOPE DECISION
  ─────────────────────────────────────────────────────────────────
  Following the Fermat-fourfolds Lean formalisation programme (which
  restricts to small odd degrees precisely because of the gaps above),
  this repository formalizes the ARITHMETIC SKELETON of the Hodge
  theory of the Fermat curve: the character census of H¹(X_N), its
  (p, q)-decomposition by the sign of a + b mod N, the conjugation
  symmetry, and the genus as their dimension count.  Components
  1 and 3–6 are explicitly out of scope until Mathlib-grade algebraic
  geometry is available; nothing in this file claims otherwise.

  Toolchain: leanprover/lean4:v4.36.0.  Run:  lake build · standalone: lean HodgeLab/HodgeScope.lean
  ═══════════════════════════════════════════════════════════════════
-/

/-
  ═══════════════════════════════════════════════════════════════════
  READING MAP — how this panel is organized
  ═══════════════════════════════════════════════════════════════════

    §H0  The triangular machinery (verbatim from the main panel §A):
         `tri`, the staircase lemmas, `tri_spec`, `genus`,
         `genus_eq_tri`.  Duplicated on purpose — the panels are
         import-free one-file units, and each must compile alone.
    §H1  The character census and its holomorphic half.  `holList` is
         the list of pairs (a, b) with 1 ≤ a, b and a + b ≤ N−1 —
         exactly the holomorphic differential indices of
         FermatGeometry.lean §G6, viewed as a census population.
         `holList_mem_iff` is the membership contract, and
         `holList_length` counts the population row-by-row: the
         staircase again, `(holList N).length = tri (N−1)`.
    §H2  The antiholomorphic half and the Hodge numbers.
         `antiholList` is the σ-image of `holList` under complex
         conjugation σ(a, b) = (N−a, N−b); the involution facts
         (`conj_involutive`, `conj_injective`), the disjointness of
         the two summands (`hol_antihol_disjoint`), the two transport
         lemmas (`conj_maps_hol_to_antihol`,
         `conj_maps_antihol_to_hol`) — and the headline
         `hodge_numbers : h^{1,0} = h^{0,1} = g(N)` with
         h^{1,0} + h^{0,1} = (N−1)(N−2) = 2·g(N).
    §H3  The Hodge type of a character.  `hodgeType` assigns (p, q) ∈
         {(1,0), (0,1)} to every census character; `hodge_type_weight`
         certifies the total weight is 1; `hodge_type_hol_iff` /
         `hodge_type_antihol_iff` identify the two types with the two
         halves of §H2.  The stand example N = 15 pins
         91 + 91 = 182 = (14)(13).

  SUGGESTED READING ORDER: §H0 → §H1 → §H2 → §H3 (about 340 lines).

  WHAT THIS PANEL IS FOR (remark 3 of the supervision, answered)
    The general Hodge conjecture has six ingredients — Weil cohomology,
    the Hodge decomposition, Chow groups, the cycle class map, Hodge
    classes, and the conjectural statement itself.  This panel states
    once and explicitly (see the status table in the file header) that
    components 1 and 3–6 are NOT formalized here, and that component 2
    IS — at the only level expressible in Lean 4 core: the weight-one
    arithmetic shadow.  The Fermat curve is the friendliest possible
    host for that shadow: its H¹ decomposes into characters, the
    characters split into two conjugate halves of equal size g(N), and
    the split is PROVED, not asserted.

  CROSS-PANEL CONNECTIONS
    · §H0/§H1 restate the genus tower of the main panel (§A) and of
      FermatGeometry.lean (§G6) so the Hodge numbers can be defined
      without imports.
    · `hodge_numbers` is the weight-one companion of
      `h10_eq_genus`: FermatGeometry counts the holomorphic
      differentials; this panel adds the antiholomorphic half and the
      symmetry between them.
    · The conductor census of the main panel (§G/§H there, the h_d
      tables) refines THIS census by conductor; the two counts agree
      by `grand_agreement` of the main panel.
    · ArithmeticEngine.lean supplies the μ-machinery that the census
      refinements run on.

  PROOF-STYLE NOTES
    · Everything is `Nat`-level list combinatorics: `range'`, `filter`,
      `map`, `flatMap`, counted by induction — the same discipline as
      the main panel's §B.
    · The conjugation involution is handled by explicit pair algebra
      (`omega` on a + b and N − b) rather than by any group theory:
      σ is its own inverse and that is all the proof ever needs.
    · Axiom status on v4.36.0 (printed at the end of this file):
      `hodge_numbers` and the symmetry lemmas carry
      `[propext, Quot.sound]` only — the lightest possible footing for
      a Hodge-theoretic statement.
  ═══════════════════════════════════════════════════════════════════
-/

namespace HodgeLaboratory.HodgeScope

/- ═══ H0. The triangular machinery (verbatim from the main panel §A,
   duplicated by design: the panels are import-free one-file units) -/

/-- `tri k = 0 + 1 + ... + (k-1)`, the k-th triangular number. -/
def tri (k : Nat) : Nat := (List.range k).sum

theorem sum_range_succ' (k : Nat) :
    (List.range (k + 1)).sum = (List.range k).sum + k := by
  rw [List.range_succ, List.sum_append, List.sum_singleton]

theorem tri_succ (k : Nat) : tri (k + 1) = tri k + k :=
  sum_range_succ' k

/-- Induction step of the triangular identity: `k(k-1) + 2k = (k+1)k`. -/
theorem mul_step (k : Nat) : k * (k - 1) + 2 * k = (k + 1) * k := by
  cases k with
  | zero => rfl
  | succ j =>
    have e : (j + 1 : Nat) - 1 = j := by omega
    rw [e]
    have h1 : (j + 1 + 1) * (j + 1) = (j + 1) * (j + 1) + (j + 1) := by
      rw [Nat.succ_mul]
    rw [h1]
    have h2 : (j + 1) * (j + 1) = (j + 1) * j + (j + 1) := by
      rw [Nat.succ_mul, Nat.mul_comm j (j + 1)]
    rw [h2]
    omega

/-- The triangular identity `2·(0+1+…+(k-1)) = k·(k-1)`. -/
theorem tri_spec (k : Nat) : 2 * tri k = k * (k - 1) := by
  induction k with
  | zero => simp [tri]
  | succ k ih =>
    rw [tri_succ k, Nat.left_distrib, ih]
    have e1 : (k + 1 : Nat) - 1 = k := by omega
    rw [e1, mul_step k]

/-- Genus of the Fermat curve of degree `N`. -/
def genus (N : Nat) : Nat := (N - 1) * (N - 2) / 2

/-- **Genus = triangular number.** -/
theorem genus_eq_tri (N : Nat) : genus N = tri (N - 1) := by
  have h1 : (N - 1) - 1 = N - 2 := by omega
  unfold genus
  rw [← h1, ← tri_spec (N - 1)]
  omega

/- ═══ H1. The character census and its holomorphic half  ═══

   The characters of μ_N × μ_N occurring in H¹(X_N) are the pairs
   (a, b) with 1 ≤ a, b ≤ N−1 and a + b ≢ 0 (mod N).  In the
   arithmetic model they split by the sign of a + b vs N: the pairs
   with a + b < N form the holomorphic summand H^{1,0} (they are the
   indices of the differentials ω_{a,b} = x^{a−1} y^{b−1} dx/y^{N−1}),
   the pairs with a + b > N form H^{0,1}.                            -/

/-- The list of holomorphic differential indices: pairs `(a, b)` with
    `1 ≤ a, b` and `a + b ≤ N − 1`. -/
def holList (N : Nat) : List (Nat × Nat) :=
  (List.range (N - 1)).flatMap fun j =>
    (List.range' 1 j).map fun b => (N - 1 - j, b)

/-- Membership in `holList` is exactly the holomorphy condition of the
    differential `ω_{a,b}`: both coordinates positive, sum below `N`. -/
theorem holList_mem_iff {N : Nat} {a b : Nat} :
    (a, b) ∈ holList N ↔ 1 ≤ a ∧ 1 ≤ b ∧ a + b ≤ N - 1 := by
  constructor
  · intro h
    obtain ⟨j, hj, hb⟩ := List.mem_flatMap.1 h
    have hjlt : j < N - 1 := List.mem_range.1 hj
    rw [List.mem_map] at hb
    obtain ⟨b', hbin, hEq⟩ := hb
    obtain ⟨i, hi, hb'⟩ := List.mem_range'.1 hbin
    have hi1 : 1 + 1 * i = 1 + i := by omega
    rw [hi1] at hb'
    rw [Prod.mk.injEq] at hEq
    obtain ⟨hEq1, hEq2⟩ := hEq
    refine ⟨?_, ?_, ?_⟩ <;> omega
  · intro h
    obtain ⟨h1, h2, h3⟩ := h
    show (a, b) ∈ (List.range (N - 1)).flatMap fun j =>
      (List.range' 1 j).map fun b => (N - 1 - j, b)
    rw [List.mem_flatMap]
    refine ⟨N - 1 - a, List.mem_range.2 (by omega), ?_⟩
    rw [List.mem_map]
    refine ⟨b, List.mem_range'.2 ⟨b - 1, by omega, by omega⟩, ?_⟩
    rw [Prod.mk.injEq]
    exact ⟨by omega, rfl⟩

/-- Row-by-row count: the number of holomorphic differential indices
    is the triangular number `tri (N-1)`. -/
theorem holList_length (N : Nat) : (holList N).length = tri (N - 1) := by
  show ((List.range (N - 1)).flatMap fun j =>
      (List.range' 1 j).map fun b => (N - 1 - j, b)).length = tri (N - 1)
  rw [List.length_flatMap]
  have hrow : ∀ j ∈ List.range (N - 1),
      ((List.range' 1 j).map fun b => (N - 1 - j, b)).length = j := by
    intro j _
    rw [List.length_map, List.length_range']
  have hconst : (List.range (N - 1)).map
      (fun j => ((List.range' 1 j).map fun b => (N - 1 - j, b)).length)
    = (List.range (N - 1)).map (fun j : Nat => j) := by
    exact List.map_congr_left hrow
  have hid : ∀ l : List Nat, (l.map fun j : Nat => j) = l := by
    intro l
    induction l with
    | nil => rfl
    | cons a l ih => rw [List.map_cons, ih]
  rw [hconst, hid]
  rfl

/-- **The Hodge number h^{1,0}.**  The number of holomorphic
    differentials of the Fermat curve of degree `N` equals the genus. -/
theorem h10_eq_genus (N : Nat) : (holList N).length = genus N := by
  rw [holList_length, genus_eq_tri]

/- ═══ H2. The antiholomorphic half and the Hodge numbers  ═══ -/

/-- The antiholomorphic character indices: the image of `holList`
    under the conjugation involution `σ(a, b) = (N−a, N−b)`. -/
def antiholList (N : Nat) : List (Nat × Nat) :=
  (holList N).map fun p => (N - p.1, N - p.2)

/-- The antiholomorphic list is an equimumerous copy of the
    holomorphic one. -/
theorem antiholList_length (N : Nat) :
    (antiholList N).length = (holList N).length := by
  rw [antiholList, List.length_map]

/-- Membership in `antiholList`: both coordinates in `[1, N−1]` with
    sum strictly above `N` — the antiholomorphy condition. -/
theorem antiholList_mem_iff {N : Nat} {a b : Nat} :
    (a, b) ∈ antiholList N ↔
      1 ≤ a ∧ a ≤ N - 1 ∧ 1 ≤ b ∧ b ≤ N - 1 ∧ N < a + b := by
  constructor
  · intro h
    rw [antiholList, List.mem_map] at h
    obtain ⟨q, hq, hEq⟩ := h
    rw [Prod.mk.injEq] at hEq
    obtain ⟨hEq1, hEq2⟩ := hEq
    obtain ⟨c1, c2, c3⟩ := holList_mem_iff.1 hq
    refine ⟨?_, ?_, ?_, ?_, ?_⟩ <;> omega
  · intro h
    obtain ⟨h1, h2, h3, h4, h5⟩ := h
    rw [antiholList, List.mem_map]
    refine ⟨(N - a, N - b), ?_, ?_⟩
    · exact holList_mem_iff.2 ⟨by omega, by omega, by omega⟩
    · rw [Prod.mk.injEq]
      exact ⟨by omega, by omega⟩

/-- **Conjugation is an involution** on the character range. -/
theorem conj_involutive (N : Nat) (a b : Nat) (ha : a ≤ N) (hb : b ≤ N) :
    (N - (N - a), N - (N - b)) = (a, b) := by
  rw [Prod.mk.injEq]
  exact ⟨by omega, by omega⟩

/-- Conjugation is injective on the character range. -/
theorem conj_injective (N : Nat) (a a' b b' : Nat) (ha : a ≤ N) (ha' : a' ≤ N)
    (hb : b ≤ N) (hb' : b' ≤ N) (h1 : N - a = N - a') (h2 : N - b = N - b') :
    a = a' ∧ b = b' := ⟨by omega, by omega⟩

/-- The two summands are disjoint: no character is both holomorphic
    and antiholomorphic. -/
theorem hol_antihol_disjoint {N : Nat} {a b : Nat}
    (h1 : (a, b) ∈ holList N) (h2 : (a, b) ∈ antiholList N) : False := by
  obtain ⟨c1, c2, c3⟩ := holList_mem_iff.1 h1
  obtain ⟨d1, d2, d3, d4, d5⟩ := antiholList_mem_iff.1 h2
  omega

/-- Conjugation maps holomorphic characters to antiholomorphic ones. -/
theorem conj_maps_hol_to_antihol {N : Nat} {a b : Nat}
    (h : (a, b) ∈ holList N) : (N - a, N - b) ∈ antiholList N := by
  rw [antiholList, List.mem_map]
  exact ⟨(a, b), h, rfl⟩

/-- Conjugation maps antiholomorphic characters to holomorphic ones:
    combined with the two theorems above this is a genuine bijection
    between the two summands, implemented by complex conjugation. -/
theorem conj_maps_antihol_to_hol {N : Nat} {a b : Nat}
    (h : (a, b) ∈ antiholList N) : (N - a, N - b) ∈ holList N := by
  obtain ⟨h1, h2, h3, h4, h5⟩ := antiholList_mem_iff.1 h
  exact holList_mem_iff.2 ⟨by omega, by omega, by omega⟩

/-- **The Hodge numbers of the Fermat curve.**  `h^{1,0} = h^{0,1} =
    g(N)`, and together they exhaust the character census:
    `h^{1,0} + h^{0,1} = 2·g(N) = (N−1)(N−2)` — the weight-one Hodge
    decomposition of H¹(X_N), in arithmetic form. -/
theorem hodge_numbers (N : Nat) :
    (holList N).length = genus N
      ∧ (antiholList N).length = genus N
      ∧ (holList N).length + (antiholList N).length = (N - 1) * (N - 2) := by
  refine ⟨h10_eq_genus N, ?_, ?_⟩
  · rw [antiholList_length]
    exact h10_eq_genus N
  · have h2 : 2 * genus N = (N - 1) * (N - 2) := by
      rw [genus_eq_tri, tri_spec (N - 1)]
      have h3 : (N - 1 : Nat) - 1 = N - 2 := by omega
      rw [h3]
    have h4 : genus N + genus N = 2 * genus N := by omega
    rw [h10_eq_genus N, antiholList_length N, h10_eq_genus N, h4]
    exact h2

/- ═══ H3. The Hodge type of a character  ═══

   Every character of the census carries a Hodge type `(p, q)` with
   `p + q = 1`: holomorphic characters are of type `(1, 0)`,
   antiholomorphic ones of type `(0, 1)`.  The sum `p + q = 1` is the
   WEIGHT of H¹(X_N) — the arithmetic statement that the Fermat curve
   contributes a weight-one Hodge structure.                        -/

/-- The Hodge type `(p, q)` of a character `(a, b)` of the census. -/
def hodgeType (N a b : Nat) : Nat × Nat :=
  if a + b < N then (1, 0) else (0, 1)

/-- **Weight one.**  Every character of the census carries a Hodge
    type with `p + q = 1`. -/
theorem hodge_type_weight (N a b : Nat) :
    (hodgeType N a b).1 + (hodgeType N a b).2 = 1 := by
  unfold hodgeType
  split
  · rfl
  · rfl

/-- The holomorphic characters are exactly those of type `(1, 0)`:
    the type is `(1, 0)` precisely when `a + b < N`. -/
theorem hodge_type_hol_iff (N a b : Nat) :
    hodgeType N a b = (1, 0) ↔ a + b < N := by
  unfold hodgeType
  by_cases hc : a + b < N
  · rw [if_pos hc]
    exact ⟨fun _ => hc, fun _ => rfl⟩
  · rw [if_neg hc]
    rw [Prod.mk.injEq]
    exact ⟨fun h => absurd h.1 (by decide), fun h => absurd h hc⟩

/-- The antiholomorphic characters are exactly those of type `(0, 1)`:
    among census characters (`a + b ≢ 0 mod N`), the type is `(0, 1)`
    precisely when `N < a + b`. -/
theorem hodge_type_antihol_iff (N a b : Nat) (hne : a + b ≠ N) :
    hodgeType N a b = (0, 1) ↔ N < a + b := by
  unfold hodgeType
  by_cases hc : a + b < N
  · rw [if_pos hc]
    rw [Prod.mk.injEq]
    exact ⟨fun h => absurd h.1 (by decide), fun h => by omega⟩
  · rw [if_neg hc]
    exact ⟨fun _ => by omega, fun _ => rfl⟩

/-- **The stand value of the Hodge numbers**: for N = 15 the census
    splits as 91 + 91 = 182 = 2·g(15) = 2·91. -/
example : (holList 15).length = 91 ∧ (antiholList 15).length = 91
    ∧ (holList 15).length + (antiholList 15).length = 182 := by
  have h := hodge_numbers 15
  refine ⟨by rw [h.1]; rfl, by rw [h.2.1]; rfl, ?_⟩
  rw [h.2.2]

#print axioms hodge_numbers
#print axioms conj_involutive
#print axioms conj_maps_hol_to_antihol
#print axioms conj_maps_antihol_to_hol
#print axioms hol_antihol_disjoint
#print axioms hodge_type_weight

end HodgeLaboratory.HodgeScope
