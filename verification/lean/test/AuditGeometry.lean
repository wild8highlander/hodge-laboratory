/-
  ═══════════════════════════════════════════════════════════════════
  HODGE LABORATORY — AXIOM AUDIT: the geometric foundation (FermatGeometry).
  Laboratory "The Dynamic Principle" (Isaev Iskhak Khamzatovich)

  Standard-layout test module (test/), driven by `lake test`.  It
  imports exactly ONE panel — the panels duplicate part 0 verbatim, so
  their declarations must never meet in one environment.  Every line
  below must print the standard foundation trio
  [propext, Classical.choice, Quot.sound] — never sorryAx.
  ═══════════════════════════════════════════════════════════════════
-/
import HodgeLab.FermatGeometry

#print axioms HodgeLaboratory.Geometry.fermat_curve_nonempty
#print axioms HodgeLaboratory.Geometry.euler_identity
#print axioms HodgeLaboratory.Geometry.no_singular_points
#print axioms HodgeLaboratory.Geometry.chart_surjective
#print axioms HodgeLaboratory.Geometry.h10_eq_genus
