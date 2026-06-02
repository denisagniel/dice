# DICE Paper Revision: Comprehensive Proposal
**Date:** 2026-05-27
**Status:** DRAFT - For discussion and editing before implementation
**Based on:** Phase 1 of revision plan + session discussions

---

## Overview

This document proposes changes to address the three critical reviewer concerns:
1. **Reviewer 1:** Missing literature (2020-2026), unclear novelty vs existing DML-DiD
2. **Reviewer 2:** Theoretical concerns about stable bias assumption validity
3. **Reviewer 3:** Simulation organization, empirical application issues

**Decision needed:** Which changes to make, in what order, and how to present them.

---

## PART 1: Literature Integration & Positioning

### 1.1 Add Missing Citations to Bibliography

**File:** `paper_source/did-bib.bib`

**New entries to add:**

```bibtex
@incollection{chang2020double,
  author = {Chang, Neng-Chieh},
  title = {Double/Debiased Machine Learning for Difference-in-Differences Models},
  booktitle = {Handbook of Labor, Human Resources and Population Economics},
  editor = {Zimmermann, Klaus F.},
  year = {2020},
  publisher = {Springer},
  note = {Also available as arXiv:2012.00389}
}

@article{arkhangelsky2023design,
  author = {Arkhangelsky, Dmitry and Imbens, Guido and Lei, Lihua and Luo, Xiaojie},
  title = {Design-Based Inference for Two-Way Fixed Effects Models},
  journal = {arXiv preprint arXiv:2107.13737},
  year = {2023}
}

@techreport{dube2023local,
  author = {Dub{\'e}, Arindrajit and Girardi, Daniele and Jord{\`a}, {\`O}scar and Taylor, Alan M.},
  title = {A Local Projections Approach to Difference-in-Differences Event Studies},
  institution = {NBER},
  number = {w31184},
  year = {2023}
}

@article{callaway2024beyond,
  author = {Callaway, Brantly and Li, Tong and Oka, Tatsushi},
  title = {Beyond Parallel Trends: Identification Using Distributional Changes},
  journal = {arXiv preprint arXiv:2404.17674},
  year = {2024}
}

@article{kellogg2021combining,
  author = {Kellogg, Maxwell and Mogstad, Magne and Pouliot, Guillaume and Torgovitsky, Alexander},
  title = {Combining Matching and Synthetic Control to Trade off Biases from Extrapolation and Interpolation},
  journal = {Journal of the American Statistical Association},
  volume = {116},
  number = {536},
  pages = {1804--1816},
  year = {2021}
}
```

**Additional useful references (reviewers didn't explicitly request but strengthen paper):**

```bibtex
@article{dechaisemartin2020two,
  author = {de Chaisemartin, Cl{\'e}ment and D'Haultf{\oe}uille, Xavier},
  title = {Two-Way Fixed Effects Estimators with Heterogeneous Treatment Effects},
  journal = {American Economic Review},
  volume = {110},
  number = {9},
  pages = {2964--2996},
  year = {2020}
}

@article{sun2021estimating,
  author = {Sun, Liyang and Abraham, Sarah},
  title = {Estimating Dynamic Treatment Effects in Event Studies with Heterogeneous Treatment Effects},
  journal = {Journal of Econometrics},
  volume = {225},
  number = {2},
  pages = {175--199},
  year = {2021}
}

@article{goodman2021difference,
  author = {Goodman-Bacon, Andrew},
  title = {Difference-in-Differences with Variation in Treatment Timing},
  journal = {Journal of Econometrics},
  volume = {225},
  number = {2},
  pages = {254--277},
  year = {2021}
}

@article{rambachan2023more,
  author = {Rambachan, Ashesh and Roth, Jonathan},
  title = {A More Credible Approach to Parallel Trends},
  journal = {Review of Economic Studies},
  volume = {90},
  number = {5},
  pages = {2555--2591},
  year = {2023}
}
```

**Question for user:** Should we add all of these, or just the critical ones requested by reviewers?

---

### 1.2 Reorganize Related Work Section

**File:** `paper_source/main.tex`, lines ~84-96

**Current:** Brief, somewhat disorganized Related Work subsection

**Proposed:** Reorganize into strategic themes that position DICE clearly

**New structure:**

```latex
\subsection{Related work}

\textbf{The DiD vs. lagged outcomes debate.} Our work addresses a longstanding tension in applied econometrics: when should researchers use difference-in-differences versus conditioning on lagged outcomes? \cite{angrist2009mostly} famously argue against lagged-dependent-variable adjustment because conditioning on lagged outcomes under parallel trends implies ignorability, eliminating the robustness to unmeasured confounding that makes DiD attractive \cite{roth2023s}. However, \cite{ding2019bracketing} show that DiD and lagged outcome adjustment ``bracket'' the true causal effect under certain conditions. We show how to condition on lagged outcomes \emph{without} requiring strict ignorability while maintaining robustness to time-invariant unmeasured confounding.

\textbf{Recent DML-DiD developments.} This work builds on recent advances applying double/debiased machine learning to DiD. \cite{chang2020double} develops DML estimators for DiD that are robust to model misspecification. \cite{arkhangelsky2023design} propose design-robust two-way fixed effects estimators. \cite{dube2023local} develop local projections approaches to DiD. These methods maintain traditional parallel trends while improving estimation. Our contribution is to show that \emph{asymmetric conditioning} -- using different lag structures for post-treatment ($\bW_{i0}$) and pre-treatment ($\bW_{i,-1}$) imputation -- can bridge DiD and ignorability under a weaker stable bias assumption.

\textbf{Identification-strategy-robust approaches.} Concurrent work by \cite{callaway2024beyond} develops a closely related approach. Like DICE, they condition on pre-treatment outcomes and require positivity/overlap -- ``close comparison groups.'' The key distinction: \cite{callaway2024beyond} seek exact distributional matches (causing the de-biasing term to vanish), achieving robustness across multiple identification strategies (DiD, CiC, LOU). DICE requires overlap but not exact matching, explicitly estimating the de-biasing term via stable bias using flexible ML. Trade-off: \cite{callaway2024beyond} offers multiple-strategy robustness when exact matches exist; DICE works under a single testable assumption when overlap exists but exact matching is difficult.

\textbf{Generalizations of parallel trends.} Many recent estimators generalize parallel trends to address treatment effect heterogeneity \cite{dechaisemartin2020two, goodman2021difference, sun2021estimating, callaway2021difference}. While these address important challenges, they maintain conditional parallel trends on time-invariant covariates. \cite{rambachan2023more} develop sensitivity analysis (HonestDiD). \cite{ban2022robust} use a similar stable bias idea for bounding. [Keep synthetic control discussion if desired]
```

**Questions for user:**
- Is this level of detail right, or too much?
- Should we keep the synthetic control paragraph?
- Should we cite all the heterogeneous treatment effects papers or just mention them generally?

---

### 1.3 Clarify Core Contribution

**File:** `paper_source/main.tex`, lines ~78-84

**Issue:** Current contribution statement doesn't clearly distinguish DICE from Chang (2020) or other DML-DiD methods.

**Proposed rewrite of contributions paragraph (line ~82):**

```latex
Our key contribution is to show that \textit{asymmetric conditioning} across time periods -- using $\bW_{i0}$ (which includes $Y_{i0}$) for post-treatment imputation but $\bW_{i,-1}$ (which includes $Y_{i,-1}$) for pre-treatment imputation -- enables more flexible counterfactual modeling than standard DiD while avoiding the full ignorability requirement. Under the stable bias assumption, this asymmetry is not merely allowed but optimal: it permits the imputation function to depend nonlinearly on lagged outcomes while maintaining robustness to time-invariant unmeasured confounding. This contrasts with existing DML-DiD approaches \cite{chang2020double} that condition symmetrically on time-invariant covariates in both periods.
```

**And update the bullet list (line ~84):**

```latex
More specifically, our contributions are: (1) We establish the stable bias assumption as a middle ground between parallel trends and ignorability, reformulating the identification problem as a comparison across time periods rather than groups; (2) We show that stable bias naturally gives rise to asymmetric conditioning, allowing richer imputation models than conditional DiD while requiring weaker assumptions than ignorability; (3) We provide simulation evidence demonstrating that DICE performs well when either ignorability or parallel trends holds, and can reduce bias when parallel trends is violated due to missing covariates; and (4) We develop doubly-robust, influence-function-based estimators using modern double/debiased machine learning.
```

**Question for user:** Does this accurately capture what makes DICE novel?

---

## PART 2: Theoretical Clarifications

### 2.1 Add Section on When Stable Bias Holds

**File:** `paper_source/main.tex`, new subsection after line ~290

**Location:** After the "Assumptions and identification" section, before "Estimation and inference"

**Rationale:** Directly addresses Reviewer 2's theoretical concerns about when stable bias assumption is valid

**Proposed new subsection:**

```latex
\subsection{When does stable bias hold? Addressing concerns about Assumption \ref{stable-bias}}

A natural question is: under what data-generating processes does the stable bias assumption hold? We examine this by considering several specific models.

\subsubsection{Unobserved heterogeneity and conditioning structure}

Consider a simple one-way fixed effects model:
\begin{align*}
    Y_{it}(0) = \alpha_i + \epsilon_{it}
\end{align*}
where $\alpha_i \sim P_\alpha$ and $\epsilon_{it} \sim P_\epsilon$ with $E(\epsilon_{it}) = 0$, independent of $\alpha_i$ and $A_i$. Suppose treatment selection depends on the fixed effect: $A_i = \mathbf{1}\{\alpha_i \geq \nu\}$.

In this setting, stable bias holds when we construct $\bW_{i0}$ and $\bW_{i,-1}$ with the same structure, shifted by one time period. Following the construction in Section \ref{preliminaries-section}:
\begin{align*}
    \bW_{i,-1} &= \{\bX_i, Y_{i,-k-1}, Y_{i,-k}, \ldots, Y_{i,-1}\} \\
    \bW_{i0} &= \{\bX_i, Y_{i,-k}, Y_{i,-k+1}, \ldots, Y_{i0}\}
\end{align*}
Both conditioning sets include $k+1$ lagged outcomes. As $k$ increases, both $E(\alpha_i | \bW_{i0}, A_i = a)$ and $E(\alpha_i | \bW_{i,-1}, A_i = a)$ converge to $\alpha_i$, ensuring the conditional biases stabilize:
\begin{align*}
    \lim_{k \to \infty} \left|E[\alpha_i | \bW_{i0}, A_i = 1] - E[\alpha_i | \bW_{i0}, A_i = 0] - \{E[\alpha_i | \bW_{i,-1}, A_i = 1] - E[\alpha_i | \bW_{i,-1}, A_i = 0]\}\right| = 0.
\end{align*}

This is a key feature: conditioning sets have the same structure across time periods, differing only by their temporal shift.

\subsubsection{Dynamic selection: a challenging case for all methods}

Consider a more difficult scenario where treatment selection is based purely on the most recent pre-treatment outcome:
\begin{align*}
    Y_{it}(0) = \rho Y_{i,t-1}(0) + \epsilon_{it}, \quad A_i = \mathbf{1}\{Y_{i0} \geq 0\}
\end{align*}
Here, stable bias fails because selection on $Y_{i0}$ creates different truncation patterns. However, this is fundamentally difficult for \emph{all} standard methods, not just DICE. Under this selection, parallel trends also fails:
\begin{align*}
    E[Y_{i1}(0) - Y_{i0}(0) | A_i = 1] &= (\rho - 1)E[Y_{i0} | Y_{i0} \geq 0] > 0 \\
    E[Y_{i1} - Y_{i0} | A_i = 0] &= (\rho - 1)E[Y_{i0} | Y_{i0} < 0] < 0
\end{align*}
These differ, so standard DiD also fails. The key insight: when treatment selection occurs based on information revealed \emph{after} all earlier pre-treatment periods, identification becomes difficult for all methods. In practice, such extreme dynamic selection is rare; treatment typically depends on longer histories and trends.

\subsubsection{Positive cases: when stable bias holds}

Beyond the canonical two-way fixed effects model, stable bias holds in several practically relevant scenarios:

\textbf{1. Time-varying confounding with stable structure:} When $Y_{it}(0) = f(Z_{it}) + \epsilon_{it}$ with $Z_{it}$ time-varying and $f(\cdot)$ stable over time, conditioning on sufficient history of $Z$ supports stable bias.

\textbf{2. Trend-based selection:} When treatment allocation depends on trends ($A_i = \mathbf{1}\{\Delta Y_i \geq c\}$ for $\Delta Y_i = Y_{i0} - Y_{i,-1}$), conditioning on $\bW_{i0} = \{Y_{i0}, Y_{i,-1}\}$ and $\bW_{i,-1} = \{Y_{i,-1}, Y_{i,-2}\}$ can support stable bias.

\textbf{3. Weakly dynamic models:} When outcomes depend weakly on lagged outcomes relative to other factors, stable bias is more plausible than strong parallel trends restrictions.
```

**Alternative approach:** Don't add this subsection at all, just reference it briefly in the discussion.

**Question for user:** Should we add this detailed theoretical discussion, or keep the paper focused on the practical estimator?

---

### 2.2 Optional: Add Brief Comparison with Chang (2020)

**File:** `paper_source/main.tex`, new subsection after identification result (line ~213)

**Shorter alternative to full theoretical section:**

```latex
\subsection{Comparison with existing DML-DiD approaches}

The key distinction from recent DML-DiD methods \cite{chang2020double} lies in asymmetric conditioning. Standard DML-DiD approaches condition symmetrically on time-invariant covariates $\bX_i$ in both periods:
\begin{align*}
    \text{Standard DML-DiD:} \quad E[Y_{i1}(0) | \bX_i, A_i] \quad \text{and} \quad E[Y_{i0} | \bX_i, A_i]
\end{align*}
Under conditional parallel trends, this is optimal. DICE conditions asymmetrically:
\begin{align*}
    \text{DICE:} \quad E[Y_{i1} | \bW_{i0}, A_i = 0] \quad \text{and} \quad E[Y_{i0} | \bW_{i,-1}, A_i = 0]
\end{align*}
where $\bW_{i0}$ includes $Y_{i0}$ and $\bW_{i,-1}$ includes $Y_{i,-1}$. This allows the imputation function to depend nonlinearly on lagged outcomes while maintaining robustness to time-invariant unmeasured confounding under the stable bias assumption.
```

**Question for user:** Include this comparison, include the longer theoretical section (2.1), both, or neither?

---

## PART 3: Simulation Section

### 3.1 Clarify DICE Specifications

**File:** `paper_source/main.tex`, line ~799 (estimator list)

**Current text:**
```latex
\item Three implementations of DICE: one where we control for only one pre-period outcome (DICE-1) -- $\bW_{it} = (\bX_i, Y_{it})$ -- one where we control for two pre-period outcomes (DICE-2) -- $\bW_{it} = (\bX_i, Y_{it}, Y_{it-1})$ -- and one where we only use time-invariant covariates (DICE-0) -- $\bW_{it} = \bX_i$.
```

**Issue:** Notation $\bW_{it} = (\bX_i, Y_{it})$ doesn't make clear that this creates overlapping windows

**Option A: Make it explicit (recommended):**
```latex
\item Three implementations of DICE: DICE-1 uses conditioning sets $\bW_{i0} = (\bX_i, Y_{i,-1}, Y_{i0})$ and $\bW_{i,-1} = (\bX_i, Y_{i,-2}, Y_{i,-1})$; DICE-2 uses $\bW_{i0} = (\bX_i, Y_{i,-2}, Y_{i,-1}, Y_{i0})$ and $\bW_{i,-1} = (\bX_i, Y_{i,-3}, Y_{i,-2}, Y_{i,-1})$; and DICE-0 uses only time-invariant covariates $\bW_{it} = \bX_i$. Note that DICE-1 and DICE-2 follow the structure from Section \ref{preliminaries-section}: the conditioning sets have the same structure, with $\bW_{i0}$ shifted one period forward from $\bW_{i,-1}$.
```

**Option B: Add clarifying note to current text:**
```latex
\item Three implementations of DICE: one where we control for only one pre-period outcome (DICE-1) -- $\bW_{it} = (\bX_i, Y_{it}, Y_{it-1})$ -- one where we control for two pre-period outcomes (DICE-2) -- $\bW_{it} = (\bX_i, Y_{it}, Y_{it-1}, Y_{it-2})$ -- and one where we only use time-invariant covariates (DICE-0) -- $\bW_{it} = \bX_i$. This creates overlapping windows: for DICE-1, $\bW_{i0} = (\bX_i, Y_{i0}, Y_{i,-1})$ and $\bW_{i,-1} = (\bX_i, Y_{i,-1}, Y_{i,-2})$.
```

**Option C: Keep current, assume it's clear from Section 2**

**Question for user:** Which option? A, B, or C?

---

### 3.2 Optional: Reorganize Simulation Section

**Not required, but Reviewer 3 suggested better organization**

Current organization is somewhat unclear. Could reorganize as:

**Scenario 1:** CPT holds → DiD, cDiD, DICE-0 perform well
**Scenario 2:** Ignorability holds → Ign, DICE-1/2 perform well
**Scenario 3:** Neither holds exactly → Show relative performance

**Question for user:** Worth reorganizing, or just clarify the existing structure?

---

## PART 4: Empirical Application

### 4.1 Address Sign Change Issue

**File:** `paper_source/main.tex`, lines ~891-911

**Issue:** Reviewer 3 notes DICE and ignorability give opposite signs - unexplained

**Proposed addition:**

```latex
The sign difference between DICE and ignorability estimates warrants discussion. DICE estimates a positive effect while ignorability estimates negative. This pattern is consistent with DICE correcting for anticipation effects that ignorability misses: if organizations began changing practices in anticipation of affiliation (violating no anticipation), ignorability would conflate these anticipatory changes with the treatment effect. DICE's pre-period de-biasing would partially account for such violations. [Include pre-trends figure if available]
```

**Question for user:** Is this explanation reasonable, or do we need more investigation?

---

### 4.2 Add Robustness Checks

**Proposed additions:**

1. **Placebo test:** Estimate "effect" at t=-1 (should be ~0)
2. **Vary lags:** Try DICE with 1, 2, 3, 4 lagged outcomes
3. **Pre-trends figure:** Show trends before treatment

**Question for user:** How much robustness is needed? Full analysis or brief mention?

---

## PART 5: Implementation Plan

### Priority Ordering

**Must do (address all reviewers):**
1. Add critical missing citations (1.1)
2. Clarify contribution vs Chang (1.3)
3. Clarify DICE specification in simulations (3.1)

**Should do (strong improvements):**
4. Reorganize Related Work (1.2)
5. Add brief comparison with existing DML-DiD (2.2 short version)
6. Explain empirical sign change (4.1)

**Could do (nice to have):**
7. Full theoretical section on when stable bias holds (2.1)
8. Comprehensive simulation reorganization (3.2)
9. Full robustness checks (4.2)

---

## Next Steps

**For user:**
1. Review this document
2. Mark which changes to make (must/should/could)
3. Edit proposed text as desired
4. Decide on implementation order

**Once agreed:**
- I'll implement changes in git branches
- You can review diffs before merging
- Compile and verify after each major change

---

## Open Questions Summary

1. Bibliography: All citations or just reviewer-requested?
2. Related Work: Full reorganization or light edit?
3. Theoretical section: Full (2.1), brief (2.2), or neither?
4. Simulation clarification: Option A, B, or C?
5. Simulation reorganization: Full overhaul or keep current?
6. Empirical: How much detail on robustness?
7. Naive specification: Omit entirely or keep as teaching point?

**User's turn:** Edit this document with your preferences!
