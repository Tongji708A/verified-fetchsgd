import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring

namespace VerifiedFetchSGD.SketchMomentumLinearCommutation

/-- Linear 2-to-1 count-sketch bucket: signed coordinates summed into one bin. -/
def bucketSketch (s1 s2 x1 x2 : ℝ) : ℝ := s1 * x1 + s2 * x2

/-- A bucket sketch is additive in the sketched coordinates. -/
lemma bucketSketch_add (s1 s2 x1 x2 y1 y2 : ℝ) :
    bucketSketch s1 s2 (x1 + y1) (x2 + y2) =
      bucketSketch s1 s2 x1 x2 + bucketSketch s1 s2 y1 y2 := by
  unfold bucketSketch
  ring

/-- A bucket sketch is homogeneous in the sketched coordinates. -/
lemma bucketSketch_hom (s1 s2 c x1 x2 : ℝ) :
    bucketSketch s1 s2 (c * x1) (c * x2) = c * bucketSketch s1 s2 x1 x2 := by
  unfold bucketSketch
  ring

/-- Server momentum on a sketched state equals the sketch of dense momentum. -/
theorem sketched_server_momentum_equals_sketch_of_dense_global_momentum
    (rho s1 s2 u1 u2 g1 g2 : ℝ) :
    rho * bucketSketch s1 s2 u1 u2 + bucketSketch s1 s2 g1 g2 =
      bucketSketch s1 s2 (rho * u1 + g1) (rho * u2 + g2) := by
  unfold bucketSketch
  ring

end VerifiedFetchSGD.SketchMomentumLinearCommutation
