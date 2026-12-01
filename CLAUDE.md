# CLAUDE.MD -- DICE Paper (new submission to Biometrika)

**Project:** Difference in Causal Estimators (DICE)
**Authors:** Denis Agniel, Max Rubinstein, Jessie Coe, Maria DeYoreo
**Status:** Rejected at JASA (JASA-T&M-2024-0333, 2024-07-08; three referees and the AE). Rebuilding for a new
submission to Biometrika.
**Story and outline:** `paper_source/story.md`, `paper_source/outline.md` (approved 2026-12-01)
**Plan:** `quality_reports/plans/2026-12-01_biometrika-revision-plan.md`

---

## Project Overview

DICE identifies the ATT under a "stable bias" assumption: the bias of a lagged-outcome ignorability estimand equals that
of its analogue on a window shifted back one period. The contribution is identification only; estimation is standard
cross-fit DML. The new version leads with sufficient conditions (TWFE with selection on latent effects; stationary
Gaussian noise with selection on latent effects and interior lags, where parallel trends and ignorability both fail)
and states the boundary (selection on the latest pre-period outcome breaks stable bias).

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
│   ├── JASA Review.pdf              # Referee 1
│   ├── report_dice.pdf              # Referee 2 (counterexamples)
│   ├── JASA_2024_0333_rr.pdf        # Referee 3
│   └── FW ... Decision ....pdf      # Rejection letter + AE report
├── quality_reports/                 # Plans, session logs
├── explorations/                    # Research sandbox for new ideas
├── scripts/                         # R analysis scripts
└── templates/                       # Session log templates
```

---

## Current Task

Follow the approved plan (`quality_reports/plans/2026-12-01_biometrika-revision-plan.md`). Decisions to date are in
`quality_reports/plans/2026-11-30_resubmission-decisions.md`. Theory drafts and verification scripts are in
`explorations/2026-11-30_sb-gaussian-latent/`; reviews in `quality_reports/reviews/`.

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

## Notes

- JASA AE's rejection reasons: stable bias "rules out dynamic selection"; estimator "lifted" from the DR literature.
- The Medicare data used in the old application are no longer accessible; new illustrations are county Medicaid
  expansion (main) and Opportunity Zones (supplement).
