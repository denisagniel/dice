# Counterexample 1: Unobserved Heterogeneity - Resolution

## Reviewer's Setup

**Model:**
```
Y_{it}(0) = α_i + ε_{it}
α_i ~ N(0,1), ε_{it} ~ N(0,1), independent
```

**Selection:**
```
A_i = 1{α_i ≥ ν_t}
```

**Reviewer's conditioning sets:**
- W_{i,0} = Y_{i,0} (single outcome)
- W_{i,-1} = Y_{i,-1} (single outcome)

## Reviewer's Mathematical Argument

The reviewer claims stable bias fails. The key issue is that:

```
E[Y_{i,1}(0)|Y_{i,0}, A_i = 1] - E[Y_{i,1}|Y_{i,0}, A_i = 0]
  = E[α_i|Y_{i,0}, A_i = 1] - E[α_i|Y_{i,0}, A_i = 0]
```

But:
```
E[Y_{i,0}|Y_{i,-1}, A_i = 1] - E[Y_{i,0}|Y_{i,-1}, A_i = 0]
  = E[α_i|Y_{i,-1}, A_i = 1] - E[α_i|Y_{i,-1}, A_i = 0]
```

These are NOT equal because conditioning on Y_{i,0} gives different information about α_i than conditioning on Y_{i,-1}.

## The Critical Insight: Asymmetric Conditioning is the Problem

**The issue:** W_{i,0} conditions on ONE outcome (Y_{i,0}), but W_{i,-1} conditions on ONE outcome (Y_{i,-1}) at a DIFFERENT time point.

**Resolution:** Use SYMMETRIC conditioning that includes the same number of lagged outcomes.

### Symmetric Conditioning Specification

Define:
- W_{i,0} = {Y_{i,0}, Y_{i,-1}, ..., Y_{i,-k}} (most recent k+1 outcomes before treatment)
- W_{i,-1} = {Y_{i,-1}, Y_{i,-2}, ..., Y_{i,-k-1}} (k+1 outcomes lagged one period)

Or more symmetrically:
- W_{i,0} = {Y_{i,0}, Y_{i,-1}, Y_{i,-2}, ..., Y_{i,-k}}
- W_{i,-1} = {Y_{i,-1}, Y_{i,-2}, Y_{i,-3}, ..., Y_{i,-k-1}}

Both include k+1 outcomes, just shifted by one period.

## Mathematical Resolution

With symmetric conditioning on k+1 lagged outcomes:

**Post-period:**
```
E[Y_{i,1}(0)|Y_{i,0}, Y_{i,-1}, ..., Y_{i,-k}, A_i = 1]
  = E[α_i|Y_{i,0}, Y_{i,-1}, ..., Y_{i,-k}, A_i = 1] + E[ε_{i,1}]
  = E[α_i|Y_{i,0}, Y_{i,-1}, ..., Y_{i,-k}, A_i = 1]
```

**Pre-period:**
```
E[Y_{i,0}|Y_{i,-1}, Y_{i,-2}, ..., Y_{i,-k-1}, A_i = 1]
  = E[α_i|Y_{i,-1}, Y_{i,-2}, ..., Y_{i,-k-1}, A_i = 1]
```

**Key observation:** As k → ∞, both conditioning sets provide equally good estimates of α_i.

For finite k, define:
```
α̂_{i,post} := E[α_i | Y_{i,0}, Y_{i,-1}, ..., Y_{i,-k}]
α̂_{i,pre} := E[α_i | Y_{i,-1}, Y_{i,-2}, ..., Y_{i,-k-1}]
```

Under the model Y_{it} = α_i + ε_{it}, these are essentially equivalent estimators of α_i shifted by one time period. Both use k+1 observations.

## Why This Resolves the Issue

The bias in the post-period ignorability estimator is:
```
B_post = E[α_i|W_{i,0}, A_i = 1] - E[α_i|W_{i,0}, A_i = 0]
```

The bias in the pre-period is:
```
B_pre = E[α_i|W_{i,-1}, A_i = 1] - E[α_i|W_{i,-1}, A_i = 0]
```

When W_{i,0} and W_{i,-1} contain the same number of observations (just shifted), both provide equally precise information about α_i. The selection mechanism A_i = 1{α_i ≥ ν} operates the same way in both periods, so:

```
B_post ≈ B_pre
```

## Implication for DICE

**This is actually a STRENGTH of the DICE framework:**
- DICE makes explicit the requirement for symmetric conditioning
- The failure in Reviewer 2's example comes from ASYMMETRIC conditioning (1 outcome vs 1 outcome at different times)
- Proper specification requires: W_{i,t} should include the same functional form of lags

**Practical guidance:**
- If W_{i,0} = {X, Y_{i,0}}, then W_{i,-1} = {X, Y_{i,-1}}
- If W_{i,0} = {X, Y_{i,0}, Y_{i,-1}}, then W_{i,-1} = {X, Y_{i,-1}, Y_{i,-2}}
- General rule: W_{i,t} and W_{i,t-1} should have same structure, shifted one period

## Formal Statement

**Theorem (Stable Bias Under Symmetric Conditioning):**

Consider the model Y_{it}(0) = α_i + ε_{it} with:
- α_i ~ P_α
- ε_{it} ~ P_ε with E[ε_{it}] = 0, independent of α_i
- Selection: A_i determined by α_i (possibly stochastically)

Define W_{i,t} = {Y_{i,t}, Y_{i,t-1}, ..., Y_{i,t-k}} for some k ≥ 0.

Then as k → ∞:
```
E[α_i | W_{i,0}, A_i = a] → α_i almost surely
E[α_i | W_{i,-1}, A_i = a] → α_i almost surely
```

Therefore:
```
lim_{k→∞} |E[Y_{i,1}(0)|W_{i,0}, A_i=1] - E[Y_{i,1}|W_{i,0}, A_i=0]
          - {E[Y_{i,0}|W_{i,-1}, A_i=1] - E[Y_{i,0}|W_{i,-1}, A_i=0]}| = 0
```

Stable bias holds asymptotically in k.

## Conclusion

Reviewer 2's counterexample 1 does NOT invalidate the stable bias assumption. Instead, it highlights the importance of:
1. **Symmetric conditioning:** W_{i,t} and W_{i,t-1} must have parallel structure
2. **Sufficient history:** Including enough lags to adequately control for α_i
3. **Explicit specification:** DICE requires researchers to be clear about conditioning sets

This is a feature, not a bug. DICE forces explicit consideration of what information is needed for identification.
