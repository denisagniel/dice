# Plan: Remediate Adversarial Audit Findings (DICE R&R)

**Status:** DRAFT (awaiting approval)
**Date:** 2026-07-09
**Source:** Full adversarial audit (5 parallel referees: theory, asymptotics, sim reproducibility, positioning/literature, empirical/presentation)
**Goal:** Bring the DICE manuscript to a resubmittable state for JASA — honest about scope, internally consistent, reproducible, with a complete response letter.

---

## Guiding principle

The estimator is correct and Sims 1–2 (main text) reproduce. The paper's failures are **honesty-of-scope, internal contradictions, one wrong simulation, an over-reaching empirical claim, and cleanup.** No fix requires abandoning the method. The strategic reframe: DICE **point-identifies** the ATT under a stability *equality*, sitting between ignorability (bias = 0) and honest-DiD (bias *bounded*). We embrace, rather than hide, where stable bias fails.

---

## Phase 1 — Critical theory reconciliation (blocks everything)

**1.1 Resolve the TWFE / stable-bias contradiction.**
- Work out precisely the model class where stable bias holds vs. fails (holds: additive time-invariant $\alpha$ with non-$\alpha$-interacted, non-trending dynamics + rich overlap; fails: one-sided selection on level, $\alpha$-dependent trends, AR(1) with level selection, selection on past outcomes).
- Replace main.tex lines 275–287 "TWFE implies stable bias" with an honest proposition + explicit failure counterexample. Use a *deterministic* $\lambda_t$ and the *integrated* (control-arm-cancelling) version of the assumption.
- Finish the `examples.tex` derivation: integrate the residual over the treated distribution; report whether it is zero. Convert `examples.tex` into either a "holds" or (more likely) a "fails" worked example in the supplement, with defined notation.
- Files: `main.tex` (196–287), `examples.tex`.

**1.2 State assumptions honestly.**
- Add baseline ignorability $Y_{i0}\indep A\mid\bW_{i,-1}$ for the ignorability⇒stable-bias claim (line 227); fix "no pre-period effect" vs "no unmeasured confounding" conflation.
- Add positivity on $\bW_{i,-1}$ (Assumption 3) or derive it from a stated condition.
- Rewrite the "no free lunch" remark (265–269) to state the positivity *failure* mode honestly, not as mere variance inflation.

**Verify:** compile; theory section internally consistent with `examples.tex`.

---

## Phase 2 — Fix the simulations (reproducibility)

**2.1 Rewrite Sim 3 to match the described DGP** (10 periods, 3 cohorts at t=5/7/9 + never-treated, individual $\alpha_i\sim N(0,\sigma_\alpha^2)$, $\lambda_t=0.5t$, logistic selection on $\alpha_i$). Re-run; regenerate Table (tab:sim3). *(Or, if the current experiment is defensible, rewrite the text to match — but the staggered/individual-heterogeneity framing is the reviewer rebuttal, so rewrite the code.)*
- File: `scripts/run_sim3_twfe.R`.

**2.2 Regenerate ALL appendix tables** with the current trimmed pipeline.
- Delete stale 1e11–1e12 numbers (ζ=0.5) and the AugSynth/sDID/DICE-0/"Additive" rows and columns unless those estimators are re-added to code and defined in text.
- Report true replication counts (504, not "500") and per-estimator completion rate (Callaway drops ~28% at ζ=0.5 — disclose).
- Files: `scripts/combine_results.R`, `main.tex` (1262–1401), `supplement.tex` (361–503).

**2.3 Fix Sim 1 omitted-variable contradiction.** Confirm which covariate is actually dropped (`run_sim1_csa.R:125` passes `X1:X3`, contradicting "X1 omitted"). Align code and text. Remove the stale conflicting `csasims.R`/`simulations.R`.

**2.4 Disclose the "Callaway" estimator honestly.** State it is an author reimplementation (not the `did` package), document the quantile-binning group construction for Sims 1–2, and either compute its CIs or state coverage was not evaluated.

**2.5 Reproducibility hygiene:** fix `folds_seed=NULL`→`set.seed(NULL)` (non-reproducible folds), remove `require()`/`Sys.sleep` in `att.R`.

**Verify:** re-run reduced-rep sanity check locally; confirm tables reconcile main↔appendix.

---

## Phase 3 — Fix asymptotics & estimation statements

- **3.1** Restate Propositions 1 & 2 as convergence to $\tau^{\text{DICE}}$, with explicit "= ATT under Assumption 4"; add a short bias/sensitivity paragraph for $\tau^{\text{DICE}}-\tau$.
- **3.2** Fix $\hat\sigma^2$ (eq. sigmahat): `Y_i`→`Y_{i1}` (post), `Y_i`→`Y_{i0}` (pre).
- **3.3** Restore the commented joint linearization (main.tex 1128–1152) as the visible Prop-1 proof; add the difference-orthogonality one-liner and the ATT-ratio delta-method step.
- **3.4** Clustered case: fix `A_i`→`A_j`; reconcile propensity argument ($\tilde W_{j0}$) with population $\phi$ ($V_{ji0}$); add $N_1$-normalizer/Slutsky step and a cluster-size moment assumption; note nuisance rates governed by $C$.
- **3.5** Staggered functional (eq. grouptime): replace $\bW_{i0}$→$\bW_{i\mathcal P}$, $\bW_{i,-1}$→$\bW_{i\mathcal P-1}$, $A_i=0$→$\bar A_{it}=\bar 0_t$ in **both** main.tex and supplement.tex.
- **3.6** Parametric appendix: distinguish "valid SE for the targeted estimand" from "consistent for ATT"; state regularity for vdV 5.41.
- Files: `main.tex`, `supplement.tex`.

---

## Phase 4 — Empirical application

- **4.1** Add a multi-period placebo / event-study defense OR reframe causal claims. With only t−2,t−1,t there is one pre-period; either obtain more pre-periods or explicitly acknowledge stable bias is untestable here and soften "sizable negative effect" language.
- **4.2** Confront anticipation directly: discuss whether the +5.14pp pre-period effect reflects anticipation/pre-trends vs. stable bias.
- **4.3** Add overlap diagnostic (propensity histogram / effective sample size / extreme-weight report).
- **4.4** Justify or sensitivity-test the 20:1 subsampling caps.
- **4.5** Address multiplicity across 4 outcomes.
- File: `main.tex` (872–889).

---

## Phase 5 — Positioning & literature

- **5.1** Add Related-Work paragraph on **Callaway et al. (2024)** (exact matching → bias=0 vs. DICE estimates the bias).
- **5.2** Cite & engage `chang2020double` (DML-DiD), `dube2023local` (LP-DiD), `rambachan2023more` (honest DiD — the point-ID-vs-bounds contrast). Add Arkhangelsky et al. synthetic DiD to the bib.
- **5.3** Qualify overclaims: "robustness to unobserved confounding" → "…whose bias is stable across periods" (abstract + lines 91, 895); delete "likely in general more plausible" (93); fix false Park & Tchetgen claim (87).
- **5.4** Elevate the "principled inference vs. heuristic placebo" novelty into the Introduction contributions list.
- **5.5** Bib cleanup: de-dup `roth2023s`/`luedtke2017sequential`/`van2012targeted`; update `borusyak2021revisiting` (RES 2024); fix garbled `bruns2023augmented`, incomplete `kang2007demystifying`; give `callaway2024difference` a real outlet.
- Files: `main.tex`, `did-bib.bib`.

---

## Phase 6 — Presentation cleanup

- **6.1** Define or remove **sDID / AugSynth / DICE-0** wherever they appear in tables; make the Section-3 estimator list match every table.
- **6.2** Reconcile main↔supplement duplication: replace hardcoded `(3)`/`(7)`/"Assumptions 1–4"/"Section 2.3" with a shared-input or verified refs; unify `\bW_{i,-1}` vs `\bW_{i-1}`.
- **6.3** Unify DiD/cDiD casing (tables use DID/cDID).
- **6.4** Remove leftover "generalized DiD"/"gDID" from live text; note package-URL/`gdid` naming (decide whether to rename repo or keep).
- **6.5** Add the conceptual assumption-hierarchy diagram Reviewer 1 requested (TikZ).
- **6.6** Remove/excise commented-out "Characterizing bias and variance" + "Leftover notes" to a scratch file; delete orphaned plot files.
- **6.7** Typos: withiin, affilliation, perecentage, "the the", "we first randomly splitting".
- Files: `main.tex`, `supplement.tex`, `plots/`.

---

## Phase 7 — Response letter

- **7.1** Write point-by-point responses in `response_letter.tex` (currently all "[To be completed]"), keyed to the fixes above. This is a hard submission blocker.

---

## Suggested execution order

1. **Phase 1** (theory) — everything downstream depends on the honest reframe.
2. **Phase 2** (sims) — long compute; kick off Sim 3 re-run early.
3. **Phases 3, 5, 6** in parallel (independent text edits).
4. **Phase 4** (empirical) — may need new data pulls; scope early.
5. **Phase 7** (response letter) — last, references all fixes.

## Verification gate (per task)
Compile `main.tex` (3-pass + bibtex) and `supplement.tex`; confirm no undefined refs, tables reconcile, no stale numbers. Nothing ships below 80/100.

## Open questions for the user
- Is more pre-period data available for the empirical application (to enable an event-study defense), or should we reframe its claims?
- Rewrite Sim 3 code (recommended) vs. rewrite text to match current code?
- Rename the `gdid` R package/repo to `dice`, or keep and note the legacy name?
- Which phase to start first?
