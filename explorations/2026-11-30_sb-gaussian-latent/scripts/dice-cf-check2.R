one_rep <- function(seed, n = 2e6, rho = 0.8) {
  set.seed(seed)
  A <- rbinom(n, 1, 0.4)
  mu <- rnorm(n, A, 1)
  s <- sqrt(1 - rho^2)
  Um2 <- rnorm(n); Um1 <- rho * Um2 + s * rnorm(n); U0 <- rho * Um1 + s * rnorm(n); U1 <- rho * U0 + s * rnorm(n)
  Ym2 <- mu + Um2; Ym1 <- mu + Um1; Y0 <- mu + U0; Y1 <- mu + U1
  c0 <- A == 0
  gap <- function(y, x) {
    b <- coef(lm.fit(cbind(1, x[c0]), y[c0]))
    mean(y[!c0] - cbind(1, x[!c0]) %*% b)
  }
  c(DICE = gap(Y1, Y0) - gap(Y0, Ym1),
    DIDM_sym = gap(Y1 - Ym1, Y0),
    DIDM_asym = gap(Y1 - Ym2, Y0),
    ignorability = gap(Y1, Y0))
}
reps <- t(sapply(1:20, one_rep))
print(round(rbind(est = colMeans(reps), se = apply(reps, 2, sd) / sqrt(20)), 4))
