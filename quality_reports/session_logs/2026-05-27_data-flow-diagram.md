# DICE Simulation Data Flow Diagram
**Date:** 2026-05-27 (Phase 0 Day 3)
**Purpose:** Document data structures and flow through simulation pipeline

---

## Overall Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                     SIMULATION MASTER LOOP                       │
│                        (500 replications)                        │
└─────────────────────────────────────────────────────────────────┘
                                 │
                                 ▼
┌─────────────────────────────────────────────────────────────────┐
│                    DATA GENERATION (DGP)                         │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐         │
│  │ Simulation 1 │  │ Simulation 2 │  │ Simulation 3 │         │
│  │  Sant'Anna   │  │   Flexible   │  │  Two-Way FE  │         │
│  └──────────────┘  └──────────────┘  └──────────────┘         │
└─────────────────────────────────────────────────────────────────┘
                                 │
                                 ▼
┌─────────────────────────────────────────────────────────────────┐
│                    RAW PANEL DATA                                │
│  Structure: Long format                                          │
│  Columns: id, cluster_id, time, Y, A, X1, X2, ..., group       │
│  Rows: n_units × n_time_periods                                 │
└─────────────────────────────────────────────────────────────────┘
                                 │
                   ┌─────────────┴─────────────┐
                   ▼                           ▼
┌──────────────────────────────┐  ┌──────────────────────────────┐
│   DICE/IGN PREPROCESSING     │  │   CALLAWAY PREPROCESSING     │
│                              │  │                              │
│  GDiD.DataProcess()          │  │  Add group variable          │
│  - Create lagged outcomes    │  │  (if not present)            │
│  - Pivot to wide format      │  │  - Sim 1: Use existing       │
│  - Split into time periods   │  │  - Sim 2: group = id         │
└──────────────────────────────┘  └──────────────────────────────┘
                   │                           │
                   ▼                           ▼
┌──────────────────────────────┐  ┌──────────────────────────────┐
│   DICE/IGN DATA STRUCTURE    │  │   CALLAWAY DATA STRUCTURE    │
│                              │  │                              │
│  List of 2+ dataframes:      │  │  Long-format panel:          │
│  [[1]] Post-period (t=1)     │  │  - Same as raw data          │
│  [[2]] Pre-period 1 (t=0)    │  │  - Plus group variable       │
│  [[3]] Pre-period 2 (t=-1)   │  │                              │
│  ...                         │  │                              │
│                              │  │                              │
│  Each df columns:            │  │                              │
│  id, cluster_id, Y, A,       │  │                              │
│  Y_lag1, Y_lag2, X1, X2, ... │  │                              │
└──────────────────────────────┘  └──────────────────────────────┘
                   │                           │
                   ▼                           ▼
┌──────────────────────────────┐  ┌──────────────────────────────┐
│      ESTIMATION METHODS      │  │      CALLAWAY METHOD         │
│                              │  │                              │
│  1. GenerateEIFs()           │  │  1. IdentifyCloseGroups()    │
│     - SuperLearner for       │  │     - Test each comparison   │
│       nuisance functions     │  │       group for closeness    │
│     - Cross-fitting          │  │     - Return G*              │
│     - Influence functions    │  │                              │
│                              │  │  2. EstimateCallaway()       │
│  2. OutputEstimates()        │  │     - Compute point est      │
│     - Aggregate EIFs         │  │     - Weight across G*       │
│     - Compute ATT            │  │                              │
│     - Variance & CIs         │  │  3. CallawayBootstrapSE()    │
│                              │  │     - Cluster bootstrap      │
│  Returns:                    │  │     - Recompute G* each rep  │
│  - DICE-0, DICE-1, DICE-2    │  │                              │
│  - Ign-1, Ign-2              │  │  Returns:                    │
│  - DiD, cDiD, AugSynth       │  │  - Callaway-mean-1           │
│                              │  │  - Callaway-mean-S           │
│                              │  │  - Callaway-dist-S           │
└──────────────────────────────┘  └──────────────────────────────┘
                   │                           │
                   └─────────────┬─────────────┘
                                 ▼
┌─────────────────────────────────────────────────────────────────┐
│                  COMBINE RESULTS                                 │
│  bind_rows() all estimator outputs                              │
│  Each row: one estimator × one replication                      │
└─────────────────────────────────────────────────────────────────┘
                                 │
                                 ▼
┌─────────────────────────────────────────────────────────────────┐
│               SIMULATION OUTPUT (per replication)                │
│                                                                  │
│  Columns:                                                        │
│  - estimator: Name (e.g., "DICE-1", "Callaway-mean-S")         │
│  - estimate: Point estimate of ATT                              │
│  - se: Standard error                                           │
│  - ci_lower, ci_upper: Confidence interval bounds              │
│  - rep: Replication number                                      │
│  - scenario: Scenario identifier (e.g., zeta=0.1)              │
│  - G_star_size: (Callaway only) Size of close comparison set   │
│  - ... other diagnostics                                        │
└─────────────────────────────────────────────────────────────────┘
                                 │
                  (Repeated 500 times)
                                 ▼
┌─────────────────────────────────────────────────────────────────┐
│              AGGREGATE ACROSS REPLICATIONS                       │
│  group_by(estimator, scenario)                                  │
│  summarize:                                                      │
│    - Bias = mean(estimate - true_tau)                          │
│    - RMSE = sqrt(mean((estimate - true_tau)^2))                │
│    - CIL = mean(ci_upper - ci_lower)                           │
│    - Coverage = mean(ci_lower < true_tau < ci_upper)           │
│    - N_NA = sum(is.na(estimate))                               │
│    - Avg_G_star_size = mean(G_star_size)  [Callaway only]     │
└─────────────────────────────────────────────────────────────────┘
                                 │
                                 ▼
┌─────────────────────────────────────────────────────────────────┐
│                       FINAL TABLES                               │
│  LaTeX tables for manuscript                                     │
│  - Table 1: Simulation 1 (ζ=0, ζ=0.1)                         │
│  - Table 2: Simulation 2 (Linear)                               │
│  - Table 3: Simulation 2 (Additive)                            │
│  - Table 4: Simulation 3 (Two-way FE)                          │
│  - Supplement: Additional scenarios                             │
└─────────────────────────────────────────────────────────────────┘
```

---

## Data Structure Specifications

### 1. Raw Panel Data (Input to DGP)

**Format:** Long format (one row per unit-time)

```R
# Example structure
raw_data <- tibble(
  id = c(1, 1, 1, 1, 2, 2, 2, 2, ...),
  cluster_id = c(1, 1, 1, 1, 1, 1, 1, 1, ...),
  time = c(-2, -1, 0, 1, -2, -1, 0, 1, ...),
  Y = c(0.5, 0.7, 0.9, 2.1, 0.3, 0.4, 0.6, 1.8, ...),
  A = c(1, 1, 1, 1, 0, 0, 0, 0, ...),
  X1 = c(...),  # Time-invariant covariates
  X2 = c(...),
  group = c(1, 1, 1, 1, 2, 2, 2, 2, ...)  # For Callaway
)

# Dimensions:
# n_units = 1000
# n_time_periods = 4
# Total rows = 4000
```

**Key characteristics:**
- Balanced panel (each unit in all time periods)
- No missing data
- Pre-treatment periods: time < 0
- Post-treatment period: time >= 1
- Treatment A is time-invariant within unit

---

### 2. DICE/Ign Processed Data (After GDiD.DataProcess)

**Format:** List of wide-format dataframes

```R
# Example structure
processed_data <- list(
  # Post-period dataframe (t=1)
  tibble(
    id = c(1, 2, 3, ...),
    cluster_id = c(1, 1, 2, ...),
    Y = c(2.1, 1.8, 2.3, ...),  # Outcome at t=1
    A = c(1, 0, 1, ...),
    Y_lag1 = c(0.9, 0.6, 0.8, ...),  # Outcome at t=0
    Y_lag2 = c(0.7, 0.4, 0.6, ...),  # Outcome at t=-1
    X1 = c(...),
    X2 = c(...)
  ),

  # Pre-period 1 dataframe (t=0)
  tibble(
    id = c(1, 2, 3, ...),
    cluster_id = c(1, 1, 2, ...),
    Y = c(0.9, 0.6, 0.8, ...),  # Outcome at t=0
    A = c(1, 0, 1, ...),
    Y_lag1 = c(0.7, 0.4, 0.6, ...),  # Outcome at t=-1
    Y_lag2 = c(0.5, 0.3, 0.5, ...),  # Outcome at t=-2
    X1 = c(...),
    X2 = c(...)
  )
)

# List length = 1 + number_bias_estimates
# For DICE-1: list of 2 dataframes
# For DICE-2: list of 3 dataframes
```

---

### 3. Callaway Data (Same as Raw, Plus Group)

**Format:** Long format with group variable

```R
# For Simulation 1 (state-level groups)
callaway_data <- raw_data %>%
  mutate(group = state_id)  # 1 = treated state, 2-50 = control states

# For Simulation 2 (unit-level groups)
callaway_data <- raw_data %>%
  mutate(group = ifelse(A == 1, 1, id))  # 1 = all treated, each control = own group

# Same long format as raw_data, just with group column added
```

---

### 4. Estimator Output (Single Replication)

**Format:** Tibble with one row per estimator

```R
# Example output from one replication
rep_results <- tibble(
  estimator = c("DiD", "DICE-0", "DICE-1", "DICE-2",
                "Ign-1", "Ign-2", "AugSynth",
                "Callaway-mean-1", "Callaway-mean-S", "Callaway-dist-S"),
  estimate = c(0.05, 0.03, 0.01, 0.02, -0.50, -0.60, -0.40,
               0.02, 0.01, 0.01),
  se = c(0.10, 0.12, 0.15, 0.14, 0.10, 0.11, NA,
         0.16, 0.17, 0.18),
  ci_lower = c(-0.15, -0.21, -0.28, -0.25, -0.70, -0.82, NA,
               -0.29, -0.32, -0.34),
  ci_upper = c(0.25, 0.27, 0.30, 0.29, -0.30, -0.38, NA,
               0.33, 0.34, 0.36),
  varest = c(0.01, 0.014, 0.022, 0.019, 0.01, 0.012, NA,
             0.026, 0.029, 0.032),
  G_star_size = c(NA, NA, NA, NA, NA, NA, NA,
                  50, 35, 25),  # Callaway diagnostic
  n_comparison_groups_tested = c(NA, NA, NA, NA, NA, NA, NA,
                                 700, 700, 700)  # Callaway diagnostic
)

# Dimensions: n_estimators × 7+ columns
```

---

### 5. Aggregated Results (Across All Replications)

**Format:** Tibble with summary statistics by estimator

```R
# Example final table (for one scenario)
final_results <- tibble(
  estimator = c("DiD", "DICE-1", "DICE-2", "Ign-1", "Ign-2",
                "Callaway-mean-1", "Callaway-mean-S"),
  bias = c(-0.21, -0.004, 0.003, -0.003, 0.002,
           0.05, 0.02),
  rmse = c(0.312, 0.172, 0.134, 0.101, 0.088,
           0.180, 0.150),
  cil = c(0.966, 0.657, 0.508, 0.380, 0.334,
          0.700, 0.720),
  coverage = c(88.2, 94.0, 94.5, 93.8, 93.2,
               92.0, 93.5),
  n_na = c(0, 0, 0, 0, 0, 5, 15),  # Number of failed replications
  avg_G_star_size = c(NA, NA, NA, NA, NA,
                      48.2, 32.5)  # Average close comparison set size
)

# Dimensions: n_estimators × 7 columns
```

---

## Function Input/Output Signatures

### DGP Functions

```R
# Simulation 1
GenerateSim1Data <- function(n, zeta, setting = c("linear", "nonlinear")) {
  # Returns: raw_data (tibble, n×4 rows)
}

# Simulation 2
GenerateSim2Data <- function(n, beta_t_spec, gamma_t_spec, functional_form) {
  # Returns: raw_data (tibble, n×4 rows)
}

# Simulation 3
GenerateSim3Data <- function(n_states, units_per_state, sigma_alpha, sigma_lambda) {
  # Returns: raw_data (tibble, n×4 rows)
}
```

### DICE/Ign Pipeline

```R
# Step 1: Preprocessing
processed_data <- GDiD.DataProcess(
  data = raw_data,
  id_var = "id",
  outcome_var = "Y",
  treatment_var = "A",
  time_varying_vars = "Y",
  time_invariant_vars = c("X1", "X2"),
  number_lags = 2,
  periods_post = 1,
  number_bias_estimates = 1
)
# Returns: list of 2 dataframes (post + pre)

# Step 2: Estimation
eif_data <- GenerateEIFs(
  data_list = processed_data,
  sl_lib = c("SL.glm", "SL.ranger"),
  outer_folds = 2,
  sl_folds = 2
)
# Returns: list of 2 dataframes with EIF columns

# Step 3: Output
results <- OutputEstimates(
  eif_data = eif_data,
  cluster_id = "cluster_id"
)
# Returns: tibble with estimator, estimate, varest, lci, uci
```

### Callaway Pipeline

```R
# Single function call
callaway_results <- Callaway.Estimate(
  data = raw_data,
  id_var = "id",
  cluster_var = "cluster_id",
  outcome_var = "Y",
  group_var = "group",
  time_var = "time",
  treated_group = 1,
  pre_periods = c(-2, -1, 0),
  post_period = 1,
  method = "mean-S",
  threshold = 0.25,
  bootstrap = TRUE,
  B = 500
)
# Returns: tibble with estimate, se, ci_lower, ci_upper, G_star_size
```

---

## Memory Footprint

### Per Replication Estimates

**Raw data:**
- 1000 units × 4 time periods = 4000 rows
- ~10 columns × 8 bytes per number = 80 bytes/row
- Total: 320 KB

**DICE processed data:**
- 1000 units × 2 dataframes = 2000 rows
- ~15 columns × 8 bytes = 120 bytes/row
- Total: 240 KB

**SuperLearner models:**
- Random forests: ~10-50 MB per model
- 4 models (2 outcome regressions + 2 propensity scores)
- Total: 40-200 MB (temporary, freed after estimation)

**Callaway bootstrap:**
- 500 bootstrap samples × 320 KB = 160 MB (temporary)

**Total peak memory per replication: ~200-250 MB**

**For 50 cores in parallel: ~10-12.5 GB**

---

## Data Validation Checks

### At Data Generation

```R
# Check 1: Balanced panel
assert_that(length(unique(table(data$id))) == 1)

# Check 2: No missing data
assert_that(sum(is.na(data)) == 0)

# Check 3: Treatment is time-invariant
assert_that(all(data %>%
  group_by(id) %>%
  summarize(n_A = n_distinct(A)) %>%
  pull(n_A) == 1))

# Check 4: Group structure valid (for Callaway)
assert_that(all(data %>%
  filter(A == 1) %>%
  pull(group) == 1))
```

### At Estimation

```R
# Check 1: G* not empty (warn if empty)
if (length(G_star) == 0) {
  warning("No close comparison groups found")
}

# Check 2: Coverage within reasonable range
if (coverage < 0.80 || coverage > 1.0) {
  warning(paste("Coverage out of bounds:", coverage))
}

# Check 3: RMSE not suspiciously large
if (rmse > 10 * abs(true_tau)) {
  warning(paste("Very large RMSE:", rmse))
}
```

---

## File Size Estimates

### Results Files

**Per chunk (100 replications):**
- 100 reps × 10 estimators × 10 columns × 8 bytes = 80 KB
- With overhead: ~100-200 KB per chunk file

**Total for all simulations:**
- Sim 1: 8 scenarios × 5 chunks × 200 KB = 8 MB
- Sim 2: 18 scenarios × 5 chunks × 200 KB = 18 MB
- Sim 3: 1 scenario × 5 chunks × 200 KB = 1 MB
- **Total: ~30 MB** (very manageable!)

### Bootstrap Details Files (Optional)

If we save full bootstrap distributions:
- 500 bootstrap estimates × 8 bytes × 500 reps = 2 MB per chunk
- Total: ~100 MB per simulation
- **Total with bootstrap details: ~300 MB**

**Recommendation:** Don't save full bootstrap distributions, only aggregated SE and CI.
