# Paper Story — `dice` (difference in causal estimators)

**Instance path:** `paper_source/story.md`
**Governed by:** `.claude/rules/paper-protocol.md`
**Status:** Under revision at JASA Theory & Methods, manuscript JASA-T&M-2024-0333, first
revision round. Substantive revision work is already in the manuscript — a third
staggered-adoption simulation with latent unit effects and a recent close-comparison-group
competitor were added specifically to answer reviewer objections — but `response_letter.tex`
is still a scaffold: every reviewer comment is transcribed and every response reads
"[To be completed]". The revision is therefore in progress, not submitted.

## Framing

Panel and longitudinal policy evaluation has settled into two camps that barely talk to each
other. One camp assumes ignorability — that treatment is as good as randomized once you
condition on everything observed before treatment, pre-period outcomes included — and has spent
two decades building machinery to exploit that: propensity weighting, augmented IPW, double
machine learning, synthetic and augmented synthetic controls. The other camp refuses that
assumption because unmeasured confounding is the whole reason it distrusts observational data,
and instead assumes parallel trends: treated and control units may differ in level, but their
untreated outcomes would have moved together. The price of that robustness is severe and
usually unremarked. Parallel trends is stated across *groups*, conditional on time-invariant
covariates only, which means the pre-treatment outcome history — the most informative data in a
panel — cannot enter the conditioning set. It is in fact standard folklore that conditioning on
lagged outcomes *under* parallel trends collapses back into ignorability, so the two camps are
understood to be genuinely incompatible strategies rather than two settings of one dial. The
practical consequence is that the DiD literature has stayed on time-invariant controls and
generalized linear models while the ignorability literature moved to nonparametric machine
learning, and an applied analyst who wants both robustness to unmeasured confounding *and*
flexible use of the outcome history has had nowhere to stand.

The gap this paper targets is that missing middle. What is absent is not another DiD estimator
but a single identifying condition that contains both strategies as special cases, so that
"control for lagged outcomes" and "allow unmeasured confounding" stop being mutually exclusive
commitments. There is a second, quieter gap the same reframing closes. Synthetic control
practice already computes exactly the object this paper needs: "in-time" placebo estimates that
use pre-treatment data to predict pre-treatment outcomes. Those placebo errors are currently
used only as an informal validity screen — look at them, and if they are small, report the main
estimate — which both discards the information and inflates Type I error in the same way that
pre-testing parallel trends does. Nobody had been subtracting them.

## Contribution

The paper introduces a *stable bias* assumption that restates conditional parallel trends as an
equality between two time periods rather than between two groups, which is what makes the entire
pre-treatment outcome history admissible in the conditioning set, and shows that the resulting
average-treatment-effect-on-the-treated functional is literally the difference of two
ignorability estimands — the post-period one debiased by its pre-period analogue — with
ignorability, DiD, and conditional DiD all recovered as special cases. It then supplies the
influence function for that functional, a cross-fit doubly robust estimator with a limiting
normal distribution under standard product-rate conditions on the nuisance estimates, extensions
to staggered adoption and clustered treatment assignment, and an R package implementation.

## Scope boundary

- Consistency and no anticipation are taken as given throughout; neither is relaxed, tested, or
  probed for sensitivity — including in the applied analysis, where affiliation decisions
  plausibly anticipate.
- No test of the stable bias assumption, and no sensitivity analysis for its violation. The
  paper argues plausibility (a two-way fixed effects model implies it once selection is
  restricted to time-invariant unit heterogeneity rather than realized transitory shocks;
  simulations show the bias correction is forgiving when it fails approximately) and explicitly
  leaves adapting omitted-variable-bias machinery to future work.
- No new semiparametric efficiency theory. The asymptotic results are inherited: because the
  estimand is a difference of two standard treated-average functionals, the limiting
  distribution follows from existing double machine learning results rather than from a fresh
  derivation.
- The stronger positivity requirement is diagnosed, not solved. The paper's remedies are
  pragmatic fallbacks — drop pre-period outcomes from the conditioning set, or condition on
  pre-period trends instead of levels — and it names targeted maximum likelihood as an untried
  alternative.
- Estimands beyond the treated average are opened but not settled. Assumptions for the overall
  average treatment effect are stated, and the paper says outright that whether pre-treatment
  outcomes can inform bias in counterfactuals requiring imputation of the *treated* potential
  outcome is an open question.
- The applied analysis is an illustration of the clustered-design machinery, not a health policy
  evaluation: four quality measures, one payer, beneficiaries subsampled within provider
  organizations for tractability.
- The manuscript does not position itself against the double-machine-learning DiD, local
  projections DiD, or synthetic learner literatures. Bibliography entries for some of that work
  have been added but are not yet cited anywhere in the text.

## Major claims

- **S1:** Conditional parallel trends can be rewritten as a statement about two time periods
  instead of two groups — the treated-versus-control gap in conditional mean untreated outcomes
  after treatment equals the same gap before treatment. Once written that way, nothing stops the
  conditioning set from containing the pre-treatment outcome history, and the identified
  treated-average effect becomes the difference between an ignorability estimand computed in the
  post-period and the same estimand computed in the pre-period. Parallel trends assumes the
  ignorability estimator's bias is zero; stable bias assumes it is merely *stable*, and therefore
  estimable from the pre-period.

- **S2:** The existing estimators are special cases, not rivals. Collapse the conditioning set to
  time-invariant covariates and stable bias becomes conditional parallel trends exactly, while
  the positivity requirement becomes the weaker time-invariant-covariate version — so DiD and
  conditional DiD are recovered. In the other direction, ignorability implies stable bias
  whenever there is no unmeasured pre-treatment confounding, which is the same as saying the
  pre-period estimate of the effect is zero. Augmented synthetic controls likewise sit inside the
  ignorability branch, treating pre-treatment outcomes as confounders.

- **S3:** The flexibility gain is mechanical, not rhetorical, and shows up in the imputation
  function each assumption licenses for the missing treated counterfactual. Under conditional
  parallel trends that function is the lagged outcome plus a covariate-specific trend: strictly
  linear in the lagged outcome, incapable of encoding interactions between the lagged outcome and
  covariates, and blind to every earlier pre-period outcome. Under ignorability its complexity is
  essentially unbounded. The stable-bias imputation function carries the same unbounded
  correction term as the ignorability one, which is precisely what DiD gives up.

- **S4:** That flexibility is bought with a strictly stronger overlap requirement, and the paper
  presents this as a bias-variance trade-off rather than a free improvement. Positivity must now
  hold in the propensity score conditional on pre-period outcomes, not just on time-invariant
  covariates, and near-violations inflate variance. The known critique that matching on
  pre-period outcomes induces regression-to-the-mean bias holds only at the boundary: selection on
  the outcome in the period immediately preceding treatment breaks stable bias outright under full
  overlap, because the debiasing term one period back cannot see the same information. Selection
  on any more distant pre-treatment period leaves stable bias exactly intact even though the same
  mean reversion still biases DiD — so this critique sharpens, rather than undercuts, the case for
  conditioning on outcome history, provided the period immediately before treatment is treated
  with the same caution the no-anticipation assumption already requires.

- **S5:** Estimation is fully nonparametric and inference is standard. The paper gives the
  influence function for the identifying functional, builds a doubly robust estimator from it,
  and establishes asymptotic normality under a product-rate condition on the nuisance
  estimates that off-the-shelf machine learning plus cross-fitting generally satisfies — so
  confidence intervals come from either a plug-in influence-function variance or a multiplier
  bootstrap. A companion result covers clustered treatment assignment with asymptotics in the
  number of clusters. The staggered-adoption extension generalizes the usual group-time
  treatment effect by placing no restriction on treatment history, so units may switch out of
  treatment rather than being absorbed.

- **S6:** Across three simulation designs the pattern is consistent: competitive where the
  alternatives' assumptions hold, better where they do not. When parallel trends holds and lagged
  outcomes are irrelevant, DiD wins narrowly and the new estimator is close behind, while
  estimators that condition on lagged outcomes unnecessarily are badly biased. When a covariate
  needed for conditional parallel trends is unobserved, conditioning on pre-period outcomes
  proxies for it and the DiD estimators are badly biased while the new estimator is nearly
  unbiased. As overlap in pre-period outcomes deteriorates, the pure ignorability estimators and
  the close-comparison-group competitor degrade sharply while the debiased version retains far
  smaller bias. In the staggered design where selection into treatment depends on an unobserved
  unit effect — the reviewers' counterexample to stable bias — the bias correction essentially
  removes a bias that reaches large magnitudes for the uncorrected ignorability estimators, even
  though stable bias does not hold exactly there.

- **S7:** The applied analysis inverts a naive finding and shows why the debiasing matters
  substantively. Estimating the effect of a physician organization affiliating with a health
  system on Medicare quality measures, the naive ignorability estimate says breast cancer
  screening is several percentage points *higher* in the year of affiliation — but the same
  estimator applied to the year *before* affiliation returns an even larger positive gap, so the
  debiased estimate is a decline of roughly one and a half percentage points. Effects on the
  other three measures are small. This is the placebo-test reframing made operational: the
  synthetic control literature's in-time placebo error is not a screen to be eyeballed and
  discarded, it is the bias term to subtract.
