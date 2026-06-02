# Minimal end-to-end test of Simulation 2 pipeline
# Verifies: GenerateData → GDiD.DataProcess → GenerateEIFs → OutputEstimates + Callaway
# Uses small n and simple learners for speed

library(tidyverse)

setwd("/Users/dagniel/RAND/rprojects/other/dice")
source("gdid/R/gdid.R")
source("gdid/R/sim_callaway_integration.R")

expit = function(x) exp(x) / (1 + exp(x))

nlfun1 = function(x) sign(x) * exp(abs(sin(x))) * (abs(x) > 1) + (0.9 * x + x^3) * (abs(x) <= 1)
nlfun2 = function(x) (x - x^2) * (abs(x) <= 1.5) + 2 * sign(x) * log(abs(x)) * (abs(x) > 1.5)

cat("=== Generating superpopulation (n=10000, 1 scenario) ===\n")
set.seed(42)

pop_size <- 10000
data1 = tibble(
  id = 1:pop_size,
  theta = rnorm(pop_size, 0, 1),
  pi = expit(theta),
  A  = rbinom(pop_size, 1, pi),
  Y0 = rnorm(pop_size, 0, 1),
  Y0.t0 = 1*Y0    + 1*theta + 0 + rnorm(pop_size, 0, 1),
  Y0.t1 = 1*Y0.t0 + 1*theta + 1 + rnorm(pop_size, 0, 1),
  Y0.t2 = 1*Y0.t1 + 1*theta + 2 + rnorm(pop_size, 0, 1),
  Y0.t3 = 1*Y0.t2 + 1*theta + 3 + rnorm(pop_size, 0, 1),
  Y0.t4 = 1*Y0.t3 + 1*theta + 4 + rnorm(pop_size, 0, 1)
) %>%
  gather(time, Y, Y0.t0:Y0.t4) %>%
  mutate(time = as.numeric(str_extract(time, "[0-9]$")),
         model = "Linear")

cat("  Population size:", pop_size, "\n")
cat("  Treated:", sum(data1$A[data1$time == 0]), "\n")
cat("  Control:", sum(1 - data1$A[data1$time == 0]), "\n\n")

# Process through GDiD pipeline
cat("=== GDiD.DataProcess ===\n")
proc_data <- tryCatch({
  all_data <- data1 %>% mutate(post = ifelse(time >= 3, 1, 0), cc = 1)
  pd <- GDiD.DataProcess(all_data, id_var = "id",
                         outcome_var = "Y",
                         treatment_var = "A",
                         time_varying_vars = "Y",
                         time_invariant_vars = NULL,
                         periods_post = 1,
                         number_bias_estimates = 1,
                         number_lags = 1)
  cat("  Success! Output is list of length", length(pd), "\n")
  cat("  First element dims:", nrow(pd[[1]]), "x", ncol(pd[[1]]), "\n")
  cat("  Columns:", paste(names(pd[[1]])[1:10], collapse=", "), "...\n\n")
  pd
}, error = function(e) {
  cat("  ERROR:", conditionMessage(e), "\n\n")
  NULL
})

if (!is.null(proc_data)) {
  # Draw sample and run EIFs
  cat("=== GenerateEIFs (n=500, SL.glm only) ===\n")
  ROWS <- sample(1:pop_size, 500, replace = FALSE)

  eif_result <- tryCatch({
    eifs <- proc_data %>%
      map(~.x[ROWS, ]) %>%
      GenerateEIFs(sl_lib = "SL.glm", outer_folds = 2, sl_folds = 2)
    cat("  Success! Output length:", length(eifs), "\n")
    cat("  First element dims:", nrow(eifs[[1]]), "x", ncol(eifs[[1]]), "\n\n")
    eifs
  }, error = function(e) {
    cat("  ERROR:", conditionMessage(e), "\n\n")
    NULL
  })

  if (!is.null(eif_result)) {
    cat("=== OutputEstimates ===\n")
    estimates <- tryCatch({
      est <- OutputEstimates(eif_result,
                             cluster_id = "id", bias_weights = 1)
      cat("  Success!\n")
      print(est$res %>% select(estimator, estimate, lci, uci))
      cat("\n")
      est$res
    }, error = function(e) {
      cat("  ERROR:", conditionMessage(e), "\n\n")
      NULL
    })
  }

  # DiD and gDiD
  cat("=== DiD / gDiD ===\n")
  did_data <- data1 %>%
    mutate(post = ifelse(time >= 3, 1, 0)) %>%
    filter(time >= 1 & time <= 3, id %in% ROWS) %>%
    group_by(id) %>%
    mutate(dY = Y - lag(Y), d2Y = dY - lag(dY)) %>%
    ungroup() %>%
    filter(time == 3)

  did.mod <- lm(dY ~ A, did_data)
  gdid.mod <- lm(d2Y ~ A, did_data)
  cat(sprintf("  DiD:  %.4f\n", coef(did.mod)[2]))
  cat(sprintf("  gDiD: %.4f\n", coef(gdid.mod)[2]))
  cat("  True ATT: 0\n\n")

  # Callaway
  cat("=== Callaway (unit-level) ===\n")
  callaway_data <- data1 %>%
    filter(id %in% ROWS) %>%
    select(id, time, Y, A)
  callaway_result <- tryCatch({
    cr <- CallawaySimulation2(callaway_data, pre_periods = c(1, 2, 3), post_period = 4,
                              thresholds = c(0.5), bootstrap = FALSE)
    print(cr %>% select(estimator, estimate, G_star_size, fraction_matched))
    cr
  }, error = function(e) {
    cat("  ERROR:", conditionMessage(e), "\n\n")
    NULL
  })
}

cat("\n=== PIPELINE TEST COMPLETE ===\n")
