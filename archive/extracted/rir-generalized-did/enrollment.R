expit = function(x) exp(x) / (1 + exp(x))

fulldata = tibble(
  time = rep(1:10, 1000),
  id   = rep(1:1000, each = 10)
) %>%
  nest(-id) %>%
  mutate(X = runif(1000, 0, 1)) %>%
  unnest() %>%
  mutate(
    p.enroll = expit(0.1 * time * X),
    S = rbinom(nrow(.), 1, p.enroll)
  ) %>%
  group_by(id) %>%
  mutate(S = cumsum(S), S = ifelse(S >= 1, 1, 0),
         pi1 = ifelse(S == 1, expit(0.5 * time * X), 0),
         pi2 = ifelse(S == 1, expit(0.5 * X), 0)) %>%
  mutate(T0 = replace_na(ifelse(S - lag(S) == 1 | (S == 1 & time == 1), 1, 0), 0)) %>%
  group_by(id) %>%
  mutate(A1 = rbinom(1, 1, pi1[T0==1]),
         A2 = rbinom(1, 1, pi2[T0==1])) %>%
  mutate(A1 = ifelse(S == 0, 0, A1),
         A2 = ifelse(S == 0, 0, A2)) %>%
  mutate(ever_treated1 = ifelse(sum(A1) > 0, 1, 0),
         ever_treated2 = ifelse(sum(A2) > 0, 1, 0)) %>%
  ungroup() %>%
  mutate(Y0 = X + 0.1 * time - 0.05*X*time + rnorm(10000, 0, 1))

cf1 = filter(fulldata, ever_treated1 == 1)
cf2 = filter(fulldata, ever_treated2 == 1)


observed1 = filter(fulldata, ever_treated1 == 0)
observed2 = filter(fulldata, ever_treated2 == 0)

cf1 = cf1 %>%
  group_by(id) %>%
  mutate(S1 = time[T0==1])
library(nnet)

cf1dat = cf1 %>%
  distinct(id, X, S1, time)

predmod = multinom(S1 ~ X + time + X:time, data = cf1dat)

classpreds = map(1:nrow(observed1), ~rmultinom(1, 1, predict(predmod, observed1, type = "probs")[.x,]))

class.preds1 = classpreds %>%
  map(~as_tibble(.x) %>% rownames_to_column) %>%
  map(~mutate(.x, S = rowname[V1 == 1])) %>%
  map(~unique(.x$S)) %>%
  unlist()

class.preds1
observed1$class.preds1 = predict(predmod, observed1)

observed1 %>%
  group_by(id) %>%
  mutate(S1 = time[T0==1]) %>%
  distinct(id, S1, class.preds1) %>%
  ungroup() %>%
  select(S1, class.preds1) %>%
  table()


# Option one: match on observed X, randomly assign times since treatment, see if you get Y0 correct
# Option two: model times of enrollment and assign, see if you get Y0 correct


