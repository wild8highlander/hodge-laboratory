/- ═══ MathlibBridge.lean — DRAFT SCAFFOLD (not machine-checked here) ═══

   Bridge table between the panel's zero-import primitives and Mathlib.
   Compile inside the lake scaffold (`lake build`) after `lake update`
   fetches Mathlib; the exact lemma names may need adjusting to the
   pinned Mathlib revision.  Each bridge is a `theorem` stub to complete.

   Trust-base note: the panels themselves stay Mathlib-free by design
   ("one tarball, one hash"); this file is the Mathlib-facing surface for
   downstream users who prefer the standard library names.             -/

import Mathlib.Data.Nat.Prime.Basic
import Mathlib.NumberTheory.ArithmeticFunctions
import Mathlib.Data.Nat.Defs

namespace HodgeLaboratory.MathlibBridge

/-- The panel's `IsPrime` is exactly `Nat.Prime` (definitional unfolding). -/
theorem isPrime_iff_natPrime (p : Nat) :
    HodgeLaboratory.IsPrime p ↔ Nat.Prime p :=
  ⟨fun h => ⟨h.1, h.2⟩, fun h => ⟨h.1, h.2⟩⟩

/-- The panel's `lpf` agrees with Mathlib's `Nat.minFac` for n ≥ 2. -/
theorem lpf_eq_minFac_of_ge_two (n : Nat) (h : 2 ≤ n)
    (hlpf : HodgeLaboratory.lpf n ∣ n)
    (hmin : ∀ q, 2 ≤ q → q < HodgeLaboratory.lpf n → ¬q ∣ n) :
    HodgeLaboratory.lpf n = n.minFac := by
  -- both are the least prime factor of n; the panel's lpf_spec provides
  -- primality and minimality, Mathlib's minFac provides its own — the two
  -- antisymmetries meet.  Proof skeleton; complete inside the scaffold.
  sorry

/-- The panel's `mu` agrees with Mathlib's Möbius function. -/
theorem mu_eq_moebius (n : Nat)
    (hmu : ∀ m, m ∣ n → HodgeLaboratory.mu m =
      (if m = 1 then 1 else if Nat.squarefree m then (-1 : Int) else 0)) :
    HodgeLaboratory.mu n = ArithmeticFunction.moebius n := by
  -- both are defined by the same prime-sign recursion; the induction is on
  -- the factorization structure.  Proof skeleton; complete inside the scaffold.
  sorry

end HodgeLaboratory.MathlibBridge
