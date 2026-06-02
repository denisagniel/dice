# Callaway Estimator Implementation Design
**Date:** 2026-05-27 (Phase 0 Day 2)
**Purpose:** Detailed design for implementing Callaway et al. (2024) estimator in gdid framework

---

## Design Decisions

### Decision 1: Which Definition of Close Comparison Groups?

**Options:**
1. **G*_mean(1)**: Same mean in one pre-period (simplest)
2. **G*_mean(S)**: Same means across S pre-periods
3. **G*_dist(S)**: Same distribution across S pre-periods (most robust)

**Decision:** Implement ALL THREE with a `method` parameter

**Rationale:**
- Different robustness properties (per Proposition 1 in paper)
- Allow direct comparison in simulations
- G*_mean(1) most comparable to DICE-1, Ign-1
- G*_dist(S) most robust but strictest

### Decision 2: Distance Metric for "Close"

For **G*_mean(S)** (mean-based):
```
Threshold: |E[Y_{t-j} | G=1] - E[Y_{t-j} | G=g]| < δ × SD(Y_{t-j} | G=1)
```

**Chosen values:** δ ∈ {0.1, 0.25, 0.5}
- Default: δ = 0.25 (quarter SD difference allowed)
- Sensitivity analysis: try all three values

For **G*_dist(S)** (distributional):
```
Use Kolmogorov-Smirnov test with α = 0.10
Cannot reject H0: F_1 = F_g
```

**Chosen α:** 0.10 (more conservative than 0.05)
- Rationale: We want to include groups that are "similar enough"
- Too strict (α = 0.01) might yield empty G*

### Decision 3: Multivariate Extension

For S > 1 (multiple pre-periods):
- **G*_mean(S)**: Check EACH period separately, require ALL to be close
- **G*_dist(S)**: Check JOINT distribution using energy distance or component-wise KS

**Energy distance** (for joint distribution):
```R
library(energy)
edist <- edist(Y_treated_matrix, Y_group_g_matrix)
# Compare to permutation-based threshold
```

**Component-wise KS** (simpler alternative):
```R
# Require each period passes KS test
all_periods_close <- sapply(1:S, function(j) {
  ks.test(Y_treated[, j], Y_g[, j])$p.value > alpha
})
is_close <- all(all_periods_close)
```

**Decision:** Use component-wise KS for G*_dist(S) (simpler, more interpretable)

### Decision 4: Weighting Across G*

When |G*| > 1, aggregate using:

**Option A: Equal weights**
```R
w(g) = 1 / |G*|
```

**Option B: Proportional to group size**
```R
w(g) = n_g / sum_{g' in G*} n_g'
```

**Decision:** Use equal weights as default (simpler, paper uses this in examples)

### Decision 5: Inference Method

**Options:**
1. Bootstrap (resample groups)
2. Analytical standard errors (if derivable)
3. Conservative Bonferroni adjustment (if multiple comparisons)

**Decision:** Cluster bootstrap (resample groups with replacement)

**Implementation:**
```R
# Bootstrap B times
boot_estimates <- replicate(B, {
  # Resample groups (not individuals)
  boot_groups <- sample(unique(cluster_id), replace = TRUE)
  # Compute Callaway estimate on bootstrap sample
  compute_callaway(data[cluster_id %in% boot_groups, ])
})

se <- sd(boot_estimates)
ci_lower <- estimate - qnorm(0.975) * se
ci_upper <- estimate + qnorm(0.975) * se
```

---

## Function Specifications

### Function 1: `IdentifyCloseComparisonGroups()`

**Purpose:** Identify which comparison groups are "close" to treated group

**Signature:**
```R
IdentifyCloseComparisonGroups <- function(data,
                                          treated_group = 1,
                                          comparison_groups,
                                          pre_periods,
                                          method = c("mean", "dist"),
                                          threshold = 0.25,
                                          alpha = 0.10) {
  # Returns: vector of group IDs in G*
}
```

**Parameters:**
- `data`: Long-format panel data with columns (id, cluster_id, time, Y, group)
- `treated_group`: Group identifier for treated group (default = 1)
- `comparison_groups`: Vector of potential comparison group IDs
- `pre_periods`: Vector of pre-treatment time periods (e.g., c(-2, -1, 0))
- `method`: "mean" for G*_mean, "dist" for G*_dist
- `threshold`: For mean method, δ threshold (default = 0.25)
- `alpha`: For dist method, significance level (default = 0.10)

**Algorithm:**
```R
# 1. Extract pre-treatment outcomes for treated group
Y_treated <- data %>%
  filter(group == treated_group, time %in% pre_periods) %>%
  select(id, time, Y) %>%
  pivot_wider(names_from = time, values_from = Y)

# 2. For each comparison group, test if "close"
G_star <- c()

for (g in comparison_groups) {
  Y_g <- data %>%
    filter(group == g, time %in% pre_periods) %>%
    select(id, time, Y) %>%
    pivot_wider(names_from = time, values_from = Y)

  if (method == "mean") {
    # Check mean difference for each period
    is_close <- sapply(pre_periods, function(t) {
      mean_treated <- mean(Y_treated[[as.character(t)]])
      mean_g <- mean(Y_g[[as.character(t)]])
      sd_treated <- sd(Y_treated[[as.character(t)]])
      abs(mean_treated - mean_g) < threshold * sd_treated
    })

    if (all(is_close)) {
      G_star <- c(G_star, g)
    }
  }

  if (method == "dist") {
    # Component-wise KS test
    # Note: Only meaningful when comparison groups have multiple observations
    # Skip if n_g = 1 (would fail or be meaningless)
    n_g <- nrow(Y_g)

    if (n_g > 1) {
      is_close <- sapply(pre_periods, function(t) {
        ks_result <- ks.test(Y_treated[[as.character(t)]],
                             Y_g[[as.character(t)]])
        ks_result$p.value > alpha
      })

      if (all(is_close)) {
        G_star <- c(G_star, g)
      }
    } else {
      # For single-unit groups, cannot use distributional test
      # Skip this group (or could fall back to mean-based test)
      warning(paste0("Group ", g, " has only 1 unit. Skipping dist test. Use method='mean' instead."))
    }
  }
}

# 3. Return G* with attributes for diagnostics
attr(G_star, "n_tested") <- length(comparison_groups)
attr(G_star, "method") <- method
attr(G_star, "threshold") <- threshold

return(G_star)
```

**Return Value:**
- Vector of group IDs in G*
- Attributes: n_tested, method, threshold (for diagnostics)

---

### Function 2: `EstimateCallaway()`

**Purpose:** Compute Callaway ATT estimate using close comparison groups

**Signature:**
```R
EstimateCallaway <- function(data,
                             treated_group = 1,
                             G_star,
                             post_period,
                             weights = c("equal", "proportional")) {
  # Returns: list(estimate, weights_used, diagnostics)
}
```

**Parameters:**
- `data`: Long-format panel data
- `treated_group`: Treated group ID
- `G_star`: Vector of close comparison group IDs (from previous function)
- `post_period`: Post-treatment time period
- `weights`: Weighting scheme ("equal" or "proportional")

**Algorithm:**
```R
# 1. Check if G* is empty
if (length(G_star) == 0) {
  return(list(
    estimate = NA,
    se = NA,
    ci_lower = NA,
    ci_upper = NA,
    G_star_size = 0,
    status = "No close comparison groups found"
  ))
}

# 2. Compute mean outcome for treated in post-period
Y_treated_post <- data %>%
  filter(group == treated_group, time == post_period) %>%
  pull(Y) %>%
  mean()

# 3. Compute mean outcomes for each g in G*
Y_comparison <- sapply(G_star, function(g) {
  data %>%
    filter(group == g, time == post_period) %>%
    pull(Y) %>%
    mean()
})

# 4. Compute weights
if (weights == "equal") {
  w <- rep(1 / length(G_star), length(G_star))
} else if (weights == "proportional") {
  n_g <- sapply(G_star, function(g) {
    nrow(data %>% filter(group == g))
  })
  w <- n_g / sum(n_g)
}

# 5. Compute estimate
tau_hat <- Y_treated_post - sum(w * Y_comparison)

# 6. Return with diagnostics
list(
  estimate = tau_hat,
  G_star_size = length(G_star),
  weights = setNames(w, G_star),
  Y_treated_post = Y_treated_post,
  Y_comparison_post = setNames(Y_comparison, G_star)
)
```

---

### Function 3: `CallawayBootstrapSE()`

**Purpose:** Compute bootstrap standard errors and confidence intervals

**Signature:**
```R
CallawayBootstrapSE <- function(data,
                                treated_group = 1,
                                comparison_groups,
                                pre_periods,
                                post_period,
                                method = "mean",
                                threshold = 0.25,
                                alpha = 0.10,
                                B = 500,
                                seed = NULL) {
  # Returns: list(se, ci_lower, ci_upper, boot_estimates)
}
```

**Algorithm:**
```R
if (!is.null(seed)) set.seed(seed)

# Get unique clusters
clusters <- unique(data$cluster_id)

# Bootstrap
boot_estimates <- replicate(B, {
  # Resample clusters with replacement
  boot_clusters <- sample(clusters, size = length(clusters), replace = TRUE)

  # Create bootstrap sample
  boot_data <- lapply(boot_clusters, function(cl) {
    data %>% filter(cluster_id == cl)
  }) %>% bind_rows()

  # Recompute G* on bootstrap sample
  G_star_boot <- IdentifyCloseComparisonGroups(
    boot_data, treated_group, comparison_groups,
    pre_periods, method, threshold, alpha
  )

  # Compute estimate on bootstrap sample
  if (length(G_star_boot) == 0) {
    return(NA)
  }

  result <- EstimateCallaway(boot_data, treated_group,
                             G_star_boot, post_period)
  result$estimate
})

# Remove NAs (cases where G* was empty)
boot_estimates <- boot_estimates[!is.na(boot_estimates)]

# Compute SE and CI
se <- sd(boot_estimates)
ci_lower <- quantile(boot_estimates, 0.025)
ci_upper <- quantile(boot_estimates, 0.975)

list(
  se = se,
  ci_lower = ci_lower,
  ci_upper = ci_upper,
  boot_estimates = boot_estimates,
  n_successful_boots = length(boot_estimates),
  n_failed_boots = B - length(boot_estimates)
)
```

---

### Function 4: `Callaway.Estimate()` (Main Wrapper)

**Purpose:** Main user-facing function that combines all steps

**Signature:**
```R
Callaway.Estimate <- function(data,
                              id_var,
                              cluster_var = NULL,
                              outcome_var,
                              group_var,
                              time_var,
                              treated_group = 1,
                              pre_periods,
                              post_period,
                              method = c("mean-1", "mean-S", "dist-S"),
                              threshold = 0.25,
                              alpha = 0.10,
                              weights = "equal",
                              bootstrap = TRUE,
                              B = 500,
                              seed = NULL) {
  # Returns: tibble with estimate, se, ci_lower, ci_upper, diagnostics
}
```

**Full Implementation:**
```R
Callaway.Estimate <- function(data,
                              id_var,
                              cluster_var = NULL,
                              outcome_var,
                              group_var,
                              time_var,
                              treated_group = 1,
                              pre_periods,
                              post_period,
                              method = c("mean-1", "mean-S", "dist-S"),
                              threshold = 0.25,
                              alpha = 0.10,
                              weights = "equal",
                              bootstrap = TRUE,
                              B = 500,
                              seed = NULL) {

  # Input validation
  assert_that(id_var %in% names(data))
  assert_that(outcome_var %in% names(data))
  assert_that(group_var %in% names(data))
  assert_that(time_var %in% names(data))

  # Set cluster to id if not provided
  if (is.null(cluster_var)) {
    data$cluster_id <- data[[id_var]]
    cluster_var <- "cluster_id"
  }

  # Rename columns for internal use
  data <- data %>%
    rename(
      id = !!sym(id_var),
      cluster_id = !!sym(cluster_var),
      Y = !!sym(outcome_var),
      group = !!sym(group_var),
      time = !!sym(time_var)
    )

  # Identify comparison groups
  all_groups <- unique(data$group)
  comparison_groups <- all_groups[all_groups != treated_group]

  # Parse method argument
  method_parsed <- match.arg(method)
  if (method_parsed == "mean-1") {
    pre_periods_use <- pre_periods[length(pre_periods)]  # Only last pre-period
    method_type <- "mean"
  } else if (method_parsed == "mean-S") {
    pre_periods_use <- pre_periods  # All pre-periods
    method_type <- "mean"
  } else {
    pre_periods_use <- pre_periods  # All pre-periods
    method_type <- "dist"
  }

  # Step 1: Identify G*
  G_star <- IdentifyCloseComparisonGroups(
    data, treated_group, comparison_groups,
    pre_periods_use, method_type, threshold, alpha
  )

  # Step 2: Compute point estimate
  point_est <- EstimateCallaway(
    data, treated_group, G_star, post_period, weights
  )

  # Step 3: Bootstrap inference (if requested)
  if (bootstrap && length(G_star) > 0) {
    boot_results <- CallawayBootstrapSE(
      data, treated_group, comparison_groups,
      pre_periods_use, post_period,
      method_type, threshold, alpha, B, seed
    )

    se <- boot_results$se
    ci_lower <- boot_results$ci_lower
    ci_upper <- boot_results$ci_upper
  } else {
    se <- NA
    ci_lower <- NA
    ci_upper <- NA
  }

  # Return results
  tibble(
    estimator = paste0("Callaway-", method_parsed),
    estimate = point_est$estimate,
    se = se,
    ci_lower = ci_lower,
    ci_upper = ci_upper,
    G_star_size = point_est$G_star_size,
    n_comparison_groups_tested = length(comparison_groups),
    method = method_parsed,
    threshold = ifelse(method_type == "mean", threshold, NA),
    alpha = ifelse(method_type == "dist", alpha, NA)
  )
}
```

---

## Integration into Simulation Framework

### Structure for Simulations

Each simulation will call Callaway alongside existing estimators:

```R
# Simulation loop
results_list <- list()

for (rep in 1:n_reps) {

  # Generate data (existing DGP functions)
  data <- GenerateSimulationData(...)

  # Process data for DICE/Ign (existing)
  data_processed <- GDiD.DataProcess(...)

  # Estimate DICE (existing)
  dice_results <- GenerateEIFs(...) %>% OutputEstimates(...)

  # Estimate Callaway (NEW)
  # Note: For Sim 2, each control unit is its own group
  # Create group variable if not present
  if (!"group" %in% names(data)) {
    data <- data %>%
      mutate(group = ifelse(A == 1, 1, id))  # Treated = group 1, each control = own group
  }

  callaway_mean1 <- Callaway.Estimate(
    data, "id", "cluster_id", "Y", "group", "time",
    treated_group = 1,
    pre_periods = c(-1, 0),
    post_period = 1,
    method = "mean-1",
    threshold = 0.25
  )

  callaway_meanS <- Callaway.Estimate(
    data, "id", "cluster_id", "Y", "group", "time",
    treated_group = 1,
    pre_periods = c(-2, -1, 0),
    post_period = 1,
    method = "mean-S",
    threshold = 0.25
  )

  # Only use dist-S if groups have multiple units (e.g., Sim 1)
  if (has_multi_unit_groups(data)) {
    callaway_dist <- Callaway.Estimate(
      data, "id", "cluster_id", "Y", "group", "time",
      treated_group = 1,
      pre_periods = c(-2, -1, 0),
      post_period = 1,
      method = "dist-S",
      alpha = 0.10
    )
  }

  # Combine results
  results_list[[rep]] <- bind_rows(
    dice_results,
    callaway_mean1,
    callaway_meanS,
    callaway_dist
  )
}

# Aggregate across reps
final_results <- bind_rows(results_list) %>%
  group_by(estimator) %>%
  summarize(
    bias = mean(estimate - true_tau, na.rm = TRUE),
    rmse = sqrt(mean((estimate - true_tau)^2, na.rm = TRUE)),
    cil = mean(ci_upper - ci_lower, na.rm = TRUE),
    coverage = mean(ci_lower <= true_tau & ci_upper >= true_tau, na.rm = TRUE),
    n_na = sum(is.na(estimate)),
    avg_G_star_size = mean(G_star_size, na.rm = TRUE)
  )
```

---

## Data Structure Requirements

### Input Data Format (for Callaway functions)

Long-format panel data:
```
  id  cluster_id  time  Y      group  A
  1   1           -2    0.5    1      1
  1   1           -1    0.7    1      1
  1   1            0    0.9    1      1
  1   1            1    2.1    1      1
  2   2           -2    0.3    2      0
  2   2           -1    0.4    2      0
  ...
```

**Required columns:**
- `id`: Unit identifier (numeric)
- `cluster_id`: Cluster identifier (numeric)
- `time`: Time period (numeric, with pre < 0 and post > 0)
- `Y`: Outcome variable (numeric)
- `group`: Group identifier (1 = treated, 2+ = comparison groups)
- `A`: Treatment indicator (1 = treated, 0 = control)

### Simulation-Specific Considerations

**For Simulation 1 (Sant'Anna):**
- Multiple comparison "groups" may not exist naturally
- Solution: Create pseudo-groups by splitting control units (e.g., by state/region)
- OR: Treat each control unit as its own "group" (valid and interesting!)

**For Simulation 2 (Flexible DGP):**
- Structure: ~300 treated units, ~700 control units
- Solution: Treat each control unit as its own "group" (group_id = unit_id for controls)
- This makes Callaway equivalent to **outcome-based matching**:
  - Select control units with pre-treatment outcomes "close" to treated group average
  - Natural comparison to DICE (uses all controls) and Ignorability (uses all controls)
- **Important limitation:** Only G*_mean methods work (G*_dist requires n>1 per group)

**Decision:**
- Simulation 1: Create state-level groups OR treat each unit as group
- Simulation 2: Each control unit is its own group
  - Use G*_mean(1) and G*_mean(S) methods
  - Skip G*_dist(S) (can't test distributional equality with n=1)

**Why this is interesting:**
- Shows Callaway as a matching estimator vs DICE as a bias-adjustment estimator
- Tests overlap-based selection (Callaway) vs bias estimation (DICE)

---

## Diagnostic Outputs

For each simulation replication, track:

1. **|G*|**: Size of close comparison set
2. **Failure rate**: Proportion of reps where G* is empty
3. **Mean distance**: Average distance between treated and G* groups
4. **Balance statistics**: Pre-treatment covariate balance for G* vs treated

Example diagnostic table:
```
Estimator     | Avg |G*| | Empty G* (%) | Mean Distance | Balance
-----------------------------------------------------------------------
Callaway-mean1|  8.3     | 5.2          | 0.12          | Good
Callaway-meanS|  5.1     | 12.8         | 0.08          | Excellent
Callaway-dist |  3.2     | 18.4         | 0.05          | Excellent
```

---

## Implementation Checklist

### Phase 1 (Days 4-8): Core Functions

- [ ] `IdentifyCloseComparisonGroups()` - mean method
- [ ] `IdentifyCloseComparisonGroups()` - dist method
- [ ] `EstimateCallaway()` - point estimate
- [ ] `CallawayBootstrapSE()` - inference
- [ ] `Callaway.Estimate()` - main wrapper
- [ ] Unit tests for each function

### Phase 2 (Days 9-13): Simulation Integration

- [ ] Modify Simulation 1 to create group structure
- [ ] Add Callaway calls to Simulation 1 loop
- [ ] Test on single replication
- [ ] Test on 10 replications
- [ ] Full run (500 reps)

### Phase 3 (Days 14-18): New Simulation

- [ ] Implement Simulation 3 DGP (two-way FE)
- [ ] Add Callaway + all estimators
- [ ] Generate results tables

---

## Open Questions for User

1. ~~**Simulation 2 structure**: Should we add group structure to enable Callaway, or skip it?~~ **RESOLVED**: Each control unit is its own group (valid and interesting!)
2. **Threshold values**: Use δ = 0.25 as default, or run sensitivity analysis with {0.1, 0.25, 0.5}?
3. **Bootstrap reps**: B = 500 sufficient, or need B = 1000?
4. **Cluster resources**: How many cores available? Should we parallelize within-simulation or across-simulations?
5. **Simulation 1 group structure**: Should we create state-level groups, or also use unit-level groups like Sim 2?

---

## Next Steps (Day 3)

1. Finalize implementation choices based on user feedback
2. Create detailed data structure diagrams
3. Design parallelization strategy for cluster
4. Write skeleton R code for all functions
5. Plan Phase 1 implementation schedule
