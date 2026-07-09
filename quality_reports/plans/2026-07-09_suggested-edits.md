# DICE — Suggested Edits Document

**Status:** Reference document only (no files edited)
**Date:** 2026-07-09
**Basis:** Adversarial audit (theory, asymptotics, sim reproducibility, positioning, empirical/presentation)
**User decisions baked in:** rewrite Sim 3 *code* to match paper; reframe empirical claims cautiously (no new data pull); rename R package/repo `gdid`→`dice`.

This document lists concrete suggested edits. Each item: **location → problem → suggested change**. Severity: 🔴 Critical, 🟠 Major, 🟡 Minor. Nothing here has been applied.

---

## 1. THEORY & IDENTIFICATION (`main.tex`, `examples.tex`)

### 🔴 1.1 TWFE "implies stable bias" claim is unproven/circular — main.tex 275–287
**Problem:** Uses iid-in-time $\lambda_t$ (not a real TWFE time effect) and asserts stationarity of $(\bW_{it},A_i,\alpha_i)$ across $t$, which *is* the conclusion (time-homogeneity ⊃ stable bias). Fails under level-selection, $\alpha$-dependent trends, AR(1).
**Suggested change:**
- Replace the claim "the two-way fixed effects model implies Assumption 4" with a scoped proposition: *stable bias holds when the selection-induced conditional-mean discrepancy in $Y(0)$ is time-invariant* — e.g. additive time-invariant $\alpha$, non-$\alpha$-interacted dynamics, deterministic $\lambda_t$, and rich overlap.
- Redo the derivation with **deterministic** $\lambda_t$ and use the **integrated** version of the assumption (the $\lambda_1-\lambda_0$ trend cancels via the control arm, not termwise). Do NOT set the treated-arm difference to zero termwise (currently done at line 286 — that step is false for a deterministic trend).
- Add an explicit **failure counterexample**: $Y_{it}(0)=\alpha_i+\beta\alpha_i t+\epsilon_{it}$ (latent heterogeneity affecting a trend) where stable bias fails — this is Reviewer 2's case, met head-on.

### 🔴 1.2 examples.tex contradicts the main text — examples.tex 60–107
**Problem:** A special case of the TWFE model ($\lambda_t\equiv0$) yields a **nonzero, un-integrated residual**; the derivation never takes $E[\cdot\mid A=1]$. As written it refutes 1.1.
**Suggested change:**
- Finish the derivation: take $E[\cdot\mid A=1]$ over the treated distribution. The $(m_{i,0})_+$ / $(m_{i,-1})_+$ terms cancel by exchangeability, but the one-sided-selection term $(M_{i,0})_-\{1/2+(M_{i,0})_-/8a\}$ has no $t{=}-1$ match and **survives** ⇒ stable bias *fails* for thresholded selection on $\alpha$.
- Convert `examples.tex` into a clean supplement subsection titled e.g. "When stable bias fails: selection on the individual effect," with defined notation ($(x)_+=\max(x,0)$, $(x)_-=\min(x,0)$; fix the $\mathbb M^\pm$ signatures at lines 68–101).
- Cross-link it from the main-text proposition in 1.1 as the delimiting failure case.

### 🟠 1.3 Ignorability ⇒ stable bias condition incomplete — main.tex 227
**Problem:** Needs a *baseline* ignorability $Y_{i0}\indep A\mid\bW_{i,-1}$ (different conditioning set); "no pre-period effect" ≠ "no unmeasured confounding."
**Suggested change:** State the baseline ignorability condition explicitly and prove the implication; correct the equivalence sentence.

### 🟠 1.4 Positivity only on $\bW_{i0}$ — Assumption 3, main.tex 182–184
**Problem:** The debiasing term $E\{E(Y_{i0}\mid\bW_{i,-1},A{=}0)\mid A{=}1\}$ needs overlap on $\bW_{i,-1}$, not implied by overlap on $\bW_{i0}$.
**Suggested change:** Add a positivity condition on $\bW_{i,-1}$ (or derive from a stated stationarity condition — but note that invokes the contested assumption).

### 🟠 1.5 "No free lunch" remark understates the positivity threat — main.tex 265–269
**Problem:** Frames the cost as "inflated variance," but conditioning on full lagged-outcome history can make $\pi(\bW_{i0})\to1$ (structural identification failure), per Daw–Hatfield.
**Suggested change:** State plainly that under strong selection on lagged outcomes DICE's positivity can *fail outright*, not merely inflate variance; relate $\pi(\bW_{i0})$ to $\pi_X(\bX)$ under a stated selection model.

### 🟡 1.6 "Similar complexity to ignorability" (257–263)
Soften: DICE requires **two** nuisance regressions (post on $\bW_{i0}$, pre on $\bW_{i,-1}$) vs. one for ignorability. Say "strictly more flexible than DiD" (keep) but not "parity with ignorability."

### 🟡 1.7 Typos: `E(\epsilon_{it} = 0)` → `E(\epsilon_{it})=0` (279); clarify pointwise vs. integrated form of Assumption 4 (only the integrated scalar equality is used for identification).

---

## 2. ASYMPTOTICS & ESTIMATION (`main.tex`, `supplement.tex` — apply to BOTH)

### 🔴 2.1 Inference claimed for causal ATT, valid only for $\tau^{\text{DICE}}$ — Prop 1 (406–411), Prop 2
**Suggested change:** Restate both propositions as $n^{-1/2}\sigma^{-1}(\hat\tau-\tau^{\text{DICE}})\to N(0,1)$, then add "$\tau^{\text{DICE}}=\tau$ under Assumption 4." Add a short paragraph on the bias $b=\tau^{\text{DICE}}-\tau$ and its effect on coverage when stable bias fails (tie to Sim 1 ζ=0.1 under-coverage).

### 🟠 2.2 $\hat\sigma^2$ plug-in typo — eq. sigmahat, main.tex 414–415
**Change:** In the post term `... Y_i ...` → `Y_{i1}`; in the pre term `... Y_i ...` → `Y_{i0}` (match eq. tauhat, 380–381).

### 🟠 2.3 Prop 1 proof is asserted — app:prop-1 1102–1126
**Suggested change:**
- Restore the commented joint linearization (1128–1152): $n^{1/2}(\hat\tau-\tau^{\text{DICE}})=\delta_1+\delta_0+n^{-1/2}\sum\phi(\bO_i)+o_p(1)$, $\delta_1=\delta_0=o_p(1)$ — this is the real content and gives joint CLT (so $\sigma^2=E\{\phi^2\}$ captures the covariance).
- Add one line: orthogonality of the difference follows by linearity of $\partial_\eta$ and the disjoint nuisance blocks ($\mu_1,\pi$ on $\bW_{i0}$; $\mu_0,\pi_0$ on $\bW_{i,-1}$).
- Add the ATT-ratio delta-method step (dividing by $n_1$, $n_1/n\to P(A{=}1)$ via Assumption dgp-reg #4), or cite an explicit DML-ATT reference (Chern. et al. §5.2 / Sant'Anna–Zhao).

### 🟠 2.4 Clustered Proposition 2 — main.tex 578–598, app:clustered 1203–1259
**Suggested change:**
- Fix `A_i`→`A_j` throughout stable-bias-cl (1220) and reconcile the propensity argument: estimator uses $\hat p(\tilde W_{j0})$ but population $\phi$ uses $p(V_{ji0})$ (585, 587) — make them one object (natural choice: cluster-level $\tilde W$ for the propensity since treatment is cluster-assigned; allow individual covariates in the outcome model, and show the debiasing term still telescopes).
- Add the $N_1$-normalizer / Slutsky step (summands share random $1/N_1$; need $C^{-1}\sum n_jA_j$ to converge) and a **cluster-size moment assumption** ($E\,n_j^q<\infty$).
- Note nuisance rates are governed by $C$, not $n$ (materially stronger).
- Fix `\sumin` → cluster sum $\sum_{j=1}^C$ (bootstrap, 1171).

### 🟠 2.5 Staggered functional inconsistent with its assumption — eq. grouptime, main.tex 549–550 & supplement 220–221
**Change:** Replace $\bW_{i0}$→$\bW_{i\mathcal P_{\bar a_t}}$, $\bW_{i,-1}$→$\bW_{i\mathcal P_{\bar a_t}-1}$, and $A_i=0$→$\bar A_{it}=\bar 0_t$ so the functional matches Assumption 8 (stable-bias-sa). Add a note that stable-bias-SA must hold for *every* admissible history in $\Xi_t$ (multiplicity), and asymptotics require non-vanishing history-cell probabilities. Give the aggregate $\tau_{\omega_t}$ its influence function (weighted sum with cross-terms).

### 🟡 2.6 Minor: π₀ conditioning set (367) — write $\pi_0(\bW_{i,-1})=P(A{=}1\mid\bW_{i,-1})$ to match the symbol. Fix `\bW{_it-1}` brace typo (1091). Parametric appendix: distinguish "valid SE for the targeted estimand" from "consistent for ATT" (only under double robustness); state vdV 5.41 regularity (nonsingular Jacobian, finite 2nd moments).

---

## 3. SIMULATIONS (`scripts/`, `main.tex`, `supplement.tex`)

### 🔴 3.1 Rewrite Sim 3 code to match paper — `scripts/run_sim3_twfe.R` [USER: rewrite code]
**Target DGP (per main.tex 828–830):** n=1000; **10 periods**; **3 adoption cohorts at t=5,7,9** + never-treated; **individual** $\alpha_i\sim N(0,\sigma_\alpha^2)$; $Y_{it}(0)=\alpha_i+\lambda_t+\epsilon_{it}$, $\lambda_t=0.5t$, $\epsilon\sim N(0,1)$; $\tau=2$ post-treatment; **logistic selection on $\alpha_i$** (higher $\alpha$ → earlier adoption); $\sigma_\alpha\in\{0.5,1,1.5,2.5\}$.
**Current code has:** 4 periods, single adoption time, group-level effects, random-walk $\lambda_t$ — all wrong. Rewrite, re-run, regenerate `tab:sim3`.

### 🔴 3.2 Regenerate all appendix tables with current trimmed pipeline — `combine_results.R`, main.tex 1262–1401, supplement 361–503
- Delete stale ζ=0.5 explosions (Ign-2 8.0e11, DICE-2 2.1e12) — current code yields ~11 and ~1.3.
- Remove **AugSynth / sDID / DICE-0** rows and the **"Additive"** column unless those estimators are re-added to code AND defined in the main text.
- Report true rep counts (**504**, not "500") and Callaway's completion rate (~28% dropped at ζ=0.5).

### 🟠 3.3 Sim 1 omitted-variable contradiction — `run_sim1_csa.R:125`
`time_invariant_vars = X1:X3` conditions on X1, but the text says X1 is the omitted strong confounder. Confirm the intended omitted variable, align code↔text, and delete the stale conflicting `csasims.R` / `simulations.R` (different constants, different $v$, includes X1).

### 🟠 3.4 Disclose the "Callaway" estimator — main.tex 667, scripts
State it is an **author reimplementation** (not the `did` package); document the quantile-bin group construction used for Sims 1–2; either compute Callaway CIs or state coverage was not evaluated (currently all `NA`).

### 🟡 3.5 Reproducibility hygiene
`gdid.R:222–226` `folds_seed=NULL` → `set.seed(NULL)` re-seeds from clock (non-reproducible folds) — fix. Remove leftover `require("SuperLearner")` and `Sys.sleep(0.1)` in `att.R`. Remove empty `scripts/results/results/`.

---

## 4. EMPIRICAL APPLICATION — reframe cautiously [USER: no new data] (main.tex 872–889)

### 🔴 4.1 Confront the pre-period anomaly & anticipation
Naive ATT +3.71pp (year of), +5.14pp (year prior), DICE −1.43pp. With only one pre-period, stable bias is **untestable**.
**Suggested text changes:**
- Add explicit acknowledgment: with a single pre-period, the stability of the bias cannot be assessed; a large pre-period contrast is consistent with either stable confounding bias *or* anticipation (Assumption 2) / differential pre-trends.
- Discuss that if the pre-period reflects anticipation, DICE removes genuine signal — state this as a caveat, not a hidden risk.

### 🟠 4.2 Soften causal language
"affiliation has a sizable negative effect on breast cancer screening" → conditional phrasing, e.g. "under the stable-bias assumption, the point estimate suggests a reduction… though this cannot be distinguished from anticipation given the available pre-period."

### 🟠 4.3 Add diagnostics/caveats (no new data required)
- Overlap: report a propensity histogram / effective sample size / extreme-weight summary (from existing data).
- Subsampling: add a sentence justifying the 20:1 caps and, if feasible from existing runs, a note on stability to the caps.
- Multiplicity: state that four outcomes were examined and frame accordingly (adjusted inference or "exploratory").

---

## 5. POSITIONING & LITERATURE (`main.tex` 69–95, 893–901; `did-bib.bib`)

### 🔴 5.1 Add Callaway et al. (2024) to Related Work
New paragraph: both condition on pre-treatment outcomes and have post−pre structure; **Callaway seeks exact distributional matching (de-biasing term = 0); DICE requires only overlap and *estimates* the stable-bias term.** Move it out of the sims-only mention.

### 🔴 5.2 Cite & engage flagged-but-uncited papers (all in bib, cited 0×)
- `chang2020double` (DML-DiD) — closest prior art to the estimation contribution.
- `dube2023local` (LP-DiD).
- `rambachan2023more` (honest DiD) — frame DICE as **point ID via a stability equality** vs. their **partial ID via bounds** on the violation. (Note: the paper currently cites `rambachan2020design`, a *different* paper.)
- Add **Arkhangelsky et al. synthetic DiD** to the bib and cite it (given the synthetic-control framing).

### 🟠 5.3 Qualify overclaims
- Abstract (67) + lines 91, 895: "robustness to unobserved confounding of DiD" → "…whose bias is stable across periods."
- Line 93: delete "and thus likely in general more plausible."
- Line 87: correct the false claim that Park & Tchetgen "do not consider pre-period outcomes" — distinguish on the *form* of the identifying restriction (odds-ratio equi-confounding) instead.
- Co-locate every flexibility claim with the positivity cost.

### 🟠 5.4 Elevate the real novelty
Move the "principled inference vs. heuristic in-time placebo" point from Discussion (897) into the Introduction contributions (81): formalize the placebo error as an identifying de-biasing term + IF-based valid inference (avoids `roth2022pretest` pretest inflation) + DML/SuperLearner nuisances.

### 🟡 5.5 Bibliography cleanup — `did-bib.bib`
De-dup `roth2023s` (two entries, conflicting fields — keep vol 235(2):2218–2244), `luedtke2017sequential`, `van2012targeted`. Update `borusyak2021revisiting` → RES 2024, 91(6). Fix garbled `bruns2023augmented` (journal="Cited on", pages="3"). Complete `kang2007demystifying` (Statistical Science 22(4):523–539). Give `callaway2024difference` a real outlet. Normalize Sant'Anna apostrophes.

---

## 6. PRESENTATION & CONSISTENCY (`main.tex`, `supplement.tex`, `plots/`)

### 🔴 6.1 Undefined estimators in tables
**sDID** and **AugSynth** appear in appendix/supplement tables but are never defined; **DICE-0** appears in appendix but not the Section-3 list. Either define all in the Section-3 estimator list and use them consistently in every table, or remove them.

### 🔴 6.2 main↔supplement duplication & drift
- Supplement hardcodes `(3)`, `(7)`, "Assumptions 1,2,3,4", "Section 2.3/2.4" as literals — verify against compiled main.tex numbering (assumption order confirmed 1–4 = consistency/anticipation/positivity/stable-bias; eq numbers must be checked in the PDF) and ideally switch to a shared `\input` or a single source of truth.
- Unify notation: main uses `\bW_{i,-1}`, supplement uses `\bW_{i-1}` — pick one.

### 🟠 6.3 Casing: tables use **DID/cDID**, prose uses **DiD/cDiD** — standardize on DiD/cDiD everywhere (regenerate table labels).

### 🟠 6.4 Rename `gdid`→`dice` [USER decision]
- R package/repo rename `gdid`→`dice` (package DESCRIPTION, NAMESPACE, function/namespace refs, tests, README).
- Update paper URL (895) `github.com/mrubinst757/gdid` → new `dice` URL.
- Rename eq. label `\label{tau-gdid}` → `\label{tau-dice}` and its `\ref`.
- Remove remaining "generalized DiD"/"gDID" from live text (e.g. 517).
- (Sequencing: coordinate repo rename with any existing installs / CI.)

### 🟠 6.5 Estimator-set mismatch across Sim 1 tables
Main Tables 1/1b list Callaway but not DICE-0; appendix lists DICE-0/AugSynth but not Callaway. Reconcile the estimator set across the same simulation or explain omissions.

### 🟠 6.6 Add the conceptual assumption-hierarchy diagram (Reviewer 1 request) — a TikZ figure showing ignorability ⊂ stable bias, conditional PT ⊂ stable bias, and the positivity trade-off. Currently absent.

### 🟠 6.7 Excise dead content
Move commented "Characterizing bias and variance" (432–510, contains author-flagged possibly-incorrect math) and "Leftover notes" (909–1076) to a scratch file. Delete orphaned plots (`bias-plot-cz.png`, `real-data-plot.png`, `sims2-full.png`, `sims2-paper.png`, `trend-plot-cz.png`).

### 🟡 6.8 Typos: withiin (878), affilliation (639), perecentage (882), "the the" (395), "we first randomly splitting" (395). State Sim 1 rep count in the main text.

---

## 7. RESPONSE LETTER (`response_letter.tex`)

### 🔴 7.1 Currently 100% "[To be completed]" — hard submission blocker.
Write point-by-point responses keyed to the edits above. Map:
- R1 literature → 5.1, 5.2. R1 cDiD comparison → 1.x/5.x. R1 synthetic control → 5.4, 1.5. R1 conceptual diagram → 6.6.
- R2 stable bias validity → 1.1, 1.2, 2.1 (honest scope + failure example). R2 selection-on-past-outcomes / latent heterogeneity counterexamples → 1.1 counterexample + 3.1 Sim 3. R2 simulation design → 3.x. R2 anticipation in application → 4.1.
- Editor → summary of the honest reframe (point ID under a stability equality; scope stated; failure cases characterized).

---

## Suggested sequencing (for when execution is approved)
1. Theory (§1) — the honest reframe everything else references.
2. Sim 3 rewrite + appendix regeneration (§3) — long compute, start early.
3. §2, §5, §6 text edits in parallel (independent).
4. Empirical reframe (§4).
5. Response letter (§7) — references all fixes.

**Verification gate each step:** 3-pass compile of `main.tex` + `supplement.tex`, no undefined refs, tables reconcile, no stale numbers.
