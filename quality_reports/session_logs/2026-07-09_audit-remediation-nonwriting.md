# Session Log: Audit Remediation (Non-Writing Tasks)

**Date:** 2026-07-09
**Branch:** `audit-remediation-nonwriting` (off `main`)
**Scope:** Execute all *non-writing* items from the adversarial-audit remediation plan. Prose/theory/positioning/empirical rewrites and the response letter were explicitly deferred to a later writing pass.

## Goal & approach
Following the full adversarial audit, the user approved four decisions (rewrite Sim 3 code; reframe empirical claims cautiously — no new data; rename `gdid`→`dice`) and asked to "do everything that's not writing." Worked on a branch, verified with a full LaTeX compile + package regression check at the end.

## Completed

1. **Reproducibility hygiene** (`scripts/att.R`, `dice/R/gdid.R`)
   - `att.R`: `require("SuperLearner")` → top-level `library(SuperLearner)`; removed `Sys.sleep(0.1)` progress-bar padding.
   - `gdid.R`: guarded `folds_seed = NULL` inside `EstimateNuisanceFunctions` (a NULL would make `set.seed(NULL)` reseed from the clock → non-reproducible folds). Behaviour-preserving; production path already passed a numeric seed.
   - Removed empty `scripts/results/results/`.

2. **Sim 1 omitted-variable fix** (`scripts/run_sim1_csa.R`)
   - Code conditioned on `X1:X3` (i.e. included X1, the strongest confounder, and dropped X4) — contradicting the paper's "X1 omitted." Changed DICE/Ign `time_invariant_vars` to `c("X2","X3","X4")` and cDiD covariates to `matches("X[2-4]")`.
   - Removed stale conflicting duplicate DGP files `scripts/csasims.R`, `scripts/simulations.R` (unreferenced by the SLURM/deploy pipeline).

3. **Sim 3 rewrite** (`scripts/run_sim3_twfe.R`) — the substantive piece.
   - Old code was the wrong experiment (4 periods, single adoption time, group-level effects, random-walk λ). Rewrote to the paper's DGP: 10 periods, cohorts adopting at t=5/7/9 + never-treated, individual `alpha_i ~ N(0,sigma_alpha^2)`, `Y_it(0)=alpha_i+0.5t+eps`, `tau=2`, multinomial-logit selection on `alpha_i`, `sigma_alpha in {0.5,1,1.5,2.5}`.
   - Estimates cohort-specific adoption-period ATTs (this cohort vs never-treated) via the existing DICE/Callaway machinery, then aggregates with treated-size weights (paper §3.1 group-time framework). Kept `gIgn-lag*`/`Ign-lag*` naming so `combine_results.R` stays compatible.
   - **Bug found & fixed during validation:** inside the panel `mutate`, `A = as.integer(is.finite(group[id]))` re-indexed the *column* by `id`, scrambling treatment assignment (only ~77% of a cohort got `+tau`). Changed to `is.finite(group)`. Post-fix smoke test (5 reps, σ=1.0) reproduces the intended pattern: DiD bias ≈ −0.07, Ign biased (+0.28 to +0.43), DICE ≈ −0.09 with ~1.0 coverage; Callaway ≈ 0. All four σ levels dispatch.

4. **Rename `gdid` → `dice`** (local only)
   - `git mv gdid dice`, `gdid.Rproj → dice.Rproj`; DESCRIPTION `Package: dice`; `.Rbuildignore`, README title; all `source("gdid/R/...")` → `dice/R/...` in scripts/tests/integration; fixed hardcoded absolute path in `dice/R/example.R`. Package sources and runs from project root.
   - **Deferred (external):** GitHub/GitLab remote URLs in DESCRIPTION, `dice/README.md`, and `main.tex` (§Discussion) still say `mrubinst757/gdid` — the remote is on a co-author's account; repointing to a `dice` URL that may not exist would create a broken link. Flagged for the owner.

5. **Mechanical LaTeX + bib fixes** (`main.tex`, `supplement.tex`, `did-bib.bib`)
   - `\sigmahat^2` typo: `Y_i` → `Y_{i1}` (post) and `Y_{i0}` (pre).
   - Clustered stable-bias assumption: `A_i` → `A_j` (cluster-level treatment), both files.
   - `\label{tau-gdid}` → `\label{tau-dice}` + its `\eqref`.
   - Notation: supplement `\bW_{i-1}` (28×) → `\bW_{i,-1}` to match main.tex; fixed malformed `\bW{_it-1}` → `\bW_{it-1}` in both files.
   - Prose typos: withiin, affilliation, perecentage, "the the", "first randomly splitting".
   - Bib: de-duplicated `roth2023s` (kept complete entry), `luedtke2017sequential`, `van2012targeted`; fixed garbled `bruns2023augmented` (journal="Cited on"→arXiv); completed `kang2007demystifying` (Statistical Science 22(4):523–539).

6. **Dead content & orphaned plots**
   - Extracted the two commented-out blocks (`Characterizing bias and variance`, `Leftover notes`; 260 lines, already never compiled) to `explorations/main_scratch_commented_blocks.tex`, then removed them from `main.tex`. Verified no live content extracted; live structure intact.
   - Removed 5 orphaned plot files (only `real-data-plot-new.png` is referenced).

7. **Verification**
   - `main.tex` and `supplement.tex`: full 3-pass xelatex + bibtex, exit 0, PDFs produced, **no undefined refs/citations, no `??`**. 9 overfull hboxes are pre-existing (wide math/tables).
   - Package regression: `GDiD.DataProcess` lag output identical pre/post edits (`2,1,7,6` / `1,0,6,5`).

8. **Deploy script** (`scripts/deploy_sims.sh`)
   - Inverted the re-run logic to match what actually changed: now clears + submits **Sim 1 and Sim 3** (both changed), and **preserves Sim 2** (code unchanged, existing results valid). Was: submit Sim 1 + Sim 2, keep Sim 3. Added a comment on how to re-run Sim 2 separately (`sbatch scripts/slurm_sim2.sh`). `bash -n` clean; `slurm_sim1.sh`/`slurm_sim3.sh` interfaces unchanged.

## Commits & merge
- `a3f449f` — audit remediation (non-writing): sims, gdid→dice rename, mechanical LaTeX/bib cleanup.
- deploy_sims.sh adjustment committed on the branch, then merged to `main`.
- Merged `audit-remediation-nonwriting` → `main` on 2026-07-09.

## Results integrated (2026-07-09, post-merge)
User pulled back the cluster runs. The pull-back landed one level deep in
`scripts/results/results/` alongside stale pre-fix files at the top level.
Resolved: deleted the stale top-level `sim*_*.rds` (timestamps 09:20–11:00,
before the ~15:00 code fix), moved the new post-fix files up, removed the nested
dir, and re-ran `combine_results.R`. Full scale: 504 reps per cell for all three
sims. Verified the new files carry the post-fix structure (Sim 3 aggregated,
estimator-first columns, no `gDiD`/`Bias-t1` rows).

**Sim 3 (the reviewer-facing rewrite) — clean and on-message:**
- DiD: bias ≈ 0, coverage ~95% at every sigma_alpha (parallel trends holds; alpha_i time-invariant).
- Ign: badly biased, bias grows with sigma_alpha (lag1: 0.19 → 0.46 → 0.64 → 0.83), coverage collapses.
- DICE (gIgn): bias ≈ 0, coverage ~93–97% across all heterogeneity levels — stable-bias correction works.
- Callaway: unbiased where computable but **completion rate degrades sharply** — at sigma_alpha=2.5 the t=1.00 threshold yields 0/504 valid reps, t=2.00 only 142/504 (mean-S 41/504). Must be disclosed in the paper, not shown as a clean point estimate.

Sim 1 and Sim 2 summaries also regenerated (`sim{1,2,3}_combined_summary.rds`,
`*_paper_table.csv`). Results remain gitignored; only the regenerated summaries
+ code are in the repo. **Numbers still need to be transcribed into the LaTeX
tables — that is part of the deferred writing pass.**

## Re-run status (answer to "do we need to re-run the sims?")
- **Not for the commit/merge** — results are gitignored (`scripts/results/*.rds`); the repo holds corrected *code*, not results.
- **Done for the paper** — Sim 1 (X1→X2/X3/X4 fix) and Sim 3 (full DGP rewrite) regenerated at 504 reps; Sim 2 refreshed at 513 reps. Numbers now transcribed into the LaTeX (see below).

## Results transcribed into the manuscript (2026-07-09)
Updated `main.tex` + `supplement.tex` with the regenerated numbers and rewrote the prose the numbers contradicted.

**Substantive change (not just table-filling): Sim 1 cDiD flipped.** The X1→X2/X3/X4 fix (correctly omitting the strongest confounder) makes cDiD fail (bias −0.24→−1.82 linear, −0.14→−1.23 nonlinear) instead of looking fine. Consequences:
- `tab:sim1a` (ζ=0), `tab:sim1b` (ζ=0.1): updated; cDiD row now shows the failure; DICE-1 is best RMSE at ζ=0.1 (0.22/0.21).
- ζ=0 prose: "DiD suffers bias" → "DiD **and cDiD** suffer bias (omit the unobserved confounder)".
- ζ=0.1 prose: removed the now-false "DICE-1 … on par with cDiD"; now "DICE-1 achieves the lowest RMSE of any estimator, ~9× below DiD and cDiD, both badly biased."
- Appendix Sim 1 tables (ζ=0.3, 0.5) in both files: replaced the stale 1e11 explosions + nonexistent AugSynth/DICE-0 rows with real regenerated numbers (Ign-2 ~6.8–11.6, DICE finite) and a consistent estimator set (DiD, cDiD, Ign-1/2, Callaway, DICE-1/2).

**Sim 3 (`tab:sim3` + prose):** updated to the new staggered-DGP numbers — DiD bias ≈0/cov ~95%, Ign bias grows 0.19→0.83 with σ_α, DICE bias ≈0/cov 93–97%. Added the **Callaway completion-rate disclosure**: at σ_α=1.5 and 2.5 no comparison group met the overlap threshold in any replication, so Callaway is reported as "-" with a caption note (rather than a misleading clean point estimate).

**Sim 2:** main-text five-scenario table + prose verified against regenerated data — matches within MC noise, so left as-is. **But** the appendix Sim 2 landscape table was from the old 2024 pipeline (defunct AugSynth/sDID rows, an "Additive" column that no longer exists, 7 scenarios). Per user decision, regenerated it programmatically from the current data: correct estimator set (DiD/cDiD/Ign-1/2/Callaway/DICE-1/2), correct columns (Linear / No θ-Y interactions / Nonlinear), in both files.

Rep-count captions corrected throughout: Sim 1 = 504, Sim 3 = 504, Sim 2 = 513.

**Verification:** both `main.tex` and `supplement.tex` compile 3-pass + bibtex, exit 0, PDFs produced, **0 undefined refs/citations, 0 `??`**, no longtable alignment errors. Global sweep confirms no surviving AugSynth/sDID/Additive/1e11/"on par with cDiD"/"500 simulations" artifacts.

Results remain gitignored; only the manuscript edits + regenerated summaries are tracked.

## Known issue (pre-existing, not introduced, out of scope)
- `dice/tests/unit-tests/unit-tests.R` halts on the "balanced panel" test: its fixture `mutate(id=c(1,2,3,3))` trips the treatment-consistency assertion before the balanced-panel one, so `expect_error(...,"balanced panel")` sees the wrong message. Also `pd3b` is an undefined-variable typo (defined as `d3b`). Confirmed the **original committed package fails identically** before any of my edits. Left as-is (touches test logic/data).

## Deferred to the writing pass (by design)
- Theory reframe (TWFE/examples.tex reconciliation), Prop-1/2 restatement to `tau^DICE`, staggered-functional conditioning-set correction (changes math content), positioning/lit paragraphs + `borusyak2021revisiting` year update, empirical reframe, conceptual diagram, response letter, DID/cDID→DiD/cDiD table-label casing (bundled with table regeneration).
- **Sim re-runs at publication scale** (500 reps × full SuperLearner) are cluster jobs (`deploy_sims.sh` / `slurm_sim*.sh`); validated the rewritten pipelines locally at reduced reps. Table regeneration (task) depends on those cluster runs + is a writing step, so left pending.

## Task status
Tasks 1–4, 6–8 completed. Task 5 (re-run sims + regenerate tables) intentionally left pending — requires cluster compute and feeds the deferred writing step. Local pipeline validation done.
