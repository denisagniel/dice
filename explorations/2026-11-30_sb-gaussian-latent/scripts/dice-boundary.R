one_rep <- function(seed, n = 2e6, rho = 0.5) {
  set.seed(seed)
  A <- rbinom(n, 1, 0.4)
  alpha <- rnorm(n, A, 1)
  u0 <- rnorm(n, -0.5 * A, 1)
  s <- sqrt(1 - rho^2)
  um1 <- rho * u0 + s * rnorm(n)
  um2 <- rho * um1 + s * rnorm(n)
  u1 <- rho * u0 + s * rnorm(n)
  Ym2 <- alpha + um2; Ym1 <- alpha + um1; Y0 <- alpha + u0; Y1 <- alpha + u1
  c0 <- A == 0
  b1 <- coef(lm.fit(cbind(1, Ym1[c0], Y0[c0]), Y1[c0]))
  b0 <- coef(lm.fit(cbind(1, Ym2[c0], Ym1[c0]), Y0[c0]))
  t1 <- mean(Y1[!c0] - cbind(1, Ym1[!c0], Y0[!c0]) %*% b1)
  t0 <- mean(Y0[!c0] - cbind(1, Ym2[!c0], Ym1[!c0]) %*% b0)
  pt <- mean(Y1[!c0] - Y0[!c0]) - mean(Y1[c0] - Y0[c0])
  c(theta1 = t1, theta0 = t0, gap = t1 - t0, pt = pt)
}
reps <- t(sapply(1:20, one_rep))
est <- colMeans(reps); se <- apply(reps, 2, sd) / sqrt(nrow(reps))
print(round(rbind(est, se, z = est / se), 4))
