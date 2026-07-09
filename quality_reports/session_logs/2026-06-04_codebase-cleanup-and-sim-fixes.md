# Session: Codebase Cleanup + Simulation Bug Fixes
**Date:** 2026-06-04
**Goal:** Implement cleanup plan, pull cluster results, diagnose and fix simulation issues

## Completed

### Codebase Cleanup (committed: 81b1fb7)
- Fixed citation syntax, duplicate packages, duplicate g(x), double caption
- Added 7 bibliography entries for reviewer-requested papers
- Commented out drafting macros (\maria, \mr)
- Filled in gdid/DESCRIPTION
- Moved test files to gdid/tests/
- Replaced deprecated purrr::invoke() with bind_rows()/bind_cols()
- Tracked plot files + .bst for compilation
- Created response_letter.tex skeleton
- Updated .gitignore

### Simulation Fixes (committed: bd5ac91)

**Sim 1 bugs found and fixed:**
1. Missing `zeta` parameter — was hardcoded to effectively zeta=1, paper tests {0, 0.1, 0.3, 0.5}
2. cDiD returning all NA — `cdid_dat` didn't have `dY` column (computed after filtering)
3. Callaway failing — missing `cluster_id` column required by `Callaway.Estimate`

**Sim 2 bug:**
4. Time limit too short — 89/90 SLURM jobs killed at 2hr mark; increased to 4hr

**Sim 1 unresolved issue:**
- DiD bias is -22 at zeta=0, but paper table shows -0.21
- The archived `csasims.R` DGP (coefficients 0.25, 1, 1.75, 3, 3.5) does NOT match the paper description (0.1*t)
- Neither formula reproduces -0.21; published tables were likely from a lost code version
- Story is the same (DICE works, DiD doesn't), just at different magnitude
- Decision: use current DGP and update paper tables in revision

**Sim 3:** No bugs found, results look correct

## Local Test Results (2 reps, fast SL)
- Sim 1 zeta=0: DICE estimators (gIgn-lag1/lag2) have bias ~0, DiD biased as expected
- Sim 2 scenario 1: matches paper pattern (DiD good when PT holds, DICE competitive)

## Next Steps
- Redeploy all three simulations to cluster
- Old results in scripts/results/ should be cleared before redeployment
- Sim 1: now 72 jobs (4 zeta x 18 chunks)
- Sim 2: same 90 jobs but with 4hr time limit
- Sim 3: can keep existing results (they were correct)
