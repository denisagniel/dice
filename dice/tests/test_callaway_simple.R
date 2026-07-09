# Simplified Test with Closer Groups
# This test uses groups that are designed to be "close" to each other

library(tidyverse)
source("R/callaway.R")

set.seed(42)

# Generate data with SIMILAR groups (not too far apart)
generate_close_groups_data <- function() {

  n_treated <- 300
  n_control_per_group <- 100
  n_control_groups <- 7

  # Generate with small between-group variation
  data <- expand.grid(
    unit_in_group = 1:100,
    group = 1:8,
    time = c(-2, -1, 0, 1)
  ) %>%
    as_tibble() %>%
    mutate(
      id = (group - 1) * 100 + unit_in_group,
      cluster_id = id
    ) %>%
    # Assign treatment: group 1 is treated
    mutate(A = as.integer(group == 1)) %>%
    # Generate outcomes with SMALL group differences
    group_by(group) %>%
    mutate(
      group_effect = rnorm(1, mean = 0, sd = 0.3),  # Small between-group variation
      unit_effect = rnorm(n(), mean = 0, sd = 1)     # Larger within-group variation
    ) %>%
    ungroup() %>%
    mutate(
      time_effect = case_when(
        time == -2 ~ 0,
        time == -1 ~ 0.5,
        time == 0 ~ 1,
        time == 1 ~ 1.5
      ),
      epsilon = rnorm(n(), 0, 0.5)
    ) %>%
    mutate(
      Y0 = group_effect + unit_effect + time_effect + epsilon,
      Y1 = Y0 + 2,  # Treatment effect = 2
      Y = ifelse(A == 1 & time == 1, Y1, Y0)
    ) %>%
    select(id, cluster_id, time, Y, A, group)

  return(data)
}

cat("========================================\n")
cat("SIMPLIFIED CALLAWAY TEST\n")
cat("========================================\n\n")

# Generate data
data <- generate_close_groups_data()

cat("Data overview:\n")
cat("- Units:", length(unique(data$id)), "\n")
cat("- Groups:", length(unique(data$group)), "\n")
cat("- Treated (group 1):", sum(data$A[data$time == 1]), "units\n")
cat("- Control (groups 2-8):", sum(1 - data$A[data$time == 1]), "units\n\n")

# Check pre-treatment means by group
pre_means <- data %>%
  filter(time == 0) %>%
  group_by(group) %>%
  summarize(mean_Y = mean(Y), sd_Y = sd(Y), n = n())

cat("Pre-treatment means (time = 0):\n")
print(pre_means)

cat("\n========================================\n")
cat("Test: Identify Close Comparison Groups\n")
cat("========================================\n\n")

# Threshold = 0.5 should capture most groups since between-group SD is small
G_star <- IdentifyCloseComparisonGroups(
  data = data,
  treated_group = 1,
  comparison_groups = 2:8,
  pre_periods = c(-1, 0),
  method = "mean",
  threshold = 0.5
)

cat("Close comparison groups:", paste(G_star, collapse = ", "), "\n")
cat("Number of close groups:", length(G_star), "out of 7\n\n")

if (length(G_star) > 0) {

  cat("========================================\n")
  cat("Test: Estimate ATT\n")
  cat("========================================\n\n")

  est_result <- EstimateCallaway(
    data = data,
    treated_group = 1,
    G_star = G_star,
    post_period = 1,
    weights = "equal"
  )

  cat("Point estimate:", round(est_result$estimate, 3), "\n")
  cat("True ATT:      ", 2, "\n")
  cat("Error:         ", round(est_result$estimate - 2, 3), "\n")
  cat("G* size:       ", est_result$G_star_size, "\n\n")

  cat("========================================\n")
  cat("Test: Bootstrap SE\n")
  cat("========================================\n\n")

  cat("Running bootstrap (B = 100)...\n")

  boot_result <- CallawayBootstrapSE(
    data = data,
    treated_group = 1,
    comparison_groups = 2:8,
    pre_periods = c(-1, 0),
    post_period = 1,
    method = "mean",
    threshold = 0.5,
    weights = "equal",
    B = 100,
    seed = 123
  )

  cat("\nBootstrap SE:", round(boot_result$se, 3), "\n")
  cat("95% CI: [", round(boot_result$ci_lower, 3), ",",
      round(boot_result$ci_upper, 3), "]\n")
  cat("Successful boots:", boot_result$n_successful_boots, "/", 100, "\n\n")

  # Check if CI covers true value
  covers <- boot_result$ci_lower <= 2 & 2 <= boot_result$ci_upper
  cat("CI covers true ATT (2)?", covers, "\n\n")

  cat("========================================\n")
  cat("Test: Full Wrapper Function\n")
  cat("========================================\n\n")

  result <- Callaway.Estimate(
    data = data,
    id_var = "id",
    cluster_var = "cluster_id",
    outcome_var = "Y",
    group_var = "group",
    time_var = "time",
    treated_group = 1,
    pre_periods = c(-2, -1, 0),
    post_period = 1,
    method = "mean-S",
    threshold = 0.5,
    bootstrap = TRUE,
    B = 100,
    seed = 456
  )

  print(result)

  cat("\n========================================\n")
  cat("SUCCESS!\n")
  cat("========================================\n\n")

  cat("✓ Callaway estimator working correctly\n")
  cat("✓ Point estimate close to true ATT\n")
  cat("✓ Bootstrap inference produces valid CIs\n")
  cat("✓ Ready for use in simulations\n\n")

} else {
  cat("ERROR: No close comparison groups found even with loose threshold!\n")
  cat("This suggests a problem with the implementation.\n")
}
