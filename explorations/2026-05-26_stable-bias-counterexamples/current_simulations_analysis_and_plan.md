# Current Simulations Analysis & Enhancement Plan

## Current Simulation Setup

### DICE Conditioning Specifications (Line 805)

**Current implementation:**
1. **DICE-0:** W_{it} = X_i (time-invariant covariates only)
2. **DICE-1:** W_{it} = (X_i, Y_{it}) (covariates + one lag)
3. **DICE-2:** W_{it} = (X_i, Y_{it}, Y_{it-1}) (covariates + two lags)

**What this means:**
- W_{i,0} for DICE-1: (X_i, Y_{i,0})
- W_{i,-1} for DICE-1: (X_i, Y_{i,-1})
→ **SYMMETRIC!** Both include outcome at time t

- W_{i,0} for DICE-2: (X_i, Y_{i,0}, Y_{i,-1})
- W_{i,-1} for DICE-2: (X_i, Y_{i,-1}, Y_{i,-2})
→ **SYMMETRIC!** Both include current + one lag

**GOOD NEWS: Current DICE implementation IS using symmetric conditioning!**

This means we're already addressing Reviewer 2's counterexample 1 concern correctly.

---

## Current Simulation 1 (Sant'Anna-based)

### Setup:
- Based on Sant'Anna & Zhao (2020)
- n = 1000, 4 time periods
- **Key modification:** Omit one covariate (X_1) → violates conditional PT
- Varies overlap level (ζ ∈ {0, 0.1, 0.3, 0.5})

### DGP:
```
Y_t(0) = 0.1t·f_reg(X) + v(A,X;ζ) + ε_t
A = 1{expit(f_ps(X)) ≥ U}
```

### Key Results:
- **ζ=0:** Ignorability ≈ holds → Ign & DICE-1/2 work well
- **ζ=0.1:** Positivity near-violation → Ign fails badly, DICE-1 stays competitive with DiD

### What it shows:
✓ DICE competitive with Ign when ign holds
✓ DICE more robust than Ign when positivity stretched
✓ DiD/cDiD suffer from omitted variable bias

---

## Current Simulation 2 (Flexible DGP)

### Setup:
- n = 1000, 4 time periods (-2,-1,0,1)
- Single unobserved confounder θ
- Lagged outcomes can enter model
- No observed covariates (besides lags)

### DGP:
```
Y_t(0) = β_t f(θ) + γ_t g(Y_{t-1}(0)) + (t-1) + ε_t
A = 1{expit(f(θ)) > U}
```

### Variations:
- β_t: constant vs changing over time
- γ_t: {0, constant, linear growth, random}
- f,g: linear vs additive (nonlinear)

### Key Results:
- When γ=0 (no lag effects) & β constant → DiD best (as expected)
- All other cases → **DICE-1/2 outperform by factor of 2+ in RMSE**
- Ignorability fails (θ unmeasured)

### What it shows:
✓ DICE works when lagged outcomes proxy for unobserved confounding
✓ DICE handles time-varying effects
✓ Flexible ML gives advantage

---

## What's Missing (Relative to Reviewer Concerns)

### Critical Gaps:

1. **No explicit counterexample scenarios**
   - Reviewer 2 gave specific DGPs where stable bias fails
   - We don't directly simulate these
   - Need to show: naive spec fails, correct spec works

2. **No Callaway et al. comparison**
   - Concurrent work with very similar approach
   - Should compare in same simulations

3. **No "symmetric vs asymmetric conditioning" demonstration**
   - This is our key response to Reviewer 2's counterexample 1
   - Need explicit table showing this matters

4. **Limited transparency about when DICE fails**
   - Reviewer 3: "second simulation addresses violation" but not clear
   - Need explicit "hard case" scenario

---

## Enhancement Plan

### Priority 1: Address Reviewer 2's Counterexample 1 Directly (CRITICAL)

**New Simulation 3: Unobserved Heterogeneity with Asymmetric vs Symmetric Conditioning**

**DGP:**
```
Y_{it}(0) = α_i + λ_t + ε_{it}
α_i ~ N(0, σ_α²), λ_t ~ N(0, σ_λ²), ε_{it} ~ N(0,1)
Treatment effect: τ = 2
Selection: A_i = 1{α_i + η_i ≥ c} (mix of observed/unobserved)
```

**Multiple groups:** 10 states/groups, groups 1-3 treated at t=0, groups 4-10 control
**Periods:** t ∈ {-2, -1, 0, 1}

**Methods to compare:**
1. **DICE-naive:** W_{i,0} = Y_{i,0} ONLY, W_{i,-1} = Y_{i,-1} ONLY (asymmetric time points)
2. **DICE-1:** W_{i,0} = {Y_{i,0}}, W_{i,-1} = {Y_{i,-1}} (symmetric structure)
3. **DICE-2:** W_{i,0} = {Y_{i,0}, Y_{i,-1}}, W_{i,-1} = {Y_{i,-1}, Y_{i,-2}} (symmetric)
4. **Callaway:** Identify close comparison groups on Y_{-1}
5. **DiD, Ignorability** (for reference)

**Expected Results:**
- DICE-naive: Shows bias (confirms Reviewer 2)
- DICE-1/2: Works (shows our fix)
- Callaway: Works (if close groups exist)

**Key Table:** "Effect of Conditioning Specification on Bias"
| Method | Bias | RMSE | Coverage |
|---------|------|------|----------|
| DICE-naive | ~0.X | X.XX | <90% |
| DICE-1 | ~0.0X | X.XX | ~95% |
| DICE-2 | ~0.0X | X.XX | ~95% |

→ **This directly addresses Reviewer 2's concern!**

---

### Priority 2: Add Callaway et al. Estimator

**Implementation:**
```R
estimate_callaway <- function(Y_post, Y_pre, Y_prepre, A, G, ...) {
  # 1. For each untreated group g, compute distance to treated group
  #    based on pre-treatment outcome distribution
  #    Options:
  #      a) Wasserstein distance: d_g = W_2(F_Y|G=1, F_Y|G=g)
  #      b) Mean difference: d_g = |E[Y|G=1] - E[Y|G=g]|
  #      c) KS statistic: d_g = sup|F_Y|G=1(y) - F_Y|G=g(y)|

  # 2. Identify close comparison groups G*
  #    G* = {g : d_g < threshold}
  #    Or: G* = {g : KS test p-value > 0.05}

  # 3. Estimate ATT as weighted diff-in-diff
  #    τ = E[Y_post | G=1] - Σ w_g E[Y_post | G=g]
  #      - (E[Y_pre | G=1] - Σ w_g E[Y_pre | G=g])
  #
  #    where w_g = n_g / Σ_{g∈G*} n_g

  return(list(estimate = tau, se = se_tau, close_groups = G*))
}
```

**Key decisions:**
- **Distance metric:** Start with mean difference (simplest), optionally add Wasserstein
- **Threshold:** Set based on SD of Y_{-1}, e.g., threshold = 0.25·SD(Y_{-1})
- **Inference:** Bootstrap (resample groups)

**Add to all simulations:**
- Compare Callaway to DICE in every scenario
- Report which groups identified as "close"
- Show robustness to threshold choice

---

### Priority 3: Add "Hard Case" Scenario (Honest About Limits)

**New Simulation 4: Dynamic Selection on Y_0 (Counterexample 2)**

**DGP:**
```
Y_{it}(0) = ρY_{i,t-1}(0) + ε_{it}
ρ = 0.7, ε_{it} ~ N(0,1)
Treatment effect: τ = 2
Selection: A_i = 1{Y_{i,0} ≥ c}  (c chosen for ~30% treated)
```

**Periods:** t ∈ {-2, -1, 0, 1}

**Methods:**
1. DiD (should fail)
2. DICE-1/2 (should fail - stable bias violated)
3. Callaway close groups (should fail - no overlap)
4. Callaway LOU (should work - this is ignorability)
5. Ignorability (should work)

**Expected Results:**
- DiD, DICE, Callaway(close): All show bias
- Ignorability, Callaway(LOU): Work

**Key Message:** "When selection is purely on Y_0, all DiD-type methods struggle. Only ignorability (conditioning on Y_0) works, but requires strong assumption."

→ **Honest about when DICE doesn't work**

---

### Priority 4: Update Existing Simulations

**Simulation 1 enhancements:**
- Add Callaway estimator
- Clarify in text that DICE-1/2 use symmetric conditioning
- Note: "Our specification addresses concerns about asymmetric conditioning raised by reviewers"

**Simulation 2 enhancements:**
- Add Callaway estimator
- Add one scenario where stable bias clearly fails (for honesty)

---

## Implementation Timeline

### Week 1: Core Infrastructure
- [ ] Implement Callaway estimator function
- [ ] Test on simple DGPs
- [ ] Verify matches their theoretical results

### Week 2: New Simulations
- [ ] Implement Simulation 3 (counterexample 1)
- [ ] Generate results, create tables
- [ ] **Key deliverable:** Table showing naive vs correct specification

### Week 3: Integration
- [ ] Add Callaway to existing Simulations 1 & 2
- [ ] Implement Simulation 4 (counterexample 2 - hard case)
- [ ] Generate all figures and tables

### Week 4: Writing
- [ ] Update simulation section text
- [ ] Add discussion of when each method works
- [ ] Create response to reviewers referencing specific simulation results

---

## Proposed New Simulation Section Structure

### Section 6: Simulations

**6.1 Overview**
- Three complementary simulation studies
- Study 1: Sant'Anna-based (positivity violations)
- Study 2: Flexible DGP (various violations)
- **Study 3 (NEW):** Symmetric conditioning & Callaway comparison
- **Study 4 (NEW):** Hard case (honest about limits)

**6.2 Study 1** (current content, add Callaway)

**6.3 Study 2** (current content, add Callaway)

**6.4 Study 3: Importance of Symmetric Conditioning** (NEW)
- Directly addresses Reviewer 2's counterexample 1
- Table comparing naive vs correct DICE
- Callaway comparison

**6.5 Study 4: Limitations and Hard Cases** (NEW)
- Dynamic selection scenario (Reviewer 2's counterexample 2)
- Shows when all DiD-type methods fail
- Demonstrates importance of understanding assumptions

---

## Key Tables to Create

**Table 3.1: Effect of Conditioning Specification (NEW - Priority 1)**
| Method | Conditioning | Bias | RMSE | Coverage |
|---------|--------------|------|------|----------|
| DICE-naive | Asymmetric | X.XX | X.XX | XX% |
| DICE-1 | Symmetric | 0.0X | X.XX | 95% |
| Callaway | Close groups | 0.0X | X.XX | 95% |

**Table 4.1: Hard Case - Dynamic Selection (NEW - Priority 2)**
| Method | Assumption | Bias | RMSE | Note |
|---------|------------|------|------|------|
| DiD | PT | X.XX | X.XX | Fails |
| DICE | Stable bias | X.XX | X.XX | Fails |
| Callaway | Close groups | - | - | No overlap |
| Callaway | LOU | 0.XX | X.XX | Works (ign) |

**Updates to existing tables:**
- Add Callaway row to all current tables
- Add note about symmetric conditioning

---

## Questions for Discussion

1. **Simulation 3 Priority:**
   - Is this the most critical addition? (I think yes - directly addresses Reviewer 2)
   - Should this go in main text or supplement?
   - Recommendation: Main text, replace or complement current Sim 2

2. **Callaway Implementation Details:**
   - Which distance metric? (mean difference? Wasserstein?)
   - What threshold for "close"? (0.25 SD? p>0.05 on KS test?)
   - Recommendation: Start simple (mean difference), add robustness check

3. **Hard Case (Simulation 4):**
   - Include in main text or supplement?
   - How much detail on why it fails?
   - Recommendation: Supplement with reference in main text

4. **Effort vs Impact:**
   - Simulation 3: HIGH impact (addresses reviewer), MEDIUM effort
   - Adding Callaway: MEDIUM impact, MEDIUM effort
   - Simulation 4: LOW-MEDIUM impact (honesty), LOW effort
   - Total: ~2-3 weeks work

**Proceed with implementation?**
