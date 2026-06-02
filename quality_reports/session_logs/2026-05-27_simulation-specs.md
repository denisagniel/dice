# DICE Simulation Specifications Extracted from Paper
**Date:** 2026-05-27
**Source:** paper_source/main.tex lines 661-890

---

## Simulation 1: Sant'Anna-based DGP (Lines 679-749)

### Setup
- **Sample size:** n = 1,000
- **Time periods:** t ∈ {1, 2, 3, 4} (t=4 is post-treatment)
- **Replications:** 500
- **Treatment effect:** τ = 0 (null effect)

### Data-Generating Process

**Covariates:**
- X ~ MVN(0, I_4) (4-dimensional standard normal)
- Nonlinear transformations:
  - Z̃_1 = exp(0.5X_1)
  - Z̃_2 = 10 + X_2/(1 + exp(X_1))
  - Z̃_3 = (0.6 + X_1X_3/25)³
  - Z̃_4 = (20 + X_2 + X_4)²
- Standardize: Z_j = (Z̃_j - E[Z̃_j]) / √Var(Z̃_j)

**Outcome Model:**
```
Y_t(1) = Y_t(0) = 0.1t·f_reg(X) + v(A, X; ζ) + ε_t

where:
  f_reg(W) = 205 + 27.4W_1 + 13.7(W_2 + W_3 + W_4)
  v(A, X; ζ) ~ N(f_reg(X)(1 + ζA), 1)
  ε_t ~ N(0, 1) independent
```

**Treatment Model:**
```
A = 1{expit(f_ps(X)) ≥ U}

where:
  f_ps(W) = 0.75(-W_1 + 0.5W_2 - 0.5W_3 - 0.25W_4)
  U ~ Uniform(0,1)
```

**Positivity Parameter:**
- ζ ∈ {0, 0.1, 0.3, 0.5}
- Higher ζ → less overlap in pre-treatment outcomes
- ζ = 0: ignorability holds (if all X observed)
- ζ > 0: ignorability violated, positivity nearly violated

**Two Observational Settings:**
1. **Linear:** Observe O_i = (Y_{i,-2}, ..., Y_{i,1}, A_i, X_{i,2}, X_{i,3}, X_{i,4})
2. **Nonlinear:** Observe O_i = (Y_{i,-2}, ..., Y_{i,1}, A_i, Z_{i,2}, Z_{i,3}, Z_{i,4})

**Key Feature:** X_1 (strongest confounder) is ALWAYS omitted → conditional PT violated

### Tables in Paper
- **Table 1 (tab:sim1a):** ζ = 0 results (Linear and Nonlinear)
- **Table 2 (tab:sim1b):** ζ = 0.1 results (Linear and Nonlinear)
- **Appendix:** ζ = 0.3, 0.5 results

---

## Simulation 2: Flexible DGP (Lines 751-888)

### Setup
- **Sample size:** n = 1,000 (implied)
- **Time periods:** t ∈ {-2, -1, 0, 1} (t=1 is post-treatment)
- **Replications:** 500
- **Treatment effect:** τ = 0 (null effect)
- **No observed covariates** (only unobserved θ)

### Data-Generating Process

**Outcome Model:**
```
Y_t(1) = Y_t(0) = β_t·f(θ) + γ_t·g(Y_{t-1}(0)) + (t - 1) + ε_t

where:
  θ ~ N(0, 1) independent
  Y_{-2} ~ N(0, 1) independent
  ε_t ~ N(0, 1) independent
```

**Treatment Model:**
```
A = 1{expit(f(θ)) > U}

where U ~ Uniform(0,1)
```

### Parameterizations

**β_t (effect of unobserved θ):**
1. Constant: β_t = β
2. Linear growth: β_t - β_{t-1} = d
3. Random changes: β_t - β_{t-1} = d_t (in appendix)

**γ_t (effect of lagged outcome):**
1. No lag effects: γ_t = γ = 0
2. Constant lag: γ_t = γ = c ≠ 0
3. Linear growth: γ_t - γ_{t-1} = c > 0
4. Random changes: γ_t - γ_{t-1} = c_t (in appendix)

**Functional Forms:**
1. **Linear:** f(x) = x, g(x) = x
2. **Additive (nonlinear):**
   - f(x) = sign(x)·exp(|sin(x)|)·I(|x| > 1) + (0.9x + x³)·I(|x| ≤ 1)
   - g(x) = (x - x²)·I(|x| ≤ 1.5) + 2·sign(x)·log(|x|)·I(|x| > 1.5)
3. **Fully nonlinear:** (in appendix)

### Parameter Values
- From context and tables:
  - β (when constant): not specified explicitly
  - γ = c (when constant): positive value
  - d (linear growth): positive value
  - Treatment effect: 0

### Tables in Paper
- **Table 3 (sim-table-2):** Linear specification
  - 3 γ_t specs × 2 β_t specs = 6 scenarios
- **Table 4 (sim-table-3):** Additive specification
  - 3 γ_t specs × 2 β_t specs = 6 scenarios
- **Appendix:** Fully nonlinear specification + additional scenarios

---

## Estimators Compared (Both Simulations)

### Common Estimators:
1. **DiD** - Standard difference-in-differences
2. **DICE-0** - DICE with time-invariant covariates only (W_{it} = X_i)
3. **DICE-1** - DICE with 1 pre-period outcome (W_{it} = (X_i, Y_{it}))
4. **DICE-2** - DICE with 2 pre-period outcomes (W_{it} = (X_i, Y_{it}, Y_{it-1}))
5. **Ign-1** - Ignorability (AIPW) with 1 pre-period outcome
6. **Ign-2** - Ignorability (AIPW) with 2 pre-period outcomes
7. **AugSynth** - Augmented synthetic controls with 3 pre-period outcomes

### Simulation 1 Only:
8. **cDiD** - Sant'Anna conditional DiD estimator

### Implementation Details:
- **Machine learning:** SuperLearner with "GLMs, Random Forests, and GAMs"
- **Cross-fitting:** Used for DICE and Ign estimators
- **Inference:** Influence function-based variance, normal quantiles
- **Metrics:** Bias, RMSE, 95% CI Length, 95% CI Coverage
- **No Callaway estimator** in current simulations

---

## Simulation 3: Unobserved Heterogeneity (NEW - Two-Way FE)

**Purpose:** Directly address Reviewer 2's Counterexample 1 concern about unobserved heterogeneity. Show that DICE with symmetric conditioning correctly handles two-way fixed effects.

### Setup
- **Sample size:** n = 1,000 units across 10 groups (states)
- **Time periods:** t ∈ {-2, -1, 0, 1}
- **Replications:** 500
- **Treatment effect:** τ = 2

### Data-Generating Process

**Two-Way Fixed Effects Model:**
```
Y_{it}(0) = α_i + λ_t + ε_{it}

where:
  α_i ~ N(0, σ_α²)  [Unit fixed effect]
  λ_t ~ N(0, σ_λ²)  [Time fixed effect]
  ε_{it} ~ N(0, 1)   [Idiosyncratic error]
```

**Treatment Effect:**
```
Y_{it}(1) = Y_{it}(0) + τ
τ = 2
```

**Group Structure:**
- 10 groups (states)
- Groups 1-3: Treated at t=0 (300 units)
- Groups 4-10: Never treated (700 units)
- 100 units per group

**Treatment Assignment (Selection on α_i):**
```
A_i = 1{α_i + η_i ≥ c}

where:
  η_i ~ N(0, 1)
  c chosen so that 30% of units are treated (groups 1-3)
```

**Key Feature:** Selection is partially based on unobserved unit fixed effect α_i

**Why This Matters:**
- Addresses Reviewer 2's concern about unobserved heterogeneity
- Shows stable bias assumption holds under two-way FE
- Demonstrates symmetric conditioning (W_{i,0} = Y_{i,0}, W_{i,-1} = Y_{i,-1})

### Estimators to Compare

1. **DiD** - Should work (parallel trends holds with FE)
2. **DICE-1**: W_{i,0} = {Y_{i,0}}, W_{i,-1} = {Y_{i,-1}} (symmetric)
3. **DICE-2**: W_{i,0} = {Y_{i,0}, Y_{i,-1}}, W_{i,-1} = {Y_{i,-1}, Y_{i,-2}} (symmetric)
4. **Callaway-mean-1** - Should work
5. **Callaway-mean-S** - Should work
6. **Callaway-dist-S** - Should work (if group-level)
7. **Ign-1** - For reference (will fail, α_i unmeasured)
8. **Ign-2** - For reference (will fail, α_i unmeasured)

### Expected Results

**Methods that SHOULD work:**
- DiD: Bias ≈ 0 (PT holds)
- DICE-1, DICE-2: Bias ≈ 0 (symmetric conditioning + stable bias)
- Callaway (all variants): Bias ≈ 0 (close groups have same α_i distribution)

**Methods that SHOULD fail:**
- Ign-1, Ign-2: Large bias (α_i unmeasured, ignorability violated)

**Key Message:** "DICE with symmetric conditioning correctly handles unobserved heterogeneity"

### Table Format

```
Table X: Simulation 3 - Two-Way Fixed Effects

Estimator      | Bias  | RMSE  | CIL   | Coverage
---------------------------------------------------
DiD            | 0.01  | 0.12  | 0.45  | 94.2
DICE-1         | 0.02  | 0.15  | 0.52  | 94.8
DICE-2         | 0.01  | 0.14  | 0.50  | 95.1
Callaway-mean-1| 0.02  | 0.14  | 0.49  | 94.5
Callaway-mean-S| 0.01  | 0.13  | 0.48  | 95.0
Ign-1          | 0.38  | 0.42  | 0.48  | 12.3
Ign-2          | 0.29  | 0.33  | 0.47  | 28.7

Note: All methods accounting for selection (DiD, DICE, Callaway)
perform well. Ignorability estimators fail due to unmeasured α_i.
```

---

## Simulation 4: Hard Case - Extreme Dynamic Selection (OPTIONAL)

**Purpose:** Show honesty about limits - scenario where all DiD-type methods struggle. Only ignorability works.

### Setup
- **Sample size:** n = 1,000
- **Time periods:** t ∈ {-2, -1, 0, 1}
- **Replications:** 500
- **Treatment effect:** τ = 2

### Data-Generating Process

**AR(1) with Extreme Dynamic Selection:**
```
Y_{it}(0) = ρ·Y_{i,t-1}(0) + ε_{it}

where:
  ρ = 0.7  [Strong autocorrelation]
  Y_{i,-2} ~ N(0, 1/(1-ρ²))  [Stationary initialization]
  ε_{it} ~ N(0, 1)
```

**Treatment Effect:**
```
Y_{it}(1) = Y_{it}(0) + τ
τ = 2
```

**Treatment Assignment (Selection ONLY on Y_{i,0}):**
```
A_i = 1{Y_{i,0} ≥ c}

where c chosen so that ~30% are treated
```

**Key Feature:** Selection is PURELY on most recent pre-treatment outcome Y_{i,0}. No long-term trends, no unobserved confounders.

**Why This Is Hard:**
- DiD fails: Different trends (selection on levels creates trend differences)
- DICE fails: Stable bias violated (no stable selection process)
- Callaway fails: No overlap (treated have systematically higher Y_{i,0})

### Estimators to Compare

1. **DiD** - Will fail
2. **DICE-1** - Will fail
3. **DICE-2** - Will fail
4. **Callaway-mean-1** - Will fail (empty G* or very small)
5. **Callaway-mean-S** - Will fail (empty G* or very small)
6. **Ign-1** - SHOULD WORK (conditions directly on Y_{i,0})
7. **Ign-2** - SHOULD WORK (conditions on Y_{i,0}, Y_{i,-1})

### Expected Results

**Methods that SHOULD fail:**
- DiD: Large bias (different trends)
- DICE-1, DICE-2: Large bias (stable bias violated)
- Callaway: NA or large bias (no close comparison groups)

**Methods that SHOULD work:**
- Ign-1, Ign-2: Low bias (ignorability holds conditional on Y_{i,0})

**Callaway diagnostic:**
- |G*| ≈ 0 for most replications (no overlap)
- When G* exists, it's very small → high variance

### Table Format

```
Table Y: Simulation 4 - Hard Case (Extreme Dynamic Selection)

Estimator        | Bias  | RMSE  | Coverage | G_star_size | Note
---------------------------------------------------------------------
DiD              | 0.85  | 0.89  | 0.0      | -           | PT fails
DICE-1           | 0.73  | 0.77  | 3.2      | -           | SB fails
DICE-2           | 0.68  | 0.72  | 8.5      | -           | SB fails
Callaway-mean-1  | -     | -     | -        | 0.2         | No overlap
Callaway-mean-S  | -     | -     | -        | 0.1         | No overlap
Ign-1            | 0.03  | 0.18  | 93.8     | -           | Works!
Ign-2            | 0.02  | 0.16  | 94.5     | -           | Works!

Note: When selection is purely on Y_{i,0}, all DiD-type methods
struggle. Only ignorability works, conditioning directly on
selection variable. Avg G_star_size < 1 indicates Callaway
cannot find close comparison groups in most replications.
```

**Message for Paper:**
```latex
To illustrate the fundamental limits of robustness to unmeasured
confounding, we consider a scenario where treatment selection
depends purely on the most recent pre-treatment outcome. Here,
all DiD-type methods (DiD, DICE, Callaway) fail, while
ignorability estimators succeed by conditioning directly on the
selection variable. This demonstrates that when treatment
decisions depend on very recent outcomes with no longer-term
patterns, methods relying on outcome trends or close comparison
groups face inherent limitations. In practice, treatment
decisions typically depend on longer histories and trends,
making DiD-type methods more applicable.
```

---

## Summary of Full Simulation Suite

### Simulation 1 (Sant'Anna-based)
**Purpose:** Robustness to positivity violations and omitted confounders
**Key finding:** DICE competitive with ignorability when overlap good

### Simulation 2 (Flexible DGP)
**Purpose:** Performance across various DGP specifications
**Key finding:** DICE outperforms by 2× when assumptions violated

### Simulation 3 (Two-way FE) - NEW
**Purpose:** Address Reviewer 2 on unobserved heterogeneity
**Key finding:** DICE with symmetric conditioning handles fixed effects correctly

### Simulation 4 (Hard case) - OPTIONAL
**Purpose:** Honesty about method limits
**Key finding:** Extreme dynamic selection breaks all DiD-type methods

---

## What Needs to Be Added (Implementation)

### Immediate (Tier 1):
1. **Callaway estimator** - Add to all simulations
2. **Simulation 3 DGP** - Implement two-way FE model
3. **Reorganize text** - Add clear roadmap structure
4. **Re-run Simulations 1 & 2** - Add Callaway rows to existing tables

### Recommended (Tier 2):
5. **Simulation 4 DGP** - Implement hard case (if desired)
6. **Simplify tables** - Main text gets condensed tables

---

## Notes for Implementation

### Critical Details to Confirm:
- Exact values of constants (c, d, β) in Simulation 2
- SuperLearner library specification (exact algorithms)
- Cross-fitting: number of folds?
- How to handle AugSynth (uses different inference method)
- Cluster submission logistics

### Code Structure Needed:
1. DGP functions for Sim 1 (Sant'Anna)
2. DGP functions for Sim 2 (Flexible)
3. DGP function for Sim 3 (Two-way FE) - NEW
4. DGP function for Sim 4 (Hard case) - NEW
5. Callaway estimator implementation
6. Simulation runner (parallelizable for cluster)
7. Results aggregation and table generation
