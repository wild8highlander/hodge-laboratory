/-
  ═══════════════════════════════════════════════════════════════════
  HODGE LABORATORY — ARITHMETIC ENGINE PANEL  (the enriched engine)
  Laboratory "The Dynamic Principle" (Isaev Iskhak Khamzatovich)

  Response to supervisory remark 4 ("limited arithmetic engine").

  Part 0 (§C1–C6 of the main panel, duplicated verbatim): the Möbius
  machine — primality, the least prime factor `lpf`, the μ function,
  the finite-sum calculus `sumTo`, and the key lemma
  Σ_{d ∣ k} μ(d) = [k = 1].  The duplication is deliberate: the panels
  are import-free one-file units, and the trust base stays at
  "Lean 4 core, v4.36.0" — one tarball, one hash.

  Part 1 (new, §E1–E3): the classical enrichment of the engine —

    · Euler's totient as the Möbius convolution φ = μ * id (§E1);
    · GAUSS'S IDENTITY  Σ_{d ∣ n} φ(d) = n, proved by the same
      Fubini-and-key-lemma technique as the census master identity
      of the main panel (§E1);
    · the GENERAL MÖBIUS INVERSION theorem: if g = Σ_{d ∣ n} f(d)
      for all n, then f = μ * g (§E2) — the abstract form of which
      the census master identity is an instance;
    · the commutativity link tying φ to the coprimality census of
      the main panel (§E3), and the Mertens function as a defined
      companion.

  Every new statement is a proved theorem, not an assumption; every
  concrete stand value is a `decide`-checked corollary.  Toolchain:
  leanprover/lean4:v4.36.0.  Run:  lake build · standalone: lean HodgeLab/ArithmeticEngine.lean
  ═══════════════════════════════════════════════════════════════════
-/

/-
  ═══════════════════════════════════════════════════════════════════
  READING MAP — how this panel is organized
  ═══════════════════════════════════════════════════════════════════

  PART 0 — the Möbius machine (verbatim from the main panel §C1–C6)

    §C1  Trial division with fuel: `IsPrime`, `lpfF`, the two loop
         lemmas (`div_ge_two`, `le_of_mul_self_le`) and the full
         specification `lpfF_spec` (divides · is ≥ 2 · is minimal).
    §C2  The public least prime factor `lpf := lpfF n n 2`, its spec,
         and primality of the answer (`lpf_isPrime`).
    §C3  The Möbius function with fuel (`muF`/`mu`), the fuel-independence
         lemma `muF_fuel` and the recursion equation `mu_eq`.
    §C4  `lpf` under multiplication: `lpf_eq_of_min`, the μ-recursion at
         p·e (`mu_mul_prime`), coprime cancellation (`dvd_of_coprime`).
    §C5  The finite-sum calculus `sumTo` (a fold over `List.range`):
         zero/succ/add/neg/congr/tail and the reindexing lemma
         `sumTo_mul_div` — "a sum over multiples of p is a sum over
         quotients".
    §C6  THE KEY LEMMA `sum_mu_divisors`: Σ_{d ∣ k} μ(d) = [k = 1] —
         proved locally at the least prime factor (no induction on k,
         no multiplicativity of μ): the A-part (divisors coprime to p)
         reindexes to divisors of k/p, the B-part (multiples of p) is
         its exact negative, the total is 0.
    §C6+ the extension calculus used by Part 1: `sumTo_head_zero`,
         `sumTo_smul(_pre)`, `sumTo_last`, `sumTo_single`,
         `sumTo_fubini(_square)`, and the convolution commutativity
         `sumTo_conv_comm`.

  PART 1 — the enrichment (new in this panel)

    §E1  Euler's totient as the Möbius convolution φ = μ ∗ id
         (`phiSum`), the guard lemma `ite_mul_distr`, the two
         divisibility reductions across a quotient (`dvd_div_iff`,
         `dvd_div_dvd`), and GAUSS'S IDENTITY
         `gauss : Σ_{d ∣ n} φ(d) = n` — proved by the three moves:
         expand, Fubini-transpose, collapse columns by the key lemma.
    §E2  THE GENERAL MÖBIUS INVERSION `moebius_inversion`: if
         g(m) = Σ_{d ∣ m} f(d) for every m, then
         Σ_{d ∣ n} μ(d)·g(n/d) = f(n) for every n ≥ 1 — the abstract
         form of which the census master identity of the main panel is
         an instance.  Four moves: reindex by the complement divisor
         (`sumTo_conv_comm`), expand + Fubini (`sumTo_fubini`) with the
         guard-redundancy lemma `ite_guard_le`, collapse columns by
         `sum_mu_divisors`, and read off the single survivor
         (`sumTo_single`).  `f` lives in `Nat → Int`; the hypothesis
         `0 < n` is the convention that arithmetic functions live on
         the positive integers (at n = 0 the μ-weighted sum degenerates
         since μ(0) = 0).
    §E3  The totient as the coprime census (`phi_eq_coprime`), the
         Mertens function as a defined companion (`mertens`), the
         corollary `coprime_expansion` (the general inversion applied
         to φ), and the stand values as `decide`-corollaries:
         φ(10) = 4, φ(12) = 4, φ(15) = 8, Σ_{d∣12} φ(d) = 12,
         Σ_{d∣30} φ(d) = 30, M(10) = M(15) = −1.

  SUGGESTED READING ORDER: §C1 → §C6 (the machine), then §E1 → §E2 →
  §E3 (the enrichment).  §C5 is the grammar both parts speak.

  WHY THE DUPLICATION (remark 2 of the supervision, answered)
    The panels are import-free one-file units BY DESIGN: the trust
    base stays "Lean 4 core, v4.36.0 — one tarball, one hash", and any
    panel can be compiled alone in one command with no project
    scaffolding.  The cost — Part 0 repeats ~600 lines of the main
    panel — is deliberate and is the price of the contract.  The
    Mathlib-facing surface for downstream users is provided separately
    (MathlibBridge.lean + the lake scaffold), so the isolation never
    becomes an obstacle for Mathlib users.

  THE ONE RECIPE OF PART 1 (worth reading twice)
    Every nontrivial theorem of Part 1 — `gauss`, `moebius_inversion`,
    and in the main panel `census_master` — is proved by the SAME
    three moves:
      ① expand each row into an inner sum (after the convolution-
         commutativity reindexing that puts μ where it is needed);
      ② transpose the divisor triangle (`sumTo_fubini`);
      ③ collapse every column by the key lemma
         Σ_{d ∣ k} μ(d) = [k = 1] and read off the diagonal.
    One technique, three theorems, zero new ideas to trust.

  CROSS-PANEL CONNECTIONS
    · `census_master` (main panel) is `moebius_inversion` specialized
      to f = c, g = c-the-divisor-sum: the general theorem here
      subsumes the master identity's proof pattern.
    · `phi_eq_coprime` ties φ to the coprimality census of the main
      panel (§H: condCount N d = 2·censusSum d).
    · HodgeScope.lean and FermatGeometry.lean consume the census the
      μ-machine feeds; MathlibBridge.lean will restate C1–C6 in
      Mathlib names (`Nat.Prime`, `Nat.minFac`, `ArithmeticFunction`)
      inside the lake scaffold.

  PROOF-STYLE NOTES
    · No `import`, no Mathlib, no `native_decide`, no `sorry`; case
      analysis only on `Decidable` props.
    · `ite` conditions are PINNED with explicit `show` terms
      (`if_neg (show ¬(d ∣ n ∧ e ∣ d) from fun hc => ...)`) so the
      kernel never has to guess which decidable instance is meant —
      the single most reused trick of the panel.
    · μ lives in `Int` (the sign flip is the essence of inversion);
      the transport back to `Nat` happens only where nonnegativity is
      proved.
    · Axiom status on v4.36.0 (printed at the end of this file):
      `gauss`, `moebius_inversion`, `phi_eq_coprime`,
      `coprime_expansion` carry `[propext, Classical.choice,
      Quot.sound]` — the standard trio pulled in by the `rw` motive
      machinery of the toolchain; no `sorryAx`, nothing else.
  ═══════════════════════════════════════════════════════════════════
-/

namespace HodgeLaboratory.Arithmetic

/- ═══ C1. Least prime factor by trial division  ═══

   Lean core has no `Nat.Prime`, so primality is defined here.       -/

/-- Primality. -/
def IsPrime (p : Nat) : Prop := 2 ≤ p ∧ ∀ d, d ∣ p → d = 1 ∨ d = p

/-- Trial division with fuel: the least divisor `d ≥ 2` of `n` found
    by testing `d, d+1, …`; returns `n` itself when no divisor below
    `√n` exists (i.e. when `n` is prime). -/
def lpfF : Nat → Nat → Nat → Nat
  | 0, _, _ => 0
  | f + 1, n, d =>
    if d * d > n then n
    else if d ∣ n then d
    else lpfF f n (d + 1)

/-- A quotient `n / q` of `n` by a proper divisor `q ≥ 2` is again a
    divisor of `n`, of size at least 2. -/
theorem div_ge_two (q n : Nat) (hdvd : q ∣ n) (hlt : q < n) (hq2 : 2 ≤ q) :
    2 ≤ n / q := by
  obtain ⟨k, hk⟩ := hdvd
  have hq0 : 0 < q := by omega
  have hkq : n / q = k := by rw [hk, Nat.mul_div_cancel_left k hq0]
  rw [hkq]
  rcases Nat.lt_or_ge k 2 with h | h
  · rcases Nat.lt_or_ge k 1 with h0 | h1
    · have h0' : k = 0 := by omega
      rw [h0'] at hk
      omega
    · have h1' : k = 1 := by omega
      rw [h1'] at hk
      omega
  · exact h

theorem le_of_mul_self_le {d n : Nat} (h : d * d ≤ n) : d ≤ n := by
  rcases Nat.lt_or_ge d 1 with h0 | h1
  · omega
  · have h1' : d * 1 ≤ d * d := Nat.mul_le_mul_left d h1
    omega

/-- Main specification of the trial-division loop: with enough fuel it
    returns a divisor of `n` that is `≥ 2` and minimal in `[2, result)`. -/
theorem lpfF_spec (f : Nat) : ∀ (n d : Nat), 2 ≤ n → 2 ≤ d → d ≤ n + 1 →
    d + f ≥ n + 2 →
    (∀ q, 2 ≤ q ∧ q < d → ¬(q ∣ n)) →
    lpfF f n d ∣ n ∧ 2 ≤ lpfF f n d ∧ ∀ q, 2 ≤ q ∧ q < lpfF f n d → ¬(q ∣ n) := by
  induction f with
  | zero =>
    intro n d h2n hd hdn hf' hinv
    omega
  | succ f ih =>
    intro n d h2n hd hdn hf' hinv
    rw [lpfF]
    by_cases hsq : d * d > n
    · -- early return: n itself (n is prime)
      rw [if_pos hsq]
      refine ⟨Nat.dvd_refl n, h2n, fun q hq hn_q => ?_⟩
      obtain ⟨hq2, hqlt⟩ := hq
      rcases Nat.lt_or_ge q d with hlt | hge
      · exact hinv q ⟨hq2, hlt⟩ hn_q
      · have hqn : ∃ k, n = q * k := hn_q
        obtain ⟨k, hk⟩ := hqn
        have hk2 : 2 ≤ n / q := div_ge_two q n hn_q hqlt hq2
        have hkn : n / q ∣ n := by
          have hq0 : 0 < q := by omega
          rw [hk, Nat.mul_div_cancel_left k hq0]
          exact ⟨q, Nat.mul_comm q k⟩
        have hkq : k = n / q := by
          rw [hk, Nat.mul_div_cancel_left k (by omega)]
        by_cases hkd : n / q < d
        · exact hinv (n / q) ⟨hk2, hkd⟩ hkn
        · have h1 : d * d ≤ q * d := Nat.mul_le_mul_right d (by omega)
          have h2 : q * d ≤ q * k := Nat.mul_le_mul_left q (by omega)
          omega
    · by_cases hdvd : d ∣ n
      · -- hit: d is the least divisor ≥ 2
        rw [if_neg hsq, if_pos hdvd]
        exact ⟨hdvd, hd, hinv⟩
      · -- continue with d + 1
        rw [if_neg hsq, if_neg hdvd]
        have hdle : d ≤ n := le_of_mul_self_le (by omega)
        refine ih n (d + 1) h2n (by omega) (by omega) (by omega) fun q hq hn_q => ?_
        obtain ⟨hq2, hqlt⟩ := hq
        rcases Nat.lt_or_ge q d with hlt | hge
        · exact hinv q ⟨hq2, hlt⟩ hn_q
        · have hqe : q = d := by omega
          subst hqe
          exact hdvd hn_q

/- ═══ C2. The least prime factor `lpf` and its properties  ═══ -/

/-- `lpf n` — the least prime factor of `n` (for `n ≥ 2`). -/
def lpf (n : Nat) : Nat := lpfF n n 2

theorem lpf_spec (n : Nat) (h2 : 2 ≤ n) :
    lpf n ∣ n ∧ 2 ≤ lpf n ∧ ∀ q, 2 ≤ q ∧ q < lpf n → ¬(q ∣ n) := by
  exact lpfF_spec n n 2 h2 (by omega) (by omega) (by omega) (fun q hq => absurd hq.2 (by omega))

/-- The least divisor `≥ 2` of `n` is prime: any proper divisor of it
    would be a smaller divisor of `n`. -/
theorem lpf_isPrime (n : Nat) (h2 : 2 ≤ n) : IsPrime (lpf n) := by
  obtain ⟨hdvd, hge, hmin⟩ := lpf_spec n h2
  refine ⟨hge, fun d hd_d => ?_⟩
  rcases Nat.lt_or_ge d 2 with h1 | h2'
  · rcases Nat.eq_zero_or_pos d with h0 | hpos
    · subst h0
      obtain ⟨k, hk⟩ := hd_d
      rw [Nat.zero_mul] at hk
      omega
    · exact Or.inl (by omega)
  · have hdn : d ∣ n := Nat.dvd_trans hd_d hdvd
    have h1 : lpf n ≤ d := by
      rcases Nat.lt_or_ge d (lpf n) with hlt | hge'
      · exact (hmin d ⟨h2', hlt⟩ hdn).elim
      · exact hge'
    have h2'' : d ≤ lpf n := Nat.le_of_dvd (by omega) hd_d
    exact Or.inr (by omega)

/- ═══ C3. The Möbius function  ═══

   μ(1) = 1; for n ≥ 2 with p = lpf n:  μ(n) = 0 if p² ∣ n, else
   −μ(n / p).  The fuel makes the recursion structural, so the kernel
   can evaluate μ on concrete numbers directly (no native_decide).  -/

def muF : Nat → Nat → Int
  | 0, _ => 0
  | f + 1, n =>
    if n = 0 then 0
    else if n = 1 then 1
    else if lpf n * lpf n ∣ n then 0
    else -muF f (n / lpf n)

/-- The Möbius function. -/
def mu (n : Nat) : Int := muF n n

theorem mu_zero : mu 0 = 0 := rfl
theorem mu_one : mu 1 = 1 := rfl

theorem muF_succ (f n : Nat) :
    muF (f + 1) n =
      (if n = 0 then 0
       else if n = 1 then 1
       else if lpf n * lpf n ∣ n then 0
       else -muF f (n / lpf n)) := rfl

/-- The value of `muF` does not depend on the amount of fuel, as long
    as the fuel is at least `n`. -/
theorem muF_fuel (f : Nat) : ∀ (n f' : Nat), n ≤ f → n ≤ f' → muF f n = muF f' n := by
  induction f with
  | zero =>
    intro n f' hn hf'
    have h0 : n = 0 := by omega
    subst h0
    cases f' with
    | zero => simp [muF]
    | succ k => simp [muF]
  | succ f ih =>
    intro n f' hn hf'
    by_cases h0 : n = 0
    · subst h0
      cases f' with
      | zero => simp [muF]
      | succ k => simp [muF]
    by_cases h1 : n = 1
    · subst h1
      cases f' with
      | zero => omega
      | succ k => simp [muF]
    have hn2 : 2 ≤ n := by omega
    cases f' with
    | zero => omega
    | succ k =>
      simp only [muF_succ,
        if_neg (by omega : ¬(n = 0)),
        if_neg (by omega : ¬(n = 1))]
      have hlpf2 : 2 ≤ lpf n := (lpf_spec n hn2).2.1
      have hdivlt : n / lpf n < n := Nat.div_lt_self (by omega) (by omega)
      have hdivle1 : n / lpf n ≤ f := by omega
      have hdivle2 : n / lpf n ≤ k := by omega
      rw [ih (n / lpf n) k hdivle1 hdivle2]

/-- The recursion equation of μ. -/
theorem mu_eq (n : Nat) (h2 : 2 ≤ n) :
    mu n = if lpf n * lpf n ∣ n then 0 else -mu (n / lpf n) := by
  rcases n with _ | m
  · omega
  · have hlpf2 : 2 ≤ lpf (m + 1) := (lpf_spec (m + 1) (by omega)).2.1
    have hdivlt : (m + 1) / lpf (m + 1) < m + 1 :=
      Nat.div_lt_self (by omega) (by omega)
    show muF (m + 1) (m + 1)
      = if lpf (m + 1) * lpf (m + 1) ∣ m + 1 then 0
        else -mu ((m + 1) / lpf (m + 1))
    rw [muF_succ, if_neg (by omega : ¬((m + 1 : Nat) = 0)),
      if_neg (by omega : ¬((m + 1 : Nat) = 1))]
    have hX : mu ((m + 1) / lpf (m + 1))
        = muF ((m + 1) / lpf (m + 1)) ((m + 1) / lpf (m + 1)) := rfl
    rw [hX, muF_fuel m ((m + 1) / lpf (m + 1)) ((m + 1) / lpf (m + 1)) (by omega) (by omega)]

/- ═══ C4. `lpf` under multiplication and the μ recursion at `p·e`  ═══ -/

/-- If `p` divides `m`, `2 ≤ p`, and no `q ∈ [2, p)` divides `m`, then
    `lpf m = p`. -/
theorem lpf_eq_of_min (m p : Nat) (h2m : 2 ≤ m) (hp2 : 2 ≤ p) (hdvd : p ∣ m)
    (hmin : ∀ q, 2 ≤ q ∧ q < p → ¬(q ∣ m)) : lpf m = p := by
  obtain ⟨hdvd_lpf, hge, hminlpf⟩ := lpf_spec m h2m
  have h1 : p ≤ lpf m := by
    rcases Nat.lt_or_ge (lpf m) p with hlt | hge'
    · exact absurd hdvd_lpf (hmin (lpf m) ⟨hge, hlt⟩)
    · exact hge'
  have h2 : lpf m ≤ p := by
    rcases Nat.lt_or_ge p (lpf m) with hlt | hge'
    · exact (hminlpf p ⟨hp2, hlt⟩ hdvd).elim
    · exact hge'
  omega

/-- μ(p·e) in terms of μ(e), when nothing in `[2, p)` divides `p·e`.
    This is the shape of the μ-recursion used in the census proof. -/
theorem mu_mul_prime (p e : Nat) (h2p : 2 ≤ p) (h2e : 2 ≤ e)
    (hmin : ∀ q, 2 ≤ q ∧ q < p → ¬(q ∣ p * e)) :
    mu (p * e) = if p ∣ e then 0 else -mu e := by
  have hpe : 2 ≤ p * e := by
    have hle := Nat.le_mul_of_pos_right p (by omega : 0 < e)
    omega
  have hlpf : lpf (p * e) = p :=
    lpf_eq_of_min (p * e) p hpe h2p (Nat.dvd_mul_right p e) hmin
  rw [mu_eq (p * e) hpe, hlpf, Nat.mul_div_cancel_left e (by omega : 0 < p)]
  have hsq : p * p ∣ p * e ↔ p ∣ e := by
    constructor
    · intro h
      obtain ⟨k, hk⟩ := h
      have hpe' : p * e = p * (p * k) := by rw [hk, Nat.mul_assoc]
      exact ⟨k, Nat.mul_left_cancel (by omega) hpe'⟩
    · intro h
      obtain ⟨k, hk⟩ := h
      exact ⟨k, by rw [hk, ← Nat.mul_assoc]⟩
  by_cases hpe2 : p ∣ e
  · rw [if_pos hpe2, if_pos ((hsq).2 hpe2)]
  · have hnsq : ¬(p * p ∣ p * e) := fun h => hpe2 ((hsq).1 h)
    rw [if_neg hpe2, if_neg hnsq]

/-- Coprime cancellation: `d ∣ p * m` and `gcd(p, d) = 1` give `d ∣ m`
    (core `Nat.Coprime` machinery). -/
theorem dvd_of_coprime (d p m : Nat) (hcop : Nat.gcd p d = 1) (h : d ∣ p * m) :
    d ∣ m := by
  have hc : Nat.Coprime d p := by
    show Nat.gcd d p = 1
    rwa [Nat.gcd_comm]
  exact Nat.Coprime.dvd_of_dvd_mul_right hc (by rw [Nat.mul_comm]; exact h)

/- ═══ C5. Finite sums and the Möbius key lemma  ═══ -/

/-- Σ_{d = 0}^{n} f d. -/
def sumTo (f : Nat → Int) (n : Nat) : Int :=
  (List.range (n + 1)).foldl (fun acc d => acc + f d) 0

theorem sumTo_zero (f : Nat → Int) : sumTo f 0 = f 0 := by
  show (0 : Int) + f 0 = f 0
  omega

theorem sumTo_succ (f : Nat → Int) (n : Nat) :
    sumTo f (n + 1) = sumTo f n + f (n + 1) := by
  show (List.foldl (fun acc d => acc + f d) 0 (List.range (n + 1 + 1)))
    = (List.foldl (fun acc d => acc + f d) 0 (List.range (n + 1))) + f (n + 1)
  rw [List.range_succ, List.foldl_append, List.foldl_cons, List.foldl_nil]

theorem sumTo_add (f g : Nat → Int) (n : Nat) :
    sumTo (fun d => f d + g d) n = sumTo f n + sumTo g n := by
  induction n with
  | zero => rw [sumTo_zero, sumTo_zero, sumTo_zero]
  | succ n ih =>
    rw [sumTo_succ, sumTo_succ, sumTo_succ, ih]
    omega

theorem sumTo_neg (f : Nat → Int) (n : Nat) :
    sumTo (fun d => -f d) n = -sumTo f n := by
  induction n with
  | zero => rw [sumTo_zero, sumTo_zero]
  | succ n ih => rw [sumTo_succ, sumTo_succ, ih]; omega

theorem sumTo_congr (f g : Nat → Int) (n : Nat) (h : ∀ d, d ≤ n → f d = g d) :
    sumTo f n = sumTo g n := by
  induction n with
  | zero => rw [sumTo_zero, sumTo_zero]; exact h 0 (by omega)
  | succ n ih =>
    rw [sumTo_succ, sumTo_succ, ih (fun d hd => h d (by omega)), h (n + 1) (by omega)]

theorem sumTo_tail (f : Nat → Int) :
    ∀ k m, k ≥ m → (∀ d, m < d → f d = 0) → sumTo f k = sumTo f m := by
  intro k
  induction k with
  | zero =>
    intro m hge _
    have hm : m = 0 := by omega
    subst hm
    rfl
  | succ k ih =>
    intro m hge h0
    rcases Nat.lt_or_ge m (k + 1) with hlt | heq
    · rw [sumTo_succ, ih m (by omega) h0, h0 (k + 1) (by omega)]
      omega
    · have hm : m = k + 1 := by omega
      subst hm
      rfl

/-- Reindexing a sum over multiples of `p`:
    Σ_{d ≤ k, p ∣ d} G(d/p) = Σ_{e ≤ k/p} G(e). -/
theorem sumTo_mul_div (p : Nat) (G : Nat → Int) (hp : 1 ≤ p) :
    ∀ k, sumTo (fun d => if p ∣ d then G (d / p) else 0) k = sumTo G (k / p) := by
  intro k
  induction k with
  | zero =>
    rw [Nat.zero_div, sumTo_zero, sumTo_zero]
    simp [Nat.zero_div, Nat.dvd_zero]
  | succ k ih =>
    rw [sumTo_succ, ih]
    by_cases hc : p ∣ k + 1
    · have hcp0 : p ∣ k + 1 := hc
      obtain ⟨c, hcp⟩ := hcp0
      have hc1 : 1 ≤ c := by
        rcases Nat.eq_zero_or_pos c with h0 | hp0
        · rw [h0] at hcp
          omega
        · exact hp0
      have hceq : c = c - 1 + 1 := by omega
      have hdiv : (k + 1) / p = c := by
        rw [hcp, Nat.mul_div_cancel_left c (by omega)]
      have hkeq : (p - 1) + p * (c - 1) = k := by
        have hma := Nat.mul_add p (c - 1) 1
        rw [Nat.mul_one, ← hceq] at hma
        omega
      have hkp : k / p = c - 1 := by
        have hdm : k / p = c - 1 ∧ k % p = p - 1 ↔
            p - 1 + p * (c - 1) = k ∧ p - 1 < p :=
          Nat.div_mod_unique (show 0 < p from by omega)
        exact (hdm.2 (And.intro hkeq (by omega))).1
      rw [if_pos hc, hdiv, hceq, hkp, sumTo_succ]
    · rw [if_neg hc, Nat.succ_div, if_neg hc, Nat.add_zero]
      omega

/- ═══ C6. The key lemma: Σ_{d ≤ k, d | k} μ(d) = [k = 1]  ═══

   For k ≥ 2, with p = lpf k and m = k / p, the divisor sum splits by
   p ∣ d into A + B; A reindexes to the divisors of m not divisible
   by p (coprime cancellation), B reindexes to μ(p·e) over e ∣ m, and
   pointwise μ(p·e) = 0 for p ∣ e and = −μ(e) for p ∤ e — so B = −A
   and the total is 0.  No induction needed.                        -/

theorem sum_mu_divisors (k : Nat) :
    sumTo (fun d => if d ∣ k then mu d else 0) k = if k = 1 then 1 else 0 := by
  rcases Nat.lt_or_ge k 2 with hlt | hge
  · rcases Nat.lt_or_ge k 1 with h0 | h1
    · have hk : k = 0 := by omega
      subst hk
      rw [sumTo_zero]
      simp [mu_zero]
    · have hk : k = 1 := by omega
      subst hk
      rw [show (1 : Nat) = 0 + 1 from rfl, sumTo_succ, sumTo_zero]
      simp [mu_one, Nat.zero_dvd]
  · have h2 : 2 ≤ k := hge
    obtain ⟨hdvd_p, hp2, hpmin⟩ := lpf_spec k h2
    have hprime : IsPrime (lpf k) := lpf_isPrime k h2
    have hpk : lpf k * (k / lpf k) = k := Nat.mul_div_cancel' hdvd_p
    have hm1 : 1 ≤ k / lpf k := by
      rcases Nat.eq_zero_or_pos (k / lpf k) with h0 | hp0
      · rw [h0] at hpk
        rw [Nat.mul_zero] at hpk
        omega
      · exact hp0
    have h0k : ¬(0 ∣ k) := fun hc => by
      obtain ⟨j, hj⟩ := hc
      rw [Nat.zero_mul] at hj
      omega
    have hmltk : k / lpf k ≤ k := by
      have h1 := Nat.mul_le_mul_right (k / lpf k) (show 1 ≤ lpf k from by omega)
      rw [Nat.one_mul] at h1
      rw [hpk] at h1
      exact h1
    -- pointwise equivalence of the "p ∤ d" divisor conditions
    have heq : ∀ d, (d ∣ k ∧ ¬(lpf k ∣ d)) ↔ (d ∣ k / lpf k ∧ ¬(lpf k ∣ d)) := by
      intro d
      constructor
      · intro h
        obtain ⟨hd1, hd2⟩ := h
        have hcop : Nat.gcd (lpf k) d = 1 := by
          have h1 := Nat.gcd_dvd_left (lpf k) d
          have h2' := Nat.gcd_dvd_right (lpf k) d
          rcases hprime.2 (Nat.gcd (lpf k) d) h1 with he1 | he2
          · exact he1
          · rw [he2] at h2'
            exact absurd h2' hd2
        exact ⟨dvd_of_coprime d (lpf k) (k / lpf k) hcop (by rw [hpk]; exact hd1), hd2⟩
      · intro h
        obtain ⟨hd1, hd2⟩ := h
        exact ⟨Nat.dvd_trans hd1 (⟨lpf k, by rw [Nat.mul_comm]; exact hpk.symm⟩), hd2⟩
    -- split S(k) by p ∣ d
    have hsplit : sumTo (fun d => if d ∣ k then mu d else 0) k
        = sumTo (fun d => if d ∣ k ∧ ¬(lpf k ∣ d) then mu d else 0) k
          + sumTo (fun d => if d ∣ k ∧ lpf k ∣ d then mu d else 0) k := by
      rw [← sumTo_add]
      exact sumTo_congr _ _ k (fun d _ => by
        by_cases hA : d ∣ k <;> by_cases hB : lpf k ∣ d <;> simp [hA, hB])
    -- A: divisors of k not divisible by p  =  divisors of m not divisible by p
    have hA : sumTo (fun d => if d ∣ k ∧ ¬(lpf k ∣ d) then mu d else 0) k
        = sumTo (fun d => if d ∣ k / lpf k ∧ ¬(lpf k ∣ d) then mu d else 0)
            (k / lpf k) := by
      have hcongr : sumTo (fun d => if d ∣ k ∧ ¬(lpf k ∣ d) then mu d else 0) k
          = sumTo (fun d => if d ∣ k / lpf k ∧ ¬(lpf k ∣ d) then mu d else 0) k := by
        apply sumTo_congr
        intro d hd
        have he := heq d
        by_cases h1 : d ∣ k ∧ ¬(lpf k ∣ d)
        · obtain ⟨ha, hb⟩ := he.1 h1
          simp [h1, ha, hb]
        · by_cases ha : d ∣ k / lpf k
          · by_cases hb : lpf k ∣ d
            · simp [hb]
            · exact absurd (he.2 ⟨ha, hb⟩) h1
          · have hnk : ¬(d ∣ k ∧ ¬(lpf k ∣ d)) := fun hc => ha (he.1 hc).1
            simp [hnk, ha]
      have hzero : ∀ d, k / lpf k < d →
          (if d ∣ k / lpf k ∧ ¬(lpf k ∣ d) then mu d else 0) = 0 := by
        intro d hd
        by_cases hdc : d ∣ k / lpf k
        · exact absurd (Nat.le_of_dvd (by omega) hdc) (by omega)
        · simp [hdc]
      rw [hcongr, sumTo_tail _ k (k / lpf k) (by omega) hzero]
    -- B: divisors of k divisible by p  =  μ(p·e) over divisors e of m
    have hB : sumTo (fun d => if d ∣ k ∧ lpf k ∣ d then mu d else 0) k
        = sumTo (fun d => if d ∣ k / lpf k then mu (lpf k * d) else 0)
            (k / lpf k) := by
      have hcongr : sumTo (fun d => if d ∣ k ∧ lpf k ∣ d then mu d else 0) k
          = sumTo (fun d => if lpf k ∣ d then
                (if lpf k * (d / lpf k) ∣ k then mu (lpf k * (d / lpf k)) else 0)
              else 0) k := by
        apply sumTo_congr
        intro d hd
        by_cases hb : lpf k ∣ d
        · have hdpe : lpf k * (d / lpf k) = d := Nat.mul_div_cancel' hb
          rw [hdpe]
          by_cases hdk : d ∣ k
          · simp [hb, hdk]
          · simp [hb, hdk]
        · simp [hb]
      rw [hcongr, sumTo_mul_div (lpf k)
        (fun e => if lpf k * e ∣ k then mu (lpf k * e) else 0) (by omega)]
      apply sumTo_congr
      intro e hd
      have hpem : (lpf k * e ∣ k ↔ e ∣ k / lpf k) := by
        constructor
        · intro h
          obtain ⟨j, hj⟩ := h
          have hpm : lpf k * (k / lpf k) = lpf k * (e * j) := by
            rw [hpk]
            exact hj.trans (Nat.mul_assoc (lpf k) e j)
          exact ⟨j, Nat.mul_left_cancel (by omega) hpm⟩
        · intro h
          obtain ⟨j, hj⟩ := h
          have h1 : lpf k * (k / lpf k) = lpf k * (e * j) :=
            congrArg (fun x => lpf k * x) hj
          have h2 : lpf k * (e * j) = lpf k * e * j :=
            (Nat.mul_assoc (lpf k) e j).symm
          exact ⟨j, hpk.symm.trans (h1.trans h2)⟩
      by_cases he : e ∣ k / lpf k
      · rw [if_pos he, if_pos (hpem.2 he)]
      · rw [if_neg he, if_neg (fun hc => he (hpem.1 hc))]
    -- B(m) = −A(m), pointwise
    have hBneg : sumTo (fun d => if d ∣ k / lpf k then mu (lpf k * d) else 0)
            (k / lpf k)
        = -sumTo (fun d => if d ∣ k / lpf k ∧ ¬(lpf k ∣ d) then mu d else 0)
            (k / lpf k) := by
      rw [← sumTo_neg]
      have hpt : ∀ d, d ≤ k / lpf k →
          (if d ∣ k / lpf k then mu (lpf k * d) else 0)
            = -(if d ∣ k / lpf k ∧ ¬(lpf k ∣ d) then mu d else 0) := by
        intro d hd
        by_cases he : d ∣ k / lpf k
        · have hd1 : 1 ≤ d := by
            rcases Nat.eq_zero_or_pos d with h0 | hp0
            · subst h0
              rw [Nat.zero_dvd] at he
              omega
            · exact hp0
          by_cases hd1 : d = 1
          · subst hd1
            -- d = 1: μ(p·1) = μ(p) = −μ(1)
            have hlpfp : lpf (lpf k) = lpf k := by
              obtain ⟨hdv, hge, _⟩ := lpf_spec (lpf k) (by omega)
              have h1 : lpf k ≤ lpf (lpf k) := by
                rcases Nat.lt_or_ge (lpf (lpf k)) (lpf k) with hlt | hge'
                · rcases hprime.2 (lpf (lpf k)) hdv with he1 | he2
                  · omega
                  · omega
                · exact hge'
              have h2' : lpf (lpf k) ≤ lpf k := Nat.le_of_dvd (by omega) hdv
              omega
            have hnpp : ¬(lpf k * lpf k ∣ lpf k) := by
              intro hc
              obtain ⟨j, hj⟩ := hc
              have h1 : lpf k * 1 = lpf k * (lpf k * j) := by
                rw [Nat.mul_one, ← Nat.mul_assoc]
                exact hj
              have h2' : 1 = lpf k * j := Nat.mul_left_cancel (by omega) h1
              rcases Nat.eq_zero_or_pos j with h0 | hp0
              · rw [h0] at h2'
                omega
              · have hle := Nat.mul_le_mul_left (lpf k) (show 1 ≤ j from by omega)
                rw [Nat.mul_one] at hle
                omega
            have hmu : mu (lpf k * 1) = -mu 1 := by
              rw [Nat.mul_one, mu_eq (lpf k) (by omega), hlpfp, if_neg hnpp,
                Nat.div_self (by omega), mu_one]
            have hone : 1 ∣ k / lpf k :=
              ⟨k / lpf k, (Nat.one_mul _).symm⟩
            rw [if_pos hone, hmu]
            simp [mu_one, Nat.dvd_one]
            omega
          · -- d ≥ 2: μ(p·d) = if p ∣ d then 0 else −μ(d)
            have hd2 : 2 ≤ d := by omega
            have hmin : ∀ q, 2 ≤ q ∧ q < lpf k → q ∣ lpf k * d → False := by
              intro q hq hqdiv
              exact hpmin q ⟨hq.1, hq.2⟩
                (Nat.dvd_trans hqdiv
                  (Nat.dvd_trans (Nat.mul_dvd_mul_left (lpf k) he)
                    (by rw [hpk]; exact Nat.dvd_refl k)))
            rw [if_pos he, mu_mul_prime (lpf k) d (by omega) hd2 hmin]
            by_cases hb : lpf k ∣ d
            · rw [if_pos hb]
              simp [hb]
            · rw [if_neg hb]
              simp [he, hb]
        · simp [he]
      exact sumTo_congr _ _ (k / lpf k) hpt
    -- assemble
    have hkey : sumTo (fun d => if d ∣ k then mu d else 0) k = 0 := by
      rw [hsplit, hA, hB, hBneg]
      omega
    rw [hkey]
    simp [hge]
    omega

theorem sumTo_head_zero (f : Nat → Int) (n : Nat) (h : ∀ d, d ≤ n → f d = 0) :
    sumTo f n = 0 := by
  induction n with
  | zero => rw [sumTo_zero]; exact h 0 (by omega)
  | succ k ih =>
    rw [sumTo_succ, ih (fun d hd => h d (by omega)), h (k + 1) (by omega)]
    omega

theorem sumTo_smul (f : Nat → Int) (s : Int) (n : Nat) :
    sumTo (fun d => f d * s) n = sumTo f n * s := by
  induction n with
  | zero => rw [sumTo_zero, sumTo_zero]
  | succ k ih =>
    rw [sumTo_succ, sumTo_succ, ih, Int.add_mul]

/-- The pre-multiplication twin of `sumTo_smul`. -/
theorem sumTo_smul_pre (f : Nat → Int) (s : Int) (n : Nat) :
    s * sumTo f n = sumTo (fun k => s * f k) n := by
  rw [Int.mul_comm s (sumTo f n), ← sumTo_smul]
  exact sumTo_congr (fun k => f k * s) (fun k => s * f k) n
    (fun k _ => Int.mul_comm (f k) s)

/-- Fubini for the divisor triangle: summing over rows `d ≤ N` with
    inner sums `e ≤ d` equals summing over columns `e ≤ N` with inner
    sums `e ≤ d ≤ N`. -/
theorem sumTo_fubini (F : Nat → Nat → Int) (N : Nat) :
    sumTo (fun d => sumTo (F d) d) N
      = sumTo (fun e => sumTo (fun d => if e ≤ d then F d e else 0) N) N := by
  induction N with
  | zero => simp [sumTo_zero, Nat.zero_le]
  | succ N ih =>
    have hT : ∀ e, e ≤ N →
        (sumTo (fun d => if e ≤ d then F d e else 0) (N + 1))
          = sumTo (fun d => if e ≤ d then F d e else 0) N + F (N + 1) e := by
      intro e he
      rw [sumTo_succ, if_pos (by omega)]
    have hTlast : sumTo (fun d => if N + 1 ≤ d then F d (N + 1) else 0) (N + 1)
        = F (N + 1) (N + 1) := by
      rw [sumTo_succ, sumTo_head_zero _ N (fun d hd => by
        rw [if_neg (show ¬(N + 1 ≤ d) from by omega)])]
      rw [if_pos (Nat.le_refl (N + 1))]
      omega
    have hsplitR : sumTo
        (fun e => sumTo (fun d => if e ≤ d then F d e else 0) (N + 1)) N
      = sumTo (fun e => sumTo (fun d => if e ≤ d then F d e else 0) N) N
        + sumTo (F (N + 1)) N := by
      rw [← sumTo_add, sumTo_congr
          (fun e => sumTo (fun d => if e ≤ d then F d e else 0) (N + 1))
          (fun e => sumTo (fun d => if e ≤ d then F d e else 0) N + F (N + 1) e) N
          (fun e he => hT e (by omega))]
    rw [sumTo_succ, sumTo_succ, sumTo_succ, ih, hsplitR, hTlast]
    omega


/-- Sum with only one surviving term: if `f` vanishes strictly below
    `n`, the finite sum is the last term itself. -/
theorem sumTo_last (f : Nat → Int) (n : Nat) (h : ∀ d, d < n → f d = 0) :
    sumTo f n = f n := by
  rcases n with _ | m
  · rw [sumTo_zero]
  · rw [sumTo_succ, sumTo_head_zero _ m (fun d hd => h d (by omega))]
    omega

/-- A finite sum in which one designated term survives is that term —
    the one-point pigeonhole of the `sumTo` calculus. -/
theorem sumTo_single (f : Nat → Int) : ∀ n k, k ≤ n →
    (∀ d, d ≤ n → d ≠ k → f d = 0) → sumTo f n = f k := by
  intro n
  induction n with
  | zero =>
    intro k hk h
    have hk0 : k = 0 := by omega
    subst hk0
    rw [sumTo_zero]
  | succ n ih =>
    intro k hk h
    rcases Nat.lt_or_ge k (n + 1) with hlt | heq
    · rw [sumTo_succ, ih k (by omega) (fun d hd => h d (by omega)),
        h (n + 1) (by omega) (by omega)]
      omega
    · have hk0 : k = n + 1 := by omega
      subst hk0
      rw [sumTo_succ, sumTo_head_zero f n (fun d hd => h d (by omega) (by omega))]
      omega

/-- Square Fubini: Σ_{a ≤ N} Σ_{b ≤ N} F a b = Σ_{b ≤ N} Σ_{a ≤ N} F a b. -/
theorem sumTo_fubini_square (F : Nat → Nat → Int) (N : Nat) :
    sumTo (fun a => sumTo (F a) N) N
      = sumTo (fun b => sumTo (fun a => F a b) N) N := by
  induction N with
  | zero =>
    rw [sumTo_zero (fun a => sumTo (F a) 0), sumTo_zero (fun b => sumTo (fun a => F a b) 0)]
    rfl
  | succ N ih =>
    have hrow : ∀ a, sumTo (F a) (N + 1) = sumTo (F a) N + F a (N + 1) :=
      fun a => sumTo_succ (F a) N
    have hcol : ∀ b, sumTo (fun a => F a b) (N + 1)
        = sumTo (fun a => F a b) N + F (N + 1) b := fun b => sumTo_succ _ N
    have h1 : sumTo (fun a => sumTo (F a) N) (N + 1)
        = sumTo (fun a => sumTo (F a) N) N + sumTo (fun b => F (N + 1) b) N := by
      rw [sumTo_succ]
    have h2 : sumTo (fun a => F a (N + 1)) (N + 1)
        = sumTo (fun a => F a (N + 1)) N + F (N + 1) (N + 1) := by
      rw [sumTo_succ]
    have h3 : sumTo (fun b => sumTo (fun a => F a b) N) (N + 1)
        = sumTo (fun b => sumTo (fun a => F a b) N) N + sumTo (fun a => F a (N + 1)) N := by
      rw [sumTo_succ]
    have h4 : sumTo (fun b => F (N + 1) b) (N + 1)
        = sumTo (fun b => F (N + 1) b) N + F (N + 1) (N + 1) := by
      rw [sumTo_succ]
    have hL : sumTo (fun a => sumTo (F a) (N + 1)) (N + 1)
        = sumTo (fun a => sumTo (F a) N) N + sumTo (fun a => F a (N + 1)) N
          + (sumTo (fun b => F (N + 1) b) N + F (N + 1) (N + 1)) := by
      rw [sumTo_congr (fun a => sumTo (F a) (N + 1))
          (fun a => sumTo (F a) N + F a (N + 1)) (N + 1) (fun a _ => hrow a),
        sumTo_add, h1, h2]
      omega
    have hR : sumTo (fun b => sumTo (fun a => F a b) (N + 1)) (N + 1)
        = sumTo (fun b => sumTo (fun a => F a b) N) N + sumTo (fun b => F (N + 1) b) N
          + (sumTo (fun a => F a (N + 1)) N + F (N + 1) (N + 1)) := by
      rw [sumTo_congr (fun b => sumTo (fun a => F a b) (N + 1))
          (fun b => sumTo (fun a => F a b) N + F (N + 1) b) (N + 1) (fun b _ => hcol b),
        sumTo_add, h3, h4]
      omega
    rw [hL, hR, ih]
    omega

/-- Commutativity of the divisor convolution: Σ_{e ∣ n} φ(e)·ψ(n/e)
    = Σ_{f ∣ n} φ(n/f)·ψ(f) — both sides are Σ_{e·f = n} φ(e)·ψ(f)
    over the factorisations of `n`. -/
theorem sumTo_conv_comm (φ ψ : Nat → Int) (n : Nat) :
    sumTo (fun e => if e ∣ n then φ e * ψ (n / e) else 0) n
      = sumTo (fun f => if f ∣ n then φ (n / f) * ψ f else 0) n := by
  have hL : sumTo (fun e => if e ∣ n then φ e * ψ (n / e) else 0) n
      = sumTo (fun e => sumTo (fun f => if e * f = n then φ e * ψ f else 0) n) n := by
    apply sumTo_congr
    intro e he
    by_cases hd : e ∣ n
    · have hs1 : ∀ f, f = n / e → e * f = n := by
        intro f h1
        rw [h1, Nat.mul_div_cancel' hd]
      have hs2 : ∀ f, f ≤ n → e * f = n → f = n / e := by
        intro f hf hfe
        rcases Nat.eq_zero_or_pos e with h0 | h0
        · rw [h0, Nat.zero_mul] at hfe
          have hz : n / e = 0 := by rw [h0, Nat.div_zero]
          omega
        · exact Nat.mul_right_cancel h0 (by
            rw [Nat.mul_comm f e, Nat.mul_comm (n / e) e, Nat.mul_div_cancel' hd, ← hfe])
      have hpoint : ∀ f, f ≤ n →
          (if e * f = n then φ e * ψ f else 0) = (if f = n / e then φ e * ψ f else 0) := by
        intro f hf
        by_cases hfe : e * f = n
        · rw [if_pos hfe, if_pos (hs2 f hf hfe)]
        · rw [if_neg hfe, if_neg (fun hc2 => hfe (hs1 f hc2))]
      rw [if_pos hd, sumTo_congr _ _ n hpoint,
        sumTo_single _ n (n / e) (Nat.div_le_self n e) (fun f _ hfne => by rw [if_neg hfne])]
      rw [if_pos rfl]
    · rw [if_neg hd]
      rw [sumTo_head_zero _ n
        (fun f _ => if_neg (fun hc2 : e * f = n => hd ⟨f, hc2.symm⟩))]
  rw [hL, sumTo_fubini_square]
  have hR : sumTo (fun f => sumTo (fun e => if e * f = n then φ e * ψ f else 0) n) n
      = sumTo (fun f => if f ∣ n then φ (n / f) * ψ f else 0) n := by
    apply sumTo_congr
    intro f hf
    by_cases hd : f ∣ n
    · have hs1 : ∀ e, e = n / f → e * f = n := by
        intro e h1
        rw [h1, Nat.mul_comm (n / f) f, Nat.mul_div_cancel' hd]
      have hs2 : ∀ e, e ≤ n → e * f = n → e = n / f := by
        intro e he hfe
        rcases Nat.eq_zero_or_pos f with h0 | h0
        · rw [h0, Nat.mul_zero] at hfe
          have hz : n / f = 0 := by rw [h0, Nat.div_zero]
          omega
        · exact Nat.mul_right_cancel h0 (by
            rw [Nat.mul_comm (n / f) f, Nat.mul_div_cancel' hd, ← hfe])
      have hpoint : ∀ e, e ≤ n →
          (if e * f = n then φ e * ψ f else 0) = (if e = n / f then φ e * ψ f else 0) := by
        intro e he
        by_cases hfe : e * f = n
        · rw [if_pos hfe, if_pos (hs2 e he hfe)]
        · rw [if_neg hfe, if_neg (fun hc2 => hfe (hs1 e hc2))]
      rw [if_pos hd, sumTo_congr _ _ n hpoint,
        sumTo_single _ n (n / f) (Nat.div_le_self n f) (fun e _ hfne => by rw [if_neg hfne])]
      rw [if_pos rfl]
    · rw [if_neg hd]
      rw [sumTo_head_zero _ n
        (fun e _ => if_neg (fun hc2 : e * f = n => hd ⟨e, hc2.symm.trans (Nat.mul_comm e f)⟩))]
  rw [hR]


-- PANEL VERSION 9
/- ═══ E1. Euler's totient via the Möbius convolution  ═══

   φ(n) = Σ_{e ∣ n} μ(n/e)·e = (μ * id)(n) — the classical convolution
   definition, built on the panel's own Möbius machine.  Its master
   property is Gauss's identity Σ_{d ∣ n} φ(d) = n, proved below by
   the same Fubini-and-key-lemma technique as the census master
   identity of the main panel.                                     -/

/-- Euler's totient function, as the Möbius convolution `μ * id`. -/
def phiSum (n : Nat) : Int :=
  sumTo (fun e => if e ∣ n then mu (n / e) * (e : Int) else 0) n

/-- Pointwise distribution of a scalar multiplication over a guarded
    summand — the workhorse of the per-point congruences below. -/
theorem ite_mul_distr (X s : Int) (c : Prop) [inst : Decidable c] :
    (if c then X * s else 0) = (if c then X else 0) * s := by
  by_cases hc : c
  · exact (if_pos hc).trans (congrArg (fun w : Int => w * s) (if_pos hc)).symm
  · exact (if_neg hc).trans
      ((Int.zero_mul s).symm.trans (congrArg (fun w : Int => w * s) (if_neg hc)).symm)

/-- Divisibility reduction across a quotient by a common factor:
    for `e ∣ n`, `e ∣ d` one may divide both divisibility targets by
    the factor `e`. -/
theorem dvd_div_iff (e n d : Nat) (he0 : 0 < e) (he : e ∣ n) (hed : e ∣ d) :
    d ∣ n ↔ d / e ∣ n / e := by
  obtain ⟨k, vk⟩ := hed
  obtain ⟨m, vm⟩ := he
  have vk1 : d / e = k := by rw [vk, Nat.mul_div_cancel_left k he0]
  have vm1 : n / e = m := by rw [vm, Nat.mul_div_cancel_left m he0]
  rw [vk1, vm1]
  constructor
  · rintro ⟨j, vj⟩
    have v1 : e * m = e * (k * j) := by rw [← vm, vj, vk, Nat.mul_assoc]
    have v2 : m = k * j := Nat.mul_left_cancel he0 v1
    exact ⟨j, v2⟩
  · rintro ⟨j, vj⟩
    have v1 : n = d * j := by rw [vm, vj, vk, ← Nat.mul_assoc]
    exact ⟨j, v1⟩

/-- Divisibility reduction in the other bracketing: for `e ∣ n` the
    pair of conditions `d ∣ n` and `e ∣ n/d` is equivalent to
    `d ∣ n/e`. -/
theorem dvd_div_dvd (e n d : Nat) (he0 : 0 < e) (wn1 : 0 < n) (he : e ∣ n) :
    (d ∣ n ∧ e ∣ n / d) ↔ d ∣ n / e := by
  have vm : e * (n / e) = n := Nat.mul_div_cancel' he
  constructor
  · rintro ⟨wdn, vcd⟩
    obtain ⟨t, vt⟩ := vcd
    have v1 : d * (n / d) = n := Nat.mul_div_cancel' wdn
    have v2 : e * (n / e) = e * (d * t) := by
      rw [vm, ← v1, vt, ← Nat.mul_assoc d e t, Nat.mul_comm d e]
      rw [← Nat.mul_assoc e d t]
    have v3 : n / e = d * t := Nat.mul_left_cancel he0 v2
    exact ⟨t, v3⟩
  · rintro ⟨t, vt⟩
    have v1 : n = d * (e * t) := by
      rw [← vm, vt, ← Nat.mul_assoc e d t, Nat.mul_comm e d]
      rw [← Nat.mul_assoc d e t]
    have vdvd : d ∣ n := ⟨e * t, v1⟩
    have vd1 : 0 < d := by
      rcases Nat.eq_zero_or_pos d with hz | hp
      · rw [hz, Nat.zero_dvd] at vdvd
        omega
      · exact hp
    refine ⟨vdvd, ?_⟩
    rw [v1, Nat.mul_div_cancel_left (e * t) vd1]
    exact ⟨t, rfl⟩

/-- **Gauss's identity**: `Σ_{d ∣ n} φ(d) = n` — the totient is the
    Möbius inverse of the identity function.  The proof runs the same
    three moves as the census master identity: expand, Fubini the
    divisor triangle, and collapse the inner column by the key lemma
    `Σ_{d ∣ k} μ(d) = [k = 1]`.                                     -/
theorem gauss (n : Nat) : sumTo (fun d => if d ∣ n then phiSum d else 0) n = n := by
  rcases Nat.lt_or_ge n 1 with w0 | wn1
  · -- n = 0: only the d = 0 term survives, and φ(0) = 0
    have wn : n = 0 := by omega
    subst wn
    rw [sumTo_zero]
    show phiSum 0 = 0
    rw [phiSum, sumTo_zero]
    show (if 0 ∣ 0 then mu (0 / 0) * ((0 : Nat) : Int) else 0) = 0
    rw [if_pos (Nat.dvd_zero 0), Nat.zero_div, mu_zero, Int.zero_mul]
  · -- Step 1: expand φ inside and rewrite as a double sum
    have wstep : sumTo (fun d => if d ∣ n then phiSum d else 0) n
        = sumTo (fun d => sumTo (fun e =>
            if d ∣ n ∧ e ∣ d then mu (d / e) * (e : Int) else 0) d) n := by
      apply sumTo_congr
      intro d wd
      by_cases wdn : d ∣ n
      · rw [if_pos wdn, phiSum]
        apply sumTo_congr
        intro e _
        by_cases wed : e ∣ d
        · have wpair : d ∣ n ∧ e ∣ d := ⟨wdn, wed⟩
          rw [if_pos wed, if_pos wpair]
        · rw [if_neg wed]
          exact (if_neg (show ¬(d ∣ n ∧ e ∣ d) from fun vcd => wed vcd.2)).symm
      · rw [if_neg wdn]
        exact (sumTo_head_zero
          (fun e => if d ∣ n ∧ e ∣ d then mu (d / e) * (e : Int) else 0) d
          (fun e _ => if_neg (show ¬(d ∣ n ∧ e ∣ d) from fun vcd => wdn vcd.1))).symm
    rw [wstep, sumTo_fubini]
    -- Step 2: the `e ≤ d` guard is redundant on the support of the sum
    have wcong : ∀ e, sumTo (fun d => if e ≤ d then
        (if d ∣ n ∧ e ∣ d then mu (d / e) * (e : Int) else 0) else 0) n
      = sumTo (fun d => if d ∣ n ∧ e ∣ d then mu (d / e) * (e : Int) else 0) n := by
      intro e
      apply sumTo_congr
      intro d _
      by_cases wd1 : 0 < d
      · by_cases wcA : d ∣ n ∧ e ∣ d
        · obtain ⟨wdn, wed⟩ := wcA
          exact (congrArg (fun w : Int => if e ≤ d then w else 0)
              (if_pos ⟨wdn, wed⟩)).trans
            ((if_pos (Nat.le_of_dvd wd1 wed)).trans (if_pos ⟨wdn, wed⟩).symm)
        · by_cases wle : e ≤ d
          · exact (congrArg (fun w : Int => if e ≤ d then w else 0)
              (if_neg wcA)).trans ((if_pos wle).trans (if_neg wcA).symm)
          · exact (congrArg (fun w : Int => if e ≤ d then w else 0)
              (if_neg wcA)).trans ((if_neg wle).trans (if_neg wcA).symm)
      · have wd0 : d = 0 := by omega
        subst wd0
        have wcA : ¬(0 ∣ n ∧ e ∣ 0) := fun vcd => by
          have wz := vcd.1
          rw [Nat.zero_dvd] at wz
          omega
        by_cases wle : e ≤ 0
        · exact (congrArg (fun w : Int => if e ≤ 0 then w else 0)
            (if_neg wcA)).trans ((if_pos wle).trans (if_neg wcA).symm)
        · exact (congrArg (fun w : Int => if e ≤ 0 then w else 0)
            (if_neg wcA)).trans ((if_neg wle).trans (if_neg wcA).symm)
    -- Step 3: evaluate the inner column for each e
    have wS0 : ∀ e, sumTo (fun d => if d ∣ n ∧ e ∣ d then mu (d / e) else 0) n
      = if e ∣ n then if n / e = 1 then (1 : Int) else 0 else 0 := by
      intro e
      by_cases we0 : e = 0
      · subst we0
        rw [if_neg (show ¬(0 ∣ n) from by rw [Nat.zero_dvd]; omega)]
        apply sumTo_head_zero
        intro d _
        rw [Nat.div_zero, mu_zero]
        split <;> rfl
      · have we1 : 1 ≤ e := by omega
        by_cases wen : e ∣ n
        case neg =>
          rw [if_neg wen]
          apply sumTo_head_zero
          intro d _
          exact if_neg (show ¬(d ∣ n ∧ e ∣ d) from fun vcd => wen
            (Nat.dvd_trans vcd.2 vcd.1))
        case pos =>
          rw [if_pos wen]
          have wcong2 : ∀ d, d ≤ n →
              (if d ∣ n ∧ e ∣ d then mu (d / e) else 0)
                = (if e ∣ d then (if d / e ∣ n / e then mu (d / e) else 0) else 0) := by
            intro d _
            by_cases wdn : d ∣ n
            · by_cases wed : e ∣ d
              · have wpair : d ∣ n ∧ e ∣ d := ⟨wdn, wed⟩
                rw [if_pos wpair, if_pos wed]
                exact (if_pos ((dvd_div_iff e n d we1 wen wed).mp wdn)).symm
              · rw [if_neg (show ¬(d ∣ n ∧ e ∣ d) from fun vcd => wed vcd.2),
                  if_neg wed]
            · rw [if_neg (show ¬(d ∣ n ∧ e ∣ d) from fun vcd => wdn vcd.1)]
              by_cases wed : e ∣ d
              · rw [if_pos wed,
                  if_neg (show ¬(d / e ∣ n / e) from fun vcd => wdn
                    ((dvd_div_iff e n d we1 wen wed).mpr vcd))]
              · rw [if_neg wed]
          rw [sumTo_congr (fun d => if d ∣ n ∧ e ∣ d then mu (d / e) else 0)
            (fun d => if e ∣ d then (if d / e ∣ n / e then mu (d / e) else 0) else 0) n wcong2,
            sumTo_mul_div e (fun k => if k ∣ n / e then mu k else 0) we1 n]
          exact sum_mu_divisors (n / e)
    have wS : ∀ e, sumTo (fun d => if d ∣ n ∧ e ∣ d then mu (d / e) * (e : Int) else 0) n
      = (if e ∣ n then if n / e = 1 then (1 : Int) else 0 else 0) * (e : Int) := by
      intro e
      rw [sumTo_congr (fun d => if d ∣ n ∧ e ∣ d then mu (d / e) * (e : Int) else 0)
          (fun d => (if d ∣ n ∧ e ∣ d then mu (d / e) else 0) * (e : Int)) n
          (fun d _ => by
            by_cases wc : d ∣ n ∧ e ∣ d
            · exact ite_mul_distr (mu (d / e)) (e : Int) (d ∣ n ∧ e ∣ d)
            · rw [if_neg wc]
              rw [if_neg wc]
              rw [Int.zero_mul]),
        sumTo_smul (fun d => if d ∣ n ∧ e ∣ d then mu (d / e) else 0) (e : Int) n,
        wS0 e]
    -- Step 4: assemble — the only surviving term is e = n
    have wfinal : ∀ e, sumTo (fun d => if e ≤ d then
        (if d ∣ n ∧ e ∣ d then mu (d / e) * (e : Int) else 0) else 0) n
      = if e = n then (n : Int) else 0 := by
      intro e
      rw [wcong e, wS e]
      by_cases wen : e ∣ n
      · rw [if_pos wen]
        by_cases w1 : n / e = 1
        · rw [if_pos w1, Int.one_mul]
          have weq : e = n := by
            have v2 : e * (n / e) = n := Nat.mul_div_cancel' wen
            rw [w1] at v2
            rw [Nat.mul_one] at v2
            exact v2
          rw [weq, if_pos rfl]
        · rw [if_neg w1, Int.zero_mul]
          exact (if_neg (show ¬(e = n) from fun vcd => by
            rw [vcd] at w1
            exact w1 (Nat.div_self wn1))).symm
      · rw [if_neg wen, Int.zero_mul]
        exact (if_neg (show ¬(e = n) from fun vcd => wen (by
          rw [vcd]; exact Nat.dvd_refl n))).symm
    rw [sumTo_congr (fun e => sumTo (fun d => if e ≤ d then (if d ∣ n ∧ e ∣ d then mu (d / e) * (e : Int) else 0) else 0) n) (fun e => if e = n then (n : Int) else 0) n (fun e _ => wfinal e)]
    rw [sumTo_single _ n n (Nat.le_refl n) (fun d _ wd => by rw [if_neg wd])]
    rw [if_pos rfl]

/- ═══ E2. General Möbius inversion on the natural numbers  ═══

   The census master identity of the main panel (Σ_{d ∣ N} h(d) = c(N),
   where h = μ * c) is one instance of the general inversion theorem:
   if g(n) = Σ_{d ∣ n} f(d) for every n, then conversely
   f(n) = Σ_{d ∣ n} μ(d)·g(n/d).  This panel proves the general
   statement, by the same three moves as Gauss's identity — expand
   (after the convolution-commutativity reindexing), transpose the
   divisor triangle by Fubini, and collapse each column by the key
   lemma Σ_{d ∣ k} μ(d) = [k = 1].                                 -/

/-- Pointwise redundancy of the triangle guard: when the conjunction
    `c` already forces `e ∣ d` (hence, with `0 < d`, also `e ≤ d`),
    the `e ≤ d` guard introduced by the Fubini transposition changes
    nothing at the level of a single summand.                       -/
theorem ite_guard_le (e d : Nat) (X : Int) (c : Prop) [inst : Decidable c]
    (h1 : c → e ∣ d) (h2 : c → 0 < d) :
    (if e ≤ d then (if c then X else 0) else 0) = (if c then X else 0) := by
  by_cases hc : c
  · rw [if_pos (Nat.le_of_dvd (h2 hc) (h1 hc)), if_pos hc]
  · rw [if_neg hc]
    by_cases hle : e ≤ d
    · rw [if_pos hle]
    · rw [if_neg hle]

/-- **General Möbius inversion.**  If `g` is the divisor sum of `f`,
    `g(m) = Σ_{d ∣ m} f(d)`, then `f` is the μ-weighted divisor sum of
    `g`:  `Σ_{d ∣ n} μ(d)·g(n/d) = f(n)`.  The proof first reindexes
    the μ-weighted sum by the complement divisor (convolution
    commutativity), expands `g` into a double sum, transposes the
    divisor triangle by Fubini, and collapses every column by the key
    lemma `Σ_{d ∣ k} μ(d) = [k = 1]`, so only the term `e = n`
    survives.  The hypothesis `0 < n` is the usual convention that
    arithmetic functions live on the positive integers: at `n = 0` the
    μ-weighted sum degenerates, since μ(0) = 0.                     -/
theorem moebius_inversion (f g : Nat → Int)
    (w : ∀ m, sumTo (fun d => if d ∣ m then f d else 0) m = g m)
    (n : Nat) (wn : 0 < n) :
    sumTo (fun d => if d ∣ n then mu d * g (n / d) else 0) n = f n := by
  -- Step 0: reindex the μ-weighted sum by the complement divisor
  rw [sumTo_conv_comm mu g n]
  -- Step 1: expand g inside and view each row as a double sum
  have wstep : sumTo (fun d => if d ∣ n then mu (n / d) * g d else 0) n
      = sumTo (fun d => sumTo (fun e =>
          if d ∣ n ∧ e ∣ d then mu (n / d) * f e else 0) d) n := by
    apply sumTo_congr
    intro d wd
    by_cases wdn : d ∣ n
    · rw [if_pos wdn, ← w d,
        sumTo_smul_pre (fun e => if e ∣ d then f e else 0) (mu (n / d)) d]
      apply sumTo_congr
      intro e _
      by_cases wed : e ∣ d
      · rw [if_pos wed, if_pos ⟨wdn, wed⟩]
      · rw [if_neg wed, Int.mul_zero,
          if_neg (show ¬(d ∣ n ∧ e ∣ d) from fun vcd => wed vcd.2)]
    · rw [if_neg wdn]
      exact (sumTo_head_zero
        (fun e => if d ∣ n ∧ e ∣ d then mu (n / d) * f e else 0) d
        (fun e _ => if_neg (show ¬(d ∣ n ∧ e ∣ d) from fun vcd => wdn vcd.1))).symm
  rw [wstep, sumTo_fubini]
  -- Step 2: the triangle guard is redundant on the support of the summand
  have wcol : ∀ e, sumTo (fun d => if e ≤ d then
      (if d ∣ n ∧ e ∣ d then mu (n / d) * f e else 0) else 0) n
    = sumTo (fun d => if d ∣ n ∧ e ∣ d then mu (n / d) * f e else 0) n := by
    intro e
    apply sumTo_congr
    intro d _
    exact ite_guard_le e d (mu (n / d) * f e) (d ∣ n ∧ e ∣ d) (fun hc => hc.2)
      (fun hc => by
        rcases Nat.eq_zero_or_pos d with wz | wp
        · rw [wz] at hc
          obtain ⟨k, hk⟩ := hc.1
          rw [Nat.zero_mul] at hk
          omega
        · exact wp)
  rw [sumTo_congr
    (fun e => sumTo (fun d => if e ≤ d then
      (if d ∣ n ∧ e ∣ d then mu (n / d) * f e else 0) else 0) n)
    (fun e => sumTo (fun d => if d ∣ n ∧ e ∣ d then mu (n / d) * f e else 0) n) n
    (fun e _ => wcol e)]
  -- Step 3: collapse each column by the key lemma Σ_{d ∣ k} μ(d) = [k = 1]
  have wS : ∀ e, sumTo (fun d => if d ∣ n ∧ e ∣ d then mu (n / d) * f e else 0) n
      = (if e ∣ n then if n / e = 1 then (1 : Int) else 0 else 0) * f e := by
    intro e
    rw [sumTo_congr (fun d => if d ∣ n ∧ e ∣ d then mu (n / d) * f e else 0)
        (fun d => (if d ∣ n ∧ e ∣ d then mu (n / d) else 0) * f e) n
        (fun d _ => ite_mul_distr (mu (n / d)) (f e) (d ∣ n ∧ e ∣ d)),
      sumTo_smul]
    have wW : sumTo (fun d => if d ∣ n ∧ e ∣ d then mu (n / d) else 0) n
        = (if e ∣ n then if n / e = 1 then (1 : Int) else 0 else 0) := by
      have hA : sumTo (fun d => if d ∣ n ∧ e ∣ d then mu (n / d) else 0) n
          = sumTo (fun d => if d ∣ n then
              mu (n / d) * (if e ∣ d then (1 : Int) else 0) else 0) n := by
        apply sumTo_congr
        intro d _
        by_cases hdn : d ∣ n
        · by_cases hed : e ∣ d
          · rw [if_pos ⟨hdn, hed⟩, if_pos hdn, if_pos hed, Int.mul_one]
          · rw [if_neg (show ¬(d ∣ n ∧ e ∣ d) from fun vcd => hed vcd.2),
              if_pos hdn, if_neg hed, Int.mul_zero]
        · rw [if_neg (show ¬(d ∣ n ∧ e ∣ d) from fun vcd => hdn vcd.1), if_neg hdn]
      rw [hA, ← sumTo_conv_comm mu (fun d => if e ∣ d then (1 : Int) else 0) n]
      by_cases wen : e ∣ n
      · have he1 : 1 ≤ e := by
          rcases Nat.eq_zero_or_pos e with wz | wp
          · rw [wz] at wen
            obtain ⟨k, hk⟩ := wen
            rw [Nat.zero_mul] at hk
            omega
          · exact wp
        have hpos : 0 < n / e := Nat.div_pos (Nat.le_of_dvd wn wen) he1
        rw [sumTo_congr
            (fun j => if j ∣ n then mu j * (if e ∣ n / j then (1 : Int) else 0) else 0)
            (fun j => if j ∣ n / e then mu j else 0) n
            (fun j _ => by
              by_cases hjc : j ∣ n / e
              · have hpair : j ∣ n ∧ e ∣ n / j := (dvd_div_dvd e n j he1 wn wen).2 hjc
                rw [if_pos hjc, if_pos hpair.1, if_pos hpair.2, Int.mul_one]
              · rw [if_neg hjc]
                by_cases hjn : j ∣ n
                · rw [if_pos hjn,
                    if_neg (show ¬(e ∣ n / j) from fun hcd => hjc
                      ((dvd_div_dvd e n j he1 wn wen).1 ⟨hjn, hcd⟩)), Int.mul_zero]
                · rw [if_neg hjn]),
          sumTo_tail (fun j => if j ∣ n / e then mu j else 0) n (n / e)
            (Nat.div_le_self n e) (fun j wj => by
              rw [if_neg (fun vcd => Nat.lt_irrefl (n / e)
                (Nat.lt_of_lt_of_le wj (Nat.le_of_dvd hpos vcd)))]),
          sum_mu_divisors (n / e), if_pos wen]
      · rw [if_neg wen]
        apply sumTo_head_zero
        intro j _
        by_cases hjn : j ∣ n
        · rw [if_pos hjn,
            if_neg (show ¬(e ∣ n / j) from fun hcd => wen
              (by
                obtain ⟨m, hm⟩ := hcd
                have h1 : j * (n / j) = n := Nat.mul_div_cancel' hjn
                rw [hm] at h1
                exact ⟨j * m, by rw [← h1]; exact Nat.mul_left_comm j e m⟩)),
          Int.mul_zero]
        · rw [if_neg hjn]
    rw [wW]
  rw [sumTo_congr
    (fun e => sumTo (fun d => if d ∣ n ∧ e ∣ d then mu (n / d) * f e else 0) n)
    (fun e => (if e ∣ n then if n / e = 1 then (1 : Int) else 0 else 0) * f e) n
    (fun e _ => wS e)]
  -- Step 4: the only surviving term is e = n
  have wfin : ∀ e, (if e ∣ n then if n / e = 1 then (1 : Int) else 0 else 0) * f e
      = if e = n then f e else 0 := by
    intro e
    by_cases wen : e ∣ n
    · by_cases w1 : n / e = 1
      · rw [if_pos wen, if_pos w1, Int.one_mul]
        have weq : e = n := by
          have v2 : e * (n / e) = n := Nat.mul_div_cancel' wen
          rw [w1, Nat.mul_one] at v2
          exact v2
        rw [weq, if_pos rfl]
      · rw [if_pos wen, if_neg w1, Int.zero_mul]
        exact (if_neg (show ¬(e = n) from fun vcd => by
          rw [vcd] at w1
          exact w1 (Nat.div_self wn))).symm
    · rw [if_neg wen, Int.zero_mul]
      exact (if_neg (show ¬(e = n) from fun vcd => wen (by
        rw [vcd]; exact Nat.dvd_refl n))).symm
  rw [sumTo_congr
    (fun e => (if e ∣ n then if n / e = 1 then (1 : Int) else 0 else 0) * f e)
    (fun e => if e = n then f e else 0) n
    (fun e _ => wfin e)]
  rw [sumTo_single _ n n (Nat.le_refl n) (fun d _ wd => by rw [if_neg wd])]
  rw [if_pos rfl]
/- ═══ E3. The totient as the coprime census  ═══ -/

/-- The totient is also the μ-weighted divisor sum `Σ_{e ∣ n} μ(e)·(n/e)`
    — the commutativity of the divisor convolution identifies the two
    expansions, tying φ to the coprimality census of the main panel
    (§H: condCount N d = 2·censusSum d).                            -/
theorem phi_eq_coprime (n : Nat) :
    phiSum n
      = sumTo (fun e => if e ∣ n then mu e * ((n / e : Nat) : Int) else 0) n := by
  have w1 : phiSum n = sumTo (fun e => if e ∣ n then (e : Int) * mu (n / e) else 0) n := by
    rw [phiSum]
    apply sumTo_congr
    intro e _
    by_cases wc : e ∣ n
    · rw [if_pos wc]
      rw [if_pos wc]
      exact Int.mul_comm _ _
    · rw [if_neg wc]
      rw [if_neg wc]
  rw [w1, sumTo_conv_comm (fun e => (e : Int)) mu n]
  apply sumTo_congr
  intro e _
  by_cases wc : e ∣ n
  · rw [if_pos wc]
    rw [if_pos wc]
    exact Int.mul_comm _ _
  · rw [if_neg wc]
    rw [if_neg wc]

/-- The Mertens function `M(n) = Σ_{k ≤ n} μ(k)` — defined for the
    completeness of the arithmetic engine; no estimates are claimed
    about it here.                                                  -/
def mertens (n : Nat) : Int := sumTo (fun k => mu k) n

/-- The coprime expansion is the general inversion applied to φ:
    `Σ_{d ∣ n} μ(d)·(n/d) = φ(n)` — one theorem, two readings.       -/
theorem coprime_expansion (n : Nat) (hn : 0 < n) :
    sumTo (fun d => if d ∣ n then mu d * ((n / d : Nat) : Int) else 0) n = phiSum n :=
  moebius_inversion phiSum (fun k => (k : Int)) gauss n hn

-- Concrete stand values of the totient:
example : phiSum 10 = 4 := by decide
example : phiSum 12 = 4 := by decide
example : phiSum 15 = 8 := by decide

-- Gauss's identity on the stands:
example : sumTo (fun d => if d ∣ 12 then phiSum d else 0) 12 = 12 := by decide
example : sumTo (fun d => if d ∣ 30 then phiSum d else 0) 30 = 30 := by decide

-- The Mertens values on the small stands:
example : mertens 10 = -1 := by decide
example : mertens 15 = -1 := by decide

#print axioms gauss
#print axioms moebius_inversion
#print axioms phi_eq_coprime
#print axioms coprime_expansion

end HodgeLaboratory.Arithmetic
