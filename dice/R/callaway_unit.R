library(tidyverse)

################################################################################
############ CALLAWAY UNIT-LEVEL ESTIMATOR (for Simulation 2 setup) ############
################################################################################

#' Unit-Level Callaway Estimator
#'
#' Implements Callaway et al. (2024) close comparison groups at the unit level,
#' where each control unit is its own "group." This is the relevant version for
#' settings without natural group structure (e.g., Simulation 2).
#'
#' Two estimator types are available:
#' - "simple": Post-period comparison only (Theorem 1 / basic estimator from p.19).
#'   Consistent when close comparison groups truly have matching distributions.
#' - "mr" (multiply robust / tau_mr from p.18): Adds pre-period de-biasing.
#'   Consistent under EITHER close comparison groups OR time homogeneity (DiD).
#'   Recommended for unit-level data where exact distributional matching is impossible.
#'
#' @param data Long-format panel data with columns: id, time, Y, A
#' @param pre_periods Vector of pre-treatment time periods
#' @param post_period Post-treatment time period
#' @param method One of "mean-1" (last pre-period only), "mean-S" (all pre-periods)
#' @param threshold Multiple of SD for closeness (default = 0.25)
#' @param type "mr" for multiply robust (recommended), "simple" for post-only comparison
#' @param bootstrap Whether to compute bootstrap SEs (default = TRUE)
#' @param B Number of bootstrap replications (default = 200)
#' @param seed Random seed
#'
#' @return Tibble with estimate, se, ci_lower, ci_upper, G_star_size, estimator name
#' @export
Callaway.UnitLevel <- function(data,
                               pre_periods,
                               post_period,
                               method = c("mean-1", "mean-S"),
                               threshold = 0.25,
                               type = c("mr", "simple"),
                               bootstrap = TRUE,
                               B = 200,
                               seed = NULL) {

  method <- match.arg(method)
  type <- match.arg(type)

  # Determine which pre-periods to use for matching
  if (method == "mean-1") {
    match_periods <- pre_periods[length(pre_periods)]
  } else {
    match_periods <- pre_periods
  }

  # Compute point estimate and G* info
  point_result <- callaway_unit_point(data, match_periods, post_period,
                                      threshold, type, pre_periods)

  # Bootstrap inference
  if (bootstrap && point_result$G_star_size > 0) {
    if (!is.null(seed)) set.seed(seed)

    boot_estimates <- replicate(B, {
      # Resample units (ids) with replacement
      ids <- unique(data$id)
      boot_ids <- sample(ids, length(ids), replace = TRUE)

      # Build bootstrap dataset with new ids
      boot_data <- lapply(seq_along(boot_ids), function(i) {
        d <- data[data$id == boot_ids[i], ]
        d$id <- i
        d
      })
      boot_data <- do.call(rbind, boot_data)

      result <- callaway_unit_point(boot_data, match_periods, post_period,
                                    threshold, type, pre_periods)
      result$estimate
    })

    boot_estimates <- boot_estimates[!is.na(boot_estimates)]
    n_successful <- length(boot_estimates)

    if (n_successful > 1) {
      se <- sd(boot_estimates)
      ci_lower <- quantile(boot_estimates, 0.025)
      ci_upper <- quantile(boot_estimates, 0.975)
    } else {
      se <- NA_real_
      ci_lower <- NA_real_
      ci_upper <- NA_real_
    }
  } else {
    se <- NA_real_
    ci_lower <- NA_real_
    ci_upper <- NA_real_
  }

  tibble(
    estimator = paste0("Callaway-", method, "-", type),
    estimate = point_result$estimate,
    se = se,
    ci_lower = as.numeric(ci_lower),
    ci_upper = as.numeric(ci_upper),
    G_star_size = point_result$G_star_size,
    n_control = point_result$n_control,
    fraction_matched = point_result$G_star_size / point_result$n_control
  )
}


#' Compute Callaway unit-level point estimate (internal)
#'
#' @param data Long-format panel data with columns: id, time, Y, A
#' @param match_periods Pre-treatment periods to match on (for identifying G*)
#' @param post_period Post-treatment time period
#' @param threshold Multiple of SD for closeness
#' @param type "simple" (post only) or "mr" (multiply robust: post - pre)
#' @param pre_periods All pre-treatment periods (for computing pre-period mean in mr)
#'
#' @return List with estimate, G_star_size, n_control
callaway_unit_point <- function(data, match_periods, post_period, threshold,
                                type = "mr", pre_periods = NULL) {

  # Separate treated and control
  # Get treatment status per unit (assumed constant over time)
  unit_treatment <- data %>%
    distinct(id, A)

  treated_ids <- unit_treatment$id[unit_treatment$A == 1]
  control_ids <- unit_treatment$id[unit_treatment$A == 0]

  n_control <- length(control_ids)

  if (n_control == 0) {
    return(list(estimate = NA_real_, G_star_size = 0L, n_control = 0L))
  }

  # Pivot to wide: one row per unit, columns for each pre-period outcome
  pre_data <- data %>%
    filter(time %in% match_periods) %>%
    select(id, time, Y, A) %>%
    pivot_wider(names_from = time, values_from = Y, names_prefix = "t")

  time_cols <- paste0("t", match_periods)

  # Compute treated group means and SDs for each matching period
  treated_pre <- pre_data %>% filter(A == 1)
  control_pre <- pre_data %>% filter(A == 0)

  treated_means <- colMeans(treated_pre[, time_cols, drop = FALSE], na.rm = TRUE)
  treated_sds <- apply(treated_pre[, time_cols, drop = FALSE], 2, sd, na.rm = TRUE)

  # For each control unit, check if ALL pre-period outcomes are within threshold
  # |unit_value - treated_mean| < threshold * treated_sd
  control_matrix <- as.matrix(control_pre[, time_cols, drop = FALSE])

  # Vectorized: compute whether each control unit is "close" in each period
  # Result: matrix of logicals (n_control x n_periods)
  close_matrix <- sweep(control_matrix, 2, treated_means, FUN = `-`)
  close_matrix <- abs(close_matrix)
  close_matrix <- sweep(close_matrix, 2, threshold * treated_sds, FUN = `<`)

  # A unit is in G* if close in ALL matching periods
  in_G_star <- apply(close_matrix, 1, all, na.rm = FALSE)

  # Handle NAs (units missing pre-period data)
  in_G_star[is.na(in_G_star)] <- FALSE

  G_star_ids <- control_pre$id[in_G_star]
  G_star_size <- length(G_star_ids)

  if (G_star_size == 0) {
    return(list(estimate = NA_real_, G_star_size = 0L, n_control = n_control))
  }

  # Compute ATT estimate
  # Post-period comparison
  post_data <- data %>% filter(time == post_period)
  Y_treated_post <- mean(post_data$Y[post_data$id %in% treated_ids], na.rm = TRUE)
  Y_control_post <- mean(post_data$Y[post_data$id %in% G_star_ids], na.rm = TRUE)
  post_diff <- Y_treated_post - Y_control_post

  if (type == "simple") {
    # Basic estimator: just post-period comparison
    estimate <- post_diff
  } else {
    # Multiply robust (tau_mr): post_diff - pre_diff
    # Use the last pre-period (t*_1 - 1) for the pre-period comparison
    # This is the period immediately before treatment
    last_pre <- max(if (!is.null(pre_periods)) pre_periods else match_periods)

    pre_data_full <- data %>% filter(time == last_pre)
    Y_treated_pre <- mean(pre_data_full$Y[pre_data_full$id %in% treated_ids], na.rm = TRUE)
    Y_control_pre <- mean(pre_data_full$Y[pre_data_full$id %in% G_star_ids], na.rm = TRUE)
    pre_diff <- Y_treated_pre - Y_control_pre

    estimate <- post_diff - pre_diff
  }

  list(estimate = estimate, G_star_size = G_star_size, n_control = n_control)
}


#' Run multiple Callaway specifications (convenience wrapper for simulations)
#'
#' @param data Long-format panel data with columns: id, time, Y, A
#' @param pre_periods Vector of pre-treatment time periods
#' @param post_period Post-treatment time period
#' @param thresholds Vector of thresholds to try (default = c(0.25, 0.5))
#' @param bootstrap Whether to compute bootstrap SEs
#' @param B Number of bootstrap replications
#' @param seed Random seed
#'
#' @return Tibble with one row per specification
#' @export
Callaway.UnitLevel.Suite <- function(data,
                                     pre_periods,
                                     post_period,
                                     thresholds = c(0.25, 0.5),
                                     bootstrap = TRUE,
                                     B = 200,
                                     seed = NULL) {

  specs <- expand.grid(
    method = c("mean-1", "mean-S"),
    threshold = thresholds,
    stringsAsFactors = FALSE
  )

  results <- map2(specs$method, specs$threshold, function(m, th) {
    Callaway.UnitLevel(
      data = data,
      pre_periods = pre_periods,
      post_period = post_period,
      method = m,
      threshold = th,
      bootstrap = bootstrap,
      B = B,
      seed = seed
    ) %>%
      mutate(estimator = paste0("Callaway-", m, "-t", th))
  })

  bind_rows(results)
}
