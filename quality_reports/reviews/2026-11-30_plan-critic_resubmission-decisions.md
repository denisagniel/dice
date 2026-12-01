# plan-critic — resubmission decisions log (2026-11-30)

Verdict: fix first.

1. Boundary-lag (Y_0) selection — the AE's "dynamic selection" reason and R2 ex. 2 — has no decision (limit / lag-shifted window / sensitivity).
2. Interior-lag Prop gives theta(1)=theta(0)=0, so ignorability also holds; TWFE Prop case also has unconditional PT. No result yet where PT AND ignorability fail but SB holds (R3 regime iii; AE novelty). Novelty rests on finding one (C2/C3?) or is empirical only.
3. Order: novelty -> venue -> scope; scope committed first.
4. On disk missing: full C1, C2, C3, interior-lag proof, TWFE proof (main.tex:289 cites supplement; absent), ex:mean-reversion undefined (main.tex:291). Each needs a numeric check.
5. Application: naive ATT 5.14 (year before) vs 3.71 (year of) fits selection on prior-year quality, which the boundary-lag result says breaks SB. "Anticipation: discussion only" leaves headline -1.43pp exposed.
6. SC exception = 4 jobs (re-derive C2, long-panel DGP, SCM/SynthDiD, title). Manuscript already dropped SC from title (main.tex:57) and AugSynth. Undefined: n, T, window, what if SCM wins, Arkhangelsky & Hirshberg (2023).
7. R3 sim items: zeta->c calibration (cheap), Mora-Reggio comparator (new runs), label rename; R2 realism — undecided.
8. Inconsistencies: main.tex:757/761 and story S6 say SB "may not hold exactly" in Sim 3 (TWFE + selection on alpha: Prop covers it, modulo single-post scope); main.tex:93 Daw-Hatfield = positivity failure (wrong).
9. Overclaims: abstract "generalizes"; main.tex:816 "significantly weaker"; main.tex:227 (R3 flagged) unchanged. Non-nesting must go in main text.
10. Unaddressed objections: R1 shifted-conditioning-set point, diagram, Sec 2.4 vs DML-DiD, lit (Chang, LP-DiD, Synthetic Learner); R3 lit (Angrist-Pischke, Ding-Li, Roth et al. 4.2, Kellogg, Cattaneo), CPT-given-lags = mean independence, data-driven-assumption critique, notation/typos; 4 verified refs; 2024-26 lit; Callaway et al. 2024.
11. Stale CLAUDE.md / story.md / response_letter.tex; which of main.tex vs jasa-submission.tex is baseline.
12. Stationarity already in Prop (main.tex:279) — remark only is new.
13. No done-criteria; no table-to-regime map.

Spot-checked by main session: main.tex:57 title (SC gone), :279 stationarity, supplement has no TWFE proof — all confirmed.
