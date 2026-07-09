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

## Re-run status (answer to "do we need to re-run the sims?")
- **Not for the commit/merge** — results are gitignored (`scripts/results/*.rds`); the repo holds corrected *code*, not results.
- **Yes for the paper** — Sim 1 (X1→X2/X3/X4 fix) and Sim 3 (full DGP rewrite) results are now stale and must be regenerated at publication scale (500 reps × full SuperLearner) on the cluster via `bash scripts/deploy_sims.sh` → `Rscript scripts/combine_results.R`. Sim 2 unchanged. This is task #5 (pending) and feeds the deferred writing pass where the new numbers go into the tables.

## Known issue (pre-existing, not introduced, out of scope)
- `dice/tests/unit-tests/unit-tests.R` halts on the "balanced panel" test: its fixture `mutate(id=c(1,2,3,3))` trips the treatment-consistency assertion before the balanced-panel one, so `expect_error(...,"balanced panel")` sees the wrong message. Also `pd3b` is an undefined-variable typo (defined as `d3b`). Confirmed the **original committed package fails identically** before any of my edits. Left as-is (touches test logic/data).

## Deferred to the writing pass (by design)
- Theory reframe (TWFE/examples.tex reconciliation), Prop-1/2 restatement to `tau^DICE`, staggered-functional conditioning-set correction (changes math content), positioning/lit paragraphs + `borusyak2021revisiting` year update, empirical reframe, conceptual diagram, response letter, DID/cDID→DiD/cDiD table-label casing (bundled with table regeneration).
- **Sim re-runs at publication scale** (500 reps × full SuperLearner) are cluster jobs (`deploy_sims.sh` / `slurm_sim*.sh`); validated the rewritten pipelines locally at reduced reps. Table regeneration (task) depends on those cluster runs + is a writing step, so left pending.

## Task status
Tasks 1–4, 6–8 completed. Task 5 (re-run sims + regenerate tables) intentionally left pending — requires cluster compute and feeds the deferred writing step. Local pipeline validation done.
