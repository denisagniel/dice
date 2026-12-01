# derivation-checker — numerical checks of R and M (2026-11-30)

Verdict: errors found (in our favour). Exact quadrature for m0 where nonlinear.

| Design | theta1 | theta0 | SB gap (z) | PT gap | Verdict |
|---|---|---|---|---|---|
| R-B (T=2, bounded link, strict positivity) | 0.2233 | 0.2235 | -0.0002 (-0.26) | 0.178 | SB holds |
| NC1 (T=3, J={1}, asymmetric) | 0.1977 | 0.1979 | -0.0002 (-0.42) | 0.176 | SB HOLDS (predicted fail) |
| Gaussian T=3, asymmetric two-lag selection | 0.1904 | 0.1904 | 0.0000 (0.01) | — | SB holds |
| M (phi=0.6) | 0.5002 | 0.5003 | -0.0001 | 0.324 | holds, all targets match |
| M random walk (phi=1) | 0.3005 | 0.2999 | 0.0006 (1.5) | 0.300 | holds |
| NC2 (non-Gaussian AR(1)) | 0.1629 | 0.1585 | reduced 0.0034 (36) | 0.175 | fails, ~2% of theta |
| NC3 (unit-level intercepts in M) | 0.4124 | 0.3836 | 0.0288 (31) | 0.324 | fails |

Correction to R: mirror symmetry is NOT needed. With Gaussian stationary u indep of alpha, control-arm
posterior of alpha depends on W only through (S = 1'Sigma^{-1}W, Y_J); law of (alpha, A, S_t, Y_J) is the same
for t=0,1 when J lies in the window overlap {-T+1..-1}. Gaussianity and a single common alpha still needed.

NC2 note: flexible spline fits carry ~1-2e-3 approximation error, same order as the true violation; use exact
quadrature in any simulation of this design.

## Boundary negative control (main session)
Gaussian, T=2, selection on alpha and Y_0 (outside window overlap), within-arm exact OLS, 20 reps x n=2e6:
theta1 = 0.3213, theta0 = -0.1074, SB gap = 0.4287 (se 0.0005), PT gap = 0.2498. SB fails badly. Script /tmp/dice-boundary.R.

Resulting scope: SB holds for Gaussian stationary noise + latent alpha + any selection on lags strictly inside
both windows; fails for selection on Y_0, non-Gaussian non-reversible noise (mildly), unit-level dynamics heterogeneity.
