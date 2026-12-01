suppressMessages({library(dplyr); library(purrr); library(tibble)}); source("R/gdid.R")
set.seed(20261201)
n <- 5000
A <- rbinom(n, 1, 0.4)
d1 <- data.frame(id = 1:n, cluster_id = 1:n, A = A, eif.att = (A * (2 + rnorm(n)) + rnorm(n)) / 0.4)
d0 <- data.frame(id = 1:n, cluster_id = 1:n, A = A, eif.att = (A * (0.5 + rnorm(n)) + rnorm(n)) / 0.4)
p <- mean(A)
single <- EIFVarianceEstimate(d1)[[1]]
tau1 <- mean(d1$eif.att)
cat("single:", single, " formula:", mean((d1$eif.att - A * tau1 / p)^2) / n, "\n")
diff <- EIFVarianceEstimate(list(d1, d0), bias_weights = 1, bias_estimate = FALSE)[[1]]
e <- d1$eif.att - d0$eif.att; tau <- mean(e)
cat("dice:  ", diff, " formula:", mean((e - A * tau / p)^2) / n, "\n")
