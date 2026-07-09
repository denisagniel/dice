# Session Log: Sim 1 Re-run Integration, Table Fill, Callaway Naming

**Date:** 2026-07-09
**Goal:** Integrate fresh cluster simulation results, fill Sim 1 paper tables, reconcile Callaway estimator naming.

## Context / Diagnosis

The Jun 9 combined summaries were **stale**: they re-aggregated pre-fix raw
task files (Jun 3-5) that predated the DGP fix, Callaway `cluster_var` fix
(both `5c86d7d`), and the propensity-trimming fix (`8ce252a`). Symptoms in the
stale data: Callaway all-NA / 0 reps, `gIgn-lag2` RMSE ~1e12, DiD bias ~-20.

Root causes traced this session:
- Callaway NA rows were named `Callaway-...-t0.50-mr` = the **error-handler**
  label, i.e. Callaway was *throwing* every rep (pre-`5c86d7d` `cluster_var`
  collision), not returning empty G*.
- `8ce252a` (trimming) was never pushed to origin at the time, so the cluster's
  `git pull` ("Already up to date") couldn't pick it up → blow-ups persisted.

## What Was Done

### 1. Integrated fresh cluster results
- Fresh Jul 9 raw files (72 Sim1 / 90 Sim2 / 36 Sim3, 504 reps) had synced into
  a **nested** `scripts/results/results/` dir (rsync one level too deep).
- Archived 218 stale top-level files → `scripts/_stale_results_archive_20260709/`
  (non-destructive).
- Promoted the 198 fresh raw task files up to `scripts/results/`.
- Re-ran `combine_results.R` → regenerated all `*_combined_summary.rds` +
  `*_paper_table.csv` from clean data.

**Verified clean:** no blow-ups (max DICE RMSE 1.27 at zeta=0.5), Callaway
populated (504 reps), DiD bias ~-1.9 (corrected DGP).

### 2. Callaway naming reconciliation (`sim_callaway_integration.R`)
- `CallawaySimulation1` used `r$estimator` (internal default `Callaway-mean-1-mr`,
  **no threshold**) → inconsistent with Sim 3's `Callaway-%s-t%.2f-mr`, and a
  latent collision bug (>1 threshold → duplicate labels).
- Fixed to `sprintf("Callaway-%s-t%.2f-mr", method, th)`. **Applies next run.**
- NOTE: combine-script filters were verified **correct** for Sim 2/Sim 3 (0 rows
  dropped) — earlier worry about silent filtering was wrong.

### 3. Filled Sim 1 paper tables (`main.tex`)
- `tab:sim1a` (zeta=0) and `tab:sim1b` (zeta=0.1) filled with 504-rep numbers;
  both `% TODO` markers removed.
- Key story (Linear, bias): DICE gIgn-lag1 stays ~0 (0.00 -> 0.13 -> 0.34 -> 0.55
  across zeta) while Ign, Callaway, DiD diverge.

### 4. Prose update (`main.tex`, zeta=0.1 paragraph)
- Added Callaway to the narrative (degrades like ignorability as overlap drops;
  bias -1.57/-1.41 vs Ign-1 -1.43).
- Reframed RMSE claim honestly: DICE-1 RMSE 0.33 = ~6x better than DiD (1.93),
  "on par with cDiD" (0.29) rather than a clear win.

### 5. .gitignore
- Added rules for `scripts/results/*.rds|*.csv`, nested `results/`, logs, and the
  stale archive (repo tracks no results files; keeps clutter out of git status).

## Verification
- LaTeX compiles clean, 38 pages (xelatex at `/Library/TeX/texbin/`; note `timeout`
  is unavailable on this macOS sandbox and `xelatex` is not on the default PATH).

## Open Questions / Remaining
1. **Callaway coverage is NaN** (dashes in tables) — runs used `bootstrap = FALSE`.
   Needs a bootstrap re-run for Callaway CIs, or a caption/footnote noting absence.
2. **Callaway-mean-S thin coverage** in Sim 1 (min_n 225/504 at some cells) — G*
   empties on ~half the reps. Report effective n / footnote rather than silently
   averaging survivors.
3. **Supplement appendix tables** (zeta=0.3, 0.5) not yet updated with fresh data.
4. Next Sim 1 run will emit the new Callaway label; `combine_results.R` Sim 1
   path has no name filter so it is unaffected, but double-check any downstream
   consumers expecting `Callaway-mean-1-mr`.
