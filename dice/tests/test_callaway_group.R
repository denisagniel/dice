# Test Callaway GROUP-LEVEL estimator
# Uses a two-way fixed effects DGP with natural group structure
# This is how the Callaway estimator is DESIGNED to work

source("R/callaway.R")

set.seed(42)

# ============================================================
# DGP: Two-way fixed effects with group structure
# Y_{it}(0) = alpha_g + lambda_t + epsilon_{it}
# Treatment: groups 1-3 treated, groups 4-10 control
# Selection: groups with higher alpha_g are more likely treated
# True ATT = 2
# ============================================================

generate_twfe_data <- function(n_groups = 10,
                               units_per_group = 100,
                               sigma_alpha = 1.5,
                               tau = 2) {

  n_total <- n_groups * units_per_group

  # Group-level fixed effects (higher for treated groups)
  alpha_g <- c(rnorm(3, 1, sigma_alpha),   # Treated groups: higher mean
               rnorm(7, -0.5, sigma_alpha)) # Control groups: lower mean

  # Time effects
  lambda_t <- c(0, 0.5, 1, 1.5)  # 4 time periods

  data <- expand.grid(
    unit_in_group = 1:units_per_group,
    group = 1:n_groups,
    time = 1:4
  ) %>%
    as_tibble() %>%
    mutate(
      id = (group - 1) * units_per_group + unit_in_group,
      cluster_id = id,
      A = as.integer(group <= 3),
      alpha = alpha_g[group],
      lambda = lambda_t[time],
      epsilon = rnorm(n(), 0, 1),
      Y0 = alpha + lambda + epsilon,
      Y = ifelse(A == 1 & time == 4, Y0 + tau, Y0)
    ) %>%
    select(id, cluster_id, time, Y, A, group)

  data
}

cat("================================================================\n")
cat("CALLAWAY GROUP-LEVEL TEST: Two-Way Fixed Effects\n")
cat("True ATT = 2\n")
cat("================================================================\n\n")

data <- generate_twfe_data()

# Show group means in pre-treatment
cat("Pre-treatment group means (time=3, last pre-period):\n")
pre_means <- data %>%
  filter(time == 3) %>%
  group_by(group, A) %>%
  summarize(mean_Y = mean(Y), sd_Y = sd(Y), n = n(), .groups = "drop")
print(pre_means)

cat("\n\n--- Standard Callaway (group-level) ---\n\n")

# Test with different thresholds
for (th in c(0.25, 0.5, 0.75, 1.0)) {

  G_star <- IdentifyCloseComparisonGroups(
    data = data,
    treated_group = 1,  # Compare group 1 to control groups
    comparison_groups = 4:10,
    pre_periods = c(2, 3),
    method = "mean",
    threshold = th
  )

  if (length(G_star) > 0) {
    est <- EstimateCallaway(data, treated_group = 1, G_star = G_star,
                            post_period = 4, type = "simple")
    cat(sprintf("  threshold=%.2f: G*={%s}, estimate=%.3f (error=%.3f)\n",
                th, paste(G_star, collapse=","), est$estimate, est$estimate - 2))
  } else {
    cat(sprintf("  threshold=%.2f: G* empty (no close groups)\n", th))
  }
}

cat("\n\n--- Multiply Robust version (tau_mr) at group level ---\n\n")

# tau_mr = (post_diff) - (pre_diff)
# where diff = mean(Y | treated group) - weighted mean(Y | G*)

callaway_mr_group <- function(data, treated_group, G_star, post_period, pre_period) {
  if (length(G_star) == 0) return(NA_real_)

  # Post-period
  post_data <- data %>% filter(time == post_period)
  Y_treated_post <- mean(post_data$Y[post_data$group == treated_group])
  Y_control_post <- mean(post_data$Y[post_data$group %in% G_star])
  post_diff <- Y_treated_post - Y_control_post

  # Pre-period
  pre_data <- data %>% filter(time == pre_period)
  Y_treated_pre <- mean(pre_data$Y[pre_data$group == treated_group])
  Y_control_pre <- mean(pre_data$Y[pre_data$group %in% G_star])
  pre_diff <- Y_treated_pre - Y_control_pre

  post_diff - pre_diff
}

for (th in c(0.25, 0.5, 0.75, 1.0)) {

  G_star <- IdentifyCloseComparisonGroups(
    data = data,
    treated_group = 1,
    comparison_groups = 4:10,
    pre_periods = c(2, 3),
    method = "mean",
    threshold = th
  )

  if (length(G_star) > 0) {
    est_mr <- callaway_mr_group(data, 1, G_star, post_period = 4, pre_period = 3)
    cat(sprintf("  threshold=%.2f: G*={%s}, tau_mr=%.3f (error=%.3f)\n",
                th, paste(G_star, collapse=","), est_mr, est_mr - 2))
  } else {
    cat(sprintf("  threshold=%.2f: G* empty\n", th))
  }
}

cat("\n\n--- DiD comparison ---\n")
did_data <- data %>%
  filter(time %in% c(3, 4)) %>%
  pivot_wider(names_from = time, values_from = Y, names_prefix = "t") %>%
  mutate(dY = t4 - t3)
did_est <- mean(did_data$dY[did_data$A == 1]) - mean(did_data$dY[did_data$A == 0])
cat(sprintf("  DiD estimate: %.3f (error=%.3f)\n", did_est, did_est - 2))

cat("\n\n--- Average across all treated groups ---\n")

all_estimates <- list()
for (tg in 1:3) {
  G_star <- IdentifyCloseComparisonGroups(
    data = data,
    treated_group = tg,
    comparison_groups = 4:10,
    pre_periods = c(2, 3),
    method = "mean",
    threshold = 0.75
  )
  if (length(G_star) > 0) {
    est_simple <- EstimateCallaway(data, treated_group = tg, G_star = G_star,
                                    post_period = 4, type = "simple")$estimate
    est_mr <- EstimateCallaway(data, treated_group = tg, G_star = G_star,
                               post_period = 4, pre_period = 3, type = "mr")$estimate
    all_estimates[[tg]] <- tibble(
      treated_group = tg,
      G_star = paste(G_star, collapse = ","),
      G_star_size = length(G_star),
      simple = est_simple,
      mr = est_mr
    )
  }
}

results <- bind_rows(all_estimates)
print(results)
cat(sprintf("\n  Avg simple: %.3f, Avg mr: %.3f (true=2)\n",
            mean(results$simple), mean(results$mr)))

cat("\n================================================================\n")
cat("DONE\n")
cat("================================================================\n")
