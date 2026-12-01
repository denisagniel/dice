# r-reviewer — EIF centring fix in gdid.R (2026-12-01)

Single-period fix: CORRECT in all three branches of EIFVarianceEstimate, including clustered; adding A breaks nothing
downstream (A dropped at resdat). Applied review suggestions: compute p once; one why-comment.

Staggered aggregation has the same bug (CRITICAL for staggered SEs):
(a) CohortTimeVariance l.987 centres eif_final - estimate -> should be eif_final - A * estimate / p_c (keep A in resdat).
(b) CohortAverageVariance diagonal l.1052-1058 -> centre at A_c τ_c / p_c with p_c from cohort c's own data.
(c) CalculateCovariance l.1091 wrong three ways: cov() constant centring; denominator n_12^2 should be n_c n_d;
    number_groups factor inconsistent with diagonal. Correct cross term w_c w_d Σ_g C_cg C_dg / (n_c n_d).
Simplest fix: single stacked IF ψ_i = Σ_c w_c (N/n_c) 1{i∈S_c}(eif_ci − A_ci τ_c / p_c), variance Σ_g(Σ_{i∈g}ψ_i)²/N²;
CohortAverageVariance2 (unused) already has the N/n_c rescaling.
Other issues: l.678 varest matched by position to sorted estimator names (locale-dependent); l.599
all(cohort_weights) > 0 should be all(cohort_weights > 0); l.662 select(-weights) may fail; l.766 print() for status;
stale roxygen in EIFVarianceEstimate.
