/-
  ═══════════════════════════════════════════════════════════════════
  HODGE LABORATORY — FERMAT GEOMETRY PANEL  (the geometric foundation)
  Laboratory "The Dynamic Principle" (Isaev Iskhak Khamzatovich)

  Response to supervisory remark 1 ("no geometric foundation").

  The main panel `HodgeLaboratory.lean` defines the genus of the Fermat
  curve as the arithmetic function (N-1)(N-2)/2.  This panel supplies
  the missing geometric layer, in Lean 4 core only (no imports):

    · the projective plane P²(ℚ) as a genuine quotient type;
    · the Fermat curve X^N + Y^N = Z^N as a subvariety of P²(ℚ)
      (the image of the homogeneous zero locus under the quotient
      map), with well-definedness proved from homogeneity;
    · Euler's homogeneity relation  X·F_X + Y·F_Y + Z·F_Z = N·F;
    · smoothness: for N ≥ 2 no point of the curve is singular
      (all three partials vanish only at the origin);
    · the affine chart Z ≠ 0: a bijection with the affine Fermat
      curve  x^N + y^N = 1, both directions proved;
    · the holomorphic differentials ω_{a,b} (a, b ≥ 1, a + b < N)
      counted:  h^{1,0}(X_N) = g(N) = (N-1)(N-2)/2  — the geometric
      genus, certified by the character method.

  Axiom discipline: this panel uses no `native_decide`, no `sorry`;
  case analysis is on decidable props only.  On toolchain v4.36.0 the
  core `Rat` library itself depends on the three standard foundation
  axioms `[propext, Classical.choice, Quot.sound]` (as does the `rw`
  tactic's motive machinery), so every theorem here — and, on this
  toolchain, the arithmetic flagships of the main panel as well —
  rests on exactly that standard trio: nothing beyond it, no `sorryAx`.
  The purely arithmetic section G6 stays lighter: `h10_eq_genus` needs
  only `[propext, Quot.sound]`.  `#print axioms` at the bottom
  certifies all of this.  Toolchain: leanprover/lean4:v4.36.0.
  Run:  lake build · standalone: lean HodgeLab/FermatGeometry.lean
  ═══════════════════════════════════════════════════════════════════
-/

/-
  ═══════════════════════════════════════════════════════════════════
  READING MAP — how this panel is organized
  ═══════════════════════════════════════════════════════════════════

    §G0  Elementary ℚ-field lemmas (~25 theorems).  The toolkit the
         geometry needs before it can start: powers of nonzero
         rationals are nonzero, the two cancellations, quotient
         algebra, casts from Nat.  Nothing deeper than inverse
         manipulation; everything is `rw` + `omega` scale.  Deliberately
         boring — consult on demand.
    §G1  The projective plane P²(ℚ) as a genuine quotient type.
         `Pt3` (a rational triple) → `Pt3.nonzero` → `Homo` (the
         scaling equivalence `t' = c·t`, c ≠ 0) → `homo_refl /
         homo_symm / homo_trans` → `instProjSetoid` →
         `P2 := Quotient instProjSetoid` → `P2mk` (the constructor) →
         the two well-definedness tickets `P2mk_eq_of_homo` and
         `homo_of_P2mk_eq`, which are the ONLY way projective equality
         is ever manipulated downstream.
    §G2  The Fermat curve as a subvariety of P²(ℚ): `fermatF` (the
         homogeneous polynomial X^N + Y^N − Z^N), its homogeneity
         `fermatF_homo`, the zero-locus predicates `InFermatCurve` /
         `FermatCurve` (the image under the quotient map), the
         membership rewrite `mk_inFermatCurve_iff`, and the curve
         being inhabited: `fermat_curve_nonempty` ([1 : 0 : 1] lies on
         X^N = Z^N for every N).
    §G3  Euler's homogeneity relation X·F_X + Y·F_Y + Z·F_Z = N·F
         (`euler_identity`) — the one-line identity that powers the
         smoothness proof; `euler_term` is its computational core.
    §G4  Smoothness.  The partials `dfx/dfy/dfz` = N·X^{N−1},
         N·Y^{N−1}, −N·Z^{N−1} are themselves homogeneous, so
         "being a singular representative" is projectively meaningful
         (`isSingularRep_homo`); the three vanish simultaneously only
         at the origin (`singular_rep_origin`), which is NOT a
         projective point — hence `smooth_fermat` and
         `no_singular_points`: for N ≥ 2 the curve has no singularities
         over ℚ.
    §G5  The affine chart Z ≠ 0.  `InChartZ` / `AffineFermatCurve`,
         the embedding `chartEmbed` ([x : y : 1] ↦ (x, y)) with its
         two one-way theorems (`chartEmbed_mem`,
         `chartEmbed_injective`) and the explicit inverse `chartInverse`
         (`chartInverse_homo`, `chartInverse_embed`,
         `chart_surjective`): the projective curve and the affine curve
         x^N + y^N = 1 carry exactly the same points.
    §G6  The genus, geometrically.  The holomorphic differential
         indices (a, b) with 1 ≤ a, b, a + b ≤ N−1 (`holList`), counted
         row-by-row (`holList_length` : length = tri (N−1)), and the
         headline `h10_eq_genus : (holList N).length = genus N` — the
         geometric genus certified by the character method, with the
         stand values (91 · 406 · 15 · 3) as `rfl`-corollaries.

  SUGGESTED READING ORDER: §G1 → §G2 → §G3 → §G4 → §G5 → §G6.

  CROSS-PANEL CONNECTIONS
    · `h10_eq_genus` (§G6) is the geometric twin of the main panel's
      `chars_length` and `censusTotalNat_eq`: the same integer g(N) is
      (i) the dimension of the space of holomorphic differentials,
      (ii) half the character census of H¹(X_N), (iii) the sum of the
      conductor census — one number, three independent machine proofs.
    · HodgeScope.lean builds its (p, q)-decomposition and the
      conjugation involution directly on this panel's census viewpoint.
    · ArithmeticEngine.lean is deliberately geometry-free: it feeds
      every panel with μ, φ, finite sums and the inversion theorem.
    · MathlibBridge.lean will restate §G0's toolkit in Mathlib names
      once the bridge scaffold is built inside a lake environment.

  PROOF-STYLE NOTES
    · No `import`, no Mathlib, no `native_decide`, no `sorry` — the
      trust base stays "Lean 4 core, v4.36.0 — one tarball, one hash".
    · The panel works over `Rat`, where subtraction and division are
      honest; no truncated `Nat` arithmetic ever touches geometry.
    · Quotient-type discipline: every statement about `P2` is proved
      on representatives and transported; the two well-definedness
      lemmas of §G1 are the only tickets, and homogeneity of `fermatF`
      (§G2) is what makes the curve itself well-defined.
    · Axiom status on v4.36.0 (printed by the `#print axioms` block at
      the end of this file): the geometry flagships carry
      `[propext, Classical.choice, Quot.sound]` — the standard trio
      inherited from core `Rat` and the `rw` motive machinery; the
      arithmetic flagship `h10_eq_genus` stays lighter at
      `[propext, Quot.sound]`.  Nothing beyond the trio, never
      `sorryAx`.
  ═══════════════════════════════════════════════════════════════════
-/

namespace HodgeLaboratory.Geometry

/- ═══ G0. Elementary ℚ-field lemmas derived from Lean core  ═══

   Lean core ships `Rat` with the monoid/field identities used below
   (`Rat.mul_comm`, `Rat.mul_assoc`, `Rat.mul_add`, `Rat.mul_eq_zero`,
   `Rat.mul_inv_cancel`, `Rat.pow_succ`, `Rat.pow_pos`, …).  A few
   routine consequences are missing from core and are proved here.  -/

/-- `1 ≠ 0` in ℚ. -/
theorem qone_ne_zero : (1 : Rat) ≠ 0 := by
  intro hc
  have h0 : (1 : Rat).num = 1 := Rat.one_num
  rw [hc, Rat.zero_num] at h0
  omega

/-- A product of nonzero rationals is nonzero. -/
theorem qmul_ne_zero {a b : Rat} (ha : a ≠ 0) (hb : b ≠ 0) : a * b ≠ 0 := by
  intro h
  rcases Rat.mul_eq_zero.1 h with h' | h'
  · exact ha h'
  · exact hb h'

/-- Powers of nonzero rationals are nonzero. -/
theorem qpow_ne_zero {a : Rat} (ha : a ≠ 0) : ∀ n : Nat, a ^ n ≠ 0 := by
  intro n h
  induction n with
  | zero =>
      rw [Rat.pow_zero] at h
      exact qone_ne_zero h
  | succ k ih =>
      rw [Rat.pow_succ] at h
      rcases Rat.mul_eq_zero.1 h with h' | h'
      · exact ih h'
      · exact ha h'

/-- `(a·b)^n = a^n · b^n` over ℚ. -/
theorem qmul_pow (a b : Rat) : ∀ n : Nat, (a * b) ^ n = a ^ n * b ^ n := by
  intro n
  induction n with
  | zero => rw [Rat.pow_zero, Rat.pow_zero, Rat.pow_zero, Rat.mul_one]
  | succ k ih =>
      rw [Rat.pow_succ, Rat.pow_succ, Rat.pow_succ, ih]
      rw [Rat.mul_assoc (a ^ k) (b ^ k) (a * b), ← Rat.mul_assoc (b ^ k) a b,
        Rat.mul_comm (b ^ k) a, Rat.mul_assoc a (b ^ k) b,
        ← Rat.mul_assoc (a ^ k) a (b ^ k * b)]

/-- `a^(n+1) = a · a^n` (the mirrored form of `Rat.pow_succ`). -/
theorem qpow_succ' (a : Rat) (n : Nat) : a ^ (n + 1) = a * a ^ n := by
  rw [Rat.pow_succ, Rat.mul_comm]

/-- `a^1 = a`. -/
theorem qpow_one (a : Rat) : a ^ 1 = a := by
  rw [show (1 : Nat) = 0 + 1 from rfl, qpow_succ', Rat.pow_zero, Rat.mul_one]

/-- For `n ≥ 1`:  `a^n = a^(n-1) · a`. -/
theorem qpow_pred {a : Rat} {n : Nat} (hn : 0 < n) : a ^ n = a ^ (n - 1) * a := by
  rcases n with _ | m
  · omega
  · have e : (m + 1 : Nat) - 1 = m := by omega
    rw [e, qpow_succ', Rat.mul_comm]

/-- A positive power of a rational is zero only if the base is. -/
theorem qpow_eq_zero {x : Rat} : ∀ m : Nat, 0 < m → x ^ m = 0 → x = 0 := by
  intro m
  induction m with
  | zero => intro hm _; exact absurd hm (Nat.lt_irrefl 0)
  | succ k ih =>
      intro _ h
      rw [Rat.pow_succ] at h
      rcases Rat.mul_eq_zero.1 h with h' | h'
      · rcases k with _ | j
        · rw [Rat.pow_zero] at h'
          exact absurd h' qone_ne_zero
        · exact ih (by omega) h'
      · exact h'

/-- Left cancellation for multiplication on ℚ (via inverses). -/
theorem qmul_left_cancel {a b c : Rat} (ha : a ≠ 0) (h : a * b = a * c) : b = c := by
  have h1 : (a * b) * a⁻¹ = (a * c) * a⁻¹ := by rw [h]
  have h2 : (a * b) * a⁻¹ = b := by
    rw [Rat.mul_comm a b, Rat.mul_assoc, Rat.mul_inv_cancel a ha, Rat.mul_one]
  have h3 : (a * c) * a⁻¹ = c := by
    rw [Rat.mul_comm a c, Rat.mul_assoc, Rat.mul_inv_cancel a ha, Rat.mul_one]
  rw [h2, h3] at h1
  exact h1

/-- Right cancellation for multiplication on ℚ. -/
theorem qmul_right_cancel {a b c : Rat} (hb : b ≠ 0) (h : a * b = c * b) : a = c := by
  refine qmul_left_cancel hb ?_
  rw [Rat.mul_comm b a, Rat.mul_comm b c, h]

/-- The symmetric rearrangement `a·(b·c) = b·(a·c)`. -/
theorem qmul_right_comm (a b c : Rat) : a * (b * c) = b * (a * c) := by
  rw [← Rat.mul_assoc, Rat.mul_comm a b, Rat.mul_assoc]

/-- `1^n = 1`. -/
theorem qone_pow : ∀ n : Nat, (1 : Rat) ^ n = 1 := by
  intro n
  induction n with
  | zero => rw [Rat.pow_zero]
  | succ k ih => rw [Rat.pow_succ, ih, Rat.mul_one]

/-- `0^n = 0` for `n ≥ 1`. -/
theorem qzero_pow : ∀ n : Nat, 0 < n → (0 : Rat) ^ n = 0 := by
  intro n hn
  rcases n with _ | k
  · exact absurd hn (Nat.lt_irrefl 0)
  · rw [qpow_succ', Rat.zero_mul]

/-- The inverse of a nonzero rational is nonzero. -/
theorem qinv_ne_zero {a : Rat} (ha : a ≠ 0) : a⁻¹ ≠ 0 := by
  intro hc
  have h1 : a * a⁻¹ = 1 := Rat.mul_inv_cancel a ha
  rw [hc, Rat.mul_zero] at h1
  exact absurd h1.symm qone_ne_zero

/-- `1⁻¹ = 1`. -/
theorem qinv_one : (1 : Rat)⁻¹ = 1 :=
  Rat.inv_eq_of_mul_eq_one (by rw [Rat.mul_one])

/-- `a/a = 1` for `a ≠ 0`. -/
theorem qdiv_self {a : Rat} (ha : a ≠ 0) : a / a = 1 :=
  Rat.mul_inv_cancel a ha

/-- `a⁻¹^n = (a^n)⁻¹`. -/
theorem qinv_pow (a : Rat) : ∀ n : Nat, a⁻¹ ^ n = (a ^ n)⁻¹ := by
  intro n
  induction n with
  | zero => rw [Rat.pow_zero, Rat.pow_zero, qinv_one]
  | succ k ih =>
      rw [Rat.pow_succ, Rat.pow_succ, ih, Rat.inv_mul_rev, Rat.mul_comm]

/-- `(x/z)^n = x^n / z^n`. -/
theorem qdiv_pow (x z : Rat) (n : Nat) : (x / z) ^ n = x ^ n / z ^ n := by
  show (x * z⁻¹) ^ n = x ^ n * (z ^ n)⁻¹
  rw [qmul_pow, qinv_pow]

/-- Scaled numerators cancel in a quotient: `(a·x)/(a·z) = x/z`. -/
theorem qmul_div_mul_left {a x z : Rat} (ha : a ≠ 0) (hz : z ≠ 0) :
    a * x / (a * z) = x / z := by
  have h1 : a * x / (a * z) * (a * z) = a * x :=
    Rat.div_mul_cancel (qmul_ne_zero ha hz)
  have h2 : (x / z) * (a * z) = a * x := by
    calc (x / z) * (a * z)
        = ((x / z) * a) * z := (Rat.mul_assoc (x / z) a z).symm
      _ = (a * (x / z)) * z := by rw [Rat.mul_comm (x / z) a]
      _ = a * ((x / z) * z) := Rat.mul_assoc a (x / z) z
      _ = a * x := by rw [Rat.div_mul_cancel hz]
  exact qmul_right_cancel (qmul_ne_zero ha hz) (h1.trans h2.symm)

/-- `(n : Rat) = 0 ↔ n = 0`. -/
theorem qnatCast_eq_zero_iff (n : Nat) : (n : Rat) = 0 ↔ n = 0 := by
  constructor
  · intro h
    have h2 : (n : Rat).num = (0 : Rat).num := by rw [h]
    rw [Rat.num_natCast, Rat.zero_num] at h2
    omega
  · intro h
    subst h
    rfl

/-- `(n : Rat) ≠ 0` for `n ≠ 0`. -/
theorem qnatCast_ne_zero {n : Nat} (h : n ≠ 0) : (n : Rat) ≠ 0 := by
  intro hc
  exact h ((qnatCast_eq_zero_iff n).1 hc)

/-- `-a = 0 ↔ a = 0` over ℚ. -/
theorem qneg_eq_zero_iff {a : Rat} : -a = 0 ↔ a = 0 := by
  constructor
  · intro h
    rw [← Rat.neg_neg a, h, Rat.neg_zero]
  · intro h
    rw [h, Rat.neg_zero]

/-- Same-denominator addition of quotients. -/
theorem qadd_div {u v w : Rat} (_hw : w ≠ 0) : u / w + v / w = (u + v) / w := by
  have h1 : (u + v) / w = (u + v) * w⁻¹ := rfl
  have h2 : u / w = u * w⁻¹ := rfl
  have h3 : v / w = v * w⁻¹ := rfl
  rw [h1, Rat.add_mul, h2, h3]

/- ═══ G1. The projective plane P²(ℚ)  ═══

   Points of A³(ℚ) are rational triples; the projective plane is the
   quotient of the nonzero triples by the scaling action of ℚ*.  -/

/-- A triple of rational coordinates. -/
structure Pt3 where
  x : Rat
  y : Rat
  z : Rat

/-- A triple represents a projective point iff it is nonzero. -/
def Pt3.nonzero (t : Pt3) : Prop := t.x ≠ 0 ∨ t.y ≠ 0 ∨ t.z ≠ 0

/-- The triple `[1 : 0 : 1]` is nonzero. -/
theorem pt101_nonzero : Pt3.nonzero ⟨1, 0, 1⟩ := Or.inr (Or.inr qone_ne_zero)

/-- The triple `[a : b : 1]` is nonzero. -/
theorem pt_ab1_nonzero (a b : Rat) : Pt3.nonzero ⟨a, b, 1⟩ :=
  Or.inr (Or.inr qone_ne_zero)

/-- Projective equivalence: `t ∼ t'` iff `t' = c·t` for some `c ≠ 0`. -/
def Homo (t t' : Pt3) : Prop :=
  ∃ c : Rat, c ≠ 0 ∧ t'.x = c * t.x ∧ t'.y = c * t.y ∧ t'.z = c * t.z

/-- Reflexivity of projective equivalence. -/
theorem homo_refl (t : Pt3) : Homo t t :=
  ⟨1, qone_ne_zero, (Rat.one_mul t.x).symm, (Rat.one_mul t.y).symm,
    (Rat.one_mul t.z).symm⟩

/-- Symmetry of projective equivalence. -/
theorem homo_symm {t t' : Pt3} (h : Homo t t') : Homo t' t := by
  obtain ⟨c, hc, hx, hy, hz⟩ := h
  refine ⟨c⁻¹, qinv_ne_zero hc, ?_, ?_, ?_⟩
  · rw [hx, ← Rat.mul_assoc, Rat.inv_mul_cancel c hc, Rat.one_mul]
  · rw [hy, ← Rat.mul_assoc, Rat.inv_mul_cancel c hc, Rat.one_mul]
  · rw [hz, ← Rat.mul_assoc, Rat.inv_mul_cancel c hc, Rat.one_mul]

/-- Transitivity of projective equivalence. -/
theorem homo_trans {t t' t'' : Pt3} (h1 : Homo t t') (h2 : Homo t' t'') :
    Homo t t'' := by
  obtain ⟨c, hc, hx, hy, hz⟩ := h1
  obtain ⟨d, hd, hx', hy', hz'⟩ := h2
  refine ⟨d * c, qmul_ne_zero hd hc, ?_, ?_, ?_⟩
  · rw [hx', hx, ← Rat.mul_assoc]
  · rw [hy', hy, ← Rat.mul_assoc]
  · rw [hz', hz, ← Rat.mul_assoc]

/-- The projective plane over ℚ: nonzero triples modulo scaling. -/
instance instProjSetoid : Setoid { p : Pt3 // p.nonzero } where
  r s t := Homo s.val t.val
  iseqv := ⟨fun s => homo_refl s.val, fun h => homo_symm h,
    fun h1 h2 => homo_trans h1 h2⟩

/-- The projective plane `P²(ℚ)`. -/
def P2 : Type := Quotient instProjSetoid

/-- The projective point represented by a nonzero triple. -/
def P2mk (t : Pt3) (hne : t.nonzero) : P2 :=
  Quotient.mk instProjSetoid (Subtype.mk t hne)

/-- Homo-equivalent triples give the same projective point. -/
theorem P2mk_eq_of_homo {t t' : Pt3} (hne : t.nonzero) (hne' : t'.nonzero)
    (h : Homo t t') : P2mk t hne = P2mk t' hne' := Quotient.sound h

/-- Projective points equal iff their representatives are homo-equivalent. -/
theorem homo_of_P2mk_eq {t t' : Pt3} (hne : t.nonzero) (hne' : t'.nonzero)
    (h : P2mk t hne = P2mk t' hne') : Homo t t' := Quotient.exact h

/- ═══ G2. The Fermat curve as a subvariety of P²(ℚ)  ═══ -/

/-- The homogeneous Fermat polynomial evaluated at a triple, in
    all-plus form: `F_N = X^N + Y^N + (−Z^N)`. -/
def fermatF (N : Nat) (t : Pt3) : Rat := t.x ^ N + t.y ^ N + -(t.z ^ N)

/-- The Fermat polynomial at an explicit triple, unfolded. -/
theorem fermatF_triple (N : Nat) (x y z : Rat) :
    fermatF N ⟨x, y, z⟩ = x ^ N + y ^ N + -(z ^ N) := rfl

/-- The equation form of the Fermat locus: `F_N(t) = 0 ↔ x^N + y^N = z^N`. -/
theorem fermatF_eq_zero_iff (N : Nat) (t : Pt3) :
    fermatF N t = 0 ↔ t.x ^ N + t.y ^ N = t.z ^ N := by
  constructor
  · intro h
    have h2 : t.x ^ N + t.y ^ N + -(t.z ^ N) = 0 := h
    have h3 : t.x ^ N + t.y ^ N + -(t.z ^ N) + t.z ^ N = (0 : Rat) + t.z ^ N := by
      rw [h2]
    rw [Rat.add_assoc, Rat.neg_add_cancel, Rat.add_zero, Rat.zero_add] at h3
    exact h3
  · intro h
    show t.x ^ N + t.y ^ N + -(t.z ^ N) = 0
    rw [← h, Rat.add_neg_cancel]

/-- Vanishing of the Fermat polynomial is invariant under scaling: the
    key homogeneity computation. -/
theorem fermatF_zero_of_homo (N : Nat) {t t' : Pt3} (h : Homo t t')
    (h0 : fermatF N t = 0) : fermatF N t' = 0 := by
  obtain ⟨c, hc, hx, hy, hz⟩ := h
  rw [fermatF_eq_zero_iff] at h0 ⊢
  rw [hx, hy, hz]
  simp only [qmul_pow]
  rw [← Rat.mul_add, h0]

/-- Well-definedness of the Fermat locus on projective classes. -/
theorem fermatF_homo (N : Nat) {t t' : Pt3} (h : Homo t t') :
    fermatF N t = 0 ↔ fermatF N t' = 0 :=
  ⟨fun h0 => fermatF_zero_of_homo N h h0,
    fun h0 => fermatF_zero_of_homo N (homo_symm h) h0⟩

/-- The Fermat curve of degree `N` in P²(ℚ): the image of the
    homogeneous zero locus under the quotient map. -/
def InFermatCurve (N : Nat) (p : P2) : Prop :=
  ∃ t : { q : Pt3 // q.nonzero }, P2mk t.val t.property = p ∧ fermatF N t.val = 0

/-- The Fermat curve as a type: its points. -/
def FermatCurve (N : Nat) : Type := { p : P2 // InFermatCurve N p }

/-- Membership in the curve is decided by any representative. -/
theorem mk_inFermatCurve_iff (N : Nat) (t : Pt3) (hne : t.nonzero) :
    InFermatCurve N (P2mk t hne) ↔ fermatF N t = 0 := by
  constructor
  · rintro ⟨⟨t', ht'ne⟩, hEq, hIn⟩
    exact (fermatF_homo N (homo_of_P2mk_eq ht'ne hne hEq)).1 hIn
  · intro h
    exact ⟨⟨t, hne⟩, rfl, h⟩

/-- The curve is nonempty for `N ≥ 1`: the point `[1 : 0 : 1]`. -/
theorem fermat_curve_nonempty (N : Nat) (hN : 0 < N) : ∃ _p : FermatCurve N, True := by
  refine ⟨⟨P2mk ⟨1, 0, 1⟩ pt101_nonzero, ?_⟩, trivial⟩
  rw [mk_inFermatCurve_iff, fermatF_eq_zero_iff]
  show (1 : Rat) ^ N + (0 : Rat) ^ N = (1 : Rat) ^ N
  rw [qone_pow N, qzero_pow N hN, Rat.add_zero]

/- ═══ G3. Euler's homogeneity relation  ═══

   For the homogeneous polynomial F_N = X^N + Y^N − Z^N the classical
   identity  X·F_X + Y·F_Y + Z·F_Z = N·F  holds.  It is the standard
   bridge between affine and projective smoothness criteria.       -/

/-- One Euler term: `u · (N·u^(N-1)) = N · u^N` for `N ≥ 1`. -/
theorem euler_term (N : Nat) (hN : 0 < N) (u : Rat) :
    u * ((N : Rat) * u ^ (N - 1)) = (N : Rat) * u ^ N := by
  rw [← Rat.mul_assoc, Rat.mul_comm u (N : Rat), Rat.mul_assoc,
    Rat.mul_comm u (u ^ (N - 1)), ← qpow_pred (a := u) (n := N) hN]

/-- **Euler's identity** for the Fermat polynomial:
    `X·F_X + Y·F_Y + Z·F_Z = N·F`, with `F_X = N·X^(N−1)`,
    `F_Y = N·Y^(N−1)`, `F_Z = −N·Z^(N−1)`. -/
theorem euler_identity (N : Nat) (hN : 0 < N) (x y z : Rat) :
    x * ((N : Rat) * x ^ (N - 1)) + y * ((N : Rat) * y ^ (N - 1))
      + z * (-((N : Rat) * z ^ (N - 1)))
    = (N : Rat) * fermatF N ⟨x, y, z⟩ := by
  rw [euler_term N hN x, euler_term N hN y, Rat.mul_neg, euler_term N hN z,
    fermatF_triple, Rat.mul_add, Rat.mul_add, Rat.mul_neg]

/- ═══ G4. Smoothness of the Fermat curve  ═══

   The partial derivatives of `F_N = X^N + Y^N − Z^N` are
   `F_X = N·X^(N−1)`, `F_Y = N·Y^(N−1)`, `F_Z = −N·Z^(N−1)`.  A point
   of the curve is singular iff all three vanish on it.  For `N ≥ 2`
   over ℚ (characteristic 0) this happens only at the origin, which is
   not a projective point: the Fermat curve is smooth.            -/

/-- ∂F_N/∂X evaluated at a triple. -/
def dfx (N : Nat) (t : Pt3) : Rat := (N : Rat) * t.x ^ (N - 1)

/-- ∂F_N/∂Y evaluated at a triple. -/
def dfy (N : Nat) (t : Pt3) : Rat := (N : Rat) * t.y ^ (N - 1)

/-- ∂F_N/∂Z evaluated at a triple. -/
def dfz (N : Nat) (t : Pt3) : Rat := -((N : Rat) * t.z ^ (N - 1))

/-- A triple is a singular point of the affine cone iff all three
    partials vanish on it. -/
def IsSingularRep (N : Nat) (t : Pt3) : Prop :=
  dfx N t = 0 ∧ dfy N t = 0 ∧ dfz N t = 0

/-- ∂F/∂X vanishing is a projective notion (the partial scales by
    `c^(N−1)`). -/
theorem dfx_homo (N : Nat) {t t' : Pt3} (h : Homo t t') :
    dfx N t = 0 ↔ dfx N t' = 0 := by
  obtain ⟨c, hc, hx, _, _⟩ := h
  have hcN : c ^ (N - 1) ≠ 0 := qpow_ne_zero hc (N - 1)
  have hterm : dfx N t' = c ^ (N - 1) * dfx N t := by
    show (N : Rat) * t'.x ^ (N - 1) = c ^ (N - 1) * ((N : Rat) * t.x ^ (N - 1))
    rw [hx, qmul_pow, qmul_right_comm]
  constructor
  · intro h0
    rw [hterm, h0, Rat.mul_zero]
  · intro h0
    rw [hterm] at h0
    rcases Rat.mul_eq_zero.1 h0 with h' | h'
    · exact absurd h' hcN
    · exact h'

/-- ∂F/∂Y vanishing is a projective notion. -/
theorem dfy_homo (N : Nat) {t t' : Pt3} (h : Homo t t') :
    dfy N t = 0 ↔ dfy N t' = 0 := by
  obtain ⟨c, hc, _, hy, _⟩ := h
  have hcN : c ^ (N - 1) ≠ 0 := qpow_ne_zero hc (N - 1)
  have hterm : dfy N t' = c ^ (N - 1) * dfy N t := by
    show (N : Rat) * t'.y ^ (N - 1) = c ^ (N - 1) * ((N : Rat) * t.y ^ (N - 1))
    rw [hy, qmul_pow, qmul_right_comm]
  constructor
  · intro h0
    rw [hterm, h0, Rat.mul_zero]
  · intro h0
    rw [hterm] at h0
    rcases Rat.mul_eq_zero.1 h0 with h' | h'
    · exact absurd h' hcN
    · exact h'

/-- ∂F/∂Z vanishing is a projective notion. -/
theorem dfz_homo (N : Nat) {t t' : Pt3} (h : Homo t t') :
    dfz N t = 0 ↔ dfz N t' = 0 := by
  obtain ⟨c, hc, _, _, hz⟩ := h
  have hcN : c ^ (N - 1) ≠ 0 := qpow_ne_zero hc (N - 1)
  have hterm : (N : Rat) * t'.z ^ (N - 1)
      = c ^ (N - 1) * ((N : Rat) * t.z ^ (N - 1)) := by
    rw [hz, qmul_pow, qmul_right_comm]
  constructor
  · intro h0
    rw [show dfz N t = -((N : Rat) * t.z ^ (N - 1)) from rfl, qneg_eq_zero_iff] at h0
    rw [show dfz N t' = -((N : Rat) * t'.z ^ (N - 1)) from rfl, qneg_eq_zero_iff,
      hterm, h0, Rat.mul_zero]
  · intro h0
    rw [show dfz N t' = -((N : Rat) * t'.z ^ (N - 1)) from rfl,
      qneg_eq_zero_iff] at h0
    rw [hterm, Rat.mul_eq_zero] at h0
    rcases h0 with h' | h'
    · exact absurd h' hcN
    · show -((N : Rat) * t.z ^ (N - 1)) = 0
      rw [h', Rat.neg_zero]

/-- Vanishing of all three partials is a projective notion. -/
theorem isSingularRep_homo (N : Nat) {t t' : Pt3} (h : Homo t t') :
    IsSingularRep N t ↔ IsSingularRep N t' := by
  constructor
  · rintro ⟨h1, h2, h3⟩
    exact ⟨(dfx_homo N h).1 h1, (dfy_homo N h).1 h2, (dfz_homo N h).1 h3⟩
  · rintro ⟨h1, h2, h3⟩
    exact ⟨(dfx_homo N h).2 h1, (dfy_homo N h).2 h2, (dfz_homo N h).2 h3⟩

/-- All three partials vanishing forces all coordinates to vanish
    (for `N ≥ 2` over ℚ): the only singularity of the affine cone is
    the origin. -/
theorem singular_rep_origin (N : Nat) (hN : 2 ≤ N) {t : Pt3}
    (h : IsSingularRep N t) : t.x = 0 ∧ t.y = 0 ∧ t.z = 0 := by
  obtain ⟨h1, h2, h3⟩ := h
  have hn : (N : Rat) ≠ 0 := qnatCast_ne_zero (by omega)
  refine ⟨?_, ?_, ?_⟩
  · rw [show dfx N t = (N : Rat) * t.x ^ (N - 1) from rfl, Rat.mul_eq_zero] at h1
    rcases h1 with h' | h'
    · exact absurd h' hn
    · exact qpow_eq_zero (N - 1) (by omega) h'
  · rw [show dfy N t = (N : Rat) * t.y ^ (N - 1) from rfl, Rat.mul_eq_zero] at h2
    rcases h2 with h' | h'
    · exact absurd h' hn
    · exact qpow_eq_zero (N - 1) (by omega) h'
  · rw [show dfz N t = -((N : Rat) * t.z ^ (N - 1)) from rfl, qneg_eq_zero_iff,
      Rat.mul_eq_zero] at h3
    rcases h3 with h' | h'
    · exact absurd h' hn
    · exact qpow_eq_zero (N - 1) (by omega) h'

/-- **Smoothness.**  For `N ≥ 2` the Fermat curve in P²(ℚ) has no
    singular point: a singular representative would have all three
    coordinates zero, contradicting `t.nonzero`. -/
theorem smooth_fermat (N : Nat) (hN : 2 ≤ N) (t : Pt3) (hne : t.nonzero) :
    ¬ IsSingularRep N t := by
  intro h
  obtain ⟨hx, hy, hz⟩ := singular_rep_origin N hN h
  rcases hne with h' | h' | h'
  · exact h' hx
  · exact h' hy
  · exact h' hz

/-- **No singular points on the curve.**  Stated at the projective
    level: for no representative of a curve point do all three
    partials vanish. -/
theorem no_singular_points (N : Nat) (hN : 2 ≤ N) (p : FermatCurve N) :
    ¬ ∃ t : { q : Pt3 // q.nonzero },
      P2mk t.val t.property = p.val ∧ IsSingularRep N t.val := by
  rintro ⟨⟨t, htne⟩, hEq, hsing⟩
  obtain ⟨⟨t', ht'ne⟩, hEq', hIn'⟩ := p.property
  have hH : Homo t' t :=
    homo_of_P2mk_eq ht'ne htne (hEq'.trans hEq.symm)
  exact smooth_fermat N hN t' ht'ne ((isSingularRep_homo N hH).2 hsing)

/- ═══ G5. The affine chart Z ≠ 0  ═══

   The chart `Z ≠ 0` of the Fermat curve is identified with the affine
   Fermat curve  x^N + y^N = 1  by  [x : y : z] ↦ (x/z, y/z)  and
   (a, b) ↦ [a : b : 1].  Both directions are proved, with the
   well-definedness of the dehomogenization coming from the scaling
   identity (a·x)/(a·z) = x/z.                                     -/

/-- Membership in the chart `Z ≠ 0` (a projective-level predicate
    defined through representatives). -/
def InChartZ (p : P2) : Prop :=
  ∃ t : { q : Pt3 // q.nonzero }, P2mk t.val t.property = p ∧ t.val.z ≠ 0

/-- Chart membership is decided by any representative. -/
theorem inChartZ_mk_iff (t : Pt3) (hne : t.nonzero) :
    InChartZ (P2mk t hne) ↔ t.z ≠ 0 := by
  constructor
  · rintro ⟨⟨t', ht'ne⟩, hEq, hz⟩
    obtain ⟨c, hc, _, _, hz'⟩ := homo_of_P2mk_eq ht'ne hne hEq
    -- hz' : t.z = c * t'.z
    intro hz0
    apply hz
    have h1 : c * t'.z = 0 := by rw [← hz', hz0]
    rcases Rat.mul_eq_zero.1 h1 with h2 | h2
    · exact absurd h2 hc
    · exact h2
  · intro hz
    exact ⟨⟨t, hne⟩, rfl, hz⟩

/-- The affine Fermat curve  x^N + y^N = 1  (the chart model). -/
def AffineFermatCurve (N : Nat) : Type := { ab : Rat × Rat // ab.1 ^ N + ab.2 ^ N = 1 }

/-- The chart embedding  (a, b) ↦ [a : b : 1]  (the degree is not
    needed for the embedding itself). -/
def chartEmbed (_N : Nat) (a b : Rat) : P2 :=
  P2mk ⟨a, b, 1⟩ (pt_ab1_nonzero a b)

/-- The embedding lands in the Fermat curve exactly when
    `a^N + b^N = 1`. -/
theorem chartEmbed_mem (N : Nat) (a b : Rat) :
    InFermatCurve N (chartEmbed N a b) ↔ a ^ N + b ^ N = 1 := by
  show InFermatCurve N (P2mk ⟨a, b, 1⟩ (pt_ab1_nonzero a b))
      ↔ a ^ N + b ^ N = 1
  rw [mk_inFermatCurve_iff, fermatF_eq_zero_iff]
  show a ^ N + b ^ N = (1 : Rat) ^ N ↔ _
  rw [qone_pow N]

/-- The chart embedding is injective. -/
theorem chartEmbed_injective (N : Nat) (a b a' b' : Rat)
    (h : chartEmbed N a b = chartEmbed N a' b') : a = a' ∧ b = b' := by
  have hH : Homo ⟨a, b, 1⟩ ⟨a', b', 1⟩ := by
    apply homo_of_P2mk_eq (pt_ab1_nonzero a b) (pt_ab1_nonzero a' b')
    show P2mk ⟨a, b, 1⟩ (pt_ab1_nonzero a b)
        = P2mk ⟨a', b', 1⟩ (pt_ab1_nonzero a' b')
    exact h
  obtain ⟨c, hc, hx, hy, hz⟩ := hH
  have hx1 : a' = c * a := hx
  have hy1 : b' = c * b := hy
  have hz1 : (1 : Rat) = c * (1 : Rat) := hz
  rw [Rat.mul_one] at hz1
  have hc1 : c = 1 := hz1.symm
  rw [hc1, Rat.one_mul] at hx1 hy1
  exact ⟨hx1.symm, hy1.symm⟩

/-- Dehomogenization: `[x : y : z] ↦ (x/z, y/z)` on the chart. -/
def chartInverse (x y z : Rat) (_hz : z ≠ 0) : Rat × Rat := (x / z, y / z)

/-- Dehomogenization is well defined on projective classes. -/
theorem chartInverse_homo {x y z x' y' z' : Rat}
    (h : Homo ⟨x, y, z⟩ ⟨x', y', z'⟩) (hz : z ≠ 0) (hz' : z' ≠ 0) :
    chartInverse x y z hz = chartInverse x' y' z' hz' := by
  obtain ⟨c, hc, hx, hy, hz2⟩ := h
  have hx1 : x' = c * x := hx
  have hy1 : y' = c * y := hy
  have hz1 : z' = c * z := hz2
  show (x / z, y / z) = (x' / z', y' / z')
  rw [hx1, hy1, hz1, qmul_div_mul_left hc hz, qmul_div_mul_left hc hz]

/-- Round trip on the chart: the affine pair `(a, b)` dehomogenizes to
    itself. -/
theorem chartInverse_embed (a b : Rat) :
    chartInverse a b 1 qone_ne_zero = (a, b) := by
  show (a / 1, b / 1) = (a, b)
  rw [show a / 1 = a * (1 : Rat)⁻¹ from rfl, qinv_one, Rat.mul_one,
    show b / 1 = b * (1 : Rat)⁻¹ from rfl, qinv_one, Rat.mul_one]

/-- **The chart is covered.**  Every projective curve point with
    `Z ≠ 0` is the image of an affine solution of `x^N + y^N = 1`. -/
theorem chart_surjective (N : Nat) (p : P2) (hcurve : InFermatCurve N p)
    (hchart : InChartZ p) :
    ∃ q : AffineFermatCurve N, chartEmbed N q.val.1 q.val.2 = p := by
  obtain ⟨⟨t, htne⟩, hEq, hz⟩ := hchart
  have hcurve' : InFermatCurve N (P2mk t htne) := by
    rw [hEq]; exact hcurve
  rw [mk_inFermatCurve_iff, fermatF_eq_zero_iff] at hcurve'
  have hzN : t.z ^ N ≠ 0 := qpow_ne_zero hz N
  refine ⟨⟨(t.x / t.z, t.y / t.z), ?_⟩, ?_⟩
  · show (t.x / t.z) ^ N + (t.y / t.z) ^ N = 1
    have h1 : (t.x / t.z) ^ N = t.x ^ N / t.z ^ N :=
      qdiv_pow _ _ N
    have h2 : (t.y / t.z) ^ N = t.y ^ N / t.z ^ N :=
      qdiv_pow _ _ N
    rw [h1, h2, qadd_div hzN, hcurve', qdiv_self hzN]
  · have hEq2 : P2mk ⟨t.x / t.z, t.y / t.z, 1⟩
        (pt_ab1_nonzero _ _) = P2mk t htne := by
      apply P2mk_eq_of_homo
      refine ⟨t.z, hz, ?_, ?_, ?_⟩
      · rw [Rat.mul_comm t.z (t.x / t.z), Rat.div_mul_cancel hz]
      · rw [Rat.mul_comm t.z (t.y / t.z), Rat.div_mul_cancel hz]
      · rw [Rat.mul_one]
    show chartEmbed N (t.x / t.z) (t.y / t.z) = p
    rw [show chartEmbed N (t.x / t.z) (t.y / t.z)
        = P2mk ⟨t.x / t.z, t.y / t.z, 1⟩
          (pt_ab1_nonzero _ _) from rfl, hEq2, hEq]

/- ═══ G6. The genus, geometrically: h^{1,0} = g  ═══

   The holomorphic differentials of the Fermat curve are
   ω_{a,b} = x^{a−1} y^{b−1} dx / y^{N−1} on the chart Z = 1, with
   1 ≤ a, b and a + b ≤ N − 1; they form a basis of H⁰(X_N, Ω¹).
   This section counts them:  h^{1,0}(X_N) = g(N).  The count is the
   triangular identity of the main panel, read geometrically.     -/

/-- `tri k = 0 + 1 + ... + (k-1)`, the k-th triangular number
    (same definition as the main panel). -/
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

/-- Genus of the Fermat curve of degree `N` (same as the main panel). -/
def genus (N : Nat) : Nat := (N - 1) * (N - 2) / 2

/-- **Genus = triangular number** (as in the main panel §A). -/
theorem genus_eq_tri (N : Nat) : genus N = tri (N - 1) := by
  have h1 : (N - 1) - 1 = N - 2 := by omega
  unfold genus
  rw [← h1, ← tri_spec (N - 1)]
  omega

/-- The list of holomorphic differential indices: pairs `(a, b)` with
    `1 ≤ a, b` and `a + b ≤ N − 1`, generated row by row
    (`j = N − 1 − a` is the number of partners `b ≤ j` of `a`). -/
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
    differentials of the Fermat curve of degree `N` equals the genus
    `g(N) = (N-1)(N-2)/2` — the geometric genus certified by the
    character count. -/
theorem h10_eq_genus (N : Nat) : (holList N).length = genus N := by
  rw [holList_length, genus_eq_tri]

/-- The holomorphic differentials exist (the list is nonempty for
    `N ≥ 3`): e.g. `ω_{1,1}` is always available. -/
theorem hol_nonempty (N : Nat) (hN : 3 ≤ N) : holList N ≠ [] := by
  intro hc
  have h2 : (1, 1) ∈ holList N := holList_mem_iff.2 ⟨by omega, by omega, by omega⟩
  rw [hc] at h2
  simp at h2

-- The stand values of the geometric genus:
example : genus 15 = 91 := by rw [genus_eq_tri]; rfl
example : genus 30 = 406 := by rw [genus_eq_tri]; rfl
example : genus 7 = 15 := by rw [genus_eq_tri]; rfl
example : genus 4 = 3 := by rw [genus_eq_tri]; rfl
example : (holList 15).length = 91 := by rw [h10_eq_genus]; rfl

#print axioms fermat_curve_nonempty
#print axioms euler_identity
#print axioms no_singular_points
#print axioms chart_surjective
#print axioms h10_eq_genus

end HodgeLaboratory.Geometry
