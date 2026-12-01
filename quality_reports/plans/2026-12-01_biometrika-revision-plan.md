# DICE — revision plan for Biometrika submission

**Status:** APPROVED (2026-12-01), v3 (2026-12-01, after plan-critic) · Inputs: `paper_source/story.md`, `paper_source/outline.md`
(approved), `quality_reports/plans/2026-11-30_resubmission-decisions.md`. Critique:
`quality_reports/reviews/2026-12-01_plan-critic_revision-plan.md`.

## Phase 0 — Housekeeping and prerequisites
1. Correct `dice/CLAUDE.md`: JASA rejection (3 referees + AE), target Biometrika, current task.
2. Move `response_letter.tex`, `cover-letter.tex` to `paper_source/archive/`; confirm `main.tex` is the baseline.
3. Denis: coauthor sign-off on venue and direction; check Biometrika's current length limit; decide which JASA referee
   points carry over (Chang 2020, LP-DiD, Synthetic Learner, Callaway et al. 2024, Angrist–Pischke, conceptual diagram,
   CPT-given-lags = mean independence).
4. Convert the manuscript and supplement to Biometrika's class and reference style; compile clean, so length is tracked
   per section.
5. Commit story, outline, plans, reviews, specs, explorations (dice repo).
Output: commit hash; decisions appended to the decisions log.

## Phase 1 — Theory verification (before any prose)
1. Proof-writer drafts the numbered C1 identification proposition (weak overlap + integrability, both windows); output
   `explorations/2026-11-30_sb-gaussian-latent/c1-identification-proof.tex`. If Proposition M is in: proof-writer, then
   proof-auditor, before §3.
2. Audits (proof-auditor with verbatim bundles; critic-glm for an independent check of the Gaussian proof):
   C1 proposition; Gaussian proposition; TWFE + staggered corollary; generalized factor-model derivation.
3. Monte Carlo checks: part (b) PT gap (target −0.0376 at φ = ½); horizon counterexample ρ(1−ρ)β; lower boundary
   j = T; `ex:mean-reversion` closed form; NC2 by exact quadrature and NC3, scripts on disk; Referee 2's
   latent-heterogeneity example under fixed windows.
4. Read `dice/R/gdid.R`: confirm the pre-period window matches the corollary (W_{g−1} post, W_{g−2} pre).
Output: audit reports in `quality_reports/reviews/`; one result line per check in the exploration `SESSION_LOG.md`.
**Gate 1:** any audit failure, uncovered R2 example, or gdid.R mismatch (which would require rerunning Sim 3) goes to
Denis before Phase 4; a failed Gaussian proposition reopens story.md Level 1.

## Phase 2 — Literature
1. Denis supplies PDFs: Chabé-Ferret (2015) JoE; Chabé-Ferret (2025); Ghanem–Sant'Anna–Wüthrich (2026) AEA P&P;
   Marx–Tamer–Tang (2024). Each read against C2–C4; one review file per paper.
2. Bib entries added and verified for the papers above plus Ghanem et al. (@misc), Chabé-Ferret (2017), Ding–Li,
   Roth–Sant'Anna, Arkhangelsky–Hirshberg, Viviano–Bradic, Kellogg et al., Cattaneo et al., Mora–Reggio,
   Powell–Griffin–Wolfson, Baker et al. (2025), and whatever Phase 0.3 carries over.
Output: review files; citation-checker report (tier ≥ 3 for every cited claim); `/validate-bib` clean.
**Gate 2 (before §3 is drafted):** if any paper anticipates C2–C3, Denis decides whether to narrow the claim, rebuild
the story, or revisit the venue.

## Phase 3 — Computation (Medicaid and OZ alongside Phases 1–2)
1. Medicaid: locate the Baker et al. replication package (if not found, ask Denis before rebuilding from CDC WONDER +
   SAHIE); choose window T;
   write a window-check note on whether the window contains the plausible selection lag; run DICE, DiD, same-lag.
2. Opportunity Zones (supplement): same window check, recording whether selection is treated as on (X, α);
   time box: 3 working days to a usable tract panel, else drop to a one-paragraph mention.
3. SC decision study (archetype and pooled headline settled): settle remaining spec questions; waits for the factor-model audit (Phase 1.2); pilot 1 → 10 → 100
   on O2, then the full run.
Output: scripts reviewed by r-reviewer and pipeline-readability-auditor; reproducibility-auditor report each;
window-check notes in `quality_reports/`.
4. Conditional: if Gate 1 finds a gdid.R window mismatch or Phase 4 regrouping needs new arms, rerun the affected
   simulations, regenerate tables and figures, and run numbers-auditor.
**Gate 3:** §5 waits for the Medicaid window-check note; if the window lacks the selection lag, Denis chooses boundary
framing or a different window. If pooled SC is competitive everywhere, the spec's decision rule applies and Denis
decides whether the study stays in the supplement.

## Phase 4 — Manuscript, section by section (write-section; Denis approves each paragraph bullet)
Order: §2 → §3 → §4 → §5 → §6 → §1 → abstract → supplement. Proposition M decided before §3.
- Fix the influence function in eq. phi (centre at A·τ/p) to match the corrected package.
- §2: numbered identification proposition; Assumption 3 covers both windows; W = X case stated as treated-weighted
  conditional parallel trends (not equivalent to Assumption 5).
- §3 (merged): TWFE proposition + staggered corollary with the horizon-matched pre-period (matches gdid.R); Gaussian proposition; `ex:mean-reversion`;
  same-lag and symmetric-DiD results; boundary, time-varying-variance and factor-model remarks; exact-check table.
- §4: regroup Sims 1–3 by whether C2 holds; arms outside C2 to the supplement; fix main.tex:757/761.
- §5 Medicaid illustration. §6 discussion (no anticipation, Gaussianity, what is untested).
- Known errors to fix in passing:
  - main.tex:470–471 group-time identification subscripts; staggered positivity against the comparison set;
    undefined \bW_{it}; ε used for errors and positivity constant (l.183, 279).
  - main.tex:289 cites a supplement TWFE proof that does not exist (now drafted).
  - "Proposition 1" references (l.417, 830); appendix title "main result" (l.830).
  - De-sell the estimator: abstract (l.67, incl. "generalizes"), contributions (l.79–81), RMSE races (l.582, 596, 687),
    overclaim at l.816.
  - l.93 Daw–Hatfield as positivity failure; l.227 (R3's flagged sentence); cDiD label ambiguity (l.241 vs l.683)
    and the "nests conditional DiD" overclaim.
  - "Generalized DiD" naming; effect/affect typos.
Output: compile-latex clean (no undefined refs) after each section; story-auditor per section; cold-reader per
finished section; commit per section.

## Phase 5 — Full-draft review and submission package
referee-simulator (Biometrika), identification-auditor, numbers-auditor, figure-table-critic, coherence-check,
proofreader; alt text under every figure caption; Biometrika cover letter; arXiv posting. Quality bar: no Critical or Major findings left open in the referee-simulator and
identification-auditor reports (`scripts/quality_score.py` is not implemented), and the draft within Biometrika's
length limit (page/word count recorded).
Closeout: commit; exploration SESSION_LOG and MEMORY [LEARN] entries; plan status COMPLETED.

## Decisions still needed from Denis
- Phase 0.3 items (coauthors, length, carried-over JASA points).
- Disclose the JASA history in the Biometrika cover letter?
- arXiv posting before submission (Biometrika requires it unless an exemption is justified).
- SC spec: P2 favorable or residual-bias; confirm the theory's T is the window k and supply explicit q_s; headline
  window k = T_0 − 1; "competitive" = RMSE ratio ≤ 1.10; N1 = 150 / N0 = 450; code in `simulations/` or `scripts/`.
- Proposition M in or out (before §3).
