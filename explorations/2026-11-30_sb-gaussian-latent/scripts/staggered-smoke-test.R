suppressMessages({library(tidyverse); library(SuperLearner); library(assertthat)})
source("dice/R/gdid.R")
set.seed(20261201)
n <- 1500
units <- tibble(id = 1:n, alpha = rnorm(n), g = sample(c(4, 5, Inf), n, replace = TRUE, prob = c(0.25, 0.25, 0.5)))
dat <- units %>% crossing(time = 1:7) %>%
  mutate(A = as.numeric(is.finite(g)), post = as.numeric(time >= ifelse(is.finite(g), g, 4)),
         Y = alpha + rnorm(n()) + 2 * A * post) %>% select(id, time, A, post, Y, alpha)
res <- StaggeredAdoptionEffects(dat, id_var = "id", outcome_var = "Y", treatment_var = "A",
                                time_varying_vars = "Y", time_invariant_vars = NULL, number_lags = 1,
                                sl_lib = "SL.glm", number_bias_estimates = 1, outer_folds = 2)
print(res %>% filter(periods_post == "average") %>% select(estimator, cohort, estimate, varest, lci, uci), n = 20)
