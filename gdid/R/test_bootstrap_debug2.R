# More detailed bootstrap debugging

library(tidyverse)
source("R/callaway.R")

set.seed(42)

# Simplified data: 10 units, 4 time periods
data <- expand.grid(
  id = 1:10,
  time = c(-1, 0, 1)
) %>%
  as_tibble() %>%
  mutate(
    cluster_id = id,
    group = ifelse(id <= 3, 1, floor((id-4)/2) + 2),  # Groups 1, 2, 3, 4, 5
    A = as.integer(group == 1),
    Y = rnorm(n())
  ) %>%
  select(id, cluster_id, time, Y, A, group)

cat("Original data sample:\n")
print(head(data, 12))
cat("\nUnique IDs:", length(unique(data$id)), "\n")
cat("Unique cluster_ids:", length(unique(data$cluster_id)), "\n\n")

# Manual bootstrap
clusters <- unique(data$cluster_id)
cat("Clusters to resample from:", paste(clusters, collapse = ", "), "\n\n")

set.seed(100)
boot_clusters <- sample(clusters, size = length(clusters), replace = TRUE)
cat("Bootstrap sample of clusters:\n")
cat(paste(boot_clusters, collapse = ", "), "\n")
cat("(Note: some clusters appear multiple times)\n\n")

# Create bootstrap sample using my function's logic
boot_data <- lapply(seq_along(boot_clusters), function(i) {
  cl <- boot_clusters[i]
  data_cl <- data %>% filter(cluster_id == cl)

  cat("Bootstrap iteration", i, ": sampling cluster", cl, "\n")
  cat("  Old IDs in this cluster:", paste(unique(data_cl$id), collapse = ", "), "\n")

  # Get number of units in this cluster
  n_units_in_cluster <- length(unique(data_cl$id))

  # Create mapping
  old_ids <- unique(data_cl$id)
  new_ids <- (i - 1) * max(table(data$cluster_id)) + seq_along(old_ids)

  cat("  New IDs to assign:", paste(new_ids, collapse = ", "), "\n")

  # Apply mapping
  for (j in seq_along(old_ids)) {
    data_cl$id[data_cl$id == old_ids[j]] <- new_ids[j]
  }

  # Assign new cluster ID
  data_cl$cluster_id <- i

  cat("  After reassignment - IDs:", paste(unique(data_cl$id), collapse = ", "), "\n\n")

  data_cl
}) %>% bind_rows()

cat("Bootstrap data created:\n")
cat("Rows:", nrow(boot_data), "\n")
cat("Unique IDs:", length(unique(boot_data$id)), "\n")
cat("Unique cluster_ids:", length(unique(boot_data$cluster_id)), "\n\n")

# Check for duplicates
dup_check <- boot_data %>%
  group_by(id, time) %>%
  summarize(n = n(), .groups = "drop") %>%
  filter(n > 1)

if (nrow(dup_check) > 0) {
  cat("ERROR: Found duplicate id-time combinations:\n")
  print(dup_check)
} else {
  cat("✓ No duplicate id-time combinations\n")
}

cat("\nBootstrap data sample:\n")
print(head(boot_data, 12))
