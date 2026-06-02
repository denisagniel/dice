# DICE vs Callaway et al. - CORRECTED Understanding

## User's Critical Correction

**"We also require close comparison groups through the positivity assumption."**

This is CORRECT. I was wrong to say DICE "can handle settings where treated and control groups have different pre-treatment distributions."

## Both Approaches Require the Same Data Condition

### DICE Positivity (Assumption in our paper):
```
P(A=1 | W_{i,t}) < 1 - ε
```
Where W contains lagged outcomes. This means: for W values that treated units have, there must be control units with similar W values.

**This IS requiring "close comparison groups"!**

### Callaway Positivity (Assumption LOU-2, p.8):
```
For all g ∈ Ḡ and y ∈ support(Y_{t*_1-1}),
P(G=1 | Y_{t*_1-1}(0)=y, G∈{1,g}) < 1
```

**Same requirement!** Overlap in pre-treatment outcome distributions.

## What's Actually Different?

### BOTH require:
1. ✓ Positivity/overlap on pre-treatment outcomes
2. ✓ Some form of temporal stability
3. ✓ Pre-treatment outcomes as key conditioning variables

### Real Difference:

**Callaway et al.:**
- Identify groups where Y_{t-1} distributions match EXACTLY
- When distributions match, de-biasing term = 0
- Result is robust across multiple identification strategies

**DICE:**
- Requires overlap (positivity) but doesn't need EXACT matching
- Estimates de-biasing term via stable bias assumption
- Single explicit identification framework

**Key insight:** It's not about WHETHER you need close groups (both do), but about:
1. How close they need to be (exact match vs overlap)
2. What you do with the de-biasing term (eliminate vs estimate)

## Revised Comparison

| Aspect | DICE | Callaway et al. |
|--------|------|----------------|
| **Positivity requirement** | Yes - overlap on W | Yes - overlap on Y_{t-1} |
| **Close comparison groups** | Yes - via positivity | Yes - via exact distribution matching |
| **De-biasing strategy** | Estimate via stable bias | Eliminate by perfect matching |
| **Identification framework** | Single assumption (stable bias) | Multiple strategies (DiD, CiC, LOU) |
| **Temporal stability** | Stable bias | Time homogeneity OR other assumptions |

## Why This Matters for the Paper

Our current statement:
> "DICE works under a single explicit assumption (stable bias) and can handle settings where treated and control groups have different pre-treatment distributions, as long as the bias structure is stable over time."

This is **WRONG**. If positivity fails (no overlap), DICE also fails.

**Correct statement:** Both require overlap/positivity on pre-treatment outcomes. The difference is:
- Callaway: Seeks EXACT distributional matching to eliminate de-biasing
- DICE: Requires overlap, then ESTIMATES de-biasing via stable bias

## What Makes Each Approach Valuable

**Callaway advantage:**
- When you can find groups with nearly identical Y_{t-1} distributions
- Offers robustness across multiple identification strategies
- Transparent (can see if close groups exist)

**DICE advantage:**
- Explicit assumption (stable bias) that can be tested
- DML framework for efficient estimation
- May work better when overlap exists but distributions don't match exactly
- Can leverage richer conditioning (multiple lags, interactions)

**Both are valuable** - different implementations for leveraging pre-treatment outcomes under positivity/overlap.
