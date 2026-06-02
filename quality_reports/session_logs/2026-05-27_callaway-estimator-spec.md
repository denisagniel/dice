# Callaway et al. (2024) Estimator Specification
**Date:** 2026-05-27
**Paper:** "Beyond Parallel Trends: An Identification-Strategy-Robust Approach to Causal Inference with Panel Data"
**Authors:** Brantly Callaway, Derek Dyal, Pedro H.C. Sant'Anna, Emmanuel S. Tsyawo
**Source:** arXiv:2511.21977, December 1, 2025

---

## Core Concept

**Main Idea:** Instead of adjusting for unobserved heterogeneity using traditional panel data methods, select a subset of comparison groups that are "similar" to the treated group based on pre-treatment outcomes. Then compare treated outcomes to these "close comparison groups" in post-treatment periods.

**Key Innovation:** This approach is "identification-strategy-robust" — it works under multiple different identification strategies (DiD, change-in-changes, lagged outcome unconfoundedness) without needing to specify which one is correct.

---

## Mathematical Definition

### Close Comparison Groups (Primary Definition)

**Notation:**
- G = 1: treated group
- Ḡ: set of all available comparison groups
- t*₁: time period when group 1 first receives treatment
- Y_{t*₁-1}: outcome in period immediately before treatment

**Definition (Equation 1):**
```
G* = {g ∈ Ḡ : (Y_{t*₁-1} | G = 1) =^d (Y_{t*₁-1} | G = g)}
```

**Interpretation:** G* contains all comparison groups that have the SAME DISTRIBUTION of outcomes in the pre-treatment period as the treated group.

### Target Parameter

For comparison group g ∈ Ḡ:
```
τ_g = E[Y_{t*₁} | G = 1] - E[Y_{t*₁} | G = g]
```

**Theorem 1 (Main Result):** If G* is non-empty and any of these identification strategies hold:
- **(i) Difference-in-differences**
- **(ii) Lagged outcome unconfoundedness**
- **(iii) Change-in-changes**

Then: **τ_g = ATT_{t*₁}** for all g ∈ G*

**Implication:** We can use ANY close comparison group, and the comparison recovers the ATT under multiple identification strategies.

### Final Estimator (Equation 2)

When multiple close comparison groups exist:
```
τ = E[Y_{t*₁} | G = 1] - Σ_{g∈G*} w(g) · E[Y_{t*₁} | G = g]
```

where w(g) are weights, typically:
- Equal weights: w(g) = 1/|G*|
- Proportional to group size: w(g) = P(G = g | G ∈ G*)

---

## Alternative Definitions of Close Comparison Groups

### 3.1.1 Single Pre-Treatment Period

**One-period means:**
```
G*_mean(1) = {g ∈ Ḡ : E[Y_{t*₁-1} | G = 1] = E[Y_{t*₁-1} | G = g]}
```

**Note:** Weaker than G* (requires same MEAN, not same distribution)

### 3.1.2 Multiple Pre-Treatment Periods

For S ∈ {1, ..., t*₁ - 1}:

**Multiple-period means:**
```
G*_mean(S) = {g ∈ Ḡ : E[Y_{t*₁-j} | G = 1] = E[Y_{t*₁-j} | G = g] for j = 1,...,S}
```

**Multi-period distributions:**
```
G*_dist(S) = {g ∈ Ḡ : (Y_{t*₁-1},...,Y_{t*₁-S} | G = 1) =^d (Y_{t*₁-1},...,Y_{t*₁-S} | G = g)}
```

**Nested relationships:**
- G*_dist(S) ⊆ G* ⊆ G*_mean(1)
- G*_dist(S) ⊆ G*_mean(S) ⊆ G*_mean(1)
- Larger S → smaller close comparison set (more restrictive)

---

## Which Identification Strategies Work? (Proposition 1)

| Definition | DiD | CiC | LOU | IFE | Lat. Unc. |
|-----------|-----|-----|-----|-----|-----------|
| G*_mean(1) | ✓   | ✗   | ✗   | ✗   | ✗         |
| G*_mean(S) | ✓   | ✗   | ✗   | ✓*  | ✗         |
| G*_dist(S) | ✓   | ✓   | ✓   | ✓*  | ✓         |

**Key:** ✓ = recovers ATT, ✗ = does not guarantee ATT, ✓* = requires rank condition

**Interpretation:**
- **G*_mean(1)** only works for DiD
- **G*_mean(S)** works for DiD and IFE (if enough pre-periods)
- **G*_dist(S)** works for ALL five strategies (most robust)

---

## Relationship to DICE

### Similarities:
1. Both condition on pre-treatment outcomes
2. Both have DiD structure (post comparison - pre comparison)
3. **Both require positivity/overlap** on lagged outcomes

### Key Differences:

| Aspect | Callaway | DICE |
|--------|----------|------|
| **Comparison groups** | Seeks EXACT distributional match | Requires overlap but not exact match |
| **De-biasing term** | Zero (by construction) | Estimated from data |
| **When overlap perfect** | Method reduces to simple comparison | Still estimates bias term |
| **When no overlap** | Empty G* → no estimate | Can still estimate (but unstable) |
| **Robustness** | Robust to multiple ID strategies | Requires stable bias assumption |

**Critical insight from memory:** DICE ALSO requires close comparison groups through positivity assumption P(A=1|W) < 1-ε. The distinction is NOT about whether overlap is needed (both need it), but about:
1. How close distributions must be (exact vs overlap)
2. What you do with remaining bias (eliminate vs estimate)

---

## Implementation Algorithm (for Simulations)

### Step 1: Define Distance Metric

For testing same distribution, we need a statistical test. Options:

**Option A: Kolmogorov-Smirnov Test**
```R
# For each potential comparison group g:
ks_test <- ks.test(Y_treated_pre, Y_group_g_pre)
if (ks_test$p.value > alpha) {
  # Cannot reject same distribution
  g_star <- c(g_star, g)
}
```

**Option B: Quantile-Based Matching**
```R
# Check if quantiles are "close enough"
quantiles <- c(0.1, 0.25, 0.5, 0.75, 0.9)
q_treated <- quantile(Y_treated_pre, quantiles)
q_g <- quantile(Y_group_g_pre, quantiles)
distance <- max(abs(q_treated - q_g))
if (distance < threshold) {
  g_star <- c(g_star, g)
}
```

**Option C: Mean-Based (Simpler)**
```R
# For G*_mean(1) definition
mean_treated <- mean(Y_treated_pre)
mean_g <- mean(Y_group_g_pre)
if (abs(mean_treated - mean_g) < epsilon) {
  g_star <- c(g_star, g)
}
```

### Step 2: Form G* (Close Comparison Set)

```R
G_star <- c()  # Empty set initially

for (g in comparison_groups) {
  if (is_close_comparison(treated_group, g)) {
    G_star <- c(G_star, g)
  }
}

if (length(G_star) == 0) {
  return(NA)  # No close comparison groups found
}
```

### Step 3: Compute Post-Treatment Comparison

```R
# Average outcome for treated group in post-period
Y_treated_post <- mean(Y[G == 1 & time == t_post])

# Average outcomes for close comparison groups
Y_comparison_post <- sapply(G_star, function(g) {
  mean(Y[G == g & time == t_post])
})

# Weights (equal weights or proportional to size)
if (equal_weights) {
  w <- rep(1/length(G_star), length(G_star))
} else {
  n_g <- sapply(G_star, function(g) sum(G == g))
  w <- n_g / sum(n_g)
}

# Final estimate
tau_callaway <- Y_treated_post - sum(w * Y_comparison_post)
```

### Step 4: Inference

**Bootstrap Approach:**
```R
# Bootstrap over groups (cluster bootstrap)
boot_estimates <- replicate(B, {
  # Resample groups with replacement
  boot_groups <- sample(unique(G), replace = TRUE)
  # Re-compute estimator on bootstrap sample
  compute_callaway_estimator(data[G %in% boot_groups, ])
})

se_callaway <- sd(boot_estimates)
ci_lower <- tau_callaway - 1.96 * se_callaway
ci_upper <- tau_callaway + 1.96 * se_callaway
```

---

## Practical Considerations

### Edge Cases:

1. **Empty G* (no close comparison groups)**
   - Return NA or missing value
   - This is a FEATURE: signals insufficient overlap
   - In contrast to DICE which can still estimate (but poorly)

2. **Small G* (few close comparison groups)**
   - Higher variance in estimation
   - May want to report |G*| as diagnostic

3. **Multiple G* (many close comparison groups)**
   - Lower variance (good!)
   - Suggests robust identification

### Choice of Threshold

For **G*_mean(1)** with continuous outcomes:
- Use tolerance: |μ₁ - μ_g| < δ × SD(Y_pre)
- Suggested: δ ∈ {0.1, 0.25, 0.5}

For **G*_dist(S)** with KS test:
- Use significance level: α = 0.05 or 0.10
- Trade-off: smaller α → smaller G* → higher variance

### Diagnostics to Report:

1. **|G*|** - Size of matched set
2. **Mean distance** - Average |μ₁ - μ_g| for g ∈ G*
3. **Distributional overlap** - QQ plots or density plots
4. **Balance table** - Pre-treatment characteristics of G* vs treated

---

## For DICE Simulations

### What to Implement:

We need to add Callaway estimator to all existing simulations:

**Callaway-1:** Use G*_mean(1) with one pre-period
- Comparable to DICE-1 and Ign-1

**Callaway-2:** Use G*_mean(2) with two pre-periods
- Comparable to DICE-2 and Ign-2

**Callaway-dist:** Use G*_dist(S) with all available pre-periods
- Most robust version

### Expected Performance:

**When G* exists and is large:**
- Should perform similarly to DICE and Ign
- May have lower variance if many close groups

**When G* is small or empty:**
- Will return NA (no estimate)
- DICE will continue to return estimates (but may be biased)

**Key comparison:**
- Show Callaway's robustness to multiple ID strategies
- Show trade-off: Callaway requires stricter overlap
- Report |G*| to diagnose when method is feasible

---

## References to Implementation Details

### From Paper:
- Theorem 1 (page 6): Main identification result
- Proposition 1 (page 14): Which strategies work with which definitions
- Section 3.1 (pages 13-14): Alternative close comparison definitions
- Remark 3.1 (page 12): Analogy to de-biasing

### Not Specified in Paper (Need to Decide):
- Exact threshold for "close" in mean-based matching
- Whether to use KS test or other distributional test
- Bootstrap procedure details (block length, number of reps)
- How to weight multiple close comparison groups

### User's Warning: "Don't just code something up ad hoc"
This means: Base implementation on formal definitions in paper, not approximations!
