# plan-critic — story Level 3 (2026-12-01)

Verdict: fix first.
1. C5 "Sims 1-3 have": no existing sim puts selection on interior lags (C3) or Y_0 (C4). Sim 1 = time-varying loading
   (approximate SB only); Sim 2 selects on theta with non-stationary start, nonlinear f,g ("not under the required
   assumptions", main.tex:678); Sim 3 = TWFE alpha-selection (C2) but staggered; text says SB "may not hold exactly"
   (main.tex:757,761), contradicting C2.
2. C5 "change the applied conclusion": application window is t-2, t-1, t (main.tex:799) => T=1, no interior lag; C3
   cannot apply. 5.14 (year before) vs 3.71 fits selection on prior-year quality = C4 boundary. [Verified by main session.]
3. C5 need (two-lag, CF designs) conflicts with "no new runs"; exact large-n checks exist (dice-symdid.R, dice-cf-check2.R).
4. Level 2 S2 has no claim -> add C0 (CF Thm 1-2; DICE -0.0004 vs DIDM -0.0798; two-lag sym DiD -0.33/-0.18).
5. C1: identification is an unnumbered sentence (main.tex:202-209); "Proposition 1" label collision with TWFE prop;
   overlap on W_{-1} not in Asm 3 (main.tex:182-183); W=X case is treated-weighted cPT, not equivalent to Asm 5.
6. Long-panel SC supports no Level 2 sentence; factor-model result lost; label "C2" collides.
7. C3 "symmetric DiD fails" only with >=2 selection lags; PT/ignorability failure is existential (part (b)).
8. C4: no non-stationary counterexample on disk (random-walk M holds); "unit-level dynamics" = NC3 in model M;
   non-Gaussian only ~2%; NC2/NC3 scripts not on disk; ex:mean-reversion undefined (main.tex:291).
9. main.tex still sells estimator (abstract l.67, contributions l.79-81, RMSE races l.582/596/687, app. "main result" l.830).
10. C2 does not cover staggered Sim 3; R2 latent-heterogeneity coverage unverified.
11. Claims exceed one line; C5 packs three.

Suggested revision: C0 (same-lag / symmetric designs fail, DICE does not), C1 (identification, informal, need numbered
prop + W_{-1} overlap), C2 (TWFE, need supplement proof + staggered corollary), C3 (Gaussian, need audit + two-lag
example), C4 (boundary Y_0 0.43; unit-level heterogeneity; ~2% non-Gaussian), C5 (regrouped sims illustrate C2;
application reverses naive estimate, valid only absent selection on latest-year quality).

## proof-auditor (2026-12-01)
Declined: requires a verbatim bundle, not file pointers; also refused to audit a condensed proof. Full version of record
now saved at explorations/2026-11-30_sb-gaussian-latent/gauss-stable-bias-proof.tex. Auditor confirmed the identity
E[U 1{V>0}] = Cov(U,V)/(sd(V) sqrt(2 pi)) for centred Gaussians; predicted PT gap -1/(15 sqrt(pi)) = -0.03761 at phi=1/2.
