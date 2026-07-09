library(tidyverse)
library(assertthat)

################################################################################
##################### CALLAWAY ET AL. (2024) ESTIMATOR #########################
################################################################################

#' Identify Close Comparison Groups
#'
#' Identifies which comparison groups are "close" to the treated group based on
#' pre-treatment outcome distributions. Implements the close comparison group
#' definitions from Callaway et al. (2024).
#'
#' @param data Long-format panel data with columns (id, cluster_id, time, Y, group)
#' @param treated_group Group identifier for treated group (default = 1)
#' @param comparison_groups Vector of potential comparison group IDs
#' @param pre_periods Vector of pre-treatment time periods (e.g., c(-2, -1, 0))
#' @param method Method for defining closeness: "mean" for G*_mean (same means),
#'   "dist" for G*_dist (same distributions)
#' @param threshold For method="mean", threshold as multiple of SD. Groups with
#'   |mean_treated - mean_g| < threshold * SD are considered close. Default = 0.25.
#' @param alpha For method="dist", significance level for KS test. Groups where
#'   KS test p-value > alpha are considered close. Default = 0.10.
#'
#' @return Vector of group IDs in G* (close comparison set), with attributes:
#'   - n_tested: Number of comparison groups tested
#'   - method: Method used ("mean" or "dist")
#'   - threshold: Threshold value (for mean method)
#'   - alpha: Significance level (for dist method)
#'
#' @examples
#' G_star <- IdentifyCloseComparisonGroups(
#'   data, treated_group = 1, comparison_groups = 2:10,
#'   pre_periods = c(-2, -1, 0), method = "mean", threshold = 0.25
#' )
#'
#' @export
IdentifyCloseComparisonGroups <- function(data,
                                          treated_group = 1,
                                          comparison_groups,
                                          pre_periods,
                                          method = c("mean", "dist"),
                                          threshold = 0.25,
                                          alpha = 0.10) {

  method <- match.arg(method)

  # Validate inputs
  assert_that(is.data.frame(data))
  assert_that(all(c("id", "cluster_id", "time", "Y", "group") %in% names(data)))
  assert_that(is.numeric(treated_group))
  assert_that(is.numeric(comparison_groups))
  assert_that(is.numeric(pre_periods))
  assert_that(threshold > 0)
  assert_that(alpha > 0 && alpha < 1)

  # Extract pre-treatment outcomes for treated group
  Y_treated <- data %>%
    filter(group == treated_group, time %in% pre_periods) %>%
    select(id, time, Y) %>%
    pivot_wider(names_from = time, values_from = Y, names_prefix = "t")

  if (nrow(Y_treated) == 0) {
    stop("No treated units found in pre-treatment periods")
  }

  # Initialize G*
  G_star <- c()

  # Test each comparison group
  for (g in comparison_groups) {

    Y_g <- data %>%
      filter(group == g, time %in% pre_periods) %>%
      select(id, time, Y) %>%
      pivot_wider(names_from = time, values_from = Y, names_prefix = "t")

    if (nrow(Y_g) == 0) {
      warning(paste0("Group ", g, " has no observations in pre-treatment periods. Skipping."))
      next
    }

    # Test closeness based on method
    if (method == "mean") {

      # Check mean difference for each pre-period
      is_close <- sapply(pre_periods, function(t) {
        col_name <- paste0("t", t)
        mean_treated <- mean(Y_treated[[col_name]], na.rm = TRUE)
        mean_g <- mean(Y_g[[col_name]], na.rm = TRUE)
        sd_treated <- sd(Y_treated[[col_name]], na.rm = TRUE)

        # Check if within threshold
        abs(mean_treated - mean_g) < threshold * sd_treated
      })

      # Include if all periods are close
      if (all(is_close)) {
        G_star <- c(G_star, g)
      }

    } else if (method == "dist") {

      # Component-wise KS test for each pre-period
      # Only meaningful when comparison group has multiple observations
      n_g <- nrow(Y_g)

      if (n_g == 1) {
        warning(paste0("Group ", g, " has only 1 unit. Cannot perform distributional test. Use method='mean' instead."))
        next
      }

      is_close <- sapply(pre_periods, function(t) {
        col_name <- paste0("t", t)
        ks_result <- ks.test(Y_treated[[col_name]], Y_g[[col_name]])
        ks_result$p.value > alpha
      })

      # Include if all periods pass KS test
      if (all(is_close)) {
        G_star <- c(G_star, g)
      }
    }
  }

  # Add attributes for diagnostics
  # Convert to numeric if empty to ensure we can add attributes
  if (length(G_star) == 0) {
    G_star <- numeric(0)
  }

  attr(G_star, "n_tested") <- length(comparison_groups)
  attr(G_star, "method") <- method
  attr(G_star, "threshold") <- ifelse(method == "mean", threshold, NA)
  attr(G_star, "alpha") <- ifelse(method == "dist", alpha, NA)

  return(G_star)
}


#' Estimate Callaway ATT
#'
#' Compute Callaway ATT estimate using close comparison groups.
#'
#' Two estimator types:
#' - "simple": Post-period comparison only (basic estimator from Theorem 1).
#'   Consistent when G* truly has matching distributions.
#' - "mr": Multiply robust (tau_mr from Section 5). Subtracts pre-period
#'   difference to correct for imperfect matching. Consistent under EITHER
#'   close comparison groups OR time homogeneity (DiD).
#'
#' @param data Long-format panel data
#' @param treated_group Treated group ID
#' @param G_star Vector of close comparison group IDs (from IdentifyCloseComparisonGroups)
#' @param post_period Post-treatment time period
#' @param pre_period Pre-treatment period for de-biasing (required if type="mr")
#' @param type "mr" (multiply robust, recommended) or "simple" (post-only)
#' @param weights Weighting scheme: "equal" (1/|G*| for each group) or
#'   "proportional" (weighted by group size)
#'
#' @return List containing:
#'   - estimate: Point estimate of ATT
#'   - G_star_size: Number of close comparison groups used
#'   - weights: Named vector of weights for each g in G*
#'   - post_diff: Post-period treated-control difference
#'   - pre_diff: Pre-period treated-control difference (NA if type="simple")
#'   - status: Status message
#'
#' @export
EstimateCallaway <- function(data,
                             treated_group = 1,
                             G_star,
                             post_period,
                             pre_period = NULL,
                             type = c("mr", "simple"),
                             weights = c("equal", "proportional")) {

  weights <- match.arg(weights)
  type <- match.arg(type)

  if (type == "mr" && is.null(pre_period)) {
    stop("pre_period must be specified when type='mr'")
  }

  # Check if G* is empty
  if (length(G_star) == 0) {
    return(list(
      estimate = NA_real_,
      G_star_size = 0,
      weights = NULL,
      post_diff = NA_real_,
      pre_diff = NA_real_,
      status = "No close comparison groups found"
    ))
  }

  # Compute weights
  if (weights == "equal") {
    w <- rep(1 / length(G_star), length(G_star))
  } else if (weights == "proportional") {
    n_g <- sapply(G_star, function(g) {
      nrow(data %>% filter(group == g, time == post_period))
    })
    w <- n_g / sum(n_g)
  }
  names(w) <- G_star

  # Post-period comparison
  Y_treated_post <- data %>%
    filter(group == treated_group, time == post_period) %>%
    pull(Y) %>%
    mean(na.rm = TRUE)

  Y_comparison_post <- sapply(G_star, function(g) {
    data %>%
      filter(group == g, time == post_period) %>%
      pull(Y) %>%
      mean(na.rm = TRUE)
  })

  post_diff <- Y_treated_post - sum(w * Y_comparison_post)

  # Pre-period de-biasing (for multiply robust)
  if (type == "mr") {
    Y_treated_pre <- data %>%
      filter(group == treated_group, time == pre_period) %>%
      pull(Y) %>%
      mean(na.rm = TRUE)

    Y_comparison_pre <- sapply(G_star, function(g) {
      data %>%
        filter(group == g, time == pre_period) %>%
        pull(Y) %>%
        mean(na.rm = TRUE)
    })

    pre_diff <- Y_treated_pre - sum(w * Y_comparison_pre)
    estimate <- post_diff - pre_diff
  } else {
    pre_diff <- NA_real_
    estimate <- post_diff
  }

  list(
    estimate = estimate,
    G_star_size = length(G_star),
    weights = w,
    post_diff = post_diff,
    pre_diff = pre_diff,
    status = "Success"
  )
}


#' Bootstrap Standard Errors for Callaway Estimator
#'
#' Compute bootstrap standard errors and confidence intervals for the Callaway
#' estimator using cluster bootstrap (resampling at the cluster level).
#'
#' @param data Long-format panel data
#' @param treated_group Treated group ID
#' @param comparison_groups Vector of potential comparison group IDs
#' @param pre_periods Vector of pre-treatment time periods
#' @param post_period Post-treatment time period
#' @param method Method for defining closeness ("mean" or "dist")
#' @param threshold Threshold for mean method
#' @param alpha Significance level for dist method
#' @param weights Weighting scheme ("equal" or "proportional")
#' @param B Number of bootstrap replications (default = 500)
#' @param seed Random seed for reproducibility
#'
#' @return List containing:
#'   - se: Bootstrap standard error
#'   - ci_lower: Lower bound of 95% CI (percentile method)
#'   - ci_upper: Upper bound of 95% CI (percentile method)
#'   - boot_estimates: Vector of bootstrap estimates
#'   - n_successful_boots: Number of successful bootstrap replications
#'   - n_failed_boots: Number of bootstrap replications where G* was empty
#'
#' @export
CallawayBootstrapSE <- function(data,
                                treated_group = 1,
                                comparison_groups,
                                pre_periods,
                                post_period,
                                pre_period = NULL,
                                type = "mr",
                                method = "mean",
                                threshold = 0.25,
                                alpha = 0.10,
                                weights = "equal",
                                B = 500,
                                seed = NULL) {

  if (!is.null(seed)) set.seed(seed)

  # For mr type, default pre_period to last pre-period

  if (type == "mr" && is.null(pre_period)) {
    pre_period <- max(pre_periods)
  }

  # Get unique clusters
  clusters <- unique(data$cluster_id)

  # Bootstrap
  boot_estimates <- replicate(B, {

    # Resample clusters with replacement
    boot_clusters <- sample(clusters, size = length(clusters), replace = TRUE)

    # Create bootstrap sample
    # Need to handle duplicate clusters with new IDs
    boot_data <- lapply(seq_along(boot_clusters), function(i) {
      cl <- boot_clusters[i]
      data_cl <- data %>% filter(cluster_id == cl)

      # Assign new cluster ID AND new unit IDs to avoid duplicates
      # Get number of units in this cluster
      n_units_in_cluster <- length(unique(data_cl$id))

      # Create mapping from old IDs to new IDs
      old_ids <- unique(data_cl$id)
      # Base new IDs on cluster index to ensure uniqueness across bootstrap sample
      new_ids <- (i - 1) * max(table(data$cluster_id)) + seq_along(old_ids)

      # Apply mapping
      for (j in seq_along(old_ids)) {
        data_cl$id[data_cl$id == old_ids[j]] <- new_ids[j]
      }

      # Assign new cluster ID
      data_cl$cluster_id <- i
      data_cl
    }) %>% bind_rows()

    # Recompute G* on bootstrap sample
    G_star_boot <- tryCatch({
      IdentifyCloseComparisonGroups(
        boot_data, treated_group, comparison_groups,
        pre_periods, method, threshold, alpha
      )
    }, error = function(e) {
      return(numeric(0))
    })

    # Compute estimate on bootstrap sample
    if (length(G_star_boot) == 0) {
      return(NA_real_)
    }

    result <- EstimateCallaway(boot_data, treated_group,
                               G_star_boot, post_period,
                               pre_period = pre_period,
                               type = type, weights = weights)
    result$estimate
  })

  # Remove NAs (cases where G* was empty)
  n_failed <- sum(is.na(boot_estimates))
  boot_estimates <- boot_estimates[!is.na(boot_estimates)]
  n_successful <- length(boot_estimates)

  if (n_successful == 0) {
    return(list(
      se = NA_real_,
      ci_lower = NA_real_,
      ci_upper = NA_real_,
      boot_estimates = numeric(0),
      n_successful_boots = 0,
      n_failed_boots = n_failed
    ))
  }

  # Compute SE and CI using percentile method
  se <- sd(boot_estimates)
  ci_lower <- quantile(boot_estimates, 0.025)
  ci_upper <- quantile(boot_estimates, 0.975)

  list(
    se = se,
    ci_lower = ci_lower,
    ci_upper = ci_upper,
    boot_estimates = boot_estimates,
    n_successful_boots = n_successful,
    n_failed_boots = n_failed
  )
}


#' Callaway Estimator (Main Function)
#'
#' Main user-facing function for the Callaway et al. (2024) close comparison
#' group estimator. This function identifies close comparison groups based on
#' pre-treatment outcomes, computes the point estimate, and optionally performs
#' bootstrap inference.
#'
#' @param data Long-format panel data
#' @param id_var Name of unit ID variable
#' @param cluster_var Name of cluster ID variable (if NULL, uses id_var)
#' @param outcome_var Name of outcome variable
#' @param group_var Name of group variable
#' @param time_var Name of time variable
#' @param treated_group Value of group_var indicating treated group (default = 1)
#' @param pre_periods Vector of pre-treatment time periods
#' @param post_period Post-treatment time period to estimate ATT for
#' @param method Method for defining close comparison groups:
#'   - "mean-1": Same mean in last pre-period only (G*_mean(1))
#'   - "mean-S": Same means across all pre-periods (G*_mean(S))
#'   - "dist-S": Same distributions across all pre-periods (G*_dist(S))
#' @param threshold For mean methods, multiple of SD for closeness threshold (default = 0.25)
#' @param alpha For dist method, significance level for KS test (default = 0.10)
#' @param weights Weighting scheme: "equal" or "proportional" (default = "equal")
#' @param bootstrap Whether to perform bootstrap inference (default = TRUE)
#' @param B Number of bootstrap replications (default = 500)
#' @param seed Random seed for reproducibility
#'
#' @return Tibble with one row containing:
#'   - estimator: Estimator name (e.g., "Callaway-mean-1")
#'   - estimate: Point estimate of ATT
#'   - se: Standard error (if bootstrap = TRUE)
#'   - ci_lower: Lower bound of 95% CI (if bootstrap = TRUE)
#'   - ci_upper: Upper bound of 95% CI (if bootstrap = TRUE)
#'   - G_star_size: Number of close comparison groups used
#'   - n_comparison_groups_tested: Total number of comparison groups tested
#'   - method: Method used
#'   - threshold: Threshold value (for mean methods)
#'   - alpha: Significance level (for dist method)
#'
#' @examples
#' # For Simulation 2 (each control unit is own group)
#' data <- data %>%
#'   mutate(group = ifelse(A == 1, 1, id))
#'
#' result <- Callaway.Estimate(
#'   data = data,
#'   id_var = "id",
#'   cluster_var = "cluster_id",
#'   outcome_var = "Y",
#'   group_var = "group",
#'   time_var = "time",
#'   treated_group = 1,
#'   pre_periods = c(-2, -1, 0),
#'   post_period = 1,
#'   method = "mean-S",
#'   threshold = 0.25,
#'   bootstrap = TRUE,
#'   B = 500
#' )
#'
#' @export
Callaway.Estimate <- function(data,
                              id_var,
                              cluster_var = NULL,
                              outcome_var,
                              group_var,
                              time_var,
                              treated_group = 1,
                              pre_periods,
                              post_period,
                              type = c("mr", "simple"),
                              method = c("mean-1", "mean-S", "dist-S"),
                              threshold = 0.25,
                              alpha = 0.10,
                              weights = "equal",
                              bootstrap = TRUE,
                              B = 500,
                              seed = NULL) {

  type <- match.arg(type)

  # Input validation
  assert_that(is.data.frame(data))
  assert_that(id_var %in% names(data), msg = paste0("Variable '", id_var, "' not found in data"))
  assert_that(outcome_var %in% names(data), msg = paste0("Variable '", outcome_var, "' not found in data"))
  assert_that(group_var %in% names(data), msg = paste0("Variable '", group_var, "' not found in data"))
  assert_that(time_var %in% names(data), msg = paste0("Variable '", time_var, "' not found in data"))

  # Set cluster to id if not provided
  if (is.null(cluster_var)) {
    data$cluster_id <- data[[id_var]]
    cluster_var <- "cluster_id"
  }

  # Rename columns for internal use
  data <- data %>%
    rename(
      id = !!sym(id_var),
      cluster_id = !!sym(cluster_var),
      Y = !!sym(outcome_var),
      group = !!sym(group_var),
      time = !!sym(time_var)
    )

  # Identify comparison groups (all groups except treated)
  all_groups <- unique(data$group)
  comparison_groups <- all_groups[all_groups != treated_group]

  if (length(comparison_groups) == 0) {
    stop("No comparison groups found. All units are in treated group.")
  }

  # Parse method argument
  method_parsed <- match.arg(method)

  if (method_parsed == "mean-1") {
    # Only use last pre-period
    pre_periods_use <- pre_periods[length(pre_periods)]
    method_type <- "mean"
  } else if (method_parsed == "mean-S") {
    # Use all pre-periods
    pre_periods_use <- pre_periods
    method_type <- "mean"
  } else if (method_parsed == "dist-S") {
    # Use all pre-periods with distributional test
    pre_periods_use <- pre_periods
    method_type <- "dist"
  }

  # Step 1: Identify G*
  G_star <- IdentifyCloseComparisonGroups(
    data, treated_group, comparison_groups,
    pre_periods_use, method_type, threshold, alpha
  )

  # For mr type, use last pre-period for de-biasing
  pre_period_debias <- if (type == "mr") max(pre_periods) else NULL

  # Step 2: Compute point estimate
  point_est <- EstimateCallaway(
    data, treated_group, G_star, post_period,
    pre_period = pre_period_debias, type = type, weights = weights
  )

  # Step 3: Bootstrap inference (if requested)
  if (bootstrap && length(G_star) > 0) {
    boot_results <- CallawayBootstrapSE(
      data, treated_group, comparison_groups,
      pre_periods_use, post_period,
      pre_period = pre_period_debias, type = type,
      method = method_type, threshold = threshold,
      alpha = alpha, weights = weights, B = B, seed = seed
    )

    se <- boot_results$se
    ci_lower <- boot_results$ci_lower
    ci_upper <- boot_results$ci_upper
  } else {
    se <- NA_real_
    ci_lower <- NA_real_
    ci_upper <- NA_real_
  }

  # Return results as tibble
  tibble(
    estimator = paste0("Callaway-", method_parsed, "-", type),
    estimate = point_est$estimate,
    se = se,
    ci_lower = ci_lower,
    ci_upper = ci_upper,
    G_star_size = point_est$G_star_size,
    n_comparison_groups_tested = length(comparison_groups),
    method = method_parsed,
    type = type,
    threshold = ifelse(method_type == "mean", threshold, NA_real_),
    alpha = ifelse(method_type == "dist", alpha, NA_real_)
  )
}
