# Simulation Plan: DICE vs Callaway vs Standard Methods

## Goals

1. **Demonstrate when stable bias holds vs fails** (address Reviewer 2)
2. **Compare DICE and Callaway approaches** in various scenarios
3. **Show importance of symmetric conditioning** (address Reviewer 2's counterexample 1)
4. **Identify when each approach is preferred**

## Simulation Scenarios

### Scenario 1: Two-Way Fixed Effects (Both Should Work)

**DGP:**
```
Y_{it}(0) = α_i + λ_t + ε_{it}
α_i ~ N(0, σ_α^2)
λ_t ~ N(0, σ_λ^2)
ε_{it} ~ N(0, 1)
Treatment effect: τ = 2
```

**Selection mechanism:**
```
Multiple groups (e.g., G = 10 groups/states)
Groups 1-3 treated at t=3
Groups 4-10 remain control
Selection based on α_i + random component (so some heterogeneity)
```

**Pre-treatment periods:** t ∈ {1, 2}
**Post-treatment:** t = 3

**What to test:**
- ✓ Stable bias holds (by construction)
- ✓ Close comparison groups exist (can find untreated with similar pre-treatment means)
- ✓ Parallel trends holds

**Methods to compare:**
1. Standard DiD (unconditional)
2. Conditional DiD (on group effects, if observed)
3. DICE-0 (no lags)
4. DICE-1 (one lag: W_0 = {Y_0}, W_{-1} = {Y_{-1}})
5. DICE-2 (two lags: W_0 = {Y_0, Y_{-1}}, W_{-1} = {Y_{-1}, Y_{-2}})
6. Callaway (identify close comparison groups based on Y at t=2)
7. Ignorability (E[Y_3 | Y_2, Y_1, A])

**Expected results:**
- All methods should work reasonably well
- DiD most efficient (correct assumption, simplest)
- DICE and Callaway similar performance
- Ignorability may have higher variance (less restrictive assumption)

---

### Scenario 2: Dynamic Selection on Y_0 (Hard Case - Both Should Struggle)

**DGP:**
```
Y_{it}(0) = ρY_{i,t-1}(0) + ε_{it}
ρ = 0.7
ε_{it} ~ N(0, 1)
Treatment effect: τ = 2
```

**Selection:** A_i = 1{Y_{i,0} ≥ c} where c chosen so ~30% treated

**Periods:** t ∈ {-2, -1, 0, 1}

**What to test:**
- ✗ Stable bias fails (Reviewer 2's point)
- ✗ Parallel trends fails
- ✗ Close comparison groups don't exist (no overlap on Y_0)
- ✓ Ignorability works (if condition on Y_0)

**Methods:**
1. Standard DiD → Should fail
2. DICE → Should fail (stable bias violated)
3. Callaway close groups → Should fail (no overlap) OR fall back to LOU
4. Ignorability (E[Y_1 | Y_0, A]) → Should work

**Expected results:**
- DiD-type methods fail (trend differences)
- Ignorability works but requires strong assumption
- Demonstrates limits of both DICE and Callaway
- Honest about when approaches don't work

**Alternative version 3B:** Selection on TREND rather than level
```
A_i = 1{(Y_0 - Y_{-1}) ≥ c}
```
This might allow for close comparison groups and stable bias!

---

### Scenario 5: Moderate Overlap vs Perfect Matching

**DGP:** Two-way FE as in Scenario 1

**Vary:** How "close" comparison groups are
- **Setting A:** Perfect matches available (α_i distributions identical)
- **Setting B:** Good overlap but distributions differ somewhat
- **Setting C:** Limited overlap (extreme α_i values)

**What to test:**
- How does Callaway perform with different match quality?
- How does DICE perform with different overlap?
- Efficiency comparison

**Methods:**
1. DICE with standard DML
2. Callaway with exact matching threshold (only use groups with d_g < ε)
3. Callaway with relaxed matching (use all groups with any overlap)

**Expected results:**
- Setting A: Callaway very efficient (perfect matches)
- Setting B: Both work, DICE may be more efficient (uses all data)
- Setting C: Both struggle, high variance
- Demonstrates trade-off: exact matching vs estimation

---

## Simulation Design Details

### Common Parameters
- Sample size: n = 1000 units
- Replications: B = 1000
- Treatment effect: τ = 2 (moderate effect)
- Significance level: α = 0.05

### Metrics to Report
1. **Bias:** E[τ̂] - τ
2. **RMSE:** √(E[(τ̂ - τ)²])
3. **Coverage:** P(τ ∈ CI_{95%})
4. **Relative efficiency:** RMSE(method) / RMSE(oracle)

### Tables

**Table 1:** Scenario 1 (Two-way FE - all methods work)
- Rows: DiD, cDiD, DICE-0/1/2, Callaway, Ign
- Columns: Bias, RMSE, Coverage

**Table 2:** Scenario 2 (Asymmetric vs Symmetric conditioning)
- Rows: DICE-naive, DICE-corrected, Callaway
- Columns: Bias, RMSE, Coverage
- **Key point:** Show naive DICE fails, correction works

**Table 3:** Scenario 3 (Extreme dynamic selection - hard case)
- Rows: All methods
- Columns: Bias, RMSE, Coverage
- **Key point:** Honest about limitations

**Table 4:** Scenario 4 (Time-varying confounding - DICE advantage)
- Rows: All methods
- Columns: Bias, RMSE, Coverage
- **Key point:** Flexible ML advantage

**Table 5:** Scenario 5 (Overlap quality)
- Rows: DICE, Callaway (exact), Callaway (relaxed)
- Columns for each setting: Bias, RMSE, Coverage

### Computational Notes

**For Callaway implementation:**
- Need to operationalize "close comparison groups"
- Options:
  1. Exact matching: require distributions identical (KS test p > 0.05)
  2. Distance-based: use Wasserstein distance, threshold at d < ε
  3. Mean-matching: require |E[Y_{-1}|G=1] - E[Y_{-1}|G=g]| < δ

**For DICE implementation:**
- Use existing R package
- SuperLearner with: linear, random forest, XGBoost
- Cross-fitting with K=5 folds

---

## Code Structure

```
simulations/
├── 00_setup.R               # Load packages, set seed
├── 01_dgp_functions.R       # Data generation functions
│   ├── dgp_twfe()
│   ├── dgp_dynamic_selection()
│   ├── dgp_timevarying_confounding()
├── 02_estimation_methods.R  # Estimator functions
│   ├── est_did()
│   ├── est_dice()
│   ├── est_callaway_close_groups()
│   ├── est_ignorability()
├── 03_run_scenarios.R       # Main simulation loop
├── 04_analyze_results.R     # Create tables and plots
└── results/
    ├── scenario1_results.rds
    ├── scenario2_results.rds
    ...
```

---

## Timeline

1. **Week 1:** Implement DGPs and estimation methods
2. **Week 2:** Run Scenarios 1-3 (core results)
3. **Week 3:** Run Scenarios 4-5, create tables
4. **Week 4:** Write up results, integrate into paper

---

## Expected Insights

1. **Both DICE and Callaway can work** when assumptions met
2. **Symmetric conditioning is critical** for DICE (addresses Reviewer 2)
3. **Extreme dynamic selection is hard for everyone** (honest limitation)
4. **Trade-offs exist:** exact matching vs estimation, single vs multiple assumptions
5. **Context matters:** choice of method depends on data structure and application
