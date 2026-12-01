library(statmod)
rho <- 0.5
s <- sqrt(1 - rho^2)
p_sel <- function(a, y) 0.1 + 0.8 * pnorm(0.3 + a - 0.7 * y)
k <- 0:40
logc <- sapply(k, function(kk) -sum(log(abs(1 - rho^(-seq_len(kk)))))) - sum(log(1 - rho^(1:200)))
lam <- rho^(-k)
fV <- function(v) {
  out <- numeric(length(v))
  pos <- v > 0
  out[pos] <- colSums((-1)^k * exp(logc + log(lam) - outer(lam, v[pos])))
  out
}
vgrid <- seq(0, 40, by = 1e-3)
fV_tab <- splinefun(vgrid, fV(vgrid))
check_V <- c(mass = sum(fV(vgrid)) * 1e-3, mean = sum(vgrid * fV(vgrid)) * 1e-3, target_mean = 1 / (1 - rho))
noise <- list(
  exp = list(
    fu = function(x) { v <- x / s + 1 / (1 - rho); ifelse(v > 0 & v < 40, pmax(fV_tab(pmin(pmax(v, 0), 40)), 0), 0) / s },
    g = function(e) ifelse(e / s > -1, exp(-(e / s + 1)) / s, 0),
    hi = function(y1, y2) pmin(y1 + s / (1 - rho), (y2 - rho * y1 + s) / (1 - rho)),
    u = { q <- gauss.quad(150, "legendre"); list(x = s * (15 * (q$nodes + 1) - 1 / (1 - rho)), w = 15 * q$weights * fV(15 * (q$nodes + 1))) },
    e = { q <- gauss.quad.prob(30, "gamma", alpha = 1, beta = 1); list(x = s * (q$nodes - 1), w = q$weights) }),
  gauss = list(
    fu = function(x) dnorm(x),
    g = function(e) dnorm(e, 0, s),
    hi = function(y1, y2) rep(9, length(y1)),
    u = { q <- gauss.quad.prob(40, "normal"); list(x = q$nodes, w = q$weights) },
    e = { q <- gauss.quad.prob(40, "normal", sigma = s); list(x = q$nodes, w = q$weights) }))
gl <- gauss.quad(48, "legendre")
cuts <- c(1.5, 0.3, 0.05, 0)
post_mean0 <- function(y1, y2, ysel, nz) {
  hi <- nz$hi(y1, y2)
  ends <- c(Inf, cuts)
  num <- 0
  den <- 0
  for (j in seq_along(cuts)) {
    a_lo <- pmax(hi - ends[j], -9)
    a_hi <- pmax(hi - ends[j + 1], -9)
    half <- (a_hi - a_lo) / 2
    a <- outer(half, gl$nodes) + (a_hi + a_lo) / 2
    kern <- dnorm(a) * (1 - p_sel(a, ysel)) * nz$fu(y1 - a) * nz$g((y2 - a) - rho * (y1 - a))
    wk <- sweep(kern, 2, gl$weights, "*") * half
    num <- num + rowSums(wk * a)
    den <- den + rowSums(wk)
  }
  ifelse(den > 0, num / den, hi)
}
theta_exact <- function(nz) {
  ga <- gauss.quad.prob(30, "normal")
  grid <- expand.grid(ia = seq_along(ga$nodes), iu = seq_along(nz$u$x), ie = seq_along(nz$e$x))
  al <- ga$nodes[grid$ia]
  uf <- nz$u$x[grid$iu]
  w <- ga$weights[grid$ia] * nz$u$w[grid$iu] * nz$e$w[grid$ie]
  y1 <- al + uf
  y2 <- al + rho * uf + nz$e$x[grid$ie]
  idx <- split(seq_along(y1), ceiling(seq_along(y1) / 2e4))
  th <- numeric(2)
  for (sel in 1:2) {
    ysel <- if (sel == 1) y1 else y2
    wa <- w * p_sel(al, ysel)
    mu0 <- unlist(lapply(idx, function(i) post_mean0(y1[i], y2[i], ysel[i], nz)))
    th[sel] <- (1 - rho) * (sum(wa * al) - sum(wa * mu0)) / sum(wa)
    if (sel == 1) {
      pA <- sum(wa)
      pt <- (rho - 1) * rho * (sum(wa * uf) / pA - sum((w - wa) * uf) / (sum(w) - pA))
    }
  }
  c(theta1 = th[1], theta0 = th[2], gap = th[1] - th[2], gap_rel = (th[1] - th[2]) / th[2], pt_gap = pt, pA = pA, mass = sum(w))
}
print(round(check_V, 6))
print(round(rbind(exponential = theta_exact(noise$exp), gaussian_control = theta_exact(noise$gauss)), 6))
