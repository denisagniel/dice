set.seed(20261201)
one_rep <- function(n = 2000, tau = 2) {
  A <- rbinom(n, 1, 0.4)
  x <- rnorm(n, 0.5 * A)
  y <- x + tau * A + rnorm(n)
  p <- mean(A)
  pi_x <- plogis(log(0.4 / 0.6) + 0.5 * x - 0.125)
  mu0 <- x
  stuff <- A * y - ((1 - A) * pi_x * y + (A - pi_x) * mu0) / (1 - pi_x)
  est <- mean(stuff) / p
  se_paper <- sqrt(mean((stuff / p - est)^2) / n)
  se_eif <- sqrt(mean(((stuff - A * est) / p)^2) / n)
  c(est = est, cover_paper = abs(est - tau) < 1.96 * se_paper, cover_eif = abs(est - tau) < 1.96 * se_eif,
    se_paper = se_paper, se_eif = se_eif)
}
reps <- t(replicate(2000, one_rep()))
print(round(c(colMeans(reps), mc_sd = sd(reps[, "est"])), 4))
