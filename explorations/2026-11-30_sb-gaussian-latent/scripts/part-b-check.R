one_rep <- function(seed, n = 4e6, phi = 0.5) {
  set.seed(seed)
  alpha <- rnorm(n)
  s <- sqrt(1 - phi^2)
  um2 <- rnorm(n); um1 <- phi * um2 + s * rnorm(n); u0 <- phi * um1 + s * rnorm(n); u1 <- phi * u0 + s * rnorm(n)
  Ym1 <- alpha + um1; Y0 <- alpha + u0; Y1 <- alpha + u1
  A <- as.integer(runif(n) < 0.25 + 0.125 * (alpha > 0) + 0.125 * (Ym1 > 0))
  c(pA = mean(A), pt_gap = mean(Y1[A == 1] - Y0[A == 1]) - mean(Y1[A == 0] - Y0[A == 0]))
}
reps <- t(sapply(1:20, one_rep))
print(round(rbind(est = colMeans(reps), se = apply(reps, 2, sd) / sqrt(20),
                  target = c(3 / 8, 4 * (0.25 - 0.5) / (15 * sqrt(pi)))), 5))
