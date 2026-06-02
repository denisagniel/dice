#!/usr/bin/env Rscript
# Simulation 3: Two-Way Fixed Effects with Group Structure
#
# Purpose: Show DICE handles unobserved heterogeneity (Reviewer 2 concern)
# DGP: Y_{it}(0) = alpha_i + lambda_t + epsilon_{it}
# Treatment: Groups 1-3 treated at t=0, groups 4-10 never treated
# Selection: Treatment correlated with alpha_i (unobserved FE)
# True ATT = tau (default 2)
#
# This is the scenario where Callaway is DESIGNED to work (natural groups).
# DICE should also work via symmetric conditioning on lagged outcomes.
# DiD should work (parallel trends holds under additive FE).
# Ignorability should FAIL (alpha_i is unobserved).
#
# Usage:
#   Rscript scripts/run_sim3_twfe.R [n_reps] [sample_size] [sl_mode] [sigma_alpha]
#
# Defaults: 5 reps, n=1000, fast, sigma_alpha=1.5

args <- commandArgs(trailingOnly = TRUE)
n_reps <- ifelse(length(args) >= 1, as.integer(args[1]), 5)
sample_size <- ifelse(length(args) >= 2, as.integer(args[2]), 1000)
sl_mode <- ifelse(length(args) >= 3, args[3], "fast")
sigma_alpha <- ifelse(length(args) >= 4, as.numeric(args[4]), 1.5)

seed_offset <- as.integer(Sys.getenv("DICE_SEED_OFFSET", "0"))

library(tidyverse)
library(sandwich)

# Set working directory to project root
if (Sys.getenv("SLURM_SUBMIT_DIR") != "") {
  setwd(Sys.getenv("SLURM_SUBMIT_DIR"))
} else if (file.exists("gdid/R/gdid.R")) {
  # Already in project root
} else if (file.exists("../gdid/R/gdid.R")) {
  setwd("..")
} else {
  stop("Cannot find project root. Run from the dice/ directory.")
}

source("gdid/R/gdid.R")
source("gdid/R/sim_callaway_integration.R")

if (sl_mode == "fast") {
  sl.libs <- "SL.glm"
} else {
  sl.libs <- c("SL.glm", "SL.ranger", "SL.gam")
}

cat(sprintf("=== Simulation 3 (TWFE): %d reps, n=%d, sigma_alpha=%.1f, SL=%s ===\n",
            n_reps, sample_size, sigma_alpha, sl_mode))

################################################################################
# DGP
################################################################################

GenerateTWFEPopulation <- function(n_groups = 10,
                                   units_per_group = 100,
                                   n_treated_groups = 3,
                                   sigma_alpha = 1.5,
                                   sigma_lambda = 0.5,
                                   tau = 2,
                                   n_pre = 3,
                                   n_post = 1) {
  #' Generate a two-way fixed effects population
  #'
  #' Y_{it}(0) = alpha_g + lambda_t + epsilon_{it}
  #' Y_{it}(1) = Y_{it}(0) + tau  (for post-period only)
  #'
  #' Selection: groups with higher alpha_g are more likely treated
  #' Specifically: treated groups drawn from N(mu_high, sigma_alpha)
  #'              control groups drawn from N(mu_low, sigma_alpha)

  n_control_groups <- n_groups - n_treated_groups
  n_total <- n_groups * units_per_group
  n_periods <- n_pre + n_post

  # Group fixed effects: treated groups have higher means
  alpha_g <- c(
    rnorm(n_treated_groups, mean = 1.0, sd = sigma_alpha),   # Treated groups
    rnorm(n_control_groups, mean = -0.5, sd = sigma_alpha)   # Control groups
  )

  # Time effects
  lambda_t <- cumsum(c(0, rnorm(n_periods - 1, 0, sigma_lambda)))

  # Build panel
  data <- expand.grid(
    unit_in_group = 1:units_per_group,
    group = 1:n_groups,
    time = 1:n_periods
  ) %>%
    as_tibble() %>%
    mutate(
      id = (group - 1) * units_per_group + unit_in_group,
      A = as.integer(group <= n_treated_groups),
      alpha = alpha_g[group],
      lambda = lambda_t[time],
      epsilon = rnorm(n(), 0, 1),
      # Potential outcome under control
      Y0 = alpha + lambda + epsilon,
      # Post indicator
      post = as.integer(time > n_pre),
      # Observed outcome
      Y = ifelse(A == 1 & post == 1, Y0 + tau, Y0)
    ) %>%
    select(id, group, time, Y, A, post, alpha)

  attr(data, "true_att") <- tau
  attr(data, "alpha_g") <- alpha_g
  attr(data, "lambda_t") <- lambda_t
  data
}

################################################################################
# Estimation functions
################################################################################

ModProc <- function(mod) {
  covmat <- sandwich::vcovHC(mod, type = "HC1")
  varest <- covmat[2, 2]
  tibble(estimate = coef(mod)[2], varest = varest,
         lci = estimate - 1.96 * sqrt(varest),
         uci = estimate + 1.96 * sqrt(varest))
}

RunTWFEReplication <- function(pop_data, sample_size, sl.libs, tau) {
  n_total <- length(unique(pop_data$id))

  # Sample units (maintaining group structure)
  sampled_ids <- sample(unique(pop_data$id), sample_size, replace = FALSE)
  samp <- pop_data %>% filter(id %in% sampled_ids)

  n_pre <- max(samp$time[samp$post == 0])
  post_period <- n_pre + 1

  # --- DiD and gDiD ---
  # Compute first and second differences at the POST period
  diff_data <- samp %>%
    filter(time >= (n_pre - 1)) %>%
    arrange(id, time) %>%
    group_by(id) %>%
    mutate(dY = Y - lag(Y), d2Y = dY - lag(dY)) %>%
    ungroup()

  did_data <- diff_data %>% filter(time == post_period)  # dY = Y_post - Y_pre
  gdid_data <- diff_data %>% filter(time == post_period) # d2Y = (Y_post - Y_pre) - (Y_pre - Y_pre-1)

  did.res <- ModProc(lm(dY ~ A, did_data)) %>% mutate(estimator = "DiD")
  gdid.res <- tryCatch(
    ModProc(lm(d2Y ~ A, gdid_data)) %>% mutate(estimator = "gDiD"),
    error = function(e) tibble(estimator = "gDiD", estimate = NA_real_,
                                varest = NA_real_, lci = NA_real_, uci = NA_real_)
  )

  # --- DICE (gIgn) ---
  # Need long-format data with Y, time, id, A, post
  dice_data <- samp %>% select(id, time, Y, A, post)

  # DICE with 1 lag
  dice.res1 <- tryCatch({
    proc1 <- GDiD.DataProcess(dice_data, id_var = "id",
                              outcome_var = "Y", treatment_var = "A",
                              time_varying_vars = "Y", time_invariant_vars = NULL,
                              periods_post = 1, number_bias_estimates = 1, number_lags = 1)
    # proc1 already contains only sampled units (dice_data is pre-filtered)
    proc1 %>%
      GenerateEIFs(sl_lib = sl.libs, outer_folds = 2, sl_folds = 2) %>%
      OutputEstimates(cluster_id = "id", bias_weights = 1) %>%
      .$res %>%
      mutate(estimator = paste0(estimator, "-lag1"))
  }, error = function(e) {
    tibble(estimator = "ERROR-lag1", estimate = NA_real_,
           varest = NA_real_, lci = NA_real_, uci = NA_real_)
  })

  # DICE with 2 lags (if enough pre-periods)
  dice.res2 <- tryCatch({
    proc2 <- GDiD.DataProcess(dice_data, id_var = "id",
                              outcome_var = "Y", treatment_var = "A",
                              time_varying_vars = "Y", time_invariant_vars = NULL,
                              periods_post = 1, number_bias_estimates = 1, number_lags = 2)
    proc2 %>%
      GenerateEIFs(sl_lib = sl.libs, outer_folds = 2, sl_folds = 2) %>%
      OutputEstimates(cluster_id = "id", bias_weights = 1) %>%
      .$res %>%
      mutate(estimator = paste0(estimator, "-lag2"))
  }, error = function(e) {
    tibble(estimator = "ERROR-lag2", estimate = NA_real_,
           varest = NA_real_, lci = NA_real_, uci = NA_real_)
  })

  # --- Callaway (group-level) ---
  # This is where Callaway should shine: natural groups
  treated_groups <- sort(unique(samp$group[samp$A == 1]))
  control_groups <- sort(unique(samp$group[samp$A == 0]))
  pre_periods <- 1:n_pre

  callaway.res <- tryCatch({
    CallawaySimulation3(
      data = samp %>% mutate(cluster_id = id),
      treated_groups = treated_groups,
      comparison_groups = control_groups,
      pre_periods = pre_periods,
      post_period = post_period,
      thresholds = c(1.0, 2.0),  # Wider thresholds for group-level
      bootstrap = FALSE
    ) %>%
      transmute(estimator, estimate, varest = variance_estimate, lci, uci)
  }, error = function(e) {
    tibble(estimator = "Callaway-ERROR", estimate = NA_real_,
           varest = NA_real_, lci = NA_real_, uci = NA_real_)
  })

  # Combine all results
  bind_rows(did.res, gdid.res, dice.res1, dice.res2, callaway.res) %>%
    select(-any_of("weights"))
}

################################################################################
# Main simulation loop
################################################################################

# Generate scenarios with different sigma_alpha values
# Higher sigma_alpha = more group heterogeneity = harder for methods without groups
scenarios <- tibble(
  sigma_alpha = c(0.5, 1.0, 1.5, 2.5),
  label = c("Low heterogeneity (0.5)",
            "Moderate heterogeneity (1.0)",
            "High heterogeneity (1.5)",
            "Very high heterogeneity (2.5)")
)

# If sigma_alpha specified via CLI and matches a scenario, use only that
# Use sigma_alpha=0 to run ALL scenarios
if (sigma_alpha > 0 && sigma_alpha %in% scenarios$sigma_alpha) {
  scenarios <- scenarios %>% filter(sigma_alpha == !!sigma_alpha)
}

tau <- 2  # True treatment effect

all_results <- list()
idx <- 1

for (s in 1:nrow(scenarios)) {
  sc <- scenarios[s, ]
  cat(sprintf("\n--- %s ---\n", sc$label))

  set.seed(42 + seed_offset + s * 100)
  pop_data <- GenerateTWFEPopulation(
    n_groups = 10,
    units_per_group = 200,  # 2000 total for superpopulation sampling
    n_treated_groups = 3,
    sigma_alpha = sc$sigma_alpha,
    tau = tau,
    n_pre = 3,
    n_post = 1
  )

  cat(sprintf("  Population: %d units, %d groups\n",
              length(unique(pop_data$id)), length(unique(pop_data$group))))
  cat(sprintf("  Group alphas: treated=[%.2f,%.2f,%.2f], control=[%.2f,...,%.2f]\n",
              attr(pop_data, "alpha_g")[1], attr(pop_data, "alpha_g")[2],
              attr(pop_data, "alpha_g")[3], attr(pop_data, "alpha_g")[4],
              attr(pop_data, "alpha_g")[10]))

  for (rep in 1:n_reps) {
    res <- tryCatch(
      RunTWFEReplication(pop_data, sample_size, sl.libs, tau),
      error = function(e) {
        cat(sprintf("  Rep %d ERROR: %s\n", rep, conditionMessage(e)))
        tibble(estimator = "FULL_ERROR", estimate = NA_real_)
      }
    )
    all_results[[idx]] <- res %>%
      mutate(rep = rep, sigma_alpha = sc$sigma_alpha, scenario = sc$label)
    idx <- idx + 1
    if (rep %% 10 == 0) cat(sprintf("  Rep %d/%d done\n", rep, n_reps))
  }
}

# Combine and summarize
final_results <- bind_rows(all_results)

summary_results <- final_results %>%
  filter(!grepl("Bias|ERROR", estimator)) %>%
  group_by(scenario, estimator) %>%
  summarize(
    mean_est = mean(estimate, na.rm = TRUE),
    bias = mean(estimate, na.rm = TRUE) - tau,
    rmse = sqrt(mean((estimate - tau)^2, na.rm = TRUE)),
    sd = sd(estimate, na.rm = TRUE),
    coverage = mean(lci < tau & uci > tau, na.rm = TRUE),
    n_reps = sum(!is.na(estimate)),
    .groups = "drop"
  )

cat("\n\n=== SUMMARY (true ATT = 2) ===\n")
print(summary_results %>% select(scenario, estimator, bias, rmse, sd, coverage, n_reps), n = 60)

# Save
chunk_id <- Sys.getenv("SLURM_ARRAY_TASK_ID", "local")
outfile <- sprintf("scripts/results/sim3_twfe_results_%dreps_n%d_sa%.1f_task%s.rds",
                   n_reps, sample_size, sigma_alpha, chunk_id)
dir.create("scripts/results", showWarnings = FALSE)
saveRDS(final_results, outfile)
cat(sprintf("\nResults saved to: %s\n", outfile))
