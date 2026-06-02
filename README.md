# DICE Paper Revision Project

**Beyond parallel trends: unifying difference-in-differences, ignorability estimators, and synthetic controls**

## Overview

This repository contains the materials for revising the DICE (Difference in Causal Estimators) paper for resubmission to the Journal of the American Statistical Association (JASA).

**Status:** Revise & Resubmit (JASA-T&M-2024-0333)

## What is DICE?

DICE proposes a unified framework for causal inference in panel data that bridges:
- Difference-in-differences (DiD) estimators
- Ignorability estimators
- Synthetic control methods

The key innovation is the **stable bias assumption**, which generalizes conditional parallel trends by:
- Reformulating the assumption as a comparison of time periods (not groups)
- Allowing conditioning on prior outcomes
- Enabling double/debiased machine learning estimation

## Reviewer Feedback Summary

### Main Concerns
1. **Literature gaps**: Need to incorporate 2024-2026 developments (DML-DiD, Local Projections-DiD, etc.)
2. **Theoretical validity**: Reviewer skepticism about stable bias assumption holding in practice
3. **Simulation design**: Need clearer scenarios and more transparent presentation
4. **Positioning**: Clarify contribution relative to existing doubly-robust estimators

### Next Steps
- [ ] Comprehensive literature review (2024-2026)
- [ ] Theoretical response to counterexamples
- [ ] Simulation redesign
- [ ] Empirical application refinement
- [ ] Clarity improvements throughout

## Project Structure

```
dice/
├── paper_source/           # LaTeX source files
│   ├── main.tex           # Main manuscript
│   ├── supplement.tex     # Supplement
│   └── plots/             # Figures
├── jasa-review/           # Reviewer feedback
├── .claude/               # Workflow infrastructure
│   ├── agents/            # Specialized review agents
│   ├── rules/             # Workflow rules
│   ├── skills/            # Reusable skills
│   └── hooks/             # Automation hooks
├── explorations/          # Research sandbox
├── scripts/               # Analysis scripts
└── quality_reports/       # Session logs and plans
```

## Workflow

This project uses the academic research workflow from [claude-code-my-workflow](https://psantanna.com/claude-code-my-workflow/). Key features:

- **Plan-first workflow**: Enter plan mode for non-trivial tasks
- **Specialized agents**: Proofreader, domain reviewer, R reviewer
- **Quality gates**: 80/90/95 scoring thresholds
- **Research exploration**: Structured sandbox for experimental work
- **Session logging**: Track decisions and progress

## Getting Started

1. Review `CLAUDE.md` for project overview
2. Read reviewer feedback in `jasa-review/`
3. Check `.claude/WORKFLOW_QUICK_REF.md` for workflow guide
4. Start with: "I'm ready to work on the DICE paper revision. What should we tackle first?"

## Authors

- Denis Agniel
- Max Rubinstein
- Jessie Coe
- Maria DeYoreo

## License

[Add license information]
