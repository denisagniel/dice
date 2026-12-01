one_rep <- function(seed, n = 2e6, rho = 0.5, nu1 = c(-0.5, 0), nu2 = c(-0.5, 0.4)) {
  set.seed(seed)
  A <- rbinom(n, 1, 0.4)
  alpha <- rnorm(n, A, 1)
  s <- sqrt(1 - rho^2)
  nu <- if (length(nu1) == 1) nu1 else nu1
  shift <- function(v) v[1] * A
  um1 <- rnorm(n, nu2[1] * A, 1)
  um2 <- rho * um1 + s * rnorm(n) + (nu2[2] - rho * nu2[1]) * A
  u <- list(); u[["-1"]] <- um1; u[["-2"]] <- um2
  for (t in -3:-5) u[[as.character(t)]] <- rho * u[[as.character(t + 1)]] + s * rnorm(n)
  for (t in 0:1) u[[as.character(t)]] <- rho * u[[as.character(t - 1)]] + s * rnorm(n)
  Y <- lapply(u, function(x) alpha + x)
  c0 <- A == 0
  gap <- function(y, X) {
    b <- coef(lm.fit(cbind(1, X[c0, , drop = FALSE]), y[c0]))
    mean(y[!c0] - cbind(1, X[!c0, , drop = FALSE]) %*% b)
  }
  W0 <- cbind(Y[["-2"]], Y[["-1"]], Y[["0"]]); Wm1 <- cbind(Y[["-3"]], Y[["-2"]], Y[["-1"]])
  did <- function(post, pre) mean(post[!c0] - pre[!c0]) - mean(post[c0] - pre[c0])
  c(DICE_T3 = gap(Y[["1"]], W0) - gap(Y[["0"]], Wm1),
    symDiD_c_m1 = did(Y[["1"]], Y[["-3"]]),
    symDiD_c_m2 = did(Y[["1"]], Y[["-5"]]),
    DiD_adjacent = did(Y[["1"]], Y[["0"]]),
    ignorability = gap(Y[["1"]], W0))
}
reps <- t(sapply(21:60, one_rep))
print(round(rbind(est = colMeans(reps), se = apply(reps, 2, sd) / sqrt(40)), 4))
