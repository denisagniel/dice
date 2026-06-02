# MEMORY.md -- DICE Paper Revision

*Cross-session memory for the DICE paper revision project. Keep concise — first 200 lines loaded every session.*

---

## Project Context

**Paper:** "Beyond parallel trends: unifying difference-in-differences, ignorability estimators, and synthetic controls"
**Status:** Revise & Resubmit to JASA (JASA-T&M-2024-0333)
**Key Innovation:** Stable bias assumption that bridges DiD and ignorability by conditioning on lagged outcomes

---

## Critical Reviewer Feedback

### Reviewer 1 (Supportive but wants clarifications)
- Need more literature: Chang (2020) DML-DiD, Local Projections-DiD (NBER w31184), Synthetic Learner
- Clarify cDiD comparison: conditioning sets differ (X_i vs X_i, Y_{i0})
- Synthetic control connection awkward — consider dropping or strengthening
- Want conceptual diagram showing relationship between estimators
- Minor: nomenclature inconsistency (DICE vs "Generalized DiD")

### Reviewer 2 (Major theoretical concerns)
- **Core issue:** Stable bias assumption may not hold in typical models
- **Counterexample 1:** Selection on past outcomes → assumption fails
- **Counterexample 2:** Latent heterogeneity → assumption fails
- Only one simulation (sim 2) is relevant; sim 1 is ad hoc
- Empirical application: no anticipation assumption may be violated
- **Verdict:** Estimator can be reasonable but results may not be robust

### Strategic Implications
- Must address theoretical concerns head-on (not dismiss them)
- Need to clarify when/why stable bias is more plausible than alternatives
- Simulation redesign needed: three clear scenarios (CPT holds, ignorability holds, neither holds)
- Literature review must cover 2+ year gap

---

## Technical Details

### File Structure
- Main source: `paper_source/main.tex` (~4000 lines)
- Supplement: `paper_source/supplement.tex`
- Bibliography: `paper_source/did-bib.bib`
- Figures: `paper_source/plots/`
- Review materials: `jasa-review/*.pdf`

### Key Assumptions in Paper
1. Consistency
2. No anticipation
3. Positivity (on W_{i0})
4. **Stable bias** (the controversial one)

### Identification Formula (DICE)
```
τ^DICE = E(Y_i1 | A_i=1) - E{E(Y_i1 | W_{i0}, A_i=0) | A_i=1}
        - [E(Y_i0 | A_i=1) - E{E(Y_i0 | W_{i,-1}, A_i=0) | A_i=1}]
```

Where W_{i0} includes **lagged outcomes** up to t=0 (key difference from standard DiD)

---

## Literature to Incorporate

### Definitely cite
- Chang (2020): Double/debiased ML for DiD (in Causal ML textbook at causalml-book.org, Ch. 16)
- Local Projections-DiD: www.nber.org/papers/w31184
- Synthetic Learner: https://doi.org/10.1016/j.jeconom.2022.07.006
- Kellogg, Mogstad, Pouliot, & Torgovitsky (2021): Combining matching and synthetic control
- Arkhangelsky, Imbens, Lei, & Luo (2023): Design-robust estimators (arXiv:2107.13737)

### Check relevance
- Cattaneo, Keele, Titiunik, & Vazquez-Bare (2021): Regression discontinuity in time
- Mora & Reggio (2019): Alternative DiD with pretreatment periods
- Ding & Li (2019): Bracketing relationship (Political Analysis 27(4))
- Roth, Sant'Anna, Bilinski, & Poe (2023): Recent DiD synthesis (arXiv:2201.01194)

---

## Decisions & Learnings

### [LEARN] Tags appear here as we discover things

*This section will accumulate as we work through the revision*

---

## Next Steps

1. **Phase 1:** Literature review (2024-2026 papers)
2. **Phase 2:** Theoretical response to Reviewer 2 counterexamples
3. **Phase 3:** Simulation redesign
4. **Phase 4:** Manuscript revision (intro, positioning, empirical app)
5. **Phase 5:** Response letter to reviewers

---

*Last updated: [Auto-populated by workflow]*
