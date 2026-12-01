# r-reviewer — stacked cohort-average variance (commit 465dbd1), 2026-12-01

Verdict: correct; no critical issues. CohortAverageVariance formula, joins on shared never-treated ids, unit_count = N,
CohortTimeVariance A handling (all three estimator types), and name-based varest join all verified. No constant
centring remains in gdid.R.
High (pre-existing): user-supplied cohort_weights misaligned when a cohort is dropped — FIXED (weights subset to
retained cohorts and renormalised; length assertions added). Default weights unaffected (sims unaffected).
Medium (open): na.rm = TRUE in CohortTimeVariance rowSums can hide a failed join; grep("eif") column pick is fragile.
Validation gap: Monte Carlo check lacks within-cluster correlation and random p; does not exercise CohortTimeVariance.
Low (open): simpler long-stack implementation possible; stale roxygen (CohortTimeVariance, EIFVarianceEstimate,
StaggeredAdoptionEffects); print() status messages (l.771, 822); dead #cat code; mixed = / <-.
