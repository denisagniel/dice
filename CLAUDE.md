# CLAUDE.MD -- DICE Paper Revision Project

**Project:** Difference in Causal Estimators (DICE) Paper Revision for JASA
**Authors:** Denis Agniel, Max Rubinstein, Jessie Coe, Maria DeYoreo
**Status:** Revise & Resubmit to Journal of the American Statistical Association
**Submission ID:** JASA-T&M-2024-0333

---

## Project Overview

This paper proposes DICE (Difference in Causal Estimators), a unified framework for causal inference in panel data that bridges difference-in-differences and ignorability estimators through a "stable bias assumption." The paper received a revise & resubmit decision from JASA with substantive reviewer feedback requiring:

1. **Positioning and literature review**: Address gaps in recent DiD literature (2024-2026), including Double ML for DiD, Local Projections-DiD, Synthetic Learner, and related work
2. **Theoretical concerns**: Address reviewer skepticism about the stable bias assumption's validity in common data-generating processes
3. **Methodological improvements**: Enhance simulations and empirical application
4. **Clarity and presentation**: Improve conceptual exposition and address minor issues

---

## Core Principles

- **Plan first** -- enter plan mode before non-trivial tasks; save plans to `quality_reports/plans/`
- **Verify after** -- compile LaTeX and confirm output at the end of every task
- **Quality gates** -- nothing ships below 80/100
- **[LEARN] tags** -- when corrected, save `[LEARN:category] wrong → right` to MEMORY.md
- **Research rigor** -- all claims must be verifiable; simulations must be reproducible

---

## Folder Structure

```
dice/
├── CLAUDE.MD                        # This file
├── .claude/                         # Rules, skills, agents, hooks
├── paper_source/                    # Extracted LaTeX source files
│   ├── main.tex                     # Main manuscript
│   ├── supplement.tex               # Supplementary materials
│   ├── examples.tex                 # Examples section
│   ├── did-bib.bib                  # Bibliography
│   ├── plots/                       # Figures
│   └── JASA_template_2021/          # JASA template files
├── jasa-review/                     # Review materials
│   ├── JASA Review.pdf              # Reviewer 1 comments
│   ├── report_dice.pdf              # Reviewer 2 comments
│   └── JASA_2024_0333_rr.pdf        # Editor decision letter
├── quality_reports/                 # Plans, session logs
├── explorations/                    # Research sandbox for new ideas
├── scripts/                         # R analysis scripts
└── templates/                       # Session log templates
```

---

## Current Task: Paper Revision

### Key Reviewer Concerns

**Reviewer 1 (mostly positive):**
- Additional relevant literature (Chang 2020 DML-DiD, Local Projections-DiD, Synthetic Learner)
- Clarify comparison with cDiD
- Clarify contributions vs existing work
- Connection to synthetic control method needs work
- Minor: conceptual diagram would help, nomenclature issues

**Reviewer 2 (major theoretical concerns):**
- Stable bias assumption (Assumption 4) may not hold in typical models
- Provides counterexamples showing assumption fails with:
  - Selection based on past outcomes
  - Latent heterogeneity
- Questions whether results are robust enough for real applications
- Simulation setup needs improvement (clearer scenarios)
- Empirical application concerns (no anticipation assumption may be violated)

**Editor:** Revise & resubmit with thorough response to theoretical concerns

---

## Commands

```bash
# Compile LaTeX (from paper_source directory)
cd paper_source && xelatex -interaction=nonstopmode main.tex
bibtex main
xelatex -interaction=nonstopmode main.tex
xelatex -interaction=nonstopmode main.tex

# Quality score (when implemented)
python scripts/quality_score.py paper_source/main.tex
```

---

## Quality Thresholds

| Score | Gate | Meaning |
|-------|------|---------|
| 80 | Commit | Good enough to save |
| 90 | Submission | Ready for resubmission |
| 95 | Excellence | Aspirational |

---

## Skills Quick Reference

| Command | What It Does |
|---------|-------------|
| `/compile-latex [file]` | 3-pass LaTeX + bibtex |
| `/proofread [file]` | Grammar/typo review |
| `/review-paper [file]` | Manuscript review |
| `/validate-bib` | Cross-reference citations |
| `/lit-review [topic]` | Literature search + synthesis |
| `/research-ideation [topic]` | Research questions + strategies |
| `/interview-me [topic]` | Interactive research interview |
| `/data-analysis [dataset]` | End-to-end R analysis |

---

## Paper Files

| File | Purpose | Status |
|------|---------|--------|
| `main.tex` | Main manuscript (~4000 lines) | Needs revision |
| `supplement.tex` | Supplementary materials | Needs revision |
| `examples.tex` | Examples section | May need expansion |
| `did-bib.bib` | Bibliography | Needs updating (2024-2026 papers) |

---

## Immediate Next Steps

1. **Literature review**: Identify and incorporate 2024-2026 papers
2. **Theoretical response**: Address stable bias assumption concerns
3. **Simulation improvements**: Redesign to address reviewer concerns
4. **Empirical application**: Address anticipation concerns or provide robustness checks
5. **Positioning**: Clarify contribution relative to existing work

---

## Notes

- Original submission was JASA-T&M-2024-0333
- Paper has been "languishing" for ~2 years since initial submission
- Need to account for literature developments in that gap
- Reviewers are generally supportive but have substantive concerns
- Response must be thorough and address theoretical concerns head-on
