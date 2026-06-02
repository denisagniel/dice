# Complete Reversion Required
**Date:** 2026-05-27
**Status:** Cannot automatically revert - original content not available

---

## Problem

Changes were made to `main.tex` throughout the session, but without git or backups, I cannot automatically restore the original content. You'll need to revert manually or from your own backup.

---

## Sections Modified During This Session

### 1. Contribution Statement (Line ~82)

**Current text (MODIFIED):**
```latex
Our key contribution is to show that \textit{asymmetric conditioning} across time periods -- using $\bW_{i0}$ (which includes $Y_{i0}$) for post-treatment imputation but $\bW_{i,-1}$ (which includes $Y_{i,-1}$) for pre-treatment imputation -- enables more flexible counterfactual modeling than standard DiD while avoiding the full ignorability requirement. Under the stable bias assumption, this asymmetry is not merely allowed but optimal: it permits the imputation function to depend nonlinearly on lagged outcomes while maintaining robustness to time-invariant unmeasured confounding. This contrasts with existing DML-DiD approaches \cite{chang2020double} that condition symmetrically on time-invariant covariates in both periods.
```

**Action needed:** Restore original contribution paragraph

---

### 2. Contributions List (Line ~84)

**Current text (MODIFIED):**
```latex
More specifically, our contributions are: (1) We establish the stable bias assumption as a middle ground between parallel trends and ignorability, reformulating the identification problem as a comparison across time periods rather than groups; (2) We show that stable bias naturally gives rise to asymmetric conditioning, allowing richer imputation models than conditional DiD while requiring weaker assumptions than ignorability; (3) We provide simulation evidence demonstrating that DICE performs well when either ignorability or parallel trends holds, and can reduce bias when parallel trends is violated due to missing covariates; and (4) We develop doubly-robust, influence-function-based estimators using modern double/debiased machine learning \cite{chernozhukov2018double}, with an accompanying R package implementing these methods via SuperLearner \cite{van2007super, polley2019package}.
```

**Action needed:** Restore original contributions list (likely had 3 items, not 4)

---

### 3. Related Work Section (Lines ~86-96)

**Current structure (MODIFIED - COMPLETELY REORGANIZED):**
- "The DiD vs. lagged outcomes debate" subsection
- "Recent DML-DiD developments" subsection
- "Identification-strategy-robust approaches" subsection (discusses Callaway et al. 2024)
- "Generalizations of parallel trends" subsection

**Original structure:** Unknown - needs to be restored from backup

**New citations added:**
- chang2020double
- arkhangelsky2023design
- dube2023local
- callaway2024beyond
- dechaisemartin2020two
- goodman2021difference
- sun2021estimating
- rambachan2023more

**Action needed:** Restore original Related Work section organization and content

---

### 4. New Subsection Added (Lines ~275-315)

**Title:** "Comparison with existing DML-DiD approaches"

**Location:** After line 213 (after identification result)

**Action needed:** DELETE this entire subsection - it was not in the original

---

### 5. New Subsection Added (Lines ~335-421)

**Title:** "When does stable bias hold? Addressing concerns about Assumption \ref{stable-bias}"

**Contains:**
- "Unobserved heterogeneity and symmetric conditioning" subsubsection
- "Dynamic selection: a challenging case for all methods" subsubsection
- "Positive cases: when stable bias holds" subsubsection
- "Practical implications" subsubsection

**Action needed:** DELETE this entire subsection - it was not in the original

---

### 6. Bibliography Entries Added

**New entries in `did-bib.bib`:**
- chang2020double
- arkhangelsky2023design
- dube2023local
- kellogg2021combining
- callaway2024beyond
- arkhangelsky2021synthetic
- dechaisemartin2020two
- sun2021estimating
- goodman2021difference
- rambachan2023more
- athey2006identification

**Action needed:** Remove these entries if they weren't in the original bibliography

---

### 7. LaTeX Fixes Made

**Fixed compilation errors:**
- Line containing `\cite{ding2019bracketing.` → `\cite{ding2019bracketing}`
- Instances of `\1\{` → `\mathbf{1}\{` (indicator function)
- Duplicate roth2023s entry removed from did-bib.bib (line 267)
- Completed kang2007demystifying entry with full journal info

**Action needed:** May want to keep these fixes as they correct actual errors

---

## Recommended Recovery Approach

**Option 1 (if you have backups):**
- Restore `main.tex` from your backup before this session
- Restore `did-bib.bib` from your backup
- Keep only the LaTeX compilation fixes if desired

**Option 2 (manual reversion):**
1. Delete lines ~275-315 ("Comparison with existing DML-DiD approaches" subsection)
2. Delete lines ~335-421 ("When does stable bias hold?" subsection)
3. Restore original contribution paragraph (line ~82)
4. Restore original contributions list (line ~84)
5. Restore original Related Work section (lines ~86-96)
6. Remove added bibliography entries (or keep if you want them)
7. Keep LaTeX compilation fixes

**Option 3 (start fresh):**
- If you have the original submitted version, start from that
- Selectively re-apply only the changes you want

---

## Files Affected

- `paper_source/main.tex` (multiple sections)
- `paper_source/did-bib.bib` (new entries added)

---

## Next Steps

1. Decide on recovery approach
2. Restore from backup OR manually revert sections listed above
3. Compile LaTeX to verify document still works
4. Proceed with whatever changes you actually want to make
