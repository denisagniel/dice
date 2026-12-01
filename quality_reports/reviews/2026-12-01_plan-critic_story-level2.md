# plan-critic — story Level 2 (2026-12-01)
Verdict: fix first (99 words; content problems).
1. "where both alternatives fail" ignores Chabé-Ferret symmetric DiD/DIDM, unbiased under stationarity.
2. S2 overclaims: same-lag DIDM unbiased in some cases; other assumptions license both (ignorability, symmetric designs, Arellano-Bond).
3. S1 "incompatible" unfair to Ding-Li/GSW/CF -> "usually treated as rival designs".
4. S4 states unproved result as fact; omits scope (common alpha, noise indep of alpha, lags inside both windows; alpha-only selection gives PT).
5. "nests conditional DiD" only in degenerate W=X case; cDiD label ambiguous in main.tex (l.241 vs l.683).
6. S4 reads as the paper's single model -> "Sufficient conditions include".
7. S3 omits ATT identification and overlap cost; "characterize" overclaims; "estimator" vs estimand.
8. S5 should say no new estimator.
9. Level 1 "holds in dynamic-selection models" vs S5 latest-outcome failure: tension, not contradiction.

## Main-session check: DICE vs symmetric DiD, two-lag selection (2026-12-01)
Within-arm Gaussian, T=3, stationary AR(1) rho=0.5, alpha|A~N(A,1), treated shift on u_{-1} (-0.5) and u_{-2} (0.4), 40 reps x n=2e6:
DICE 0.0000 (0.0004); sym DiD centred at -1: -0.3251; centred at -2: -0.1750; adjacent DiD 0.1253; ignorability 0.2001.
Symmetric DiD needs one known selection date; DICE does not. Script /tmp/dice-symdid.R.
