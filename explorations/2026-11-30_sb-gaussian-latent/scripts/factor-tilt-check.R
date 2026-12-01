one_rep <- function(seed, f, n = 2e6, phi = 0.5) {
  set.seed(seed)
  A <- rbinom(n, 1, 0.3)
  alpha <- rnorm(n, 0.2 * A); gam <- rnorm(n, 0.8 * A)
  s <- sqrt(1 - phi^2)
  um2 <- rnorm(n); um1 <- phi * um2 + s * rnorm(n); u0 <- phi * um1 + s * rnorm(n); u1 <- phi * u0 + s * rnorm(n)
  Y <- function(u, ft) alpha + gam * ft + u
  Ym2 <- Y(um2, f[1]); Ym1 <- Y(um1, f[2]); Y0 <- Y(u0, f[3]); Y1 <- Y(u1, f[4])
  c0 <- A == 0
  gap <- function(y, X) {
    b <- coef(lm.fit(cbind(1, X[c0, ]), y[c0]))
    mean(y[!c0] - cbind(1, X[!c0, ]) %*% b)
  }
  t1 <- gap(Y1, cbind(Ym1, Y0)); t0 <- gap(Y0, cbind(Ym2, Ym1))
  c(theta1 = t1, theta0 = t0, gap = t1 - t0,
    pt = mean(Y1[!c0] - Y0[!c0]) - mean(Y1[c0] - Y0[c0]))
}
for (nm in c("exact", "neg_c", "neg_M")) {
  f <- switch(nm, exact = c(0, 1, 0, -0.5), neg_c = c(0, 1, 0, -0.2), neg_M = c(0.5, 1, 0, -0.5))
  reps <- t(sapply(1:20, one_rep, f = f))
  cat(nm, "\n"); print(round(rbind(est = colMeans(reps), se = apply(reps, 2, sd) / sqrt(20)), 4))
}
