# Session Log: Phase 1 - Critical Foundations
**Date:** 2026-05-26
**Status:** In Progress

## Goal
Implement Phase 1 of DICE paper revision: Critical Foundations (3 tasks)
- Address Reviewer 2's theoretical counterexamples
- Integrate missing 2024-2026 literature
- Clarify core contribution vs existing DML-DiD

## Strategic Decisions Confirmed
- Synthetic control: Minimize to single paragraph (Option C)
- Limitations: Transparent acknowledgment (Option A)
- Title: "Difference in Causal Estimators: Unifying DiD and ignorability via stable bias"
- Scope: Phase 1 only

## Approach
1. Start with counterexample exploration (Task 1.1) - most critical
2. Add missing literature (Task 1.2)
3. Clarify contribution positioning (Task 1.3)
4. Verify LaTeX compilation after each major change

## Progress Log

### 2026-05-26 Initial Setup
- Session log created
- Strategic decisions confirmed with user
- Beginning Task 1.1: Theoretical response to counterexamples

### Task 1.1: Counterexample Analysis (In Progress)
**Created exploration folder:** `explorations/2026-05-26_stable-bias-counterexamples/`

**Counterexample 1 (Unobserved heterogeneity):**
- Analyzed Reviewer 2's one-way fixed effects example
- KEY INSIGHT: Failure comes from asymmetric conditioning (1 outcome at t=0 vs 1 outcome at t=-1)
- RESOLUTION: Use symmetric conditioning - same number of lags in W_{i,0} and W_{i,-1}
- As k→∞, both conditioning sets provide equally good estimates of α_i
- This is actually a STRENGTH: DICE makes conditioning requirements explicit

**Counterexample 2 (Dynamic selection on Y_{i,0}):**
- Selection purely on Y_{i,0} creates truncation bias in pre-period
- CRITICAL: Standard DiD ALSO fails in this scenario (parallel trends violated)
- This is a fundamentally hard identification problem for ALL methods
- Not DICE-specific - shared challenge across causal inference approaches
- Rare in practice (selection typically on trends/history, not single level)

**New subsection drafted and integrated:**
- Comprehensive response covering both counterexamples
- Transparent acknowledgment of limitations
- Shows when stable bias holds (3 positive cases)
- Practical recommendations for researchers
- Integrated into main.tex after line 290 (now lines 291-387)
- **VERIFICATION:** LaTeX compiles successfully (39 pages, no errors)

**KEY DESIGN DECISION:** Used transparent acknowledgment strategy (Option A)
- Honest about when assumptions fail
- Shows these are shared challenges across methods
- Positions DICE as more explicit about requirements

### Task 1.1: COMPLETE ✓

---

### Task 1.2: Literature Integration (COMPLETE ✓)
**Goal:** Add 4 must-cite papers explicitly requested by reviewers

**Papers added to did-bib.bib:**
1. Chang (2020) - Double/debiased ML for DiD
2. Arkhangelsky et al. (2023) - Design-robust two-way FE (arXiv:2107.13737)
3. Dube et al. (2023) - Local Projections-DiD (NBER w31184)
4. Kellogg et al. (2021) - Combining matching and SC (JASA)

**Related Work section reorganized** (lines 84-96 → new structure):
- **DiD vs lagged outcomes debate:** Positions DICE in the Angrist/Ding & Li context
- **Recent DML-DiD developments:** Chang, Arkhangelsky, Local Proj-DiD with clear differentiation
- **KEY ADDITION:** Explicit statement of what DICE adds - "asymmetric conditioning"
- **Generalizations of PT:** Park, Ban (streamlined)
- **Synthetic control methods:** Single focused paragraph on Kellogg et al.
- **Regression to mean:** Daw & Hatfield, Ham & Miratrix

**Fixed bibliography issues:**
- Removed duplicate roth2023s entry
- Completed kang2007demystifying entry

**VERIFICATION:** LaTeX + bibtex compiles successfully (41 pages, no errors)

---

### Task 1.3: Clarify Core Contribution (MOSTLY COMPLETE ✓)
**Goal:** Make asymmetric conditioning THE story

**Contribution statement rewritten** (line 82):
- NOW LEADS with asymmetric conditioning as the key insight
- Specific: "Using W_{i0} (includes Y_{i0}) for post, W_{i,-1} (includes Y_{i,-1}) for pre"
- Positions relative to Chang (2020) DML-DiD explicitly
- Four specific contributions instead of vague "threefold"

**New subsection added:** "Comparison with existing DML-DiD approaches"
- Inserted before "Understanding the stable bias assumption" subsection
- Mathematical comparison: symmetric vs asymmetric conditioning
- Shows why asymmetry matters (3 key benefits)
- Explicit imputation function comparison
- Clear differentiation from Chang (2020), Arkhangelsky et al.

**VERIFICATION:** LaTeX compiles successfully (43 pages, no errors)

**REMAINING:** Conceptual diagram (Figure showing timeline with asymmetric conditioning)
- Timeline: t=-1, t=0, t=1
- For Y_1(0): condition on {X, Y_0}
- For Y_0: condition on {X, Y_{-1}}
- Why asymmetry matters

---

---

## Extended Literature Review (Post Phase 1)

**User request:** More thorough literature review to ensure no missing relevant papers

**Key find:** Callaway et al. (2024) "Beyond Parallel Trends" (arXiv:2511.21977)
- **HIGH RELEVANCE:** Also unifies DiD and ignorability
- **Approach:** Identification-strategy-robust via matching on pre-treatment outcomes
- **Complementary to DICE:** Different method (matching vs imputation), different assumptions

**Added 7 high-priority papers:**
1. Callaway et al. (2024) - Beyond Parallel Trends ⭐ MUST DISCUSS
2. Arkhangelsky et al. (2021) - Synthetic DiD (AER)
3. de Chaisemartin & D'Haultfœuille (2020) - Two-way FE issues (AER)
4. Sun & Abraham (2021) - Dynamic treatment effects (JoE)
5. Goodman-Bacon (2021) - Variation in treatment timing (JoE)
6. Rambachan & Roth (2023) - More credible parallel trends (ReStud)
7. Athey & Imbens (2006) - Change-in-changes (Econometrica)

**Next step:** Integrate Callaway et al. (2024) into Related Work with proper positioning

---

## Phase 1 Summary

### Completed:
✓ Task 1.1: Counterexample analysis (new subsection + exploration folder)
✓ Task 1.2: Literature integration (4 papers + reorganized Related Work)
✓ Task 1.3: Core contribution clarity (rewritten intro + DML comparison)

### Verification:
- **LaTeX compiles:** 43 pages, no errors
- **Bibliography:** All new citations working
- **Content added:** ~6 pages of new material

### Still needed for Phase 1:
- Conceptual diagram (can be deferred or done as separate task)
