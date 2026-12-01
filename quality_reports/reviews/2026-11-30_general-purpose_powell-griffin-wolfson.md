# Full read — Powell, Griffin & Wolfson (RAND WR-A2887-1, 2023), vs DICE and the SB result

Verdict: low overlap with DICE framework; none with the candidate result.
- LOM = penalized linear regression of post outcomes on all lags among controls; imputes treated counterfactual.
  Identifies under conditional mean independence given lags (p.14). = a special case of DICE's tau^ign, no debiasing.
- Pre-period placebos used only as diagnostic; nonzero placebo read as failure (LAWA, Mariel, p.23). DICE subtracts it.
- No identification theory; ESS argument (p.10). Real-data placebo simulations (Prop 99, CPS); 6 applications.
- Do not cite Agniel/DICE; DICE bib has no Powell entry.
Useful for DICE: concrete tau^ign instance; the "placebo as screen vs bias to subtract" contrast is illustrated by their
own applications; RAND LDV lineage (Griffin et al. 2021, Schell et al. 2018, Cefalu et al. 2021).
Suggested sentence: "Powell, Griffin and Wolfson (2023) impute counterfactuals by regressing post-period outcomes on
all lagged outcomes among controls (a penalized version of tau^ign) under conditional mean independence given those
lags. DICE instead allows this lagged-outcome ignorability estimand to be biased, and removes the bias by subtracting
its pre-period analogue under stable bias."
Unchecked: whether since published.
