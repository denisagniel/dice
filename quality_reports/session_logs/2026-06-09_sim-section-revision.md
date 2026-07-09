# Session Log: Simulation Section Revision

**Date:** 2026-06-09
**Goal:** Implement plan to revise simulation section for JASA R&R
**Commit:** 5c86d7d

## What Was Done

### 1. Fixed Sim 1 DGP (run_sim1_csa.R)
- **Time coefficients**: Changed from arbitrary (0.25, 1, 1.75, 3, 3.5) for t=0,...,4 to `0.1*t` = (0.1, 0.2, 0.3, 0.4) for t=1,...,4, matching paper description
- **freg intercept**: 210 → 205 (paper says 205)
- **fps coefficients**: `-0.25*W3 - 0.1*W4` → `-0.5*W3 - 0.25*W4` (paper says -0.5, -0.25)
- **Reduced to 4 time periods** (was 5): adjusted all downstream code (post indicator, DiD filters, cDiD, Callaway calls)

### 2. Fixed Callaway 0-Reps Bug (sim_callaway_integration.R)
- **Root cause**: `CallawaySimulation1` called `Callaway.Estimate` with `cluster_var = "id"` but the data already had a column named `id` being used for `id_var`. This caused `dplyr::rename()` to fail when trying to rename one column to two names.
- **Fix**: Changed to `cluster_var = "cluster_id"` (the column that was already created upstream)
- **Verified**: Callaway now produces estimates in local tests

### 3. Revised Paper Text (main.tex)
- **Intro**: Rewritten to describe 3 simulations (was 2)
- **Estimator list**: Added Callaway, removed AugSynth reference
- **Sim 1 results**: Updated text, placeholder tables (pending cluster rerun)
- **Sim 2**: Replaced two large tables (linear + additive) with one curated table showing 5 representative scenarios × 2 models. Added Callaway estimator.
- **Sim 3 (NEW)**: Complete new subsection on staggered adoption with heterogeneity (σ_α = 0.5, 1.0, 1.5, 2.5). Directly addresses Reviewer 2's concern.

### 4. Bibliography
- Added `callaway2024difference` entry

## Key Finding: DiD Bias Scale

With the corrected DGP (`0.1*t` coefficients, fps matching paper), the DiD bias is approximately **-2.0** (linear) and **-1.8** (nonlinear) for zeta=0. This is larger than the -0.21 shown in the original paper tables (which were apparently from an older code version). The story still works: DiD is substantially biased while DICE has near-zero bias.

## What Remains
1. **Deploy Sim 1 to cluster** (`sbatch scripts/slurm_sim1.sh`) to get 500+ rep results
2. **Update Sim 1 placeholder tables** with final cluster values
3. **Update supplement** appendix tables for zeta=0.3, 0.5
4. **Consider**: Whether the DiD bias magnitude (~2.0 vs paper's ~0.2) needs discussion in text

## gdid Package Fixes (Commit 8ce252a)

Implemented 11 fixes from adversarial code review:

**HIGH priority:**
- Propensity score trimming (trim=0.01 default) — prevents RMSE explosions at high zeta
- Fixed hardcoded `data$A`/`data$id` → uses function parameters

**MEDIUM priority:**
- Replaced `set.seed(NULL)` with proper RNG save/restore
- Empty-fold guard for small cluster counts
- Removed dead `cluster_id` param from `OutputEstimates` + all 13 call sites
- Rewrote `GenerateCohortIndicator` (clearer first-treatment-time logic)
- Vectorized 3 `rowwise()` patterns → `rowSums`/matrix multiply

**LOW priority:**
- Fixed regex failing for 10+ periods
- Removed misleading `weights` column
- Added `outer_folds=1` warning, SL library validation

**Verified:** `source('gdid/R/gdid.R')` clean, all scripts parse, `test_pipeline.R` passes end-to-end.

## Verification
- LaTeX compiles cleanly (38 pages)
- Local Sim 1 test (3 reps, fast SL): DICE near-zero bias, DiD biased, Callaway works
- `git push` successful
