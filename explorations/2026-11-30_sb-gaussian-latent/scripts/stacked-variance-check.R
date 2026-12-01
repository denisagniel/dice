suppressMessages({library(dplyr); library(purrr); library(tibble); library(tidyr)})
source("dice/R/gdid.R")
set.seed(20261201)
one_rep <- function(n0 = 600, n1 = 200, n2 = 300, tau = c(2, 1), w = c(0.4, 0.6), cl = 1) {
  ctrl_noise <- rnorm(n0)
  make <- function(nc, k) {
    A <- c(rep(0, n0), rep(1, nc))
    p <- mean(A)
    y <- c(-ctrl_noise, tau[k] + rnorm(nc, sd = 1.5))
    id <- c(seq_len(n0), 10000 * k + seq_len(nc))
    tibble(id = id, cluster_id = ceiling(id / cl), A = A, eif_final = A * y / p + (1 - A) * y / p)
  }
  d1 <- make(n1, 1); d2 <- make(n2, 2)
  est <- w[1] * mean(d1$eif_final) + w[2] * mean(d2$eif_final)
  c(est = est, varest = CohortAverageVariance(list(d1, d2), w))
}
for (cl in c(1, 5)) {
  r <- t(replicate(2000, one_rep(cl = cl)))
  cat("cluster size", cl, ": empirical var", signif(var(r[, "est"]), 4),
      " mean varest", signif(mean(r[, "varest"]), 4), "\n")
}
