# prior-art-scout — Ghanem, Sant'Anna & Wüthrich (arXiv 2203.09001v15, Jul 2026), full text vs SB result

Verdict: our result is NEW relative to GSW. GSW study PT for DiD only; no ignorability/lagged-outcome
estimator bias, no SB, no pre/post equality of that bias.
Closest: Sec 4.3 benchmark Δsel_post = (scale) Δsel_pre — a user-chosen sensitivity benchmark for one DiD bias
component, assumed not derived. Cor 3.6 (alpha-only selection: PT iff time homogeneity) and Cor 3.7 (lag
selection: PT iff martingale) imply the PT half of our channel claim qualitatively. Fig 1 Gaussian illustrations
study PT only; (b) allows time-varying alpha loading (we exclude; NC3 shows heterogeneity breaks SB).
No contradiction. Tensions: their "robust for all g in class" philosophy — answer that SB holds for all selection
functions of (alpha, interior lags). Remark 3.3/fn 18: Ding-Li bracketing needs stationarity.

Do not claim: DiD unbiased under alpha-only selection (Cor 3.6); martingale condition (Cor 3.7); pre-period
benchmark of a post-period bias component (Sec 4.3).

Draft citing sentence: "Ghanem, Sant'Anna and Wüthrich (2026) characterize when parallel trends holds under classes
of selection mechanisms ... and propose benchmarking the post-period selection component of DiD bias by its
pre-period analogue; they do not study the bias of estimators that condition on lagged outcomes, nor the case where
parallel trends and ignorability both fail."

Newly surfaced, unread, must check:
- Chabé-Ferret (2025) WP "Should we combine difference in differences with conditioning on pre-treatment outcomes?" — directly DICE's question.
- Chabé-Ferret (2015) JoE 185(1).
- Ghanem, Sant'Anna, Wüthrich (2026) AEA P&P 116:64-69 "When should pre-trends be parallel?"
- Marx, Tamer, Tang (2024) JPE Micro 2(1):129-171 (dynamic choice; compare to Companion M).
