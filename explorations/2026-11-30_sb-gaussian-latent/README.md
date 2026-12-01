# Stable bias under a Gaussian latent-effect model

Goal: a model where stable bias holds exactly while parallel trends and ignorability both fail.
Result: stationary Gaussian noise + common latent effect + selection on that effect and any lags inside both
windows. Proof draft in `gauss-stable-bias-proof.tex` (proof-auditor pending). Monte Carlo checks in `scripts/`.
Reviews: `quality_reports/reviews/2026-11-30_*` and `2026-12-01_*`.
