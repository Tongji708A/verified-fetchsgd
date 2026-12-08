import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring

namespace VerifiedFetchSGD.ServerSideErrorFeedbackConservation

/-- The server residual is the total sketched momentum minus the transmitted update. -/
lemma residual_eq_total_minus_transmitted
    (Se_prev eta Sv S_delta : ℝ) :
    Se_prev + eta * Sv - S_delta = (Se_prev + eta * Sv) - S_delta := by
  ring

/-- Adding the transmitted update back cancels the subtraction from any total. -/
lemma transmitted_update_cancels_in_total (total S_delta : ℝ) :
    (total - S_delta) + S_delta = total := by
  ring

/-- Stateless-client server-side sketched error conservation:
the residual left on the server plus the transmitted sketched update
recovers the total sketched momentum `Se_prev + eta * Sv`. -/
theorem server_sketched_residual_plus_transmitted_update_conserves_total_momentum
    (Se_prev eta Sv S_delta : ℝ) :
    (Se_prev + eta * Sv - S_delta) + S_delta = Se_prev + eta * Sv := by
  ring

end VerifiedFetchSGD.ServerSideErrorFeedbackConservation
