# Test: Run one full replication of Simulations() for one scenario
# This verifies the complete pipeline including att() for cDiD

library(tidyverse)
setwd("/Users/dagniel/RAND/rprojects/other/dice")
source("gdid/R/gdid.R")
source("gdid/R/sim_callaway_integration.R")
source("scripts/att.R")

expit = function(x) exp(x) / (1 + exp(x))
nlfun1 = function(x) sign(x) * exp(abs(sin(x))) * (abs(x) > 1) + (0.9 * x + x^3) * (abs(x) <= 1)
nlfun2 = function(x) (x - x^2) * (abs(x) <= 1.5) + 2 * sign(x) * log(abs(x)) * (abs(x) > 1.5)

set.seed(42)
cat("=== Generating one scenario (Y effects constant: constant theta) ===\n")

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

# Process data
all_data <- data1 %>% mutate(post = ifelse(time >= 3, 1, 0), cc = 1)

proc_data1 <- GDiD.DataProcess(all_data, id_var = "id",
                                outcome_var = "Y", treatment_var = "A",
                                time_varying_vars = "Y",
                                time_invariant_vars = NULL,
                                periods_post = 1,
                                number_bias_estimates = 1,
                                number_lags = 1)

proc_data2 <- GDiD.DataProcess(all_data, id_var = "id",
                                outcome_var = "Y", treatment_var = "A",
                                time_varying_vars = "Y",
                                time_invariant_vars = NULL,
                                periods_post = 1,
                                number_bias_estimates = 1,
                                number_lags = 2)

dat <- all_data %>%
  filter(time >= 1 & time <= 3) %>%
  group_by(id) %>%
  mutate(dY = Y - lag(Y), d2Y = dY - lag(dY)) %>%
  ungroup()

cdid_dat <- all_data %>%
  group_by(id) %>%
  mutate(X = lag(Y, 2)) %>%
  filter(time == 3) %>%
  ungroup()

ModProc <- function(mod) {
  covmat = vcov(mod, type = "HC1")
  varest = covmat[2,2]
  tibble(estimate = coef(mod)[2], varest = varest,
         lci = estimate - 1.96 * sqrt(varest),
         uci = estimate + 1.96 * sqrt(varest))
}

# Run one simulation replication
cat("=== Running Simulations() with n=500, SL.glm ===\n")
ROWS = sample(1:pop_size, 500, replace = FALSE)

ign.res1 = proc_data1 %>%
  map(~.x[ROWS, ]) %>%
  GenerateEIFs(sl_lib = "SL.glm", outer_folds = 2, sl_folds = 2) %>%
  OutputEstimates(cluster_id = "id", bias_weights = 1) %>%
  .$res %>%
  mutate(estimator = paste0(estimator, "-lag1"))

ign.res2 = proc_data2 %>%
  map(~.x[ROWS, ]) %>%
  GenerateEIFs(sl_lib = "SL.glm", outer_folds = 2, sl_folds = 2) %>%
  OutputEstimates(cluster_id = "id", bias_weights = 1) %>%
  .$res %>%
  mutate(estimator = paste0(estimator, "-lag2"))

did.samp = dat %>% filter(time == 3 & id %in% ROWS)
did.mod  = lm(dY ~ A, did.samp)
gdid.mod = lm(d2Y ~ A, did.samp)
did.res  = ModProc(did.mod) %>% mutate(estimator = "DiD")
gdid.res = ModProc(gdid.mod) %>% mutate(estimator = "gDiD")

cdid.samp = cdid_dat %>% filter(id %in% ROWS)
cdid.res = att(cdid.samp$Y, cdid.samp$A, select(cdid.samp, X), sl.lib = "SL.glm") %>%
  .$res %>%
  select(estimate = est, varest = se, lci = ci.ll, uci = ci.ul) %>%
  mutate(varest = varest^2) %>%
  slice(3) %>%
  mutate(estimator = "cDiD")

# Callaway
callaway_data <- all_data %>%
  filter(id %in% ROWS) %>%
  select(id, time, Y, A)
callaway.res <- CallawaySimulation2(callaway_data, pre_periods = c(1, 2, 3),
                                    post_period = 4, thresholds = c(0.5),
                                    bootstrap = FALSE) %>%
  transmute(estimator, estimate, varest = variance_estimate, lci, uci)

res = bind_rows(did.res, gdid.res, ign.res1, ign.res2, cdid.res, callaway.res) %>%
  select(-any_of("weights"))

cat("\n=== RESULTS (true ATT = 0) ===\n")
print(res %>% select(estimator, estimate, lci, uci) %>%
        mutate(covers_zero = lci < 0 & uci > 0))
cat("\n=== DONE ===\n")
