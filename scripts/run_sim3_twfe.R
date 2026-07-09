#!/usr/bin/env Rscript
# Simulation 3: Staggered adoption with unobserved individual heterogeneity
#
# Purpose: Show DICE handles staggered adoption when treatment selection depends
# on an unobserved individual effect alpha_i (Reviewer 2's latent-heterogeneity
# concern).
#
# DGP (matches paper Section 3.3):
#   n = 1000 units, T = 10 time periods (t = 1, ..., 10).
#   Individual effect: alpha_i ~ N(0, sigma_alpha^2).
#   Potential outcome under control: Y_{it}(0) = alpha_i + lambda_t + eps_{it},
#     with common time trend lambda_t = 0.5 * t and eps_{it} ~ N(0, 1).
#   Three adoption cohorts adopt at t = 5, 7, 9, plus a never-treated group.
#   Selection: units with higher alpha_i are more likely to adopt earlier
#     (a multinomial-logit selection model on alpha_i). The strength of the
#     confounding from unobserved heterogeneity grows with sigma_alpha.
#   True treatment effect: tau = 2 for all treated units in post-treatment
#     periods (t >= adoption time), so the group-time ATT is 2 for every cohort.
#
# Because alpha_i is time-invariant, differencing removes it: standard DiD is
# expected to perform well (parallel trends holds). Naive ignorability
# estimators (Ign) that treat lagged outcomes as sufficient controls are
# expected to be biased because alpha_i is unobserved. DICE applies the
# stable-bias correction and should recover tau despite the latent heterogeneity.
#
# Estimation follows the group-time framework (paper Section 3.1): for each
# adoption cohort we estimate the ATT at the adoption period using the
# never-treated units as the comparison group, then aggregate across cohorts
# with weights proportional to the number of treated units in each cohort
# (the "average effect among the treated" weighting in the paper's eq. for
# aggregated effects).
#
# Usage:
#   Rscript scripts/run_sim3_twfe.R [n_reps] [sample_size] [sl_mode] [sigma_alpha]
#
# Defaults: 5 reps, n=1000, fast SL, sigma_alpha=1.5.
# Set sigma_alpha=0 to run all four heterogeneity levels {0.5, 1.0, 1.5, 2.5}.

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
} else if (file.exists("dice/R/gdid.R")) {
  # Already in project root
} else if (file.exists("../dice/R/gdid.R")) {
  setwd("..")
} else {
  stop("Cannot find project root. Run from the dice/ directory.")
}

source("dice/R/gdid.R")
source("dice/R/sim_callaway_integration.R")

if (sl_mode == "fast") {
  sl.libs <- "SL.glm"
} else {
  sl.libs <- c("SL.glm", "SL.ranger", "SL.gam")
}

# Adoption structure and true effect (paper Section 3.3)
COHORTS <- c(5, 7, 9)   # adoption times
N_PERIODS <- 10
TAU <- 2                # true group-time ATT for every cohort/period

cat(sprintf("=== Simulation 3 (staggered adoption): %d reps, n=%d, sigma_alpha=%.1f, SL=%s ===\n",
            n_reps, sample_size, sigma_alpha, sl_mode))

expit <- function(x) exp(x) / (1 + exp(x))

################################################################################
# DGP
################################################################################

#' Generate a staggered-adoption population with individual heterogeneity.
#'
#' Y_{it}(0) = alpha_i + 0.5 t + eps_{it}; treated units get +tau for t >= adopt.
#' Adoption cohort is drawn from a multinomial-logit selection model on alpha_i
#' so that higher alpha_i favors earlier adoption (and never-treated is the
#' baseline category), making alpha_i an unobserved confounder.
#'
#' @return long-format tibble with columns id, time, Y, A, post, group, alpha.
#'   `group` is the adoption time (5, 7, 9) or Inf for never-treated.
GenerateStaggeredPopulation <- function(n = 1000,
                                        sigma_alpha = 1.5,
                                        tau = TAU,
                                        cohorts = COHORTS,
                                        n_periods = N_PERIODS,
                                        lambda_slope = 0.5,
                                        # selection coefficients on alpha_i for
                                        # cohorts (earliest first); never-treated
                                        # is the reference category (coef 0).
                                        sel_coefs = c(1.5, 1.0, 0.5)) {

  alpha <- rnorm(n, 0, sigma_alpha)

  # Multinomial-logit selection on alpha_i. Categories, in order:
  #   {adopt at cohorts[1], cohorts[2], cohorts[3], never-treated}.
  # Linear predictors are sel_coefs * alpha for the adopting cohorts and 0 for
  # never-treated, so larger alpha shifts mass toward earlier adoption.
  eta <- cbind(outer(alpha, sel_coefs), 0)     # n x (K+1)
  probs <- exp(eta) / rowSums(exp(eta))
  cat_idx <- apply(probs, 1, function(p) sample.int(length(p), 1, prob = p))

  group_levels <- c(cohorts, Inf)
  group <- group_levels[cat_idx]

  # Build the balanced panel. `alpha` and `group` are length-n vectors indexed
  # by unit id; A, treated_now, and Y are then derived from the per-row columns.
  panel <- expand.grid(id = 1:n, time = 1:n_periods) %>%
    as_tibble() %>%
    arrange(id, time) %>%
    mutate(
      alpha = alpha[id],
      group = group[id],
      A = as.integer(is.finite(group)),          # ever-treated indicator
      lambda = lambda_slope * time,
      eps = rnorm(n()),
      Y0 = alpha + lambda + eps,
      treated_now = as.integer(A == 1 & time >= group),
      Y = Y0 + tau * treated_now,
      post = NA_integer_                          # cohort-specific; set later
    ) %>%
    select(id, time, Y, A, post, group, alpha)

  attr(panel, "true_att") <- tau
  panel
}

################################################################################
# Estimation helpers
################################################################################

ModProc <- function(mod) {
  covmat <- sandwich::vcovHC(mod, type = "HC1")
  varest <- covmat[2, 2]
  tibble(estimate = coef(mod)[2], varest = varest,
         lci = estimate - 1.96 * sqrt(varest),
         uci = estimate + 1.96 * sqrt(varest))
}

#' Estimate cohort-specific adoption-period ATTs (DiD, DICE, Ign, Callaway).
#'
#' Restricts to the treated cohort (adopting at time g) plus the never-treated
#' units, over periods 1..g, with the adoption period g as the single post
#' period. Returns one row per estimator for this cohort.
EstimateCohort <- function(pop, g, sl.libs) {
  sub <- pop %>%
    filter(group == g | is.infinite(group)) %>%
    filter(time <= g) %>%
    mutate(A = as.integer(group == g),
           post = as.integer(time == g)) %>%
    select(id, time, Y, A, post)

  n_treated <- sub %>% filter(time == g, A == 1) %>% nrow()

  # --- DiD: 2-period difference (adoption period vs last pre-period) ---
  did_res <- tryCatch({
    dd <- sub %>%
      filter(time %in% c(g - 1, g)) %>%
      arrange(id, time) %>%
      group_by(id) %>%
      mutate(dY = Y - lag(Y)) %>%
      ungroup() %>%
      filter(time == g)
    ModProc(lm(dY ~ A, dd)) %>% mutate(estimator = "DiD")
  }, error = function(e) tibble(estimator = "DiD", estimate = NA_real_,
                                varest = NA_real_, lci = NA_real_, uci = NA_real_))

  # --- DICE (gIgn) and Ign: condition on lagged outcomes ---
  dice_row <- function(number_lags, suffix) {
    tryCatch({
      proc <- GDiD.DataProcess(sub, id_var = "id",
                               outcome_var = "Y", treatment_var = "A",
                               time_varying_vars = "Y", time_invariant_vars = NULL,
                               periods_post = 1, number_bias_estimates = 1,
                               number_lags = number_lags)
      res <- proc %>%
        GenerateEIFs(sl_lib = sl.libs, outer_folds = 2, sl_folds = 2) %>%
        OutputEstimates(bias_weights = 1) %>%
        .$res %>%
        filter(estimator %in% c("gIgn", "Ign")) %>%
        mutate(estimator = paste0(estimator, suffix))
      res
    }, error = function(e) tibble(estimator = paste0(c("gIgn", "Ign"), suffix),
                                  estimate = NA_real_, varest = NA_real_,
                                  lci = NA_real_, uci = NA_real_))
  }
  dice1 <- dice_row(1, "-lag1")
  dice2 <- dice_row(2, "-lag2")

  # --- Callaway: natural groups (this cohort vs never-treated) ---
  callaway_res <- tryCatch({
    cdat <- pop %>%
      filter(group == g | is.infinite(group)) %>%
      filter(time <= g) %>%
      mutate(group_id = if_else(group == g, as.integer(g), 0L),
             cluster_id = id) %>%
      select(id, cluster_id, time, Y, A, group = group_id)
    CallawaySimulation3(
      data = cdat,
      treated_groups = as.integer(g),
      comparison_groups = 0L,
      pre_periods = 1:(g - 1),
      post_period = g,
      thresholds = c(1.0, 2.0),
      bootstrap = FALSE
    ) %>%
      transmute(estimator, estimate, varest = variance_estimate, lci, uci)
  }, error = function(e) tibble(estimator = "Callaway-ERROR", estimate = NA_real_,
                                varest = NA_real_, lci = NA_real_, uci = NA_real_))

  bind_rows(did_res, dice1, dice2, callaway_res) %>%
    mutate(cohort = g, n_treated = n_treated)
}

#' Aggregate cohort-specific estimates into a single ATT per estimator.
#'
#' Point estimate: weighted mean across cohorts with weights proportional to the
#' number of treated units (the "average effect among the treated" aggregation).
#' Variance: sum_g w_g^2 varest_g. This treats cohorts as independent given the
#' large shared never-treated comparison pool; it ignores the (positive)
#' covariance induced by the shared controls, so the aggregate CI is a
#' first-order approximation. Monte Carlo coverage below reflects any resulting
#' miscalibration directly.
AggregateCohorts <- function(cohort_res) {
  cohort_res %>%
    filter(!grepl("ERROR", estimator)) %>%
    group_by(estimator) %>%
    summarize(
      w = list(n_treated / sum(n_treated)),
      estimate = sum((n_treated / sum(n_treated)) * estimate),
      varest = sum((n_treated / sum(n_treated))^2 * varest),
      .groups = "drop"
    ) %>%
    mutate(
      lci = estimate - 1.96 * sqrt(varest),
      uci = estimate + 1.96 * sqrt(varest)
    ) %>%
    select(estimator, estimate, varest, lci, uci)
}

RunStaggeredReplication <- function(pop, sl.libs) {
  cohort_res <- map(COHORTS, ~EstimateCohort(pop, .x, sl.libs)) %>% bind_rows()
  AggregateCohorts(cohort_res)
}

################################################################################
# Main simulation loop
################################################################################

scenarios <- tibble(
  sigma_alpha = c(0.5, 1.0, 1.5, 2.5),
  label = c("Low heterogeneity (0.5)",
            "Moderate heterogeneity (1.0)",
            "High heterogeneity (1.5)",
            "Very high heterogeneity (2.5)")
)

# If a specific sigma_alpha is requested (and matches a scenario), run only that.
# Use sigma_alpha=0 to run ALL scenarios.
if (sigma_alpha > 0 && sigma_alpha %in% scenarios$sigma_alpha) {
  scenarios <- scenarios %>% filter(sigma_alpha == !!sigma_alpha)
}

all_results <- list()
idx <- 1

for (s in 1:nrow(scenarios)) {
  sc <- scenarios[s, ]
  cat(sprintf("\n--- %s ---\n", sc$label))

  for (rep in 1:n_reps) {
    # Fresh draw of the population each replication: individual effects,
    # cohort selection, and noise are all redrawn.
    set.seed(20260709 + seed_offset + s * 100000 + rep)
    pop <- GenerateStaggeredPopulation(n = sample_size,
                                       sigma_alpha = sc$sigma_alpha,
                                       tau = TAU)

    res <- tryCatch(
      RunStaggeredReplication(pop, sl.libs),
      error = function(e) {
        cat(sprintf("  Rep %d ERROR: %s\n", rep, conditionMessage(e)))
        tibble(estimator = "FULL_ERROR", estimate = NA_real_,
               varest = NA_real_, lci = NA_real_, uci = NA_real_)
      }
    )
    all_results[[idx]] <- res %>%
      mutate(rep = rep, sigma_alpha = sc$sigma_alpha, scenario = sc$label)
    idx <- idx + 1
    if (rep %% 10 == 0) cat(sprintf("  Rep %d/%d done\n", rep, n_reps))
  }
}

final_results <- bind_rows(all_results)

summary_results <- final_results %>%
  filter(!grepl("Bias|ERROR", estimator)) %>%
  group_by(scenario, estimator) %>%
  summarize(
    mean_est = mean(estimate, na.rm = TRUE),
    bias = mean(estimate, na.rm = TRUE) - TAU,
    rmse = sqrt(mean((estimate - TAU)^2, na.rm = TRUE)),
    sd = sd(estimate, na.rm = TRUE),
    coverage = mean(lci < TAU & uci > TAU, na.rm = TRUE),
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
