# Suggested Edits: Remove Naive Specification Discussion
**Date:** 2026-05-27
**Status:** REVERTED - `main.tex` restored to original state. Apply edits below manually.
**Rationale:** Present DICE with correct specification only, without discussing failed naive approaches

---

## Change 1: Theoretical Section (lines ~341-361)

**Location:** `paper_source/main.tex`, subsection "Unobserved heterogeneity and symmetric conditioning"

**Current text (lines 341-361):**
```latex
Consider a simple one-way fixed effects model with unobserved heterogeneity:
\begin{align*}
    Y_{it}(0) = \alpha_i + \epsilon_{it}
\end{align*}
where $\alpha_i \sim P_\alpha$ and $\epsilon_{it} \sim P_\epsilon$ with $E(\epsilon_{it}) = 0$, independent of $\alpha_i$ and $A_i$. Suppose treatment selection depends on the fixed effect: $A_i = \mathbf{1}\{\alpha_i \geq \nu\}$ for some threshold $\nu$.

In this setting, stable bias holds when we construct $\bW_{i0}$ and $\bW_{i,-1}$ with the same structure, just shifted by one time period. Following the construction in Section \ref{preliminaries-section}, we specify:
\begin{align*}
    \bW_{i,-1} &= \{\bX_i, Y_{i,-k-1}, Y_{i,-k}, \ldots, Y_{i,-1}\} \\
    \bW_{i0} &= \{\bX_i, Y_{i,-k}, Y_{i,-k+1}, \ldots, Y_{i0}\}
\end{align*}
Both conditioning sets include $k+1$ lagged outcomes (plus time-invariant covariates $\bX_i$), with $\bW_{i0}$ shifted one period forward from $\bW_{i,-1}$. As $k$ increases, both
\begin{align*}
    E(\alpha_i | \bW_{i0}, A_i = a) \quad \text{and} \quad E(\alpha_i | \bW_{i,-1}, A_i = a)
\end{align*}
converge to $\alpha_i$, ensuring that the conditional biases stabilize:
\begin{align*}
    \lim_{k \to \infty} \left|E[\alpha_i | \bW_{i0}, A_i = 1] - E[\alpha_i | \bW_{i0}, A_i = 0] - \{E[\alpha_i | \bW_{i,-1}, A_i = 1] - E[\alpha_i | \bW_{i,-1}, A_i = 0]\}\right| = 0.
\end{align*}

This is a key feature of the DICE framework: conditioning sets have the same structure across time periods, differing only by their temporal shift. This ensures that each conditioning set provides comparable information about unobserved confounders like $\alpha_i$.
```

**Suggested replacement:**
Keep the same text. The current version (after my edits) is actually fine - it presents the correct approach directly without the naive specification discussion.

**OR, if you want to revert to original draft which HAD the naive discussion:**

Original draft had lines 16-22:
```latex
If we naively specify $\bW_{i0} = Y_{i0}$ and $\bW_{i,-1} = Y_{i,-1}$, then stable bias may fail because:
\begin{align*}
    E(\alpha_i | Y_{i0}, A_i = a) \neq E(\alpha_i | Y_{i,-1}, A_i = a)
\end{align*}
for $a \in \{0,1\}$. Conditioning on a single outcome at time $t=0$ provides different information about $\alpha_i$ than conditioning on a single outcome at time $t=-1$.

However, this failure arises from \emph{asymmetric} conditioning across time periods. The solution is to specify $\bW_{i0}$ and $\bW_{i,-1}$ \emph{symmetrically} -- that is, to include the same number and functional form of lagged outcomes in each, just shifted by one time period. For example:
```

To remove naive discussion: Delete those lines and replace "The solution is" with "In this setting, stable bias holds when we construct".

---

## Change 2: Simulation Section (line ~799)

**Location:** `paper_source/main.tex`, itemized list of estimators

**Current text (line 799):**
```latex
\item Three implementations of DICE: DICE-1 uses conditioning sets $\bW_{i0} = (\bX_i, Y_{i,-1}, Y_{i0})$ and $\bW_{i,-1} = (\bX_i, Y_{i,-2}, Y_{i,-1})$; DICE-2 uses $\bW_{i0} = (\bX_i, Y_{i,-2}, Y_{i,-1}, Y_{i0})$ and $\bW_{i,-1} = (\bX_i, Y_{i,-3}, Y_{i,-2}, Y_{i,-1})$; and DICE-0 uses only time-invariant covariates $\bW_{it} = \bX_i$. Note that DICE-1 and DICE-2 follow the structure from Section \ref{preliminaries-section}: the conditioning sets have the same structure, with $\bW_{i0}$ shifted one period forward from $\bW_{i,-1}$. The DICE-0 estimator is similar to the estimator in \cite{callaway2021difference} and \cite{sant2020doubly} but using machine learning models instead of parametric models.
```

**Original text (before my edits):**
```latex
\item Three implementations of DICE: one where we control for only one pre-period outcome (DICE-1) -- $\bW_{it} = (\bX_i, Y_{it})$ -- one where we control for two pre-period outcomes (DICE-2) -- $\bW_{it} = (\bX_i, Y_{it}, Y_{it-1})$ -- and one where we only use time-invariant covariates (DICE-0) -- $\bW_{it} = \bX_i$. The DICE-0 estimator is similar to the estimator in \cite{callaway2021difference} and \cite{sant2020doubly} but using machine learning models instead of parametric models.
```

**Issue:** The original notation $\bW_{it} = (\bX_i, Y_{it})$ is ambiguous - it's not clear that this creates overlapping windows when applied at different times.

**Suggested edit:** Either:
- (A) Keep current explicit version showing the overlapping structure
- (B) Use notation $\bW_{it} = (\bX_i, Y_{it}, Y_{it-1}, \ldots, Y_{it-k})$ and explicitly state "which creates overlapping windows when applied at $t=0$ and $t=-1$"
- (C) Revert to original and add clarifying note

**Recommendation:** Keep the current explicit version (option A) - it's clearer and consistent with the formal definition in line 170.

---

## Summary: Two Edits to Make

### Edit 1: Theory Section (lines ~347-361)

**Find this text:**
```
If we naively specify $\bW_{i0} = Y_{i0}$ and $\bW_{i,-1} = Y_{i,-1}$, then stable bias may fail because:
\begin{align*}
    E(\alpha_i | Y_{i0}, A_i = a) \neq E(\alpha_i | Y_{i,-1}, A_i = a)
\end{align*}
for $a \in \{0,1\}$. Conditioning on a single outcome at time $t=0$ provides different information about $\alpha_i$ than conditioning on a single outcome at time $t=-1$.

However, this failure arises from \emph{asymmetric} conditioning across time periods. The solution is to specify $\bW_{i0}$ and $\bW_{i,-1}$ \emph{symmetrically} -- that is, to include the same number and functional form of lagged outcomes in each, just shifted by one time period. For example:
```

**Replace with:**
```
In this setting, stable bias holds when we construct $\bW_{i0}$ and $\bW_{i,-1}$ with the same structure, just shifted by one time period. Following the construction in Section \ref{preliminaries-section}, we specify:
```

Also change "so the biases converge:" to "ensuring that the conditional biases stabilize:"

And change final paragraph from:
```
This example illustrates an important practical point: \textbf{stable bias requires symmetric conditioning structure across time periods}. If $\bW_{i0}$ includes $Y_{i0}$ and two lags, then $\bW_{i,-1}$ should include $Y_{i,-1}$ and two lags at corresponding time points. This is a feature of the DICE framework: it makes explicit the requirement that conditioning sets must be consistently specified across time.
```

To:
```
This is a key feature of the DICE framework: conditioning sets have the same structure across time periods, differing only by their temporal shift. This ensures that each conditioning set provides comparable information about unobserved confounders like $\alpha_i$.
```

### Edit 2: Simulation Section (line ~799)

**Find this text:**
```
\item Three implementations of DICE: one where we control for only one pre-period outcome (DICE-1) -- $\bW_{it} = (\bX_i, Y_{it})$ -- one where we control for two pre-period outcomes (DICE-2) -- $\bW_{it} = (\bX_i, Y_{it}, Y_{it-1})$ -- and one where we only use time-invariant covariates (DICE-0) -- $\bW_{it} = \bX_i$. The DICE-0 estimator is similar to the estimator in \cite{callaway2021difference} and \cite{sant2020doubly} but using machine learning models instead of parametric models.
```

**Replace with:**
```
\item Three implementations of DICE: DICE-1 uses conditioning sets $\bW_{i0} = (\bX_i, Y_{i,-1}, Y_{i0})$ and $\bW_{i,-1} = (\bX_i, Y_{i,-2}, Y_{i,-1})$; DICE-2 uses $\bW_{i0} = (\bX_i, Y_{i,-2}, Y_{i,-1}, Y_{i0})$ and $\bW_{i,-1} = (\bX_i, Y_{i,-3}, Y_{i,-2}, Y_{i,-1})$; and DICE-0 uses only time-invariant covariates $\bW_{it} = \bX_i$. Note that DICE-1 and DICE-2 follow the structure from Section \ref{preliminaries-section}: the conditioning sets have the same structure, with $\bW_{i0}$ shifted one period forward from $\bW_{i,-1}$. The DICE-0 estimator is similar to the estimator in \cite{callaway2021difference} and \cite{sant2020doubly} but using machine learning models instead of parametric models.
```

---

## Verification Checklist

After making changes:
- [ ] Compile LaTeX: `cd paper_source && xelatex main.tex`
- [ ] Check no errors introduced
- [ ] Verify cross-references work (Section \ref{preliminaries-section})
- [ ] Confirm mathematical notation consistent throughout
- [ ] Run bibtex and recompile if needed
