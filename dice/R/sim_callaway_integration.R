# Callaway Integration for DICE Simulations
#
# This script provides functions to add Callaway estimators to the
# simulation pipeline (scripts/run_sim1_csa.R, run_sim2.R, run_sim3_twfe.R).
#
# For Simulation 2 (unit-level, no groups): uses Callaway.UnitLevel (tau_mr)
# For Simulation 1 (CSA, with covariates): uses group-level Callaway.Estimate
# For Simulation 3 (staggered adoption, natural cohorts): uses group-level Callaway.Estimate

# Source callaway files from same directory
# When sourcing this file, ensure working directory is project root
# or that callaway.R and callaway_unit.R are already loaded
local({
  # Try multiple path strategies
  paths_to_try <- c(
    "dice/R/callaway.R",      # from project root
    "R/callaway.R",           # from dice/
    "callaway.R"              # from dice/R/
  )
  for (p in paths_to_try) {
    if (file.exists(p)) {
      source(p)
      source(sub("callaway\\.R", "callaway_unit.R", p))
      return(invisible())
    }
  }
  stop("Cannot find callaway.R. Source it manually or set working directory to project root.")
})

################################################################################
# SIMULATION 2 INTEGRATION (unit-level)
################################################################################

#' Run Callaway estimators for Simulation 2
#'
#' Takes a Simulation 2 dataset (long format with id, time, Y, A) and returns
#' Callaway estimates in the same format as other estimators in the pipeline.
#'
#' @param data Long-format data with columns: id, time, Y, A
#' @param pre_periods Pre-treatment time periods (e.g., c(1, 2, 3))
#' @param post_period Post-treatment time period (e.g., 4)
#' @param thresholds Vector of thresholds to use (default = c(0.25, 0.5))
#' @param bootstrap Whether to compute SEs (default = FALSE for speed in sims)
#' @param B Bootstrap replications if bootstrap=TRUE
#'
#' @return Tibble with columns: estimator, estimate, variance_estimate, lci, uci
#'   matching the format from OutputEstimates / ModProc in simulations.R
CallawaySimulation2 <- function(data,
                                pre_periods = c(1, 2, 3),
                                post_period = 4,
                                thresholds = c(0.25, 0.5),
                                bootstrap = FALSE,
                                B = 200) {

  results <- list()
  idx <- 1

  for (th in thresholds) {
    for (method in c("mean-1", "mean-S")) {
      r <- Callaway.UnitLevel(
        data = data,
        pre_periods = pre_periods,
        post_period = post_period,
        method = method,
        threshold = th,
        type = "mr",
        bootstrap = bootstrap,
        B = B
      )

      # Convert to pipeline format
      results[[idx]] <- tibble(
        estimator = sprintf("Callaway-%s-t%.2f", method, th),
        estimate = r$estimate,
        variance_estimate = ifelse(bootstrap, r$se^2, NA_real_),
        lci = ifelse(bootstrap, r$ci_lower, NA_real_),
        uci = ifelse(bootstrap, r$ci_upper, NA_real_),
        G_star_size = r$G_star_size,
        n_control = r$n_control,
        fraction_matched = r$fraction_matched
      )
      idx <- idx + 1
    }
  }

  bind_rows(results)
}


################################################################################
# SIMULATION 1 (CSA) INTEGRATION (group-level with covariate-defined groups)
################################################################################

#' Create groups from covariates for Callaway group-level estimation
#'
#' Since Simulation 1 has continuous covariates but no natural groups,
#' we create groups by binning the propensity score or key covariates.
#'
#' @param data Wide-format data with id, A, covariates, and Y at each time
#' @param long_data Long-format version with id, time, Y, A
#' @param group_method How to create groups: "ps_quantile" (propensity score
#'   quantiles) or "outcome_quantile" (pre-treatment outcome quantiles)
#' @param n_groups Number of groups to create among controls (default = 10)
#'
#' @return Long-format data with added 'group' column
CreateGroupsForCallaway <- function(long_data,
                                    group_method = "outcome_quantile",
                                    n_groups = 10,
                                    ref_period = NULL) {

  # Get unit-level info
  unit_data <- long_data %>%
    filter(time == ref_period) %>%
    select(id, Y, A)

  if (group_method == "outcome_quantile") {
    # Bin control units by their outcome in the reference period
    control_data <- unit_data %>% filter(A == 0)
    breaks <- quantile(control_data$Y,
                       probs = seq(0, 1, length.out = n_groups + 1),
                       na.rm = TRUE)
    # Ensure unique breaks
    breaks <- unique(breaks)
    n_groups_actual <- length(breaks) - 1

    control_data$group <- as.integer(cut(control_data$Y, breaks = breaks,
                                         include.lowest = TRUE))

    # Treated units are group 0 (will be treated_group in Callaway)
    treated_data <- unit_data %>%
      filter(A == 1) %>%
      mutate(group = 0L)

    group_map <- bind_rows(treated_data, control_data) %>%
      select(id, group)
  }

  # Merge group info back to long data
  long_data %>%
    left_join(group_map, by = "id")
}


#' Run Callaway estimators for Simulation 1 (CSA)
#'
#' @param long_data Long-format data with id, time, Y, A
#' @param pre_periods Pre-treatment periods
#' @param post_period Post-treatment period
#' @param ref_period Period to use for creating groups (typically last pre-period)
#' @param n_groups Number of control groups to create
#' @param thresholds Thresholds for close comparison (default = c(0.5, 0.75))
#' @param bootstrap Whether to compute bootstrap SEs
#' @param B Bootstrap replications
#'
#' @return Tibble in pipeline format
CallawaySimulation1 <- function(long_data,
                                pre_periods = c(1, 2, 3),
                                post_period = 4,
                                ref_period = 3,
                                n_groups = 10,
                                thresholds = c(0.5, 0.75),
                                bootstrap = FALSE,
                                B = 200) {

  # Ensure cluster_id column exists (required by Callaway.Estimate)
  if (!"cluster_id" %in% names(long_data)) {
    long_data <- long_data %>% mutate(cluster_id = id)
  }

  # Create groups from pre-treatment outcomes
  grouped_data <- CreateGroupsForCallaway(
    long_data,
    group_method = "outcome_quantile",
    n_groups = n_groups,
    ref_period = ref_period
  )

  results <- list()
  idx <- 1

  for (th in thresholds) {
    for (method in c("mean-1", "mean-S")) {

      r <- tryCatch({
        Callaway.Estimate(
          data = grouped_data,
          id_var = "id",
          cluster_var = "cluster_id",
          outcome_var = "Y",
          group_var = "group",
          time_var = "time",
          treated_group = 0,
          pre_periods = pre_periods,
          post_period = post_period,
          type = "mr",
          method = method,
          threshold = th,
          bootstrap = bootstrap,
          B = B
        )
      }, error = function(e) {
        tibble(
          estimator = sprintf("Callaway-%s-t%.2f-mr", method, th),
          estimate = NA_real_, se = NA_real_,
          ci_lower = NA_real_, ci_upper = NA_real_,
          G_star_size = 0L
        )
      })

      results[[idx]] <- tibble(
        # Match Sim 3's naming convention: include the threshold so distinct
        # thresholds do not collide to the same estimator label.
        estimator = sprintf("Callaway-%s-t%.2f-mr", method, th),
        estimate = r$estimate,
        variance_estimate = ifelse(!is.na(r$se), r$se^2, NA_real_),
        lci = r$ci_lower,
        uci = r$ci_upper,
        G_star_size = r$G_star_size
      )
      idx <- idx + 1
    }
  }

  bind_rows(results)
}


################################################################################
# SIMULATION 3 (TWFE) INTEGRATION (natural groups)
################################################################################

#' Run Callaway estimators for Simulation 3 (Two-Way Fixed Effects)
#'
#' Simulation 3 has natural group structure, so we use the standard group-level
#' Callaway estimator directly.
#'
#' @param data Long-format data with id, time, Y, A, group
#' @param treated_groups Vector of treated group IDs
#' @param comparison_groups Vector of control group IDs
#' @param pre_periods Pre-treatment periods
#' @param post_period Post-treatment period
#' @param thresholds Thresholds for close comparison
#' @param bootstrap Whether to compute SEs
#' @param B Bootstrap replications
#'
#' @return Tibble in pipeline format
CallawaySimulation3 <- function(data,
                                treated_groups,
                                comparison_groups,
                                pre_periods = c(1, 2, 3),
                                post_period = 4,
                                thresholds = c(0.5, 0.75),
                                bootstrap = FALSE,
                                B = 200) {

  results <- list()
  idx <- 1

  for (th in thresholds) {
    for (method in c("mean-1", "mean-S")) {

      # Estimate for each treated group, then average
      group_ests <- list()
      group_Gstar <- c()

      for (tg in treated_groups) {
        # Need group and cluster_id columns
        if (!"cluster_id" %in% names(data)) {
          data$cluster_id <- data$id
        }

        G_star <- tryCatch({
          IdentifyCloseComparisonGroups(
            data = data,
            treated_group = tg,
            comparison_groups = comparison_groups,
            pre_periods = if (method == "mean-1") max(pre_periods) else pre_periods,
            method = "mean",
            threshold = th
          )
        }, error = function(e) numeric(0))

        if (length(G_star) > 0) {
          est <- EstimateCallaway(
            data = data,
            treated_group = tg,
            G_star = G_star,
            post_period = post_period,
            pre_period = max(pre_periods),
            type = "mr"
          )
          group_ests[[length(group_ests) + 1]] <- est$estimate
          group_Gstar <- c(group_Gstar, est$G_star_size)
        }
      }

      # Average across treated groups
      if (length(group_ests) > 0) {
        avg_est <- mean(unlist(group_ests))
        avg_Gstar <- mean(group_Gstar)
      } else {
        avg_est <- NA_real_
        avg_Gstar <- 0
      }

      results[[idx]] <- tibble(
        estimator = sprintf("Callaway-%s-t%.2f-mr", method, th),
        estimate = avg_est,
        variance_estimate = NA_real_,
        lci = NA_real_,
        uci = NA_real_,
        G_star_size = avg_Gstar,
        n_treated_groups_matched = length(group_ests)
      )
      idx <- idx + 1
    }
  }

  bind_rows(results)
}


################################################################################
# UNIFIED WRAPPER FOR SIMULATION PIPELINE
################################################################################

#' Add Callaway estimates to a single simulation replication
#'
#' This is the main function to call from within the simulation loop.
#' It detects the simulation type and calls the appropriate function.
#'
#' @param data Long-format panel data
#' @param sim_type One of "sim2", "sim1", "sim3"
#' @param pre_periods Pre-treatment periods
#' @param post_period Post-treatment period
#' @param ... Additional arguments passed to the specific simulation function
#'
#' @return Tibble with Callaway estimates in pipeline-compatible format
AddCallawayEstimates <- function(data,
                                 sim_type = c("sim2", "sim1", "sim3"),
                                 pre_periods,
                                 post_period,
                                 ...) {

  sim_type <- match.arg(sim_type)

  result <- switch(sim_type,
    "sim2" = CallawaySimulation2(data, pre_periods, post_period, ...),
    "sim1" = CallawaySimulation1(data, pre_periods, post_period, ...),
    "sim3" = CallawaySimulation3(data, pre_periods = pre_periods,
                                 post_period = post_period, ...)
  )

  # Standardize output columns
  result %>%
    select(estimator, estimate,
           variance_estimate = any_of("variance_estimate"),
           lci = any_of("lci"),
           uci = any_of("uci"),
           everything())
}
