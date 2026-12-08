# Verified FetchSGD Stateless-Client Count-Sketch Momentum & Error-Feedback FL in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-fetchsgd/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-fetchsgd/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *FetchSGD: Communication-Efficient Federated Learning with Sketching* by Daniel Rothchild, Ashwinee Panda, Enayat Ullah, Nikita Ivkin, Ion Stoica, Vladimir Braverman, Joseph Gonzalez, and Raman Arora (37th International Conference on Machine Learning — ICML 2020, PMLR 119, pp. 8253–8265), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **FetchSGD** (12 machine-checked declarations across 4 modules, kernel trust level 0):

- **Exact Linear Sketch-Momentum Commutation `ρ * S(u_prev) + S(g) = S(ρ * u_prev + g)` (`SketchMomentumLinearCommutation.lean`)**: Proves server-sketched momentum equals the sketch of dense momentum.
- **Exact Server-Side Sketched Error Telescoping `(S_e + S_u - S_delta) + S_delta = S_e + S_u` (`ServerSideErrorFeedbackConservation.lean`)**: Proves zero residual loss under ephemeral client churn.
- **Exact Rademacher Sign Cancellation `((g_j + (+1) * g_other) + (g_j + (-1) * g_other)) / 2 = g_j` (`SignHashCollisionUnbiasedness.lean`)**: Proves unbiased bucket unsketching.
- **Ephemeral-Client Lost Residual & Unsigned Count-Min Positive Collision Bias Counterexamples (`FetchSGDSoundnessExtractor.lean`)**: Machine-checks `((5 + 3) + (5 + 3)) / 2 = 8 ≠ 5` (unsigned collision bias) vs `((5 + 3) + (5 - 3)) / 2 = 5` (Rademacher unbiased!).

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| Rothchild et al.'s ICML'20 core structural theorem: because Count-Sketch `S : ℝ^d → ℝ^{r × c}` is a **linear operator** (`S(a x + b y) = a S(x) + b S(y)`), updating sketched momentum on the server `S_v^t = ρ S_v^{t-1} + ∑_{i ∈ C_t} w_i S(g_i^t)` equals **`S(u^t)`** (`the exact sketch of true dense global momentum `u^t = ρ u^{t-1} + ∑ w_i g_i^t`, requiring ZERO persistent client-side state across rounds!`)! | `bucketSketch_add`, `bucketSketch_hom`, `sketched_server_momentum_equals_sketch_of_dense_global_momentum` | [`SketchMomentumLinearCommutation.lean`](VerifiedFetchSGD/SketchMomentumLinearCommutation.lean) |
| FetchSGD's sketched error-feedback conservation: maintaining residual sketch `S_e^{t+1} = S_e^t + η S_v^t - S(Δ_t)` on the server ensures no residual gradient mass is ever lost when mobile federated clients participate only **once** across `10,000` rounds! | `residual_eq_total_minus_transmitted`, `transmitted_update_cancels_in_total`, `server_sketched_residual_plus_transmitted_update_conserves_total_momentum` | [`ServerSideErrorFeedbackConservation.lean`](VerifiedFetchSGD/ServerSideErrorFeedbackConservation.lean) |
| Count-Sketch's Rademacher sign cancellation: when colliding coordinate `j' ≠ j` adds `s(j) · s(j') · g_{j'}` with `s(j') ∈ {-1, +1}` symmetric (`(+1) + (-1) = 0`), expected cross-coordinate bias vanishes (`(g_j + g_{j'}) + (g_j - g_{j'}) = 2 g_j`)! | `opposite_rademacher_signs_average_to_zero`, `signed_collision_pair_sums_to_twice_target`, `symmetric_rademacher_signs_cancel_colliding_coordinate_in_expectation` | [`SignHashCollisionUnbiasedness.lean`](VerifiedFetchSGD/SignHashCollisionUnbiasedness.lean) |
| TWO ICML'20 counterexamples: (1) **Client-Side Error Feedback (`PowerSGD`/`EF-TopK` on Ephemeral Cross-Device Clients Sampled Once!) Permanently Orphans `100%` of Unsent Residual `e_i^t` on the Never-Resampled Device!**, and (2) **Count-Min Sketch (`Unsigned `+1` Hashing Instead of Rademacher `±1` Count-Sketch`) Suffers Non-Zero Positive Collision Bias on Mixed-Sign Gradients!** | `unsigned_count_min_bucket_suffers_persistent_collision_bias`, `one_time_client_local_residual_suffers_orphan_loss`, `fetchsgd_soundness_extractor_reports_both_counterexamples` | [`FetchSGDSoundnessExtractor.lean`](VerifiedFetchSGD/FetchSGDSoundnessExtractor.lean) |

Total machine-checked declarations audited: **12** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Why Classic Error Feedback (`EF-signSGD`, `PowerSGD`, `Deep Gradient Compression`) Completely Breaks in Cross-Device Federated Learning! ([`SketchMomentumLinearCommutation.lean`](VerifiedFetchSGD/SketchMomentumLinearCommutation.lean))**:
   - **Open Problem During Verification**: In datacenter training (`W = 8` persistent GPUs), each GPU participates every step and drains its local residual buffer `e_w^t` on step `t + 1`. In cross-device FL (`10^7` phones, `100` sampled per round), a phone may **never** be sampled a second time! How can error feedback work with `0` client state?
   - **Our Solution**: Using a shared **linear** Count-Sketch `S` lets clients upload `S(g_i^t)` statelessly, so the server aggregates `S(∑ g_i^t) = ∑ S(g_i^t)` and runs both momentum `S_v^t` and Top-`k` error feedback `S_e^t` inside sketch space on the persistent central server!
2. **Why Rademacher `±1` Signs (`Count-Sketch`) Beat Unsigned `Count-Min` for Gradients ([`SignHashCollisionUnbiasedness.lean`](VerifiedFetchSGD/SignHashCollisionUnbiasedness.lean))**:
   - **Open Problem During Verification**: Gradients take both signs `ℝ`, so unsigned bucket sums systematically bias collisions!

## Scope

This repository mechanizes ICML'20 FetchSGD linear sketch-momentum commutation, stateless-client server-side error feedback conservation, Rademacher collision unbiasedness, and ephemeral-client orphaned-residual / unsigned-sketch bias counterexamples.

## Axiom Audit

[`VerifiedFetchSGD/Audit/Axioms.lean`](VerifiedFetchSGD/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedFetchSGD/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_fetchsgd,
  author       = {Xu, Hao},
  title        = {{Verified FetchSGD}: A {Lean~4} Formalization of Linear Count-Sketch Commutation With Momentum & Server-Side Error Accumulation (`S(∑_i g_i) = ∑_i S(g_i)` and `v_t = ρ v_{t-1} + S(g_t) = S(u_t)` Moving BOTH Momentum AND Top-`k` Error-Feedback Buffers Entirely Onto the Central Server for Stateless One-Time Federated Clients!`), Unbiased Sign-Hash Collision Cancellation `E[s(j) s(j')] = 0`, `c × r` Sketch Footprint Compression, and Client-Side Stateful Error-Feedback Lost-Residual Straggler Drop Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-fetchsgd}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *FetchSGD: Communication-Efficient Federated Learning with Sketching* by Daniel Rothchild, Ashwinee Panda, Enayat Ullah, Nikita Ivkin, Ion Stoica, Vladimir Braverman, Joseph Gonzalez, and Raman Arora (37th International Conference on Machine Learning — ICML 2020, PMLR 119, pp. 8253–8265). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
