# Test Callaway Unit-Level Estimator with Simulation 2 DGP
# Compares "simple" (post-only) vs "mr" (multiply robust) versions

source("R/callaway_unit.R")

set.seed(42)

expit <- function(x) exp(x) / (1 + exp(x))

# --- Simulation 2 DGP (from simulations.R) ---
# Y_t = beta_t * f(theta) + gamma_t * g(Y_{t-1}) + (t-1) + eps_t
# A = 1{expit(f(theta)) > U}
# True ATT = 0 (no treatment effect in DGP)

generate_sim2_data <- function(n = 1000,
                               theta_coefs = c(1, 1, 1, 1, 1),
                               pre_y_coefs = c(1, 1, 1, 1, 1)) {
  tibble(
    id = 1:n,
    theta = rnorm(n, 0, 1),
    pi = expit(theta),
    A = rbinom(n, 1, pi),
    Y_t0 = rnorm(n, 0, 1),
    Y_t1 = pre_y_coefs[1] * Y_t0    + theta_coefs[1] * theta + 0 + rnorm(n, 0, 1),
    Y_t2 = pre_y_coefs[2] * Y_t1 + theta_coefs[2] * theta + 1 + rnorm(n, 0, 1),
    Y_t3 = pre_y_coefs[3] * Y_t2 + theta_coefs[3] * theta + 2 + rnorm(n, 0, 1),
    Y_t4 = pre_y_coefs[4] * Y_t3 + theta_coefs[4] * theta + 3 + rnorm(n, 0, 1)
  ) %>%
    pivot_longer(cols = starts_with("Y_t"), names_to = "time", values_to = "Y") %>%
    mutate(time = as.integer(str_extract(time, "[0-9]$"))) %>%
    select(id, time, Y, A)
}

run_comparison <- function(data, label, pre_periods, post_period, threshold = 0.5) {
  cat(sprintf("\n--- %s ---\n", label))

  # Simple (post-only)
  r_simple <- Callaway.UnitLevel(data, pre_periods, post_period,
                                  method = "mean-S", threshold = threshold,
                                  type = "simple", bootstrap = FALSE)

  # Multiply robust (post - pre)
  r_mr <- Callaway.UnitLevel(data, pre_periods, post_period,
                              method = "mean-S", threshold = threshold,
                              type = "mr", bootstrap = FALSE)

  # DiD for comparison
  did_data <- data %>%
    filter(time %in% c(max(pre_periods), post_period)) %>%
    pivot_wider(names_from = time, values_from = Y, names_prefix = "t") %>%
    mutate(dY = .[[4]] - .[[3]])  # post - pre
  did_est <- mean(did_data$dY[did_data$A == 1]) - mean(did_data$dY[did_data$A == 0])

  cat(sprintf("  Simple:  est=%.4f, G*=%d/%d (%.1f%%)\n",
              r_simple$estimate, r_simple$G_star_size, r_simple$n_control,
              100 * r_simple$fraction_matched))
  cat(sprintf("  MR:      est=%.4f, G*=%d/%d (%.1f%%)\n",
              r_mr$estimate, r_mr$G_star_size, r_mr$n_control,
              100 * r_mr$fraction_matched))
  cat(sprintf("  DiD:     est=%.4f\n", did_est))
  cat(sprintf("  True ATT: 0\n"))

  invisible(list(simple = r_simple, mr = r_mr, did = did_est))
}


cat("================================================================\n")
cat("CALLAWAY UNIT-LEVEL: SIMPLE vs MULTIPLY ROBUST (tau_mr)\n")
cat("All scenarios have true ATT = 0\n")
cat("================================================================\n")

# ============================================================
# Scenario 1: Constant theta, constant lag (linear)
# Parallel trends violated (theta confounds), stable bias holds
# ============================================================
data1 <- generate_sim2_data(n = 2000,
                            theta_coefs = c(1, 1, 1, 1, 1),
                            pre_y_coefs = c(1, 1, 1, 1, 1))
run_comparison(data1, "Constant theta + lag effects", c(1, 2, 3), 4)

# ============================================================
# Scenario 2: No lag effects (gamma=0), constant theta
# Parallel trends violated, stable bias holds trivially
# ============================================================
data2 <- generate_sim2_data(n = 2000,
                            theta_coefs = c(1, 1, 1, 1, 1),
                            pre_y_coefs = c(0, 0, 0, 0, 0))
run_comparison(data2, "No lag effects (gamma=0)", c(1, 2, 3), 4)

# ============================================================
# Scenario 3: Growing theta effects
# Parallel trends violated, stable bias also violated
# ============================================================
data3 <- generate_sim2_data(n = 2000,
                            theta_coefs = c(0.5, 1, 1.5, 2, 2.5),
                            pre_y_coefs = c(1, 1, 1, 1, 1))
run_comparison(data3, "Growing theta effects (SB violated)", c(1, 2, 3), 4)

# ============================================================
# Scenario 4: Growing theta, no lag effects
# PT violated, SB violated, but simpler structure
# ============================================================
data4 <- generate_sim2_data(n = 2000,
                            theta_coefs = c(0.5, 1, 1.5, 2, 2.5),
                            pre_y_coefs = c(0, 0, 0, 0, 0))
run_comparison(data4, "Growing theta, no lag (SB violated)", c(1, 2, 3), 4)

# ============================================================
# Scenario 5: Threshold sensitivity with MR estimator
# ============================================================
cat("\n\n================================================================\n")
cat("THRESHOLD SENSITIVITY (Scenario 1: constant effects)\n")
cat("================================================================\n")

for (th in c(0.1, 0.25, 0.5, 0.75, 1.0, 1.5)) {
  r <- Callaway.UnitLevel(data1, c(1, 2, 3), 4,
                           method = "mean-S", threshold = th,
                           type = "mr", bootstrap = FALSE)
  cat(sprintf("  threshold=%.2f: mr_est=%.4f, G*=%d/%d (%.1f%%)\n",
              th, r$estimate, r$G_star_size, r$n_control,
              100 * r$fraction_matched))
}

# ============================================================
# Scenario 6: mean-1 vs mean-S matching with MR
# ============================================================
cat("\n\n================================================================\n")
cat("MEAN-1 vs MEAN-S (Scenario 1, threshold=0.5)\n")
cat("================================================================\n")

r_s <- Callaway.UnitLevel(data1, c(1, 2, 3), 4,
                           method = "mean-S", threshold = 0.5,
                           type = "mr", bootstrap = FALSE)
r_1 <- Callaway.UnitLevel(data1, c(1, 2, 3), 4,
                           method = "mean-1", threshold = 0.5,
                           type = "mr", bootstrap = FALSE)
cat(sprintf("  mean-S: est=%.4f, G*=%d\n", r_s$estimate, r_s$G_star_size))
cat(sprintf("  mean-1: est=%.4f, G*=%d\n", r_1$estimate, r_1$G_star_size))

# ============================================================
# Scenario 7: Bootstrap inference with MR
# ============================================================
cat("\n\n================================================================\n")
cat("BOOTSTRAP INFERENCE (Scenario 2, n=1000, B=100)\n")
cat("================================================================\n")

set.seed(99)
data_boot <- generate_sim2_data(n = 1000,
                                theta_coefs = c(1, 1, 1, 1, 1),
                                pre_y_coefs = c(0, 0, 0, 0, 0))

r_boot <- Callaway.UnitLevel(data_boot, c(2, 3), 4,
                              method = "mean-S", threshold = 0.5,
                              type = "mr", bootstrap = TRUE,
                              B = 100, seed = 42)
print(r_boot)
cat(sprintf("\nCI covers 0? %s\n", r_boot$ci_lower <= 0 & 0 <= r_boot$ci_upper))

cat("\n================================================================\n")
cat("DONE\n")
cat("================================================================\n")
