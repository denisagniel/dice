# deep-consultant — factor-model (interactive FE) stable bias (2026-12-01)

Model Y_it(0) = alpha_i + lambda_t + gamma_i f_t + u_it, stationary Gaussian u, selection on (alpha, gamma, interior lags).
Generalized proof (derived, unaudited): theta(s) = c_s' d_s, c_s = z_s - b'Z^(s), M_s = Z^(s)'Sigma^{-1}Z^(s).
Sufficient for exact SB: M_0 = M_1 and c_0 = c_1 (any selection on alpha, gamma, interior lags).
T=2, AR(1) phi: f_0 = f_{-2} and f_1 - phi f_0 = f_0 - phi f_{-1}. Knife-edge in f; not a natural class.
- Common stationary f: SB only ex ante (averaged over macro paths); not exact given the path.
- Harmonic factors with loadings indep of selection fold into u -> existing Gaussian proposition applies.
- Lost C2 explained: selection on lags only (no direct gamma) = selection on observables -> ignorability holds.
- Deterministic f with M_s ~ T Qbar: theta = O(1/T); SB violation O(|q_1 - q_0|/T) + O(T^-2).
Verdict: supports a remark/short subsection, NOT "SB is the SC assumption". SC justified by T -> infinity;
DICE with short windows exact only if quasi-differenced factor is stable around t=0.

## Main-session check (tilt design, OLS exact, T=2, phi=0.5, alpha|A~N(0.2A,1), gamma|A~N(0.8A,1), 20 reps x 2e6)
| f path | theta1 | theta0 | SB gap (se) | PT gap |
|---|---|---|---|---|
| exact (0,1,0,-0.5) | -0.1797 | -0.1802 | 0.0006 (0.0004) | -0.3997 |
| neg_c (f_1=-0.2) | -0.0757 | -0.1802 | 0.1045 | -0.1597 |
| neg_M (f_{-2}=0.5) | -0.1797 | -0.2820 | 0.1024 | -0.3997 |
Note: with symmetric shifts (0.5,0.5) theta was ~0 (ignorability coincidentally held) — use asymmetric shifts.
Script: explorations/2026-11-30_sb-gaussian-latent/scripts/factor-tilt-check.R
