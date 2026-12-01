# Paper Story — DICE (difference in causal estimators)

**Status:** rebuilding for new submission (JASA-T&M-2024-0333 was rejected 2024-07-08). Levels 1–3 approved 2026-12-01;
Level 4 approved 2026-12-01 (outline.md).
**Venue:** Biometrika
**Reader:** causal-panel methodologists (DR-DiD, DML, lagged-outcome-vs-DiD debate)

## Level 1 — Claim

With shifted conditioning windows, analysts can condition on outcome history yet allow unmeasured confounding: stable
bias identifies the ATT and holds in dynamic-selection models where parallel trends and ignorability both fail.

## Level 2 — Story (approved 2026-12-01)

1. **Problem.** Analysts want to adjust for outcome history yet allow unmeasured confounding; lagged-outcome adjustment
   and difference-in-differences are usually treated as rival designs.
2. **Gap.** Conditioning on the same lagged outcome in both periods reduces to ignorability or is biased under latent
   selection; symmetric designs need selection at one known date.
3. **What we do.** We propose stable bias: a lagged-outcome ignorability estimand's bias equals its analogue's on a
   window shifted back one period; with overlap in both windows it identifies the ATT.
4. **What it buys.** Sufficient conditions include two-way fixed-effects panels with selection on latent effects and,
   more strikingly, stationary Gaussian panels with selection on latent effects and any lags inside both windows, where
   parallel trends, ignorability, and symmetric DiD all fail.
5. **What we do not do.** It fails under selection on the latest outcome; we propose no new estimator or test, and keep
   no anticipation.

## Level 3 — Claims (approved 2026-12-01)

- **C1** Under overlap on both windows, stable bias identifies the ATT as τ^DICE.
  — main.tex:196–209 — `have (informal)`; `need: numbered proposition; Assumption 3 to cover W_{-1}; weak overlap + integrability (Denis)`
- **C2** Stable bias holds under TWFE with selection on latent effects, and under stationary Gaussian noise with selection on latent effects and interior lags.
  — twfe-staggered-proof.tex (single period; staggered at t = g or under H); gauss-stable-bias-proof.tex; scripts/ `have (numerical)`; Sim 3 meets the corollary
  — `need: proof audits; define H in main.tex; fix main.tex:757/761; check R2 latent-heterogeneity example`
- **C3** Where C2 holds, same-lag conditioning and symmetric DiD can be biased while DICE is not.
  — Chabé-Ferret (2017) Thm 1; dice-cf-check2.R (−0.080 vs ≈0); dice-symdid.R (−0.33/−0.18 vs 0) — `have (numerical)`
- **C4** Stable bias fails under selection on the latest outcome or heterogeneous dynamics, mildly under non-Gaussian noise, and except on knife-edge paths under factor models.
  — dice-boundary.R (0.43); NC2 (≈2%), NC3; factor-tilt-check.R — `need: written examples incl. ex:mean-reversion; NC2/NC3 scripts on disk; factor remark`
- **C5** DML estimates match C2 in simulation, and two applications illustrate DICE beside parallel-trends and same-lag estimates.
  — Sim 3 — `have`; `need: Medicaid and OZ analyses (illustrations, no stated prediction); confirm each window contains the selection lag`

## Proposed
- Companion result M (group-level shift in a dynamic transition equation) as a third sufficient condition.
- Long-panel SC decision study (spec: quality_reports/specs/2026-12-01_factor-sc-positioning.md): decided 2026-12-01 as a
  supplement extension with no story-level claim.

## Deferred to the revision plan
- De-sell the estimator: abstract (main.tex:67), contributions (l.79–81), RMSE races (l.582, 596, 687), appendix title (l.830).
- Renumber "Proposition 1" references (main.tex:417, 830) once the TWFE and Gaussian propositions are inserted.
- Sim 2 arms that do not meet C2 are reported as outside the proved conditions.
