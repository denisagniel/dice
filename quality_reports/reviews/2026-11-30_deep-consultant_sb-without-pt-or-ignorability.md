# deep-consultant — DGPs where PT and ignorability fail but stable bias holds (2026-11-30)

Key idea: shift-invariance forces PT, so SB needs another invariance.

## R (headline candidate): reflection symmetry
Y_t(0) = alpha_i + lambda_t + h_t(X) + u_t; u stationary Gaussian, indep of (alpha, X, eta).
A = f(X, alpha, detrended Y_{-j}, j in J, eta), J subset {1..T-1}, J = T - J, f symmetric under j <-> T-j.
Then SB holds: theta(1) = theta(0) = (1 - b'1) Theta_alpha, b = stationary one-step predictor.
Proof: forward-prediction step reduces theta to alpha-imputation bias; Gaussian time-reversibility +
mirror-symmetric selection give equal laws of (alpha, X, A, reversed W_0) and (alpha, X, A, W_{-1}).
T=2: every interior-lag selection qualifies (C1 story + latent alpha). Channels separate:
selection on alpha -> ignorability bias; selection on lag -> PT bias.
Design R-G closed form (T=2, AR(1) rho, tau2): theta = (1-rho^2)(d_alpha - tau2 d_nu)/(2tau2+1+rho);
PT gap = rho(rho-1) d_nu. Gaussianity used twice (prediction, reversibility); substantive.

## M (companion): arm-level shift in transition equation
Y_t(0) = g_t(Y_{t-1..t-p}, X) + kappa(X) A + e_t, E[e_t | past, X, A] = 0, p <= T.
theta(1) = theta(0) = E[kappa(X)|A=1]; PT fails unless arms at steady-state gap.
Covers group-specific trend + random-walk shocks. Risk: referee says "assumes conclusion".

## Not generic
- Deterministic unit trends Y = alpha + gamma t + eps: SB violation = w * DiD bias, w = s2/(s2 + T tau2);
  approximate only. Unit-level slopes: SB on a hypersurface only.
- Increment equivariance: exact only in M with phi=1.
- C2 (lost) per session note was interior-lag + loadings -> would give theta=0, not the target.

## Gaps flagged by consultant
General-T closed form for R; asymmetric J and non-Gaussian u failures unshown; strict positivity
fails in Gaussian designs (use bounded link); novelty vs literature unchecked; Weiss (1975) cited from memory.

## Verification (main session, 2026-11-30)
R-G Monte Carlo, 40 reps x n=2e6, control-arm OLS (correctly specified):
theta1 = 0.3212, theta0 = 0.3214, gap = -0.0003 (se 0.0003, z = -0.77); target theta 0.3214.
Single draw n=4e6: PT gap 0.127 (target 0.125); beta = (0.143, 0.642) (target 0.1429, 0.6429).
Script: /tmp/dice-rg-reps.R (to be moved into explorations/ if kept).
