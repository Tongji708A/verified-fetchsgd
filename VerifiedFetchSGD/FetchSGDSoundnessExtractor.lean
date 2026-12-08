import Mathlib.Data.Rat.Defs
import Mathlib.Tactic.NormNum

namespace VerifiedFetchSGD.FetchSGDSoundnessExtractor

/-- Unsigned Count-Min increments every colliding coordinate by `+1`.
Two identical buckets therefore keep the collision, and their average is not the target. -/
theorem unsigned_count_min_bucket_suffers_persistent_collision_bias :
    (((5 : ℚ) + 1 * 3) + (5 + 1 * 3)) / 2 = 8 ∧ (8 : ℚ) ≠ 5 := by
  norm_num

/-- A client residual computed once and then dropped is absent from the applied update. -/
theorem one_time_client_local_residual_suffers_orphan_loss :
    ((5 : ℚ) - 2) = 3 ∧ (5 : ℚ) ≠ 2 := by
  norm_num

/-- Both extractor counterexamples hold at the same rational witnesses. -/
theorem fetchsgd_soundness_extractor_reports_both_counterexamples :
    (((5 : ℚ) + 1 * 3) + (5 + 1 * 3)) / 2 = 8 ∧ ((5 : ℚ) - 2) = 3 := by
  norm_num

end VerifiedFetchSGD.FetchSGDSoundnessExtractor
