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

  sim1_summary <- sim1_all %>%
    filter(!grepl("Bias|ERROR", estimator)) %>%
    group_by(model, estimator) %>%
    summarize(
      bias = mean(estimate, na.rm = TRUE),
      rmse = sqrt(mean(estimate^2, na.rm = TRUE)),
      sd = sd(estimate, na.rm = TRUE),
      coverage = mean(lci < 0 & uci > 0, na.rm = TRUE),
      n_reps = sum(!is.na(estimate)),
      .groups = "drop"
    )

  cat("\nFull summary:\n")
  print(sim1_summary)

  saveRDS(sim1_summary, file.path(results_dir, "sim1_combined_summary.rds"))
  write_csv(sim1_summary, file.path(results_dir, "sim1_paper_table.csv"))
}

cat("\n=== Done ===\n")
