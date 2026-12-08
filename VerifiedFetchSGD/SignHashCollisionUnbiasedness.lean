import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring

namespace VerifiedFetchSGD.SignHashCollisionUnbiasedness

/-- Opposite Rademacher signs on a colliding coordinate cancel in the two-point average. -/
lemma opposite_rademacher_signs_average_to_zero (g_coll : ℝ) :
    (1 * g_coll + (-1) * g_coll) / 2 = 0 := by
  ring

/-- The two signed buckets sum to twice the target coordinate. -/
lemma signed_collision_pair_sums_to_twice_target (g_target g_coll : ℝ) :
    (g_target + 1 * g_coll) + (g_target + (-1) * g_coll) = 2 * g_target := by
  ring

/-- Symmetric Rademacher signs `+1` and `-1` on a colliding coordinate cancel in expectation,
leaving only the target gradient coordinate. -/
theorem symmetric_rademacher_signs_cancel_colliding_coordinate_in_expectation
    (g_target g_coll : ℝ) :
    ((g_target + 1 * g_coll) + (g_target + (-1) * g_coll)) / 2 = g_target := by
  ring

end VerifiedFetchSGD.SignHashCollisionUnbiasedness
