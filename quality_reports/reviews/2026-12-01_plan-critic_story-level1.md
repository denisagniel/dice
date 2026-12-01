# plan-critic — story Level 1 (2026-12-01)
Verdict: fix first. Draft: "Conditioning on outcome history and allowing unmeasured confounding are compatible: stable bias permits both, and holds under dynamic selection where parallel trends and ignorability both fail."
1. "holds under dynamic selection" overclaims: exact only for Gaussian stationary + latent effect + interior lags; fails for selection on Y_0 (the AE's likely example).
2. "holds" asserts a theorem not yet proved (numerical only).
3. "compatible" is false in general (Chabé-Ferret fixed-lag DIDM); only shifted windows make it so.
4. "permits both" is uncheckable.
5. Implicitly concedes estimator novelty (AE reason 2) — Denis should confirm.
6. Tension with "don't commit to one model".
Suggested: "Stable bias is a distinct identifying assumption: it holds in stationary Gaussian latent-effect models where parallel trends and ignorability both fail, including selection on earlier outcomes but not the latest."
