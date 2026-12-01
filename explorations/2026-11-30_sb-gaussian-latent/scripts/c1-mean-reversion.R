library(statmod)
library(splines)
pt_c1 <- function(gam, su2, sa2, rho, eps) -(1 - 2 * eps) * 2 * sqrt(2 / pi) * gam * su2 * rho * (1 - rho) / sqrt(1 + gam^2 * (sa2 + su2))
pt_bd <- function(gam, su2, sa2, rho, eps) -(1 - 2 * eps) * 2 * sqrt(2 / pi) * gam * su2 * (1 - rho) / sqrt(1 + gam^2 * (sa2 + su2))
theta0_bd <- function(gam, su2, sa2, rho, eps) {
  S <- sa2 + su2 * rho^abs(outer(0:2, 0:2, "-"))
  b <- solve(S[1:2, 1:2], S[1:2, 3])
  vm <- drop(t(b) %*% S[1:2, 1:2] %*% b)
  qm <- gauss.quad.prob(80, "normal", sigma = sqrt(vm))
  qr <- gauss.quad.prob(80, "normal", sigma = sqrt(S[3, 3] - vm))
  P <- eps + (1 - 2 * eps) * pnorm(gam * outer(qm$nodes, qr$nodes, "+"))
  W <- outer(qm$weights, qr$weights)
  psi <- drop((W * (1 - P)) %*% qr$nodes) / rowSums(W * (1 - P))
  (sum((W * P) %*% qr$nodes) - sum(rowSums(W * P) * psi)) / sum(W * P)
}
sim <- function(seed, lag, n = 2e6, gam = 1, su2 = 1, sa2 = 1, rho = 0.5, eps = 0.05) {
  set.seed(seed)
  alpha <- rnorm(n, 0, sqrt(sa2))
  sd_e <- sqrt(su2 * (1 - rho^2))
  um2 <- rnorm(n, 0, sqrt(su2))
  um1 <- rho * um2 + rnorm(n, 0, sd_e)
  u0 <- rho * um1 + rnorm(n, 0, sd_e)
  u1 <- rho * u0 + rnorm(n, 0, sd_e)
  Ym2 <- alpha + um2
  Ym1 <- alpha + um1
  Y0 <- alpha + u0
  Y1 <- alpha + u1
  A <- runif(n) < eps + (1 - 2 * eps) * pnorm(gam * if (lag == 1) Ym1 else Y0)
  th1 <- mean(Y1[A] - cbind(1, Ym1[A], Y0[A]) %*% lm.fit(cbind(1, Ym1[!A], Y0[!A]), Y1[!A])$coefficients)
  S <- sa2 + su2 * rho^abs(outer(0:2, 0:2, "-"))
  m <- drop(cbind(Ym2, Ym1) %*% solve(S[1:2, 1:2], S[1:2, 3]))
  B <- cbind(1, ns(m, df = 12))
  th0 <- mean((Y0 - m)[A] - B[A, ] %*% lm.fit(B[!A, ], (Y0 - m)[!A])$coefficients)
  c(theta1 = th1, theta0 = th0, sb_gap = th1 - th0, pt_gap = mean(Y1[A] - Y0[A]) - mean(Y1[!A] - Y0[!A]), pA = mean(A))
}
summ <- function(r) rbind(mc = colMeans(r), se = apply(r, 2, sd) / sqrt(nrow(r)))
c1 <- summ(t(sapply(1:20, sim, lag = 1)))
bd <- summ(t(sapply(1:20, sim, lag = 0)))
cat("C1 (selection on Y_-1): formula PT =", round(pt_c1(1, 1, 1, 0.5, 0.05), 5), "\n")
print(round(c1, 5))
cat("Boundary (selection on Y_0): quadrature theta0 =", round(theta0_bd(1, 1, 1, 0.5, 0.05), 5), " formula PT =", round(pt_bd(1, 1, 1, 0.5, 0.05), 5), "\n")
print(round(bd, 5))
grid <- t(sapply(c(0, 0.25, 0.5, 0.75, 0.95), function(r) {
  x <- sim(7, lag = 1, n = 4e6, gam = 1.5, su2 = 2, sa2 = 0.5, rho = r, eps = 0.1)
  c(rho = r, x[c("theta1", "theta0", "pt_gap")], formula = pt_c1(1.5, 2, 0.5, r, 0.1))
}))
print(round(grid, 4))
