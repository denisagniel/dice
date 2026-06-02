# Simulation 2: Flexible DGP with latent confounding
# Original: archive/extracted/rir-generalized-did/simulations.R
# Updated paths to use local gdid package

library(tidyverse)
source("gdid/R/gdid.R")
source("gdid/R/sim_callaway_integration.R")

expit = function(x) exp(x) / (1 + exp(x))

GenerateData <- function(population_size,
                         theta_coefs,
                         pre_y_coefs,
                         fun1, fun2) {
  data1 = tibble(
    id = 1:population_size,
    theta = rnorm(population_size, 0, 1),
    pi = expit(theta),
    A  = rbinom(population_size, 1, pi),
    Y0 = rnorm(population_size, 0, 1),
    Y0.t0 = pre_y_coefs[1]*Y0    + theta_coefs[1]*theta + 0 + rnorm(population_size, 0, 1),
    Y0.t1 = pre_y_coefs[2]*Y0.t0 + theta_coefs[2]*theta + 1 + rnorm(population_size, 0, 1),
    Y0.t2 = pre_y_coefs[3]*Y0.t1 + theta_coefs[3]*theta + 2 + rnorm(population_size, 0, 1),
    Y0.t3 = pre_y_coefs[4]*Y0.t2 + theta_coefs[4]*theta + 3 + rnorm(population_size, 0, 1),
    Y0.t4 = pre_y_coefs[5]*Y0.t3 + theta_coefs[5]*theta + 4 + rnorm(population_size, 0, 1)
  ) %>%
    gather(time, Y, Y0.t0:Y0.t4) %>%
    mutate(time = as.numeric(str_extract(time, "[0-9]$")),
           model = "Linear")

  data2 = tibble(
    id = 1:population_size,
    theta = rnorm(population_size, 0, 1),
    pi = expit(fun2(theta)),
    A  = rbinom(population_size, 1, pi),
    Y0 = rnorm(population_size, 0, 1),
    Y0.t0 = pre_y_coefs[1]*fun1(Y0)    + theta_coefs[1]*fun2(theta) + 0 + rnorm(population_size, 0, 1),
    Y0.t1 = pre_y_coefs[2]*fun1(Y0.t0) + theta_coefs[2]*fun2(theta) + 1 + rnorm(population_size, 0, 1),
    Y0.t2 = pre_y_coefs[3]*fun1(Y0.t1) + theta_coefs[3]*fun2(theta) + 2 + rnorm(population_size, 0, 1),
    Y0.t3 = pre_y_coefs[4]*fun1(Y0.t2) + theta_coefs[4]*fun2(theta) + 3 + rnorm(population_size, 0, 1),
    Y0.t4 = pre_y_coefs[5]*fun1(Y0.t3) + theta_coefs[5]*fun2(theta) + 4 + rnorm(population_size, 0, 1)
  ) %>%
    gather(time, Y, Y0.t0:Y0.t4) %>%
    mutate(time = as.numeric(str_extract(time, "[0-9]$")),
           model = "No theta-Y interactions")

  data3 = tibble(
    id = 1:population_size,
    theta = rnorm(population_size, 0, 1),
    pi = expit(fun2(theta)),
    A  = rbinom(population_size, 1, pi),
    Y0 = rnorm(population_size, 0, 1),
    Y0.t0 = pre_y_coefs[1]*fun1(Y0) + theta_coefs[1]*fun2(theta) + 0.5 * pre_y_coefs[1] * theta * Y0 + rnorm(population_size, 0, 1),
    Y0.t1 = pre_y_coefs[2]*fun1(Y0.t0) + theta_coefs[2]*fun2(theta) + 0.5 * pre_y_coefs[2] * theta * Y0.t0 + 1 + rnorm(population_size, 0, 1),
    Y0.t2 = pre_y_coefs[3]*fun1(Y0.t1) + theta_coefs[3]*fun2(theta) + 0.5 * pre_y_coefs[3] * theta * Y0.t1 + 2 + rnorm(population_size, 0, 1),
    Y0.t3 = pre_y_coefs[4]*fun1(Y0.t2) + theta_coefs[4]*fun2(theta) + 0.5 * pre_y_coefs[4] * theta * Y0.t2 + 3 + rnorm(population_size, 0, 1),
    Y0.t4 = pre_y_coefs[5]*fun1(Y0.t3) + theta_coefs[5]*fun2(theta) + 0.5 * pre_y_coefs[5] * theta * Y0.t3 + 4 + rnorm(population_size, 0, 1)
  ) %>%
    gather(time, Y, Y0.t0:Y0.t4) %>%
    mutate(time = as.numeric(str_extract(time, "[0-9]$")),
           model = "Nonlinear")

  bind_rows(data1, data2, data3)
}

nlfun1 = function(x)  {
  sign(x) * exp(abs(sin(x))) * (abs(x) > 1) + (0.9 * x + x^3) * (abs(x) <= 1)
}

nlfun2 = function(x)  {
  (x - x^2) * (abs(x) <= 1.5) + 2* sign(x) * log(abs(x)) * (abs(x) > 1.5)
}

# Generate superpopulations (10 scenarios x 3 models each)
# Pre-treatment outcomes NOT in Y(0) model
data_list0 = GenerateData(1e5, c(1, 1, 1, 1, 1), c(0, 0, 0, 0, 0), nlfun1, nlfun2)
data_list1 = GenerateData(1e5, c(0.5, 1, 1.5, 2, 2.5), c(0, 0, 0, 0, 0), nlfun1, nlfun2)
data_list2 = GenerateData(1e5, c(1, -0.5, 2, 1.5, -0.5), c(0, 0, 0, 0, 0), nlfun1, nlfun2)

# Pre-treatment outcomes in Y(0) model: Y effects constant
data_list3 = GenerateData(1e5, c(1, 1, 1, 1, 1), c(1, 1, 1, 1, 1), nlfun1, nlfun2)
data_list4 = GenerateData(1e5, c(0.5, 1, 1.5, 2, 2.5), c(1, 1, 1, 1, 1), nlfun1, nlfun2)
data_list5 = GenerateData(1e5, c(1, -0.5, 2, 1.5, -0.5), c(1, 1, 1, 1, 1), nlfun1, nlfun2)

# Pre-treatment outcomes in Y(0) model: theta effects constant
data_list6 = GenerateData(1e5, c(1, 1, 1, 1, 1), c(0.5, 0.75, 1, 1.25, 1.5), nlfun1, nlfun2)
data_list7 = GenerateData(1e5, c(1, 1, 1, 1, 1), c(1.25, -0.75, 0.5, -0.5, 1), nlfun1, nlfun2)

# Pre-treatment outcomes in Y(0) model: neither constant
data_list8 = GenerateData(1e5, c(0.5, 1, 1.5, 2, 2.5), c(0.5, 0.75, 1, 1.25, 1.5), nlfun1, nlfun2)
data_list9 = GenerateData(1e5, c(1, -0.5, 1, 1.5, -0.5), c(1.25, -0.75, 0.5, -0.5, 1), nlfun1, nlfun2)

ModProc <- function(mod) {
  covmat = vcov(mod, type = "HC1")
  varest = covmat[2,2]
  tibble(
    estimate = coef(mod)[2],
    varest = varest,
    lci = estimate - 1.96 * sqrt(varest),
    uci = estimate + 1.96 * sqrt(varest)
  )
}

all_data = map2(list(data_list0, data_list1, data_list2, data_list3,
                     data_list4, data_list5, data_list6, data_list7,
                     data_list8, data_list9),
     c("No Y effects: constant",
       "No Y effects: linear effect growth",
       "No Y effects: random effect changes",
       "Y effects constant: constant theta",
       "Y effects constant: linear effect growth",
       "Y effects constant: random changes",
       "Theta effects constant: linear growth",
       "Theta effects constant: random changes",
       "Changing effects: linear effect growth",
       "Changing effects: random changes"),
     ~mutate(.x, Specification = .y)) %>%
  invoke(rbind, .)

test = all_data %>%
  mutate(post = ifelse(time >= 3, 1, 0), cc = 1) %>%
  nest(-model, -Specification) %>%
  mutate(proc_data1 = map(data, ~GDiD.DataProcess(.x, id_var = "id",
                                                  outcome_var = "Y",
                                                  treatment_var = "A",
                                                  time_varying_vars = "Y",
                                                  time_invariant_vars = NULL,
                                                  periods_post = 1,
                                                  number_bias_estimates = 1,
                                                  number_lags = 1))) %>%
  mutate(proc_data2 = map(data, ~GDiD.DataProcess(.x, id_var = "id",
                                                  outcome_var = "Y",
                                                  treatment_var = "A",
                                                  time_varying_vars = "Y",
                                                  time_invariant_vars = NULL,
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
                           mutate(X = lag(Y, 2)) %>%
                           filter(time == 3)))


Simulations <- function(dat,
                        proc_dat1,
                        proc_dat2,
                        cdid_dat,
                        sample_size,
                        sl.libs = "SL.glm") {

  ROWS = sample(1:100000, sample_size, replace = FALSE)

  ign.res1 = proc_dat1 %>%
    map(~.x[ROWS, ]) %>%
    GenerateEIFs(sl_lib = sl.libs, outer_folds = 2, sl_folds = 2) %>%
    OutputEstimates(cluster_id = "id", bias_weights = 1) %>%
    .$res %>%
    mutate(estimator = paste0(estimator, "-lag1"))

  ign.res2 = proc_dat2 %>%
    map(~.x[ROWS, ]) %>%
    GenerateEIFs(sl_lib = sl.libs, outer_folds = 2, sl_folds = 2) %>%
    OutputEstimates(cluster_id = "id", bias_weights = 1) %>%
    .$res %>%
    mutate(estimator = paste0(estimator, "-lag2"))

  did.samp = dat %>%
    filter(time == 3 & id %in% ROWS)

  cdid.samp = cdid_dat %>%
    filter(id %in% ROWS)

  cdid.res = att(cdid.samp$Y, cdid.samp$A, select(cdid.samp, X), sl.lib = sl.libs) %>%
    .$res %>%
    select(estimate = est, varest = se, lci = ci.ll, uci = ci.ul) %>%
    mutate(varest = varest^2) %>%
    slice(3) %>%
    mutate(estimator = "cDiD")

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
    CallawaySimulation2(callaway_data, pre_periods = c(1, 2, 3), post_period = 4,
                        thresholds = c(0.5), bootstrap = FALSE) %>%
      transmute(estimator, estimate,
                varest = variance_estimate, lci, uci),
    error = function(e) tibble(estimator = character(), estimate = numeric(),
                               varest = numeric(), lci = numeric(), uci = numeric())
  )

  res = bind_rows(
    did.res, gdid.res, ign.res1, ign.res2, cdid.res, callaway.res
  ) %>%
    select(-any_of("weights"))

  return(res)
}

IterateSimulations <- function(data_list, number_simulations, sample_size, sl.libs) {
  res = list()
  for (i in 1:number_simulations) {
    res[[i]] = data_list %>%
      mutate(mod.res = pmap(list(data, proc_data1, proc_data2, cdid_data),
                            ~Simulations(..1, ..2, ..3, ..4,
                                         sample_size = sample_size,
                                         sl.libs = sl.libs))) %>%
      select(-data, -proc_data1, -proc_data2, -cdid_data)
    print(i)
  }
  return(res)
}

# Run one replication as a test
# t0 = test %>%
#   slice(1) %>%
#   mutate(mod.res = pmap(list(data, proc_data1, proc_data2, cdid_data),
#                         ~Simulations(..1, ..2, ..3, ..4,
#                                      sample_size = 1000,
#                                      sl.libs = c("SL.glm", "SL.ranger", "SL.gam"))))
#
# final = t0 %>%
#   select(model, Specification, mod.res) %>%
#   unnest(cols = c(mod.res)) %>%
#   mutate(captured = ifelse(lci < 0 & uci > 0, 1, 0)) %>%
#   filter(!grepl("Bias", estimator))
