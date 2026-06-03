#!/usr/bin/env Rscript
# Install required packages for DICE simulations
# Run once on the cluster before submitting jobs:
#   Rscript scripts/setup_cluster.R

required_packages <- c(
  "tidyverse",     # data manipulation
  "sandwich",      # HC variance estimators
  "SuperLearner",  # ML ensemble
  "gam",           # generalized additive models (SL library)
  "ranger",        # random forests (SL library)
  "MASS",          # mvrnorm
  "assertthat"     # input validation in gdid.R
)

optional_packages <- c(
  "earth"          # MARS (optional SL library, not strictly needed)
)

cat("=== Checking required packages ===\n")
missing <- required_packages[!sapply(required_packages, requireNamespace, quietly = TRUE)]

if (length(missing) > 0) {
  cat("Installing missing packages:", paste(missing, collapse = ", "), "\n")
  install.packages(missing, repos = "https://cloud.r-project.org")
} else {
  cat("All required packages installed.\n")
}

cat("\n=== Checking optional packages ===\n")
missing_opt <- optional_packages[!sapply(optional_packages, requireNamespace, quietly = TRUE)]
if (length(missing_opt) > 0) {
  cat("Optional packages not installed:", paste(missing_opt, collapse = ", "), "\n")
  cat("Install with: install.packages(c('", paste(missing_opt, collapse = "','"), "'))\n")
} else {
  cat("All optional packages installed.\n")
}

cat("\n=== Package versions ===\n")
for (pkg in required_packages) {
  v <- tryCatch(packageVersion(pkg), error = function(e) "NOT INSTALLED")
  cat(sprintf("  %-15s %s\n", pkg, v))
}

cat("\n=== Quick smoke test ===\n")
tryCatch({
  library(tidyverse)
  library(SuperLearner)
  library(sandwich)
  cat("  Libraries load OK\n")

  # Test SuperLearner works
  x <- data.frame(x1 = rnorm(50))
  y <- 2 * x$x1 + rnorm(50)
  sl <- SuperLearner(y, x, SL.library = "SL.glm", family = gaussian())
  cat("  SuperLearner runs OK\n")

  cat("\n=== READY FOR CLUSTER SUBMISSION ===\n")
}, error = function(e) {
  cat(sprintf("  ERROR: %s\n", conditionMessage(e)))
  cat("\n=== FIX ERRORS BEFORE SUBMITTING ===\n")
})
