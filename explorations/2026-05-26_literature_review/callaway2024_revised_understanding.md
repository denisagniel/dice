# Callaway et al. (2024) - Revised Understanding

## User's Key Insights

1. **"Close comparison groups is essentially our positivity condition"**
   - NOT about finding exact matches
   - About having overlap/common support in pre-treatment outcomes
   - This is the same as DICE's positivity requirement on W_{i,t}

2. **"Time homogeneity is kinda like a stronger version of stable bias maybe?"**
   - If outcomes don't systematically change over time
   - Then bias structure would be stable (or maybe zero?)
   - Related to stable bias assumption

3. **"Their approach and our approach are very similar"**
   - NOT fundamentally different methodologies
   - Both condition on pre-treatment outcomes
   - Both require some form of stability + overlap
   - Both bridge DiD and ignorability

## Questions to Understand Better

### What exactly is their approach?
- Are they doing imputation like DICE?
- Are they using DML-type methods?
- What makes it "identification-strategy-robust"?

### Time homogeneity vs. stable bias:
- Time homogeneity: Outcomes don't systematically change over time
- Stable bias: Bias in post-period = bias in pre-period

If outcomes don't change for comparison groups, does that mean:
- E[Y_{i,1}(0) | W, A=0] = E[Y_{i,0} | W, A=0]? (no time effects)
- This would make bias automatically stable?
- Or stronger - bias would be zero in all periods?

### Close comparison groups vs. positivity:
If this means overlap in pre-treatment outcome distributions:
- P(W_{i,0} ∈ support | A=1) has overlap with P(W_{i,0} ∈ support | A=0)
- This IS our positivity condition
- NOT about matching pairs, but about distributional overlap

### ID-strategy-robust:
How does one approach recover ATT under multiple strategies?
- Maybe: with their assumptions, DiD = CIC = ignorability all give same answer?
- Or: their estimator is valid under ANY of these assumptions?
- Latter seems more likely ("works under X, Y, OR Z")

## Implications for Comparison

If Callaway et al. is similar to DICE:

### Similarities might be:
- Both condition on pre-treatment outcomes (lagged Y's)
- Both require positivity/overlap on these outcomes
- Both require some form of temporal stability
- Both produce debiased estimates
- Both bridge DiD and ignorability

### Differences might be:
- Specific stability assumption (time homogeneity vs stable bias)
- Estimation approach (?)
- Whether robust across multiple ID strategies vs single framework
- How pre-treatment outcomes are used in identification

## Need to Understand from Full Paper

1. Mathematical definition of "close comparison groups"
2. Mathematical definition of "time homogeneity"
3. The identification theorem(s)
4. The estimation procedure
5. How it relates to stable bias assumption specifically

## Revised Positioning Strategy

If approaches are very similar:
- Emphasize we're both working on the same problem
- Note specific assumption differences (stable bias vs time homogeneity)
- Discuss which is stronger/weaker
- Potentially cite as "related concurrent work taking similar approach"
- Less about "different mechanisms," more about "refinements of similar idea"
