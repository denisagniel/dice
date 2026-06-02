#!/usr/bin/env Rscript
# Run Simulation 2 (Flexible DGP) - cluster or local
#
# Usage:
#   Rscript scripts/run_sim2.R [n_reps] [sample_size] [scenario_idx]
#
# Defaults: 500 reps, n=1000, all scenarios
# For cluster: submit one job per scenario (1-10), then combine

args <- commandArgs(trailingOnly = TRUE)
n_reps <- ifelse(length(args) >= 1, as.integer(args[1]), 5)
sample_size <- ifelse(length(args) >= 2, as.integer(args[2]), 1000)
scenario_idx <- if (length(args) >= 3) as.integer(args[3]) else NULL
# 4th arg: "fast" for SL.glm only (~5s/rep), "full" for SL.glm+ranger+gam (~54s/rep)
sl_mode <- ifelse(length(args) >= 4, args[4], "full")

# Seed offset for parallel chunks (set via DICE_SEED_OFFSET env var)
seed_offset <- as.integer(Sys.getenv("DICE_SEED_OFFSET", "0"))

library(tidyverse)
library(sandwich)  # for vcovHC

# Set working directory to project root (handles both local and cluster)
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
source("scripts/att.R")

expit = function(x) exp(x) / (1 + exp(x))
nlfun1 = function(x) sign(x) * exp(abs(sin(x))) * (abs(x) > 1) + (0.9 * x + x^3) * (abs(x) <= 1)
nlfun2 = function(x) (x - x^2) * (abs(x) <= 1.5) + 2 * sign(x) * log(abs(x)) * (abs(x) > 1.5)

ModProc <- function(mod) {
  covmat <- sandwich::vcovHC(mod, type = "HC1")
  varest = covmat[2,2]
  tibble(estimate = coef(mod)[2], varest = varest,
         lci = estimate - 1.96 * sqrt(varest),
         uci = estimate + 1.96 * sqrt(varest))
}

# Define scenarios
scenarios <- tibble(
  idx = 1:10,
  name = c("No Y effects: constant",
           "No Y effects: linear effect growth",
           "No Y effects: random effect changes",
           "Y effects constant: constant theta",
           "Y effects constant: linear effect growth",
           "Y effects constant: random changes",
           "Theta effects constant: linear growth",
           "Theta effects constant: random changes",
           "Changing effects: linear effect growth",
           "Changing effects: random changes"),
  theta_coefs = list(
    c(1, 1, 1, 1, 1),
    c(0.5, 1, 1.5, 2, 2.5),
    c(1, -0.5, 2, 1.5, -0.5),
    c(1, 1, 1, 1, 1),
    c(0.5, 1, 1.5, 2, 2.5),
    c(1, -0.5, 2, 1.5, -0.5),
    c(1, 1, 1, 1, 1),
    c(1, 1, 1, 1, 1),
    c(0.5, 1, 1.5, 2, 2.5),
    c(1, -0.5, 1, 1.5, -0.5)
  ),
  pre_y_coefs = list(
    c(0, 0, 0, 0, 0),
    c(0, 0, 0, 0, 0),
    c(0, 0, 0, 0, 0),
    c(1, 1, 1, 1, 1),
    c(1, 1, 1, 1, 1),
    c(1, 1, 1, 1, 1),
    c(0.5, 0.75, 1, 1.25, 1.5),
    c(1.25, -0.75, 0.5, -0.5, 1),
    c(0.5, 0.75, 1, 1.25, 1.5),
    c(1.25, -0.75, 0.5, -0.5, 1)
  )
)

# Select scenarios to run
if (!is.null(scenario_idx)) {
  scenarios <- scenarios %>% filter(idx == scenario_idx)
}

if (sl_mode == "fast") {
  sl.libs <- "SL.glm"
} else {
  sl.libs <- c("SL.glm", "SL.ranger", "SL.gam")
}
cat(sprintf("SL mode: %s (libs: %s)\n", sl_mode, paste(sl.libs, collapse=", ")))

cat(sprintf("=== Simulation 2: %d reps, n=%d, %d scenarios ===\n",
            n_reps, sample_size, nrow(scenarios)))

GeneratePopulation <- function(pop_size, theta_coefs, pre_y_coefs) {
  # Generate all 3 models (Linear, No theta-Y interactions, Nonlinear)
  data1 = tibble(
    id = 1:pop_size, theta = rnorm(pop_size, 0, 1),
    pi = expit(theta), A = rbinom(pop_size, 1, pi),
    Y0 = rnorm(pop_size, 0, 1),
    Y0.t0 = pre_y_coefs[1]*Y0    + theta_coefs[1]*theta + 0 + rnorm(pop_size, 0, 1),
    Y0.t1 = pre_y_coefs[2]*Y0.t0 + theta_coefs[2]*theta + 1 + rnorm(pop_size, 0, 1),
    Y0.t2 = pre_y_coefs[3]*Y0.t1 + theta_coefs[3]*theta + 2 + rnorm(pop_size, 0, 1),
    Y0.t3 = pre_y_coefs[4]*Y0.t2 + theta_coefs[4]*theta + 3 + rnorm(pop_size, 0, 1),
    Y0.t4 = pre_y_coefs[5]*Y0.t3 + theta_coefs[5]*theta + 4 + rnorm(pop_size, 0, 1)
  ) %>% gather(time, Y, Y0.t0:Y0.t4) %>%
    mutate(time = as.numeric(str_extract(time, "[0-9]$")), model = "Linear")

  data2 = tibble(
    id = 1:pop_size, theta = rnorm(pop_size, 0, 1),
    pi = expit(nlfun2(theta)), A = rbinom(pop_size, 1, pi),
    Y0 = rnorm(pop_size, 0, 1),
    Y0.t0 = pre_y_coefs[1]*nlfun1(Y0)    + theta_coefs[1]*nlfun2(theta) + 0 + rnorm(pop_size, 0, 1),
    Y0.t1 = pre_y_coefs[2]*nlfun1(Y0.t0) + theta_coefs[2]*nlfun2(theta) + 1 + rnorm(pop_size, 0, 1),
    Y0.t2 = pre_y_coefs[3]*nlfun1(Y0.t1) + theta_coefs[3]*nlfun2(theta) + 2 + rnorm(pop_size, 0, 1),
    Y0.t3 = pre_y_coefs[4]*nlfun1(Y0.t2) + theta_coefs[4]*nlfun2(theta) + 3 + rnorm(pop_size, 0, 1),
    Y0.t4 = pre_y_coefs[5]*nlfun1(Y0.t3) + theta_coefs[5]*nlfun2(theta) + 4 + rnorm(pop_size, 0, 1)
  ) %>% gather(time, Y, Y0.t0:Y0.t4) %>%
    mutate(time = as.numeric(str_extract(time, "[0-9]$")), model = "No theta-Y interactions")

  data3 = tibble(
    id = 1:pop_size, theta = rnorm(pop_size, 0, 1),
    pi = expit(nlfun2(theta)), A = rbinom(pop_size, 1, pi),
    Y0 = rnorm(pop_size, 0, 1),
    Y0.t0 = pre_y_coefs[1]*nlfun1(Y0) + theta_coefs[1]*nlfun2(theta) + 0.5*pre_y_coefs[1]*theta*Y0 + rnorm(pop_size, 0, 1),
    Y0.t1 = pre_y_coefs[2]*nlfun1(Y0.t0) + theta_coefs[2]*nlfun2(theta) + 0.5*pre_y_coefs[2]*theta*Y0.t0 + 1 + rnorm(pop_size, 0, 1),
    Y0.t2 = pre_y_coefs[3]*nlfun1(Y0.t1) + theta_coefs[3]*nlfun2(theta) + 0.5*pre_y_coefs[3]*theta*Y0.t1 + 2 + rnorm(pop_size, 0, 1),
    Y0.t3 = pre_y_coefs[4]*nlfun1(Y0.t2) + theta_coefs[4]*nlfun2(theta) + 0.5*pre_y_coefs[4]*theta*Y0.t2 + 3 + rnorm(pop_size, 0, 1),
    Y0.t4 = pre_y_coefs[5]*nlfun1(Y0.t3) + theta_coefs[5]*nlfun2(theta) + 0.5*pre_y_coefs[5]*theta*Y0.t3 + 4 + rnorm(pop_size, 0, 1)
  ) %>% gather(time, Y, Y0.t0:Y0.t4) %>%
    mutate(time = as.numeric(str_extract(time, "[0-9]$")), model = "Nonlinear")

  bind_rows(data1, data2, data3)
}

RunOneReplication <- function(pop_data, model_name, sample_size, sl.libs) {
  mod_data <- pop_data %>% filter(model == model_name)
  pop_size <- length(unique(mod_data$id))

  # Process data
  all_data <- mod_data %>% mutate(post = ifelse(time >= 3, 1, 0))

  proc_data1 <- GDiD.DataProcess(all_data, id_var = "id",
                                  outcome_var = "Y", treatment_var = "A",
                                  time_varying_vars = "Y", time_invariant_vars = NULL,
                                  periods_post = 1, number_bias_estimates = 1, number_lags = 1)

  proc_data2 <- GDiD.DataProcess(all_data, id_var = "id",
                                  outcome_var = "Y", treatment_var = "A",
                                  time_varying_vars = "Y", time_invariant_vars = NULL,
                                  periods_post = 1, number_bias_estimates = 1, number_lags = 2)

  dat <- all_data %>%
    filter(time >= 1 & time <= 3) %>%
    group_by(id) %>% mutate(dY = Y - lag(Y), d2Y = dY - lag(dY)) %>% ungroup()

  cdid_dat <- all_data %>%
    group_by(id) %>% mutate(X = lag(Y, 2)) %>% filter(time == 3) %>% ungroup()

  # Sample

  ROWS <- sample(1:pop_size, sample_size, replace = FALSE)

  # DICE estimators
  ign.res1 <- tryCatch({
    proc_data1 %>% map(~.x[ROWS, ]) %>%
      GenerateEIFs(sl_lib = sl.libs, outer_folds = 2, sl_folds = 2) %>%
      OutputEstimates(cluster_id = "id", bias_weights = 1) %>%
      .$res %>% mutate(estimator = paste0(estimator, "-lag1"))
  }, error = function(e) tibble(estimator = "ERROR-lag1", estimate = NA_real_,
                                 varest = NA_real_, lci = NA_real_, uci = NA_real_))

  ign.res2 <- tryCatch({
    proc_data2 %>% map(~.x[ROWS, ]) %>%
      GenerateEIFs(sl_lib = sl.libs, outer_folds = 2, sl_folds = 2) %>%
      OutputEstimates(cluster_id = "id", bias_weights = 1) %>%
      .$res %>% mutate(estimator = paste0(estimator, "-lag2"))
  }, error = function(e) tibble(estimator = "ERROR-lag2", estimate = NA_real_,
                                 varest = NA_real_, lci = NA_real_, uci = NA_real_))

  # DiD / gDiD
  did.samp <- dat %>% filter(time == 3 & id %in% ROWS)
  did.res <- ModProc(lm(dY ~ A, did.samp)) %>% mutate(estimator = "DiD")
  gdid.res <- ModProc(lm(d2Y ~ A, did.samp)) %>% mutate(estimator = "gDiD")

  # cDiD
  cdid.samp <- cdid_dat %>% filter(id %in% ROWS)
  cdid.res <- tryCatch({
    att(cdid.samp$Y, cdid.samp$A, select(cdid.samp, X), sl.lib = sl.libs) %>%
      .$res %>% select(estimate = est, varest = se, lci = ci.ll, uci = ci.ul) %>%
      mutate(varest = varest^2) %>% slice(3) %>% mutate(estimator = "cDiD")
  }, error = function(e) tibble(estimator = "cDiD", estimate = NA_real_,
                                 varest = NA_real_, lci = NA_real_, uci = NA_real_))

  # Callaway
  callaway_data <- all_data %>% filter(id %in% ROWS) %>% select(id, time, Y, A)
  callaway.res <- tryCatch({
    CallawaySimulation2(callaway_data, pre_periods = c(1, 2, 3), post_period = 4,
                        thresholds = c(0.5), bootstrap = FALSE) %>%
      transmute(estimator, estimate, varest = variance_estimate, lci, uci)
  }, error = function(e) tibble(estimator = character(), estimate = numeric(),
                                 varest = numeric(), lci = numeric(), uci = numeric()))

  bind_rows(did.res, gdid.res, ign.res1, ign.res2, cdid.res, callaway.res) %>%
    select(-any_of("weights")) %>%
    mutate(model = model_name)
}

# Main loop
all_results <- list()
result_idx <- 1

for (s in 1:nrow(scenarios)) {
  sc <- scenarios[s, ]
  cat(sprintf("\n--- Scenario %d: %s ---\n", sc$idx, sc$name))

  set.seed(sc$idx * 1000 + seed_offset)
  pop_data <- GeneratePopulation(1e5, sc$theta_coefs[[1]], sc$pre_y_coefs[[1]])

  for (model_name in c("Linear", "No theta-Y interactions", "Nonlinear")) {
    cat(sprintf("  Model: %s\n", model_name))

    for (rep in 1:n_reps) {
      res <- tryCatch(
        RunOneReplication(pop_data, model_name, sample_size, sl.libs),
        error = function(e) {
          cat(sprintf("    Rep %d ERROR: %s\n", rep, conditionMessage(e)))
          tibble(estimator = "FULL_ERROR", estimate = NA_real_,
                 model = model_name)
        }
      )
      all_results[[result_idx]] <- res %>%
        mutate(rep = rep, scenario = sc$name, scenario_idx = sc$idx)
      result_idx <- result_idx + 1
      if (rep %% 10 == 0) cat(sprintf("    Rep %d/%d done\n", rep, n_reps))
    }
  }
}

# Combine and save
final_results <- bind_rows(all_results)

# Summary
summary_results <- final_results %>%
  filter(!grepl("Bias|ERROR", estimator)) %>%
  group_by(scenario, model, estimator) %>%
  summarize(
    bias = mean(estimate, na.rm = TRUE),
    rmse = sqrt(mean(estimate^2, na.rm = TRUE)),
    sd = sd(estimate, na.rm = TRUE),
    coverage = mean(lci < 0 & uci > 0, na.rm = TRUE),
    n_reps = sum(!is.na(estimate)),
    .groups = "drop"
  )

cat("\n\n=== SUMMARY ===\n")
print(summary_results, n = 50)

# Save results
chunk_id <- Sys.getenv("SLURM_ARRAY_TASK_ID", "local")
outfile <- sprintf("scripts/results/sim2_results_%dreps_n%d_task%s.rds",
                   n_reps, sample_size, chunk_id)
dir.create("scripts/results", showWarnings = FALSE)
saveRDS(final_results, outfile)
cat(sprintf("\nResults saved to: %s\n", outfile))
