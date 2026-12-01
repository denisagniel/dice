# derivation-checker — TWFE/staggered proofs and factor-model derivation (2026-12-01)

(A) twfe-staggered-proof.tex: CORRECT WITH GAPS (no algebra/probability errors).
- (H) is sufficient, not necessary; exact condition Γ(m_h − m_1) = 0. Say "cannot be dropped", not "necessary".
- Prop horizon-cex must state "G = ∞ otherwise".
- Step 5 should apply Lemma overlap with Y = Y_1(0).
- Sim 3 overlap lower bound needs the two-line likelihood-ratio argument.
- Stale line refs: main.tex sentences are now at 749 and 753 (not 757/761).
- gdid.R: periods_post = 1 matches the corollary; periods_post = h > 1 implements the horizon-matched Cor. (c).
- Kallenberg Prop. 6.13 / Thm 6.10 unverified.
Numerics: horizon gap at ρ = 0.5: closed form 0.10358, MC 0.10273 (se 0.00064); t = g gap 0.00008 (0.00073).
Sim 3 exact SB at t = g: gaps within noise across σ ∈ {0.5, 2.5}, L ∈ {1, 2}, g ∈ {5, 7, 9} (signs flip across seeds);
binned nonparametric fits show ~0.012–0.015 gaps at σ = 2.5 attributed to overlap (estimation, not identification).

(B) factor-model derivation: CORRECT WITH GAPS. Steps 2–4 rebuilt with Z^(s)β; c_s = z_s − Z^(s)'b; Step 4's covariance
is the calendar-time row so only M_0 = M_1 is needed there; (M, c) invariance sufficient not necessary. T = 2 conditions
verified algebraically. Δθ decomposition exact (matches to 1e-4). Closed form matches factor-tilt-check.R within 1.5 se.
Gaps: q_s undefined; O(1/T) rates only in the Gaussian tilt design; state f_t non-random, E‖β‖ < ∞, full-rank Z.
Scripts: explorations/.../scripts/factor-closed-form.R, horizon-cex-check.R, sim3-exact-sb-check.R.
