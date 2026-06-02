# Explorations Folder

This is a **structured sandbox** for experimental research work — trying out new ideas, running quick analyses, testing alternative approaches.

## Purpose

Use this folder for:
- Testing theoretical arguments before adding to main paper
- Exploring alternative simulation designs
- Quick literature checks
- Proof-of-concept code
- "What if..." investigations

## Workflow

### Fast-track mode (60/100 quality threshold)
- Focus on speed and exploration, not polish
- Simpler orchestrator: implement → verify → score → done
- No multi-round reviews
- Graduate promising work to main project

### Structure
```
explorations/
├── 2026-05-26_stable-bias-counterexamples/
│   ├── README.md
│   ├── analysis.R
│   └── notes.md
├── 2026-05-27_lit-review-dml-did/
│   └── ...
└── ARCHIVE/
    └── (graduated or abandoned explorations)
```

### Lifecycle
1. **Create**: New dated folder for each exploration
2. **Work**: Fast iteration with lightweight quality checks
3. **Graduate**: Move to main project if valuable
4. **Archive**: Move to ARCHIVE/ if completed or abandoned

## Rules

- See `.claude/rules/exploration-folder-protocol.md` for details
- See `.claude/rules/exploration-fast-track.md` for workflow
- Date-prefixed folders: `YYYY-MM-DD_description/`
- Each exploration has its own README.md

## Examples

### Good explorations
- "Does stable bias hold under AR(1) outcomes?"
- "Simulation power analysis for three-scenario design"
- "Quick check: what does Chang (2020) Ch 16 cover?"

### Not for explorations (use main project)
- Final manuscript edits
- Definitive simulation studies
- Production figures
- Anything going in the submission

---

*This folder uses the fast-track workflow: quick, iterative, experimental.*
