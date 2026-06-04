#!/usr/bin/env Rscript
# Run Simulation 1 (CSA/Sant'Anna DGP) - cluster or local
#
# Replicates Simulation 1 from the paper (Kang-Schafer + Sant'Anna DGP).
# Tests DICE vs DiD vs ignorability under covariate-based confounding with
# different levels of overlap (controlled by zeta parameter).
#
# Paper DGP:
#   Y_t(0) = c_t * freg(W) + v(A, W; zeta) + epsilon_t
#   v ~ N(freg(W) * (1 + zeta * A), 1)
#   A = 1(expit(fps(W)) > U)
#   True ATT = 0 (Y(1) = Y(0))
#
# Time coefficients: c = (0.25, 1, 1.75, 3, 3.5) for t = 0,...,4
# Treatment (post) period: t = 3 (4th period, using 0-indexing)
# Observed covariates: X2, X3, X4 (X1 omitted = unobserved confounding)
#
# Usage:
#   Rscript scripts/run_sim1_csa.R [n_reps] [sample_size] [sl_mode] [zeta]
#
# Defaults: 5 reps, n=1000, full SL, zeta=0

args <- commandArgs(trailingOnly = TRUE)
n_reps <- ifelse(length(args) >= 1, as.integer(args[1]), 5)
sample_size <- ifelse(length(args) >= 2, as.integer(args[2]), 1000)
sl_mode <- ifelse(length(args) >= 3, args[3], "full")
zeta <- ifelse(length(args) >= 4, as.numeric(args[4]), 0)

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
source("scripts/att.R")

expit <- function(x) exp(x) / (1 + exp(x))
standardize <- function(x) (x - mean(x)) / sd(x)
N <- 1e5

kstransform <- function(X) {
  Z1 = standardize(exp(0.5*X[,1]))
  Z2 = standardize(10 + X[,2] / (1 + exp(X[,1])))
  Z3 = standardize((0.6 + X[,1]*X[,3] / 25)^3)
  Z4 = standardize((20 + X[,2] + X[,4])^2)
  cbind(Z1, Z2, Z3, Z4)
}

freg <- function(W) 210 + 27.4 * W[,1] + 13.7 * (W[,2] + W[,3] + W[,4])
fps <- function(W) 0.75 * (-W[,1] + 0.5 * W[,2] - 0.25 * W[,3] - 0.1 * W[,4])

GenerateTreatment <- function(W) as.numeric(expit(fps(W)) > runif(nrow(W)))

GenerateConfounder <- function(A, W, zeta) {
  # v ~ N(freg(W) * (1 + zeta * A), 1)
  # When zeta=0: v ~ N(freg(W), 1) for everyone (no treatment-dependent confounding)
  # When zeta>0: treated units get higher mean, reducing overlap
  rnorm(length(A), freg(W) * (1 + zeta * A), 1)
}

GenerateOutcomes <- function(W, V) {
  # Y_t(0) = c_t * freg(W) + V + epsilon_t
  # Time coefficients from original code: 0.25, 1, 1.75, 3, 3.5
  tibble(Y0.0 = 0.25*freg(W) + V + rnorm(N,0,1),
         Y0.1 = 1*freg(W) + V + rnorm(N,0,1),
         Y0.2 = 1.75*freg(W) + V + rnorm(N,0,1),
         Y0.3 = 3*freg(W) + V + rnorm(N,0,1),
         Y0.4 = 3.5*freg(W) + V + rnorm(N,0,1))
}

GenerateData <- function(outcomes, W, A) {
  cbind(outcomes, tibble(X1=W[,1], X2=W[,2], X3=W[,3], X4=W[,4], A=A, id=1:length(A))) %>%
    gather(time, Y, Y0.0, Y0.1, Y0.2, Y0.3, Y0.4) %>%
    mutate_at("time", ~as.numeric(str_extract(., "[0-4]$")))
}

ModProc <- function(mod) {
  covmat <- sandwich::vcovHC(mod, type = "HC1")
  varest <- covmat[2,2]
  tibble(estimate = coef(mod)[2], varest = varest,
         lci = estimate - 1.96*sqrt(varest), uci = estimate + 1.96*sqrt(varest))
}

if (sl_mode == "fast") {
  sl.libs <- "SL.glm"
} else {
  sl.libs <- c("SL.glm", "SL.ranger", "SL.gam")
}
cat(sprintf("SL mode: %s (libs: %s)\n", sl_mode, paste(sl.libs, collapse=", ")))

cat(sprintf("=== Simulation 1 (CSA): %d reps, n=%d, zeta=%.2f ===\n", n_reps, sample_size, zeta))
cat("Generating populations...\n")

set.seed(123 + seed_offset)
# Linear
X <- MASS::mvrnorm(N, c(0,0,0,0), diag(4))
A_lin <- GenerateTreatment(X)
U_lin <- GenerateConfounder(A_lin, X, zeta)
Y_lin <- GenerateOutcomes(X, U_lin)
dat.lin <- GenerateData(Y_lin, X, A_lin)

# Nonlinear
Z <- kstransform(X)
A_nl <- GenerateTreatment(Z)
U_nl <- GenerateConfounder(A_nl, Z, zeta)
Y_nl <- GenerateOutcomes(Z, U_nl)
dat.nl <- GenerateData(Y_nl, Z, A_nl)

# Process both models
process_csa <- function(dat) {
  all_data <- dat %>% mutate(post = ifelse(time >= 3, 1, 0))

  proc1 <- GDiD.DataProcess(all_data, id_var = "id", outcome_var = "Y",
                             treatment_var = "A", time_varying_vars = "Y",
                             time_invariant_vars = sprintf("X%s", 1:3),
                             periods_post = 1, number_bias_estimates = 1, number_lags = 1)
  proc2 <- GDiD.DataProcess(all_data, id_var = "id", outcome_var = "Y",
                             treatment_var = "A", time_varying_vars = "Y",
                             time_invariant_vars = sprintf("X%s", 1:3),
                             periods_post = 1, number_bias_estimates = 1, number_lags = 2)

  # DiD data: first and second differences at time=3
  did_dat <- all_data %>%
    filter(time >= 1 & time <= 3) %>%
    group_by(id) %>% mutate(dY = Y - lag(Y), d2Y = dY - lag(dY)) %>% ungroup()

  # cDiD data: outcome change (dY) at time=3 with lagged Y as covariate
  # Following original csasims.R: use dY as outcome, X[1-3] as covariates
  cdid_dat <- all_data %>%
    filter(time >= 2 & time <= 3) %>%
    group_by(id) %>%
    mutate(dY = Y - lag(Y)) %>%
    ungroup() %>%
    filter(time == 3)

  list(proc1 = proc1, proc2 = proc2, did_dat = did_dat, cdid_dat = cdid_dat, all_data = all_data)
}

cat("Processing linear data...\n")
lin_processed <- process_csa(dat.lin)
cat("Processing nonlinear data...\n")
nl_processed <- process_csa(dat.nl)

RunCSAReplication <- function(processed, model_name, sample_size) {
  pop_size <- nrow(processed$proc1[[1]])
  ROWS <- sample(1:pop_size, sample_size, replace = FALSE)

  # DICE estimators
  ign.res1 <- tryCatch({
    processed$proc1 %>% map(~.x[ROWS, ]) %>%
      GenerateEIFs(sl_lib = sl.libs, outer_folds = 2, sl_folds = 2) %>%
      OutputEstimates(cluster_id = "id", bias_weights = 1) %>%
      .$res %>% mutate(estimator = paste0(estimator, "-lag1"))
  }, error = function(e) tibble(estimator = "ERROR-lag1", estimate = NA_real_,
                                 varest = NA_real_, lci = NA_real_, uci = NA_real_))

  ign.res2 <- tryCatch({
    processed$proc2 %>% map(~.x[ROWS, ]) %>%
      GenerateEIFs(sl_lib = sl.libs, outer_folds = 2, sl_folds = 2) %>%
      OutputEstimates(cluster_id = "id", bias_weights = 1) %>%
      .$res %>% mutate(estimator = paste0(estimator, "-lag2"))
  }, error = function(e) tibble(estimator = "ERROR-lag2", estimate = NA_real_,
                                 varest = NA_real_, lci = NA_real_, uci = NA_real_))

  # DiD / gDiD
  did.samp <- processed$did_dat %>% filter(time == 3 & id %in% ROWS)
  did.res <- ModProc(lm(dY ~ A, did.samp)) %>% mutate(estimator = "DiD")
  gdid.res <- ModProc(lm(d2Y ~ A, did.samp)) %>% mutate(estimator = "gDiD")

  # cDiD (doubly-robust ATT on first differences, conditioning on X[1-3])
  cdid.samp <- processed$cdid_dat %>% filter(id %in% ROWS)
  cdid.res <- tryCatch({
    att(cdid.samp$dY, cdid.samp$A, select(cdid.samp, matches("X[1-3]")), sl.lib = sl.libs) %>%
      .$res %>% select(estimate = est, varest = se, lci = ci.ll, uci = ci.ul) %>%
      mutate(varest = varest^2) %>% slice(3) %>% mutate(estimator = "cDiD.x")
  }, error = function(e) tibble(estimator = "cDiD.x", estimate = NA_real_,
                                 varest = NA_real_, lci = NA_real_, uci = NA_real_))

  # Callaway (group-level via outcome quantiles)
  callaway_data <- processed$all_data %>%
    filter(id %in% ROWS) %>%
    mutate(cluster_id = id) %>%
    select(id, cluster_id, time, Y, A)
  callaway.res <- tryCatch({
    CallawaySimulation1(callaway_data, pre_periods = c(1, 2, 3), post_period = 4,
                        ref_period = 3, n_groups = 10,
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
idx <- 1

for (model_info in list(list(processed = lin_processed, name = "Linear"),
                        list(processed = nl_processed, name = "Nonlinear"))) {
  cat(sprintf("\n--- Model: %s ---\n", model_info$name))
  for (rep in 1:n_reps) {
    res <- tryCatch(
      RunCSAReplication(model_info$processed, model_info$name, sample_size),
      error = function(e) {
        cat(sprintf("  Rep %d ERROR: %s\n", rep, conditionMessage(e)))
        tibble(estimator = "FULL_ERROR", estimate = NA_real_, model = model_info$name)
      }
    )
    all_results[[idx]] <- res %>% mutate(rep = rep, zeta = zeta)
    idx <- idx + 1
    if (rep %% 10 == 0) cat(sprintf("  Rep %d/%d done\n", rep, n_reps))
  }
}

final_results <- bind_rows(all_results)

summary_results <- final_results %>%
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

cat("\n\n=== SUMMARY (true ATT = 0) ===\n")
cat(sprintf("zeta = %.2f\n", zeta))
print(summary_results, n = 30)

chunk_id <- Sys.getenv("SLURM_ARRAY_TASK_ID", "local")
outfile <- sprintf("scripts/results/sim1_csa_results_%dreps_n%d_z%.1f_task%s.rds",
                   n_reps, sample_size, zeta, chunk_id)
dir.create("scripts/results", showWarnings = FALSE)
saveRDS(final_results, outfile)
cat(sprintf("\nResults saved to: %s\n", outfile))
