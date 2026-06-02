# Stable Bias Counterexamples Analysis
**Date:** 2026-05-26
**Purpose:** Respond to Reviewer 2's theoretical concerns about Assumption 4

## Reviewer 2's Counterexamples

### Counterexample 1: Unobserved Heterogeneity
**Model:** Y_{it}(0) = α_i + ε_{it}, where α_i ~ N(0,1), ε_{it} ~ N(0,1)
**Selection:** A_i = 1{α_i ≥ ν_t}

**Reviewer's claim:** Stable bias fails

### Counterexample 2: Dynamic Selection on Y_{i,0}
**Model:** Y_{i,t}(0) = ρY_{i,t-1}(0) + ε_{i,t}
**Selection:** A_i = 1{Y_{i,0} ≥ 0}

**Reviewer's claim:** Stable bias fails because E[ε_{i,0}|ρY_{i,-1} + ε_{i,0} ≥ 0] > 0

## Our Response Strategy

### Part A: Counterexample 1 - Resolution via Symmetric Conditioning
- Show that if W_{i,0} and W_{i,-1} include equal numbers of lagged outcomes, the issue resolves
- The asymmetry in the reviewer's setup is the problem, not the stable bias assumption itself

### Part B: Counterexample 2 - Universal Difficulty
- Selection purely on Y_{i,0} is hard for ALL methods
- Standard DiD also fails under this selection
- Show formally that this is a challenging identification problem generally

### Part C: When Stable Bias Holds
- Two-way fixed effects (already in paper)
- Time-varying confounding with stable structure
- Provide additional positive examples
