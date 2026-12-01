one_rep <- function(seed, n = 2e6, rho = 0.5) {
  set.seed(seed)
  A <- rbinom(n, 1, 0.4)
  alpha <- rnorm(n, A, 1)
  s <- sqrt(1 - rho^2)
  um2 <- rnorm(n, -0.5 * A, 1)
  um1 <- rho * um2 + s * rnorm(n)
  u0 <- rho * um1 + s * rnorm(n)
  u1 <- rho * u0 + s * rnorm(n)
  Ym2 <- alpha + um2; Ym1 <- alpha + um1; Y0 <- alpha + u0; Y1 <- alpha + u1
  c0 <- A == 0
  gap <- function(y, X) {
    b <- coef(lm.fit(cbind(1, X[c0, ]), y[c0]))
    mean(y[!c0] - cbind(1, X[!c0, ]) %*% b)
  }
  t1 <- gap(Y1, cbind(Ym1, Y0)); t0 <- gap(Y0, cbind(Ym2, Ym1))
  c(theta1 = t1, theta0 = t0, gap = t1 - t0)
}
reps <- t(sapply(1:20, one_rep))
print(round(rbind(est = colMeans(reps), se = apply(reps, 2, sd) / sqrt(20)), 4))
