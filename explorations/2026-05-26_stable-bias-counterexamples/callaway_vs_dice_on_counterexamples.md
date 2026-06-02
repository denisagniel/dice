# Callaway et al. vs DICE on Reviewer 2's Counterexamples

## Counterexample 1: Unobserved Heterogeneity

**Setup:**
- Model: Y_{it}(0) = α_i + ε_{it}
- α_i ~ N(0,1), ε_{it} ~ N(0,1), independent
- Selection: A_i = 1{α_i ≥ ν}

### Reviewer's Claim About DICE
With asymmetric conditioning (W_{i,0} = Y_{i,0} vs W_{i,-1} = Y_{i,-1}), stable bias fails because:
- E[α_i | Y_{i,0}, A=1] ≠ E[α_i | Y_{i,-1}, A=1] (different information about α_i)

**DICE resolution:** Use symmetric conditioning (same # of lags in both periods).

### How Would Callaway Approach Work?

**Step 1: Can we find close comparison groups?**

Close comparison group requirement: Find control groups g where (Y_{t*_1-1} | G=1) ≐ (Y_{t*_1-1} | G=g)

In this setup:
- Treated: A_i = 1 means α_i ≥ ν, so Y_{i,-1} = α_i + ε_{i,-1} where α_i ≥ ν
- Need control group with same Y_{-1} distribution

**Problem:** There are NO other groups! All units with same treatment assignment pattern are in the treated group. There's only one "group" (by treatment status).

**Wait - let me reconsider.** In Callaway's framework with multiple potential comparison groups:
- If we had multiple states/regions, some treated and some not
- Could find control states where Y_{-1} distribution matches treated states' Y_{-1} distribution
- This would mean finding controls with similar α_i distribution

**If such groups exist:**
```
G* = {g : (Y_{-1} | G=1) ≐ (Y_{-1} | G=g)}
```

For groups in G*, their α_i distributions would be similar, so:
```
E[Y_{i,1}(0) | G=1] = E[α_i | G=1] ≈ E[α_i | G=g] = E[Y_{i,1}(0) | G=g]
```

The de-biasing term would be:
```
E[Y_{-1} | G=1] - E[Y_{-1} | G=g] ≈ 0  (by construction of G*)
```

**Callaway would WORK IF close comparison groups exist!**

### Comparison

| Approach | Requirement | Does it work? |
|----------|-------------|---------------|
| **DICE (naive)** | W_{i,0} = Y_{i,0} only | ✗ Fails (asymmetric conditioning) |
| **DICE (corrected)** | Symmetric: W_{i,0} = {Y_{i,0}, Y_{i,-1},...} | ✓ Works (proper conditioning) |
| **Callaway** | Find groups with matching Y_{-1} distributions | ✓ Works IF such groups exist |

**Key insight:** Both approaches can handle this, but:
- DICE: Requires careful specification (symmetric conditioning)
- Callaway: Requires data structure (multiple groups with similar pre-treatment outcomes)

## Counterexample 2: Dynamic Selection on Y_{i,0}

**Setup:**
- Model: Y_{it}(0) = ρY_{i,t-1}(0) + ε_{it}
- Selection: A_i = 1{Y_{i,0} ≥ 0}

### Reviewer's Claim
Stable bias fails because:
```
E[Y_{i,0} | Y_{i,-1}, A=1] = ρY_{i,-1} + E[ε_{i,0} | ε_{i,0} ≥ -ρY_{i,-1}]
                            = ρY_{i,-1} + positive truncation term
```

But:
```
E[Y_{i,1}(0) | Y_{i,0}, A=1] = ρY_{i,0}  (no truncation)
```

So post-period bias ≠ pre-period bias.

### How Would Callaway Approach Work?

**Looking for close comparison groups:**

Need groups g where (Y_{i,0} | G=1) ≐ (Y_{i,0} | G=g)

**Problem 1:** Selection is based ON Y_{i,0} itself!
- Treated group: Y_{i,0} ≥ 0
- Control group: Y_{i,0} < 0
- Their Y_{i,0} distributions are DIFFERENT by construction!

**Can we find close comparison groups?**

NO! By definition:
- support(Y_{i,0} | A=1) = [0, ∞)
- support(Y_{i,0} | A=0) = (-∞, 0)

These don't overlap! G* would be EMPTY.

### BUT - Using Lagged Outcome Unconfoundedness (LOU)

Callaway also considers LOU identification:
```
Assumption LOU-1: Y_{t*_1}(0) ⊥ G | Y_{t*_1-1}(0)
```

In our setup: Does Y_{i,1}(0) ⊥ A | Y_{i,0}?

Under the model Y_{i,1}(0) = ρY_{i,0} + ε_{i,1}:
```
E[Y_{i,1}(0) | Y_{i,0}, A=1] = ρY_{i,0}
E[Y_{i,1}(0) | Y_{i,0}, A=0] = ρY_{i,0}
```

YES! Conditional on Y_{i,0}, treatment is independent of Y_{i,1}(0).

So LOU holds, and:
```
ATT = E[Y_{i,1} | A=1] - E[E[Y_{i,1} | Y_{i,0}, A=0] | A=1]
```

**Callaway would use LOU, which WORKS!**

But wait - this is just the IGNORABILITY estimator, which we know is biased because:
```
Y_{i,0}(0) NOT⊥ A | Y_{i,-1}
```

Actually, let me reconsider what "close comparison groups" means here...

**Using Y_{i,-1} to define close comparison groups:**

Could we find groups with matching Y_{i,-1} distributions?
- This might be possible if there are multiple groups
- Groups with similar Y_{i,-1} would have similar Y_{i,0} distributions (via the AR structure)

If we can find such groups g ∈ G*, then:

**Under DiD assumption:** Would DiD hold?
```
E[ΔY_{t*_1}(0) | G=g] = E[ΔY_{t*_1}(0)]
```

With the AR model:
```
ΔY_1(0) = Y_1(0) - Y_0(0) = ρY_0(0) + ε_1 - Y_0(0) = (ρ-1)Y_0(0) + ε_1
```

For treated (A=1, Y_0 ≥ 0):
```
E[ΔY_1(0) | A=1] = E[(ρ-1)Y_0 + ε_1 | Y_0 ≥ 0] = (ρ-1)E[Y_0 | Y_0 ≥ 0]
```

For control (A=0, Y_0 < 0):
```
E[ΔY_1 | A=0] = E[(ρ-1)Y_0 + ε_1 | Y_0 < 0] = (ρ-1)E[Y_0 | Y_0 < 0]
```

These are DIFFERENT! So DiD fails for Callaway too (as we showed before).

### Comparison for Counterexample 2

| Approach | Assumption | Does it work? |
|----------|-----------|---------------|
| **Standard DiD** | Parallel trends | ✗ Fails |
| **DICE** | Stable bias | ✗ Fails |
| **Callaway (close groups)** | Find groups with matching Y_{-1} | ✗ Fails (G* empty or DiD fails) |
| **Callaway (time homogeneity)** | No time effects | ? Might work if no trends |
| **Callaway (LOU)** | Y_1(0) ⊥ A \| Y_0 | ✓ Works (but this is just ignorability) |

**Key insight:** This is a HARD case for everyone!
- Selection directly on Y_0 makes close comparison groups impossible (no overlap)
- Even if we match on Y_{-1}, trends differ between treated/control
- Only ignorability (conditioning on Y_0) works, but requires strong assumption

## Summary Table

| Counterexample | DICE (naive) | DICE (corrected) | Callaway (close groups) | Callaway (LOU) |
|----------------|--------------|------------------|------------------------|----------------|
| **1. Unobs. Het.** | ✗ | ✓ (symmetric conditioning) | ✓ (if groups exist) | ✓ |
| **2. Dynamic Selection** | ✗ | ✗ | ✗ (no overlap on Y_0) | ✓ (but requires ignorability) |

## Key Insights

1. **Counterexample 1 (Unobserved Heterogeneity):**
   - Both approaches CAN handle this
   - DICE: Fix via symmetric conditioning
   - Callaway: Works if can find groups with matching distributions
   - **Neither has fundamental problem** - it's about specification/data structure

2. **Counterexample 2 (Extreme Dynamic Selection):**
   - This is HARD for both approaches under DiD-type assumptions
   - Selection on Y_0 means no overlap, can't find close comparison groups
   - Callaway can fall back on LOU (ignorability) - but that's a strong assumption
   - DICE can't fall back - stable bias simply fails here

3. **Callaway's "Multiply Robust" Advantage:**
   - Can try multiple identification strategies
   - If one fails, can use another
   - DICE is committed to stable bias assumption

4. **When Each Approach Shines:**
   - **Callaway:** Multiple groups available, can find close matches, want robustness
   - **DICE:** Explicit testable assumption, groups may not match perfectly, want efficiency

## Implications for Simulations

We should simulate:

1. **Scenario where both work:**
   - Unobserved heterogeneity (two-way FE)
   - Multiple groups with similar pre-treatment distributions
   - Both should recover ATT

2. **Scenario where specification matters:**
   - Unobserved heterogeneity but need symmetric conditioning
   - Show DICE fails with naive specification, works with correction
   - Show Callaway needs to find right comparison groups

3. **Hard scenario:**
   - Dynamic selection on Y_0
   - Show both struggle under DiD-type assumptions
   - Demonstrate when ignorability/LOU is needed

4. **Practical scenario:**
   - Rich covariate structure
   - Moderate overlap
   - Compare efficiency and robustness
