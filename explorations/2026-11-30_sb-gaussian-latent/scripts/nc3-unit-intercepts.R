phi <- 0.6
dc <- 0.5
dm <- -1
moments <- function(a, sc2) {
  B <- matrix(0, 4, 6)
  B[1, 1] <- 1
  mu <- c(dm * a, 0, 0, 0)
  for (t in 2:4) {
    B[t, ] <- phi * B[t - 1, ]
    B[t, 2] <- B[t, 2] + 1
    B[t, t + 1] <- 1
    mu[t] <- dc * a + phi * mu[t - 1]
  }
  list(mu = mu, S = B %*% diag(c(1, sc2, 1, 1, 1, 1)) %*% t(B))
}
theta <- function(sc2, s) {
  M1 <- moments(1, sc2)
  M0 <- moments(0, sc2)
  w <- if (s == 1) 2:3 else 1:2
  y <- w[2] + 1
  b <- solve(M0$S[w, w], M0$S[w, y])
  (M1$mu[y] - M0$mu[y]) - sum(b * (M1$mu[w] - M0$mu[w]))
}
exact <- t(sapply(c(M = 0, NC3 = 0.25), function(sc2) {
  M1 <- moments(1, sc2)
  M0 <- moments(0, sc2)
  c(theta1 = theta(sc2, 1), theta0 = theta(sc2, 0), gap = theta(sc2, 1) - theta(sc2, 0),
    pt_gap = (M1$mu[4] - M1$mu[3]) - (M0$mu[4] - M0$mu[3]))
}))
print(round(exact, 4))
