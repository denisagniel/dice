# Simulation Design: DICE vs synthetic control under interactive fixed effects

**Date:** 2026-12-01 · **Stem:** 2026-12-01_factor-sc-positioning · **Status:** DRAFT (simulation-designer; open questions at end)
**Archetype:** decision study; headline arm pooled SC; SC point estimates only (Denis, 2026-12-01)

## 1. Objective
(A) Under Y_it(0) = α_i + λ_t + γ_i f_t + u_it with selection on loadings, for which factor paths and T_0 does DICE's
RMSE match or beat SCM, ASCM, SynthDiD; where does SC take over? (B) Does DICE's finite-sample bias equal the
population gap θ(1) − θ(0), shrink like 1/k in the window k, and stay near zero when the quasi-differenced factor is stable at t = 0?

## 2. Estimand and estimators
- ATT at t* = T_0 + 1, homogeneous τ = 1. Pseudo-truths θ_k(1) (Ign) and θ_k(1) − θ_k(0) (DICE) in closed form
  (tilt design: control regressions exactly linear, propensity exactly logistic-linear).
- Unit test: T = 2, φ = 0.5, path (0, 1, 0, −0.5) gap 0 to 1e-6; neg_c 0.1045 within MC error.
- DICE: `GenerateEIFs` + `OutputEstimates` ("gIgn"); k ∈ {1, 2, 4, T_0 − 1}, k + b ≤ T_0; headline k = T_0 − 1;
  SL.glm (secondary SL.glm+gam+ranger); explicit `folds_seed`; EIF CIs.
- Ign: same fit. DiD: 2×2 and DiD-avg, HC1.
- Pooled SCM (`synthdid::sc_estimate`, treated mean); per-unit SCM averaged (R = 500); SynthDiD (placebo SE, R = 500);
  ASCM (`augsynth`, Ridge; pilot must confirm no `multisynth` dispatch). Package-default tuning for all arms.

## 3. DGP
N1 = 150, N0 = 450; A first, then (α, γ) | A ~ N((0.2A, 0.8A), I); u stationary AR(1), φ = 0.5, var 1; λ_t = 0.1t.
Paths (s = t − t*): P1 cos(2πs/160) slow; P2 sin(2πs/12) zero crossing; P3 s/20 linear; P4 two-factor (P3, P2), loadings (0.8A, 0.4A).
Favorable/unfavorable classified by computed |Δq|. T_0 ∈ {5, 10, 20, 40}.

## 4. Regimes (64 Block A cells)
S0 baseline; S1 positivity stress shifts (0.5, 2.0) (report trimmed fraction, max weight, ESS); S2 selection on
interior shock at t* − 2 (DICE k = 1 should be biased); S3 few treated N1 = 20, N0 = 200.
Block B: P1–P4, T_0 = 40, S0, N = 20,000, DICE and Ign at k ∈ {1, 2, 4, 8, 16, 32}; SL.glm R = 500, full SL R = 200 paired.

## 5. Metrics
Bias (Block A resolves only gaps ≳ 0.015), RMSE and paired RMSE ratio DICE/best SC (bootstrap), coverage and width,
Block B empirical/closed-form bias ratio and log-log slope in k (k ≥ 4), paired SL − glm difference, failure rate per arm.

## 6. Success criteria (pre-registered)
1. Closed form reproduces T = 2 checks. 2. Block B |empirical − closed form| ≤ 3 MC SE every cell.
3. Slopes in [−1.3, −0.7] where |Δq| ≠ 0; P1 |gap| < 0.005 for k ≥ 4. 4. S0 DICE coverage 0.94–0.96 where |bias|/SE < 0.1.
5. "Competitive": RMSE ratio ≤ 1.10, upper 95% MC bound ≤ 1.20. "SC better": ratio ≥ 1.10, interval excludes 1.

## 7. Decision rule
- DICE competitive at T_0 ≤ 10 and SC better at T_0 ≥ 20 in P2, P3 → remark "competitive in short panels, SC better in long".
- Pooled SC competitive everywhere (plausible) → no short-panel advantage claim; discuss with Denis.
- DICE beats SC everywhere → audit SC implementation first.
- Ranking differs by path → condition remark on |Δq|.
- Block B disagrees with closed form → check lag alignment, refit with lm/glm, then derivation-checker.
- Slope outside range → report pre-asymptotic. DICE coverage < 0.93 in P1 → check propensity overfit/trimming.
- SL − glm difference > 3 MC SE → state nuisance-masking limit.
- Report all cells, full window grid, all failures, all of Block B.

## 8. Replications and budget
Block A R = 2,000 (coverage MC SE ≈ 0.005; bias MC SE 0.003–0.007). Block B bias MC SE ≈ 0.0013.
≈ 360 core-hours (A) + 25 (B); array tasks sized to 1–2 h from pilot timings; pilot 1 → 10 → 100.

## 9. Reproducibility
`set.seed(20261201)` once; pre-generated L'Ecuyer streams by (cell_id, rep); `folds_seed` from the stream.

## 10. Risks
Propensity overfit at long windows; nuisance error below Block A resolution; not covered: stochastic factors,
heavy tails, staggered adoption, few-treated with covariates.

## Designer's warnings
- Pooled SC may win even at T_0 = 5 (low-noise treated mean inside control loadings range).
- The O(1/T) rate is in the window k, not T_0; Ign's bias also → 0 in k.

## Questions for Denis
1. Archetype (decision / illustration / rate verification)? 2. P2 favorable or residual-bias? 3. Confirm theory "T" = k;
supply explicit q_s. 4. Headline window k = T_0 − 1? 5. Headline SC pooled or per-unit; SC inference required?
6. RMSE ratio ≤ 1.10 = competitive? 7. N1 = 150 / N0 = 450 intended? 8. Code in `simulations/` vs existing `scripts/`?
