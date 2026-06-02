# DICE vs. Callaway et al. (2024): Detailed Trade-off Analysis

## Common Ground

Both approaches:
1. **Unify DiD and ignorability** - Bridge the gap between these two identification strategies
2. **Use pre-treatment outcomes critically** - Both recognize lagged outcomes as key
3. **Avoid pure parallel trends** - Neither requires traditional parallel trends assumption
4. **Aim for robustness** - Both seek robustness to violations of standard assumptions

---

## Core Methodological Differences

### DICE Approach

**Methodology:** Imputation-based with asymmetric conditioning
- Estimate E[Y_{i1} | W_{i0}, A=0] using flexible ML (post-treatment imputation)
- Estimate E[Y_{i0} | W_{i,-1}, A=0] using flexible ML (pre-treatment imputation)
- Difference these to get debiased estimate
- Uses DML with SuperLearner (random forests, neural nets, etc.)

**Key Assumption:** Stable bias
```
E[E{Y_{i1}(0) | W_{i0}, A=1} - E{Y_{i1} | W_{i0}, A=0} | A=1]
= E[E{Y_{i0} | W_{i,-1}, A=1} - E{Y_{i0} | W_{i,-1}, A=0} | A=1]
```
The bias in the post-period ignorability estimator equals the bias in the pre-period.

**What it requires:**
- W_{i0} and W_{i,-1} must be specified correctly (symmetric conditioning)
- Positivity: overlap in distribution of lagged outcomes
- Bias structure stable across time periods

### Callaway et al. (2024) Approach

**Methodology:** Matching-based on pre-treatment outcomes
- Match treated units to control units with similar pre-treatment outcome trajectories
- Compare post-treatment outcomes between matched groups
- Non-parametric (no functional form assumptions)

**Key Assumptions:** Close comparison groups OR time homogeneity
- **(a) Close comparison groups:** Control units exist with pre-treatment outcomes similar to treated units
- **(b) Time homogeneity:** Outcomes don't systematically change over time for comparison groups

**What it requires:**
- Data structure supporting close matches
- Either similarity in pre-treatment trajectories OR stable outcomes over time
- Sufficient control units for matching

---

## Detailed Trade-off Comparison

### 1. Identification Assumptions

| Aspect | DICE | Callaway et al. |
|--------|------|-----------------|
| **Core assumption** | Stable bias | Close comparisons OR time homogeneity |
| **Allows unmeasured confounding?** | Yes (time-invariant) | Yes (under DiD framework) |
| **Requires exact matches?** | No | Effectively yes (close comparisons) |
| **Assumption testability** | Pre-period placebo tests | Assess match quality |

**DICE advantage:** Works even when groups are NOT similar (just needs bias stability)
- Can have very different treated vs control groups
- Doesn't require finding "close" matches
- Only needs bias structure to be stable

**Callaway advantage:** Robust across multiple ID strategies simultaneously
- Works under DiD, change-in-changes, OR ignorability
- Less sensitive to specific assumption violations
- Multiple "safety nets"

### 2. Data Requirements

| Requirement | DICE | Callaway et al. |
|-------------|------|-----------------|
| **Overlap needed** | On lagged outcomes (positivity) | Close matches in pre-treatment trajectories |
| **Minimum periods** | 3 (t=-1, 0, 1) | Multiple pre-treatment periods preferred |
| **Control group size** | Standard (for estimation) | Large (for matching) |
| **Treatment group** | Any size | Any size |

**DICE advantage:** Can work with moderate overlap
- Only needs overlap in conditional distributions
- Can extrapolate within learned functions
- Uses all data (not just matched)

**Callaway advantage:** More transparent about data support
- Match quality directly observable
- Clear when assumption fails (no good matches)
- Can trim when matches are poor

### 3. Estimation Approach

| Feature | DICE | Callaway et al. |
|---------|------|-----------------|
| **Functional forms** | Flexible ML via DML | Non-parametric |
| **Nuisance functions** | E[Y|W,A] estimated flexibly | Match weights non-parametric |
| **Computational** | Standard DML | Matching algorithms |
| **Software** | R package with SuperLearner | (Presumably provided) |

**DICE advantage:** Semi-parametric efficiency
- DML achieves √n-rate, efficient influence function
- Can use ensemble ML methods
- Cross-fitting reduces overfitting

**Callaway advantage:** True non-parametric
- No functional form assumptions at all
- Matching is conceptually simple
- Direct comparison of similar units

### 4. Interpretability

| Aspect | DICE | Callaway et al. |
|--------|------|-----------------|
| **What you're assuming** | Bias stability over time | Close comparisons exist |
| **When it fails** | Bias structure changes | No good matches OR time trends |
| **Diagnosis** | Pre-period tests, balance | Match quality, common support |
| **Communication** | Need to explain stable bias | Easy (matching similar units) |

**DICE advantage:** Explicit identification condition
- Stable bias is a clear, testable condition
- Provides guidance on specification (symmetric conditioning)
- Formal theoretical framework

**Callaway advantage:** Intuitive approach
- Matching is easy to explain to applied researchers
- Similarity is a natural concept
- Multiple identification strategies increase trust

### 5. Flexibility and Extensions

| Feature | DICE | Callaway et al. |
|---------|------|-----------------|
| **Conditioning variables** | Any W_{it} (must be symmetric) | Pre-treatment outcomes |
| **Functional forms** | Fully flexible (via ML) | Non-parametric |
| **Multiple periods** | Extends naturally | Works with multiple pre-periods |
| **Heterogeneity** | Can model HTE with DML | Matching preserves heterogeneity |

**DICE advantage:** Rich conditioning
- Can include X, Y lags, interactions
- Asymmetric structure natural
- DML handles high-dimensional covariates

**Callaway advantage:** ID-strategy robustness
- Works under DiD, CIC, ignorability simultaneously
- Don't need to choose which assumption
- More robust to assumption violations

---

## When to Use Which Approach?

### Use DICE when:
1. **Treated and control groups are different** - No close matches exist
2. **Bias structure is plausibly stable** - Selection mechanism doesn't change
3. **Rich covariate information** - Can condition on many lags and covariates
4. **Want semi-parametric efficiency** - DML advantages matter
5. **Clear identification assumption preferred** - Stable bias is testable

**Example:** Health system affiliation
- Hospitals that join systems vs. those that don't are very different
- But selection bias (unobservables) may be stable over time
- Rich administrative data available
- No obviously "similar" control hospitals

### Use Callaway et al. when:
1. **Close comparison groups exist** - Can find similar control units
2. **Uncertainty about identification strategy** - Want robustness across multiple approaches
3. **Simplicity valued** - Matching easier to explain
4. **Large control group available** - Enough units for good matches
5. **Time homogeneity plausible** - Outcomes stable over time in controls

**Example:** State policy adoption
- Some states adopt policy, others don't
- Can find states with similar pre-policy trends
- Want robustness (don't know if DiD or ignorability better)
- Many potential control states available

---

## Complementarity, Not Competition

**Key insight:** These approaches are **complementary tools**, not competitors.

### Both are valid contributions:
- DICE: Imputation-based bridge with explicit stable bias assumption
- Callaway: Matching-based bridge with multiple identification strategies

### In practice, could use both:
1. Try DICE first (explicit assumption)
2. Check with Callaway approach (robustness)
3. If results agree: Strong evidence
4. If results differ: Investigate why (different assumptions binding)

### Different researchers will prefer different approaches based on:
- Application context (are matches available?)
- Philosophical stance (explicit assumptions vs. robustness)
- Practical constraints (data availability, software)
- Communication audience (technical vs. applied)

---

## Positioning in Our Paper

**Current approach:** Acknowledge Callaway et al. as concurrent work with different lens

**Suggested framing:**
1. **Both valid:** Two ways to bridge DiD and ignorability
2. **Different assumptions:** Stable bias vs. close comparisons/time homogeneity
3. **Different mechanisms:** Imputation vs. matching
4. **Different trade-offs:** Explicit identification vs. ID-strategy robustness
5. **Complementary:** Not competing, offering different tools for different contexts

**Key message:** "The panel data causal inference toolbox now includes multiple approaches to unifying DiD and ignorability, each with distinct advantages depending on the application."

---

## Open Questions for Discussion

1. **Can we characterize when stable bias holds but close comparisons don't (or vice versa)?**
   - This would clarify when each approach is preferred

2. **Could DICE and Callaway approaches be combined?**
   - Use matching for sample selection, then DML for imputation?
   - Use both as sensitivity checks?

3. **How do performance compare in simulations?**
   - Would be interesting to compare in scenarios where both apply

4. **What about inference?**
   - DICE: DML influence functions (√n-rate)
   - Callaway: Matching-based inference
   - Which has better finite-sample properties?

5. **Practical guidance for applied researchers?**
   - Decision tree: When to use which approach?
   - Can both be applied and compared?
