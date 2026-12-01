# derivation-checker — NC2/NC3 scripts and ex:mean-reversion (2026-12-01)

Verdict: errors found (fixed in drafts).
- main.tex:283 cites ex:mean-reversion for the wrong claim: C1 violates asmp:selection-twfe yet stable bias holds
  (sufficient, not necessary). Failure needs selection on Y_0 — added as second part of the example. Rewording drafted.
- C1 closed form: sign was wrong (DiD understates): PT gap = −(1−2δ)·2√(2/π)·γσ_ε²ρ(1−ρ)/√(1+γ²(σ_α²+σ_ε²));
  τ² = Var(Y_{-1}); bounded link δ needed for overlap (pure probit violates Assumption 3).
- In C1 both biases are zero (ignorability holds): C1 separates DICE from DiD, not from ignorability.
- Boundary variant: θ(1)=0, θ(0)=0.875, PT −0.415 — DICE bias −0.875 is worse than DiD's.
- NC2 reproduces exactly by quadrature: θ1 0.162229, θ0 0.158883, gap 0.003346 (2.1%), PT 0.1738; Gaussian control
  θ1 = θ0 = 0.223763.
- NC3 does not reproduce the earlier 0.0288: model M was never written down. Reconstructed M (T=2, A~Bern(0.4),
  Y_{-2}~N(−A,1), Y_t = 0.5A + 0.6Y_{t−1} + e) reproduces M exactly; NC3 with c_i~N(c_A, 0.5²): exact gap 0.0256
  (θ1 0.4256, θ0 0.4000), MC 0.0249 (se 0.0006). Quote 0.0256 and state the M spec.
Scripts: explorations/.../scripts/nc2-exact-quadrature.R, nc3-unit-intercepts.R, c1-mean-reversion.R.
LaTeX: explorations/.../ex-mean-reversion.tex.
