# prior-art-scout — Chabé-Ferret, "Should We Combine DiD with Conditioning on Pre-Treatment Outcomes?" (TSE WP 17-824, 2017)

Threat to DICE premise: MEDIUM (logically low, reputationally high). Novelty of SB result: incremental on mechanism,
new as estimator/result.

- His DIDM conditions on the SAME last pre-period outcome Y_{k-1} (= DICE's Y_0) in both periods (eq. 2c p.7). DICE shifts
  the window. DICE is not the estimator he shows fails.
- His selection rule (1c) D* = theta + gamma Y_{k-1} is selection on DICE's boundary lag Y_0 -> DICE also fails there.
  Full-information selection (on Y_k = DICE's Y_1) also breaks DICE.
- Thm 1: B(M)=0 iff rho_{theta,mu}=0; B(DID)=0 iff gamma=0 or rho=0; B(DIDM)=0 iff rho_{theta,mu}=0 or rho=0.
  (Lemma 7 omits "or rho=0" — internal inconsistency in his paper.)
- Thm 2 symmetric DID (unconditional, equidistant around k) unbiased under full-info selection + stationarity + linear CEF
  — same family of argument (invariance under time relabeling) as our result. Ancestor; concede.
- His own lemmas imply DIDM symmetric around the conditioning date (tau' = tau+2) is unbiased — unremarked by him.
- RCT benchmarks (HIST 1998, Smith-Todd 2005): one-lag DIDM much worse than sym DID; boundary regime, not evidence vs interior-lag claim.
- Matching on 3 lags performs well in his sims — the competitor DICE should beat in his RIP/HIP designs.

DICE must: distinguish shifted windows from fixed-lag DIDM; concede Y_0 and Y_1 selection boundaries; state
stationarity/Gaussian scope; cite Thm 1/Fig 1d as a case DICE corrects; consider DICE vs 3-lag matching vs sym DID in his designs.
Draft positioning paragraph: in agent report (copied to session transcript).
Unread: Chabé-Ferret (2015) JoE; 2025 version of this paper.

## Numerical check (main session), his Thm 1(iii) case: gamma=0, mu|A ~ N(A,1), stationary AR(1) rho=0.8, Gaussian, 20 reps x n=2e6
| estimator | bias (se) |
|---|---|
| DICE (shifted window, T=1) | -0.0004 (0.0003) |
| DIDM symmetric (Y1 - Y_{-1} given Y0) | 0.0000 (0.0003) |
| DIDM asymmetric (Y1 - Y_{-2} given Y0) | -0.0798 (0.0004) |
| ignorability given Y0 | 0.0998 (0.0002) |
Confirms: DICE unbiased where his DIDM fails; his symmetric exception holds. Script /tmp/dice-cf-check2.R.
