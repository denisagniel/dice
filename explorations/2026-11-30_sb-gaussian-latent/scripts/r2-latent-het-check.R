grid <- seq(-8, 8, by = 0.005)
prior <- dnorm(grid) * (1 - pnorm(grid))
post_mean_control <- function(ybar, m) {
  ll <- outer(ybar, grid, function(y, a) -m * (y - a)^2 / 2)
  w <- exp(ll - apply(ll, 1, max)) * rep(prior, each = length(ybar))
  rowSums(w * rep(grid, each = length(ybar))) / rowSums(w)
}
set.seed(3)
n_t <- 5e4
alpha <- rnorm(4 * n_t)
alpha <- alpha[rnorm(4 * n_t) <= alpha][1:n_t]
theta_window <- function(m) {
  ybar <- alpha + rnorm(n_t, sd = 1 / sqrt(m))
  mean(alpha) - mean(post_mean_control(ybar, m))
}
T0 <- 3
fixed <- c(theta1 = theta_window(T0), theta0 = theta_window(T0))
growing <- c(theta1 = theta_window(T0 + 1), theta0 = theta_window(T0))
print(round(rbind(fixed = c(fixed, gap = unname(fixed[1] - fixed[2])),
                  growing = c(growing, gap = unname(growing[1] - growing[2]))), 4))
