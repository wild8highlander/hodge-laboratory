/-
  ═══════════════════════════════════════════════════════════════════
  HODGE LABORATORY — AXIOM AUDIT: the kernel panel (HodgeLaboratory).
  Laboratory "The Dynamic Principle" (Isaev Iskhak Khamzatovich)

  Standard-layout test module (test/), driven by `lake test`.  It
  imports exactly ONE panel — the panels duplicate part 0 verbatim, so
  their declarations must never meet in one environment.  Every line
  below must print "does not depend on any axioms" or the standard
  foundation trio [propext, Classical.choice, Quot.sound] — never
  sorryAx.  The panel itself stays an import-free one-file unit.
  ═══════════════════════════════════════════════════════════════════
-/
import HodgeLab.HodgeLaboratory

#print axioms HodgeLaboratory.genus_eq_tri
#print axioms HodgeLaboratory.chars_length
#print axioms HodgeLaboratory.census_master
#print axioms HodgeLaboratory.censusTotalNat_eq
#print axioms HodgeLaboratory.mu_prime
#print axioms HodgeLaboratory.censusSum_prime
#print axioms HodgeLaboratory.grand_agreement
#print axioms HodgeLaboratory.protocol_30
#print axioms HodgeLaboratory.condCount_eq_coprime
#print axioms HodgeLaboratory.coprimeSum_eq
#print axioms HodgeLaboratory.condCount_eq_two_censusSum
#print axioms HodgeLaboratory.sumTo_conv_comm
#print axioms HodgeLaboratory.char_count_sumTo
#print axioms HodgeLaboratory.arf1_polar
#print axioms HodgeLaboratory.arf1_even
#print axioms HodgeLaboratory.arf2_polar
#print axioms HodgeLaboratory.arf2_even
