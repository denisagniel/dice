# DICE resubmission — decisions log

**Status:** DRAFT (decisions in progress; no plan yet)

## Facts established 2026-11-30
- JASA-T&M-2024-0333 was REJECTED (Small, 2024-07-08; 3 referees + AE all reject), not R&R.
  CLAUDE.md, story.md, and response_letter.tex wrongly describe an R&R with 2 referees.
- AE reasons: stable bias "rules out dynamic selection models"; estimator "lifted" from DR literature.
- R2's latent-heterogeneity counterexample conditions on a growing history (T0+1 vs T0 terms);
  main.tex uses equal-length windows. UNVERIFIED: that the TWFE proposition then covers R2's
  example (needs derivation-checker).
- JASA_2024_0333_rr.pdf is a referee report (header "Referee report on..."); decision letter
  lists Reviewers 1-3, so three referees.
- C2 (factor-model construction) is not on disk; only its headline survives in
  quality_reports/reviews/2026-09-28_stable-bias-twfe-proposition.md. Must be re-derived.

## Decisions (Denis)
- Venue: new journal (which one: open).
- Interior-lag Proposition + C1 example: main text.
- Synthetic control: strengthen — C2 factor-model result plus new long-panel SC simulations
  (SCM / SynthDiD comparators). Exception to "restructure only".
- Other simulations: restructure existing results into the three regimes; no new runs.
  Anticipation in the application: discussion only.
- Time-varying-variance failure: remark in main text (stationarity already in Prop, main.tex:279).
- Novelty claim (2026-11-30): do NOT commit to a single model. Stable bias stays the general assumption; the
  Gaussian latent-effect result is made prominent as the lead case where SB holds while PT and ignorability both fail,
  alongside other sufficient conditions (TWFE/alpha selection, interior lag, group shift M) and the boundary.

## Novelty search result (2026-11-30)
- Candidate headline (verified numerically, not yet proved formally): stationary Gaussian u + latent alpha +
  selection on alpha and any lags strictly inside both windows => stable bias exact; PT and ignorability both fail.
  Fails for selection on Y_0 (gap 0.43), mildly for non-Gaussian noise (~2%), for unit-level dynamics (~6%).
  Companion M (group shift in transition equation) holds. Deterministic unit trends: approximate only.
- Prior art: no competitor found at abstract level; Chabé-Ferret (2015) and Ghanem et al. must be read in full.
- Reviews: 2026-11-30_deep-consultant_*, _derivation-checker_*, _prior-art-scout_*.
- Open for Denis: adopt as the novelty lead? Then venue, proof-writer, critic-glm.
- Full-text reads (2026-11-30): Ghanem et al. v15 — result new relative to it; Powell-Griffin-Wolfson (RAND 2023) — no
  overlap with result, cite as tau^ign instance. Still unread (need Denis to supply): Chabé-Ferret (2015) JoE;
  Chabé-Ferret (2025) WP "Should we combine DiD with conditioning on pre-treatment outcomes?"; GSW (2026) AEA P&P;
  Marx-Tamer-Tang (2024).
- Chabé-Ferret 2017 WP read (2026-11-30): threat medium; his fixed-lag DIDM is not DICE; DICE verified unbiased in his
  Thm 1(iii) case where DIDM is biased (-0.080). His symmetric DID (Thm 2) is an ancestor of the invariance mechanism.
  Still unread: Chabé-Ferret (2015) JoE; 2025 version; GSW (2026) AEA P&P; Marx-Tamer-Tang (2024).

## Story rebuild (2026-12-01)
- Level 1 approved: shifted-window compatibility claim; venue Biometrika; reader causal-panel methodologists.
- Contribution is identification only; estimator presented as standard DR/DML machinery.
- Gaussian result proceeds as `need: proof` at Level 3; proof-writer runs in parallel.
- Level 2 approved (TWFE named in S4). Extensions kept, no story-level claim.
- Level 3 critique (plan-critic, fix first): see quality_reports/reviews/2026-12-01_plan-critic_story-level3.md.
- Two-lag and Chabé-Ferret designs: cite existing large-n exact checks; no new runs.
- Synthetic control: re-derive the lost factor-model construction first, then decide on SC work.
- Staggered: proof-writer to extend the TWFE proposition to staggered adoption so Sim 3 can be cited whole.
- Application: under discussion (window t-2,t-1,t has no interior lag; 5.14 vs 3.71 fits boundary selection).
- Proof of Gaussian result: full version of record saved in explorations/2026-11-30_sb-gaussian-latent/; proof-auditor
  declined pointer-only input — audit still pending.
- Medicare data unreachable (Denis, 2026-12-01). Application: search for a replacement (agent running).
- Factor model (2026-12-01): exact SB only under knife-edge factor-path conditions (verified). SC: remark + long-panel
  SC simulations in supplement (Denis); simulation-designer drafting the spec.
- Staggered (2026-12-01): TWFE proof written in full; staggered corollary exact at t = g only. For t > g the paper's
  stable-bias-sa compares an h-step to a 1-step bias and can fail (gap rho(1-rho)beta). Decision for Denis: restrict to
  t = g, add horizon condition (H), or use a horizon-matched pre-period. Sim 3 satisfies the corollary; main.tex:757,761 wrong.
- Decisions (Denis, 2026-12-01): applications = county Medicaid expansion (main) + Opportunity Zones (lagged-data
  selection showcase); staggered t > g handled by adding condition (H); SC simulation = decision study, pooled SC headline,
  point estimates only for SC.
- Phase 0 (Denis, 2026-12-01): coauthor sign-off already handled. JASA points carried over: DML-DiD / LP-DiD /
  Synthetic Learner positioning; lagged-outcome debate (Angrist–Pischke, Ding–Li, Roth et al. §4.2, CPT-given-lags =
  mean independence); conceptual diagram; R3 minor points (notation, expit, Kellogg, Cattaneo, typos). Convert to
  Biometrika format now. main.tex confirmed as baseline (jasa-submission.tex = 2024 original, kept for reference).
- Biometrika requirements (author instructions, fetched 2026-12-01): regular papers normally < 20 pages; supplement as a
  separate PDF; arXiv posting required before submission (exemption must be justified); alt text under every figure
  caption; datasets cited with DOI/accession. Converted main.tex runs 22 pages of main text (refs start p.23) before
  the Phase 4 rewrite. Decision for Denis: arXiv posting.
- Gate 1 (Denis, 2026-12-01): fix EIF centring in main.tex eq. phi and gdid.R and rerun Sims 1-3 (lifts "no new runs"
  for those); skip the GLM-5 cross-family check (omo runtime missing; noted); fold minor proof fixes into Phase 4;
  staggered horizon-matched vs (H): under discussion.
- Staggered (Denis, 2026-12-01, supersedes condition (H)): state the horizon-matched pre-period for t > g (placebo
  looks back h steps); matches gdid.R; holds under TWFE stationarity alone. Cost: needs g − L − h ≥ 1, limits horizons
  in short-pre-period cohorts (e.g. Medicaid 2014).
