# Simulation 1: CSA (Callaway-Sant'Anna) DGP with covariate-based confounding
# Original: archive/extracted/rir-generalized-did/csasims.R
# Updated paths to use local gdid package
#
# Key features:
# - 4 covariates X1-X4, with X1 OMITTED from observed data
# - Nonlinear transforms via kstransform
# - Confounding through treatment-covariate interaction (V = f(A, W))
# - True ATT = 0

library(tidyverse)
source("gdid/R/gdid.R")
source("scripts/att.R")
source("gdid/R/sim_callaway_integration.R")

expit <- function(x) exp(x) / (1 + exp(x))
standardize <- function(x) (x - mean(x)) / sd(x)
N = 1e5

kstransform <- function(X) {
  Z1 = standardize(exp(0.5*X[,1]))
  Z2 = standardize(10 + X[,2] / (1 + exp(X[,1])))
  Z3 = standardize((0.6 + X[,1]*X[,3] / 25)^3)
  Z4 = standardize((20 + X[,2] + X[,4])^2)
  cbind(Z1, Z2, Z3, Z4)
}

freg <- function(W) {
  210 + 27.4 * W[,1] + 13.7 * (W[,2] + W[,3] + W[,4])
}

fps <- function(W) {
  0.75 * (-W[,1] + 0.5 * W[,2] - 0.25 * W[,3] - 0.1 * W[,4])
}

GenerateTreatment <- function(W) {
  U = runif(nrow(W))
  prop.score = expit(fps(W))
  as.numeric(prop.score > U)
}

GenerateConfounder <- function(D, W) {
  rnorm(length(D), D * freg(W), 1)
}

GenerateOutcomes <- function(W, V) {
  tibble(
    Y0.0 = 0.25 * freg(W) + V + rnorm(N, 0, 1),
    Y0.1 = 1 * freg(W) + V + rnorm(N, 0, 1),
    Y0.2 = 1.75 * freg(W) + V + rnorm(N, 0, 1),
    Y0.3 = 3 * freg(W) + V + rnorm(N, 0, 1),
    Y0.4 = 3.5 * freg(W) + V + rnorm(N, 0, 1)
  )
}

GenerateData = function(outcomes, W, A) {
  cov.mat = tibble(
    X1 = W[,1],
    X2 = W[,2],
    X3 = W[,3],
    X4 = W[,4],
    A = A,
    id = 1:length(A)
  )
  cbind(outcomes, cov.mat) %>%
    gather(time, Y, Y0.0, Y0.1, Y0.2, Y0.3, Y0.4) %>%
    mutate_at("time", ~as.numeric(str_extract(., "[0-4]$")))
}

# Generate linear data
X = MASS::mvrnorm(N, c(0, 0, 0, 0), diag(rep(1, 4)))
A = GenerateTreatment(X)
U = GenerateConfounder(A, X)
Y = GenerateOutcomes(X, U)
dat.lin = GenerateData(Y, X, A)

# Generate non-linear data
Z = kstransform(X)
A = GenerateTreatment(Z)
U = GenerateConfounder(A, Z)
Y = GenerateOutcomes(Z, U)
dat.nl = GenerateData(Y, Z, A)

ModProc <- function(mod) {
  covmat = vcov(mod, type = "HC1")
  varest = covmat[2,2]
  tibble(
    estimate = coef(mod)[2],
    variance_estimate = varest,
    lci = estimate - 1.96 * sqrt(varest),
    uci = estimate + 1.96 * sqrt(varest)
  )
}

all_data = tibble(
  model = c("Linear", "Nonlinear"),
  Specification = c("cDiD", "cDiD"),
  data = list(dat.lin, dat.nl)
) %>%
  unnest(cols = c(data))

# NOTE: time_invariant_vars uses X1:X3 -- X1 is OMITTED (key to this simulation)
test = all_data %>%
  mutate(post = ifelse(time >= 3, 1, 0)) %>%
  nest(-model, -Specification) %>%
  mutate(proc_data1 = map(data, ~GDiD.DataProcess(.x, id_var = "id",
                                                  outcome_var = "Y",
                                                  treatment_var = "A",
                                                  time_varying_vars = "Y",
                                                  time_invariant_vars = sprintf("X%s", 1:3),
                                                  periods_post = 1,
                                                  number_bias_estimates = 1,
                                                  number_lags = 1))) %>%
  mutate(proc_data2 = map(data, ~GDiD.DataProcess(.x, id_var = "id",
                                                  outcome_var = "Y",
                                                  treatment_var = "A",
                                                  time_varying_vars = "Y",
                                                  time_invariant_vars = sprintf("X%s", 1:3),
                                                  periods_post = 1,
                                                  number_bias_estimates = 1,
                                                  number_lags = 2))) %>%
  mutate(data = map(data, ~mutate(.x, post = ifelse(time >= 3, 1, 0)) %>%
                      filter(time >= 1 & time <= 3) %>%
                      group_by(id) %>%
                      mutate(dY = Y - lag(Y),
                             d2Y = dY - lag(dY)) %>%
                      ungroup()),
         cdid_data = map(data, ~group_by(.x, id) %>%
                           mutate(lY = lag(Y, 2)) %>%
                           filter(time == 3)))


CSASimulations <- function(dat,
                           proc_dat1,
                           proc_dat2,
                           cdid_dat,
                           sample_size,
                           sl.libs = "SL.glm") {

  ROWS = sample(1:nrow(proc_dat1[[1]]), sample_size, replace = FALSE)

  ign.res1 = proc_dat1 %>%
    map(~.x[ROWS, ]) %>%
    GenerateEIFs(sl_lib = sl.libs, outer_folds = 2, sl_folds = 2) %>%
    OutputEstimates(variance_estimate = "SP",
                    cluster_id = "id",
                    bias_weights = 1) %>%
    mutate(estimator = paste0(estimator, "-lag1"))

  ign.res2 = proc_dat2 %>%
    map(~.x[ROWS, ]) %>%
    GenerateEIFs(sl_lib = sl.libs, outer_folds = 2, sl_folds = 2) %>%
    OutputEstimates(variance_estimate = "SP",
                    cluster_id = "id",
                    bias_weights = 1) %>%
    mutate(estimator = paste0(estimator, "-lag2"))

  did.samp = dat %>%
    filter(time == 3 & id %in% ROWS)

  cdid.samp = cdid_dat %>%
    filter(id %in% ROWS)

  cdid.res = att(cdid.samp$dY, cdid.samp$A, select(cdid.samp, matches("X[1-3]")), sl.lib = sl.libs) %>%
    .$res %>%
    select(estimate = est, variance_estimate = se, lci = ci.ll, uci = ci.ul) %>%
    mutate(variance_estimate = variance_estimate^2) %>%
    slice(3) %>%
    mutate(estimator = "cDiD.x")

  did.mod  = lm(dY ~ A, did.samp)
  gdid.mod = lm(d2Y ~ A, did.samp)

  did.res  = ModProc(did.mod) %>%
    mutate(estimator = "DiD")
  gdid.res = ModProc(gdid.mod) %>%
    mutate(estimator = "gDiD")

  # Callaway estimators (new)
  callaway_data <- dat %>%
    filter(id %in% ROWS) %>%
    select(id, time, Y, A)
  callaway.res <- tryCatch(
    CallawaySimulation1(callaway_data, pre_periods = c(1, 2, 3), post_period = 4,
                        ref_period = 3, n_groups = 10,
                        thresholds = c(0.5), bootstrap = FALSE) %>%
      select(estimator, estimate, variance_estimate, lci, uci),
    error = function(e) tibble(estimator = character(), estimate = numeric(),
                               variance_estimate = numeric(), lci = numeric(), uci = numeric())
  )

  res = bind_rows(
    did.res, gdid.res, ign.res1, ign.res2, cdid.res, callaway.res
  ) %>%
    select(-any_of("weights"))

  return(res)
}

IterateSimulationsCSA <- function(data_list, number_simulations, sample_size, sl.libs) {
  res = list()
  for (i in 1:number_simulations) {
    res[[i]] = data_list %>%
      mutate(mod.res = pmap(list(data, proc_data1, proc_data2, cdid_data),
                            ~CSASimulations(..1, ..2, ..3, ..4,
                                            sample_size = sample_size,
                                            sl.libs = sl.libs))) %>%
      select(-data, -proc_data1, -proc_data2, -cdid_data)
    print(i)
  }
  return(res)
}

# Run one replication as a test
# final = IterateSimulationsCSA(data_list = test,
#                               number_simulations = 1,
#                               sample_size = 1000,
#                               sl.libs = c("SL.glm", "SL.ranger", "SL.gam"))
