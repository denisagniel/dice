# Debug Bootstrap Issue

library(tidyverse)
source("R/callaway.R")

set.seed(42)

# Use simple data from previous test
data <- expand.grid(
  unit_in_group = 1:100,
  group = 1:8,
  time = c(-2, -1, 0, 1)
) %>%
  as_tibble() %>%
  mutate(
    id = (group - 1) * 100 + unit_in_group,
    cluster_id = id,
    A = as.integer(group == 1)
  ) %>%
  group_by(group) %>%
  mutate(
    group_effect = rnorm(1, mean = 0, sd = 0.3),
    unit_effect = rnorm(n(), mean = 0, sd = 1)
  ) %>%
  ungroup() %>%
  mutate(
    time_effect = case_when(
      time == -2 ~ 0,
      time == -1 ~ 0.5,
      time == 0 ~ 1,
      time == 1 ~ 1.5
    ),
    epsilon = rnorm(n(), 0, 0.5),
    Y0 = group_effect + unit_effect + time_effect + epsilon,
    Y1 = Y0 + 2,
    Y = ifelse(A == 1 & time == 1, Y1, Y0)
  ) %>%
  select(id, cluster_id, time, Y, A, group)

cat("Original data:\n")
cat("- Clusters:", length(unique(data$cluster_id)), "\n")
cat("- Groups:", length(unique(data$group)), "\n\n")

# Try ONE bootstrap replication manually
cat("Manual bootstrap replication:\n")

clusters <- unique(data$cluster_id)
cat("- Original clusters:", length(clusters), "\n")

# Resample clusters
set.seed(100)
boot_clusters <- sample(clusters, size = length(clusters), replace = TRUE)
cat("- Bootstrap clusters sampled\n")

# Create bootstrap sample
boot_data <- lapply(seq_along(boot_clusters), function(i) {
  cl <- boot_clusters[i]
  data_cl <- data %>% filter(cluster_id == cl)
  # Assign new cluster ID
  data_cl$cluster_id <- i
  data_cl
}) %>% bind_rows()

cat("- Bootstrap data created\n")
cat("  Rows:", nrow(boot_data), "\n")
cat("  Unique cluster_ids:", length(unique(boot_data$cluster_id)), "\n")
cat("  Unique groups:", length(unique(boot_data$group)), "\n")
cat("  Group distribution:", paste(table(boot_data$group[boot_data$time == 1]), collapse = ", "), "\n\n")

# Try to identify G* on bootstrap sample
cat("Trying to identify G* on bootstrap sample...\n")

G_star_boot <- tryCatch({
  IdentifyCloseComparisonGroups(
    boot_data,
    treated_group = 1,
    comparison_groups = 2:8,
    pre_periods = c(-1, 0),
    method = "mean",
    threshold = 0.5
  )
}, error = function(e) {
  cat("ERROR in IdentifyCloseComparisonGroups:\n")
  cat(e$message, "\n")
  return(numeric(0))
})

cat("G* on bootstrap:", paste(G_star_boot, collapse = ", "), "\n")
cat("Length:", length(G_star_boot), "\n\n")

if (length(G_star_boot) > 0) {
  cat("Trying to estimate ATT on bootstrap sample...\n")

  est_boot <- tryCatch({
    EstimateCallaway(
      boot_data,
      treated_group = 1,
      G_star = G_star_boot,
      post_period = 1,
      weights = "equal"
    )
  }, error = function(e) {
    cat("ERROR in EstimateCallaway:\n")
    cat(e$message, "\n")
    return(list(estimate = NA))
  })

  cat("Bootstrap estimate:", est_boot$estimate, "\n")
} else {
  cat("G* is empty on bootstrap sample\n")
}
