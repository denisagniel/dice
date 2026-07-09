# Test: Callaway integration with Simulation 2 pipeline
# Mimics the structure of simulations.R to verify compatibility

source("R/sim_callaway_integration.R")

set.seed(123)

expit <- function(x) exp(x) / (1 + exp(x))
nlfun1 <- function(x) sign(x) * exp(abs(sin(x))) * (abs(x) > 1) + (0.9 * x + x^3) * (abs(x) <= 1)
nlfun2 <- function(x) (x - x^2) * (abs(x) <= 1.5) + 2 * sign(x) * log(abs(x)) * (abs(x) > 1.5)

# Generate Simulation 2 data (same structure as simulations.R GenerateData)
GenerateData_Sim2 <- function(n, theta_coefs, pre_y_coefs, fun1 = identity, fun2 = identity) {
  tibble(
    id = 1:n,
    theta = rnorm(n, 0, 1),
    pi = expit(fun2(theta)),
    A = rbinom(n, 1, pi),
    Y_t0 = rnorm(n, 0, 1),
    Y_t1 = pre_y_coefs[1] * fun1(Y_t0)   + theta_coefs[1] * fun2(theta) + 0 + rnorm(n, 0, 1),
    Y_t2 = pre_y_coefs[2] * fun1(Y_t1) + theta_coefs[2] * fun2(theta) + 1 + rnorm(n, 0, 1),
    Y_t3 = pre_y_coefs[3] * fun1(Y_t2) + theta_coefs[3] * fun2(theta) + 2 + rnorm(n, 0, 1),
    Y_t4 = pre_y_coefs[4] * fun1(Y_t3) + theta_coefs[4] * fun2(theta) + 3 + rnorm(n, 0, 1)
  ) %>%
    pivot_longer(cols = starts_with("Y_t"), names_to = "time", values_to = "Y") %>%
    mutate(time = as.integer(str_extract(time, "[0-9]$"))) %>%
    select(id, time, Y, A)
}

# ============================================================
# Run a single replication mimicking the simulation loop
# ============================================================

cat("================================================================\n")
cat("SIMULATION 2 INTEGRATION TEST\n")
cat("Mimics the simulation pipeline from simulations.R\n")
cat("True ATT = 0 in all scenarios\n")
cat("================================================================\n\n")

# Generate population data (like simulations.R does with 1e5)
pop_data <- GenerateData_Sim2(
  n = 10000,
  theta_coefs = c(1, 1, 1, 1, 1),
  pre_y_coefs = c(1, 1, 1, 1, 1),
  fun1 = identity,
  fun2 = identity
)

# Simulate one replication: draw sample of 1000
ROWS <- sample(unique(pop_data$id), 1000, replace = FALSE)
sample_data <- pop_data %>% filter(id %in% ROWS)

cat("Sample: n =", length(ROWS), "\n")
cat("Treated:", sum(sample_data$A[sample_data$time == 1]), "\n")
cat("Control:", sum(1 - sample_data$A[sample_data$time == 1]), "\n\n")

# Run Callaway estimators
# Using time 1,2,3 as pre-treatment, time 4 as post-treatment
callaway_results <- CallawaySimulation2(
  data = sample_data,
  pre_periods = c(1, 2, 3),
  post_period = 4,
  thresholds = c(0.25, 0.5, 0.75),
  bootstrap = FALSE
)

cat("Callaway results:\n")
print(callaway_results %>% select(estimator, estimate, G_star_size, fraction_matched))

# ============================================================
# Compare with DiD and "gDiD" (second difference)
# ============================================================

cat("\n\nComparison estimators:\n")

# DiD: first difference in last pre-period to post
did_data <- sample_data %>%
  filter(time %in% c(3, 4)) %>%
  pivot_wider(names_from = time, values_from = Y, names_prefix = "t") %>%
  mutate(dY = t4 - t3)
did_est <- mean(did_data$dY[did_data$A == 1]) - mean(did_data$dY[did_data$A == 0])

# gDiD: second difference
gdid_data <- sample_data %>%
  filter(time %in% c(2, 3, 4)) %>%
  pivot_wider(names_from = time, values_from = Y, names_prefix = "t") %>%
  mutate(dY = t4 - t3, d2Y = (t4 - t3) - (t3 - t2))
gdid_est <- mean(gdid_data$d2Y[gdid_data$A == 1]) - mean(gdid_data$d2Y[gdid_data$A == 0])

cat(sprintf("  DiD:      %.4f\n", did_est))
cat(sprintf("  gDiD:     %.4f\n", gdid_est))
cat(sprintf("  True ATT: 0\n"))

# ============================================================
# Run 20 replications to assess bias distribution
# ============================================================

cat("\n\n================================================================\n")
cat("MINI SIMULATION: 20 reps, n=1000, Linear DGP\n")
cat("================================================================\n")

n_reps <- 20
all_results <- list()

for (rep in 1:n_reps) {
  # Draw new sample
  ROWS <- sample(unique(pop_data$id), 1000, replace = FALSE)
  samp <- pop_data %>% filter(id %in% ROWS)

  # Callaway
  cal <- CallawaySimulation2(samp, c(1, 2, 3), 4,
                             thresholds = c(0.5), bootstrap = FALSE)

  # DiD
  did_d <- samp %>%
    filter(time %in% c(3, 4)) %>%
    pivot_wider(names_from = time, values_from = Y, names_prefix = "t") %>%
    mutate(dY = t4 - t3)
  did_e <- mean(did_d$dY[did_d$A == 1]) - mean(did_d$dY[did_d$A == 0])

  # gDiD
  gdid_d <- samp %>%
    filter(time %in% c(2, 3, 4)) %>%
    pivot_wider(names_from = time, values_from = Y, names_prefix = "t") %>%
    mutate(d2Y = (t4 - t3) - (t3 - t2))
  gdid_e <- mean(gdid_d$d2Y[gdid_d$A == 1]) - mean(gdid_d$d2Y[gdid_d$A == 0])

  all_results[[rep]] <- bind_rows(
    cal %>% select(estimator, estimate, G_star_size),
    tibble(estimator = "DiD", estimate = did_e, G_star_size = NA_integer_),
    tibble(estimator = "gDiD", estimate = gdid_e, G_star_size = NA_integer_)
  ) %>%
    mutate(rep = rep)
}

sim_results <- bind_rows(all_results)

# Summary statistics
summary <- sim_results %>%
  group_by(estimator) %>%
  summarize(
    mean_est = mean(estimate, na.rm = TRUE),
    bias = mean(estimate, na.rm = TRUE),  # true ATT = 0
    rmse = sqrt(mean(estimate^2, na.rm = TRUE)),
    sd = sd(estimate, na.rm = TRUE),
    mean_Gstar = mean(G_star_size, na.rm = TRUE),
    n_NA = sum(is.na(estimate)),
    .groups = "drop"
  )

cat("\nResults across", n_reps, "replications (true ATT = 0):\n\n")
print(summary %>% select(estimator, bias, rmse, sd, mean_Gstar, n_NA))

# ============================================================
# Now with nonlinear functions
# ============================================================

cat("\n\n================================================================\n")
cat("MINI SIMULATION: 20 reps, Nonlinear DGP (additive)\n")
cat("================================================================\n")

pop_data_nl <- GenerateData_Sim2(
  n = 10000,
  theta_coefs = c(1, 1, 1, 1, 1),
  pre_y_coefs = c(1, 1, 1, 1, 1),
  fun1 = nlfun1,
  fun2 = nlfun2
)

all_results_nl <- list()

for (rep in 1:n_reps) {
  ROWS <- sample(unique(pop_data_nl$id), 1000, replace = FALSE)
  samp <- pop_data_nl %>% filter(id %in% ROWS)

  cal <- CallawaySimulation2(samp, c(1, 2, 3), 4,
                             thresholds = c(0.5), bootstrap = FALSE)

  did_d <- samp %>%
    filter(time %in% c(3, 4)) %>%
    pivot_wider(names_from = time, values_from = Y, names_prefix = "t") %>%
    mutate(dY = t4 - t3)
  did_e <- mean(did_d$dY[did_d$A == 1]) - mean(did_d$dY[did_d$A == 0])

  gdid_d <- samp %>%
    filter(time %in% c(2, 3, 4)) %>%
    pivot_wider(names_from = time, values_from = Y, names_prefix = "t") %>%
    mutate(d2Y = (t4 - t3) - (t3 - t2))
  gdid_e <- mean(gdid_d$d2Y[gdid_d$A == 1]) - mean(gdid_d$d2Y[gdid_d$A == 0])

  all_results_nl[[rep]] <- bind_rows(
    cal %>% select(estimator, estimate, G_star_size),
    tibble(estimator = "DiD", estimate = did_e, G_star_size = NA_integer_),
    tibble(estimator = "gDiD", estimate = gdid_e, G_star_size = NA_integer_)
  ) %>%
    mutate(rep = rep)
}

summary_nl <- bind_rows(all_results_nl) %>%
  group_by(estimator) %>%
  summarize(
    bias = mean(estimate, na.rm = TRUE),
    rmse = sqrt(mean(estimate^2, na.rm = TRUE)),
    sd = sd(estimate, na.rm = TRUE),
    mean_Gstar = mean(G_star_size, na.rm = TRUE),
    n_NA = sum(is.na(estimate)),
    .groups = "drop"
  )

cat("\nResults across", n_reps, "replications (true ATT = 0):\n\n")
print(summary_nl %>% select(estimator, bias, rmse, sd, mean_Gstar, n_NA))

cat("\n================================================================\n")
cat("INTEGRATION TEST COMPLETE\n")
cat("================================================================\n")
