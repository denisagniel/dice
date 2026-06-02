Sim <- function(N, Q) {
  #test.stats = rnorm(N, c(rep(1, N/2), rep(0, N/2)), 1)
  test.stats = rnorm(N, c(10, rep(0, (N - 1))), 1)
  pvals = 2 * (1 - pnorm(abs(test.stats)))
  qvals = p.adjust(pvals, "BH")
  num.rejections = sum(qvals < Q)
  #num.false.rejections = sum(qvals[(N/2 + 1):N] < Q)
  num.false.rejections = sum(qvals[2:N] < Q)
  num.false.rejections / max(num.rejections, 1)
}

mean(map_dbl(1:1000, ~Sim(100, 0.1)))

data = tibble(
  A = c(rep(2, N2), rep(1, N1), rep(0, N0)),
  Y1 = c(Y2[, 1], Y1[, 1], Y0[, 1]),
  Y2 = c(Y2[, 2], Y1[, 2], Y0[, 2]),
  Y3 = c(Y2[, 3], Y1[, 3], Y0[, 3])
)
what = c(Y2[, 2], Y1[, 2], Y0[, 2])
what = c(Y1[, 2], Y1[, 2], Y1[, 2])

Sim <- function(d, N1, N0, dropout = 0.25) {
  n0 = floor(N0 * dropout)
  n1 = n2 = floor(N1 * dropout)
  
  Y2 = MASS::mvrnorm(n2, mu = c(d, d, 0), Sigma = matrix(c(1, 0.25, 0.25, 0.25, 1, 0.25, 0.25, 0.25, 1), 3, 3))
  Y1 = MASS::mvrnorm(n1, mu = c(d, d, 0), Sigma = matrix(c(1, 0.25, 0.25, 0.25, 1, 0.25, 0.25, 0.25, 1), 3, 3))
  Y0 = MASS::mvrnorm(n0, mu = c(0, 0, 0), Sigma = matrix(c(1, 0.25, 0.25, 0.25, 1, 0.25, 0.25, 0.25, 1), 3, 3))
  
  Z1 = c(Y2[, 1], Y1[, 1], Y0[, 1])
  Z2 = c(Y2[, 2], Y1[, 2], Y0[, 2])
  Z3 = c(Y2[, 3], Y1[, 3], Y0[, 3])
  
  data = tibble(
    A = c(rep(2, n2), rep(1, n1), rep(0, n0)),
    Y1 = Z1,
    Y2 = Z2,
    Y3 = Z3
  )
  mod1 = lm(Y1 ~ factor(A), data)
  mod2 = lm(Y2 ~ factor(A), data)
  mod3 = lm(Y3 ~ factor(A), data)
  varest1 = vcov(mod1, type = "HC1")
  varest2 = vcov(mod2, type = "HC1")
  varest3 = vcov(mod3, type = "HC1")
  
  res = tibble(
    ests = c(coef(mod1)[2:3], coef(mod2)[2:3], coef(mod3)[2:3]),
    varests = c(varest1[2,2], varest1[3,3], varest2[2,2], varest2[3,3], varest3[2,2], varest3[3,3]),
    lci = ests - 1.96*sqrt(varests), 
    uci = ests + 1.96*sqrt(varests),
    pval = 2*pnorm(-abs(ests / sqrt(varests))),
    qval = p.fdr(pval, BY.corr = "positive", adjust.method = "BY")$`Results Matrix`$`BY Adjusted p-values`,
    h0.true = c(FALSE, FALSE, FALSE, FALSE, TRUE, TRUE),
    false.rejection = ifelse(qval < 0.05 & h0.true, 1, 0),
    rejection = ifelse(qval < 0.05, 1, 0),
    bf.rejection = ifelse(pval < 0.01, 1, 0)
  )
  
  fdp = with(res, sum(false.rejection) / max(1, sum(rejection)))
  reject.bh = res$rejection[1]
  reject.bf = res$bf.rejection[1]
  reject.marg = (res$lci[1] > 0)
  
  res1 = c(reject.bh, reject.bf, reject.marg, fdp)
  names(res1) = c("BH", "BF", "Marg", "FDP")
  res1
}

Sim(0.15, 1000, 1258, 0.25)

test = map(1:1000, ~Sim(0.13, 1000, 1258, 0.8)) 

test %>%
  invoke(rbind, .) %>%
  colMeans()

((51.0 - 37.1) - (68.9 - 46.5)) / sqrt(88.5)
((51.0 - 37.1) - (68.9 - 46.5)) / sqrt(148.6)

2 * 0.5 * sqrt(88.5) * sqrt(82.2)
2 * 0.5 * sqrt(60.1) * sqrt(53.8)


install.packages("FDRestimation", repos='http://cran.us.r-project.org')
library(FDRestimation)

# Example 1
pi0 = 0.8
pi1 = 1-pi0
n = 10000
n.0 = ceiling(n*pi0)
n.1 = n-n.0
sim.data = c(rnorm(n.1,3,1),rnorm(n.0,0,1))
sim.data.p = 2*pnorm(-abs(sim.data))
fdr.output = p.fdr(pvalues=sim.data.p, adjust.method="BY")
fdr.output$`Results Matrix`$
fdr.output$pi0
fdr.output$`Results Matrix`$`Adjusted p-values`
