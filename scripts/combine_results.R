#!/usr/bin/env Rscript
# Combine simulation results from cluster runs and produce summary tables
#
# Usage: Rscript scripts/combine_results.R

library(tidyverse)

results_dir <- "scripts/results"

# Combine Simulation 2 results (one file per scenario)
sim2_files <- list.files(results_dir, pattern = "sim2_results_", full.names = TRUE)
if (length(sim2_files) > 0) {
  cat("=== Simulation 2 Results ===\n")
  sim2_all <- map(sim2_files, readRDS) %>% bind_rows()

  sim2_summary <- sim2_all %>%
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

  cat("\nFull summary:\n")
  print(sim2_summary, n = 100)

  # Paper-ready table: focus on key estimators
  key_estimators <- c("DiD", "gDiD", "gIgn-lag1", "gIgn-lag2", "cDiD",
                      "Callaway-mean-1-t0.50", "Callaway-mean-S-t0.50")

  sim2_paper <- sim2_summary %>%
    filter(estimator %in% key_estimators) %>%
    mutate(estimator = factor(estimator, levels = key_estimators)) %>%
    arrange(scenario, model, estimator)

  cat("\n\nPaper-ready (key estimators):\n")
  print(sim2_paper, n = 200)

  saveRDS(sim2_summary, file.path(results_dir, "sim2_combined_summary.rds"))
  write_csv(sim2_paper, file.path(results_dir, "sim2_paper_table.csv"))
}

# Combine Simulation 1 results
sim1_files <- list.files(results_dir, pattern = "sim1_csa_results_", full.names = TRUE)
if (length(sim1_files) > 0) {
  cat("\n\n=== Simulation 1 (CSA) Results ===\n")
  sim1_all <- map(sim1_files, readRDS) %>% bind_rows()

  # Group by zeta if available (new format), otherwise just model/estimator
  group_vars <- c("model", "estimator")
  if ("zeta" %in% names(sim1_all)) group_vars <- c("zeta", group_vars)

  sim1_summary <- sim1_all %>%
    filter(!grepl("Bias|ERROR", estimator)) %>%
    group_by(across(all_of(group_vars))) %>%
    summarize(
      bias = mean(estimate, na.rm = TRUE),
      rmse = sqrt(mean(estimate^2, na.rm = TRUE)),
      sd = sd(estimate, na.rm = TRUE),
      coverage = mean(lci < 0 & uci > 0, na.rm = TRUE),
      n_reps = sum(!is.na(estimate)),
      .groups = "drop"
    )

  cat("\nFull summary:\n")
  print(sim1_summary, n = 80)

  saveRDS(sim1_summary, file.path(results_dir, "sim1_combined_summary.rds"))
  write_csv(sim1_summary, file.path(results_dir, "sim1_paper_table.csv"))
}

# Combine Simulation 3 results (TWFE)
sim3_files <- list.files(results_dir, pattern = "sim3_twfe_results_", full.names = TRUE)
if (length(sim3_files) > 0) {
  cat("\n\n=== Simulation 3 (TWFE) Results ===\n")
  sim3_all <- map(sim3_files, readRDS) %>% bind_rows()

  tau <- 2  # true ATT for Sim 3
  sim3_summary <- sim3_all %>%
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

  cat("\nFull summary:\n")
  print(sim3_summary, n = 80)

  key_estimators_3 <- c("DiD", "gDiD", "gIgn-lag1", "gIgn-lag2",
                         "Ign-lag1", "Ign-lag2",
                         "Callaway-mean-1-t1.00-mr", "Callaway-mean-S-t1.00-mr",
                         "Callaway-mean-1-t2.00-mr", "Callaway-mean-S-t2.00-mr")

  sim3_paper <- sim3_summary %>%
    filter(estimator %in% key_estimators_3) %>%
    arrange(scenario, estimator)

  cat("\n\nPaper-ready (key estimators):\n")
  print(sim3_paper, n = 80)

  saveRDS(sim3_summary, file.path(results_dir, "sim3_combined_summary.rds"))
  write_csv(sim3_paper, file.path(results_dir, "sim3_paper_table.csv"))
}

cat("\n=== Done ===\n")
