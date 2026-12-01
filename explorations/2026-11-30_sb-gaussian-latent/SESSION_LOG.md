- 2026-11-30: deep-consultant proposed reflection result R and companion M; R-G verified (gap -0.0003 +/- 0.0003).
- 2026-11-30: derivation-checker: symmetry not needed; boundary Y_0 breaks SB (0.43); non-Gaussian breaks mildly.
- 2026-11-30: Chabé-Ferret case: DICE ~0, his asymmetric DIDM -0.080. Two-lag selection: sym DiD -0.33/-0.18, DICE 0.
- 2026-12-01: proof-writer draft saved; overlap on W_{-1} needed (not in main.tex Assumption 3).
- 2026-12-01: factor model: exact SB only under knife-edge f conditions (verified: gap 0.0006 vs 0.10 when broken).
- 2026-12-01: TWFE single-period proof + staggered corollary saved (twfe-staggered-proof.tex). Exact at t=g; t>g needs (H).
- 2026-12-01 Phase 1: part (b) PT gap -0.03765 (se 0.00026) vs -0.03761 target; lower boundary j=T (selection on Y_{-2},
  T=2) breaks SB, gap -0.0542 (se 0.0004); R2 latent-het example (alpha~N(0,1), A=1{alpha>=nu}, iid errors, T0=3):
  fixed windows gap 0.0005 (noise), growing window gap -0.070.
- 2026-12-01 Phase 1: gdid.R GDiD.DataProcess (l.106-147): periods_post=1 uses W_{g-1} post / W_{g-2} pre (matches
  corollary; Sim 3 fine). periods_post=h>1 uses lags h..L+h-1 in both -> pre window ends T0-h: the package already
  implements the HORIZON-MATCHED pre-period (Corollary part (c)), not the paper's one-step assumption needing (H).
- 2026-12-01 Phase 1: proof-auditor CONDITIONAL PASS on Gaussian proposition (0 Critical, 1 Major resolved by design
  statement, 8 Minor presentation fixes).
- 2026-12-01 Phase 1: critic-glm FAILED (omo runtime missing; needs 'npx --yes lazycodex-ai@latest install --no-tui'). No cross-family check yet.
- 2026-12-01 Phase 1: C1 identification proposition drafted (c1-identification-proof.tex; unaudited). Found: main.tex:258 'equivalent' should be 'implied by'; EIF centring -tau vs -A tau/p in main.tex phi and gdid.R OutputEstimates l.505-515.
- 2026-12-01 Phase 1: EIF centring check (oracle nuisances, tau=2, n=2000, 2000 reps): paper/package centring SE 0.073, coverage 0.9965; correct (stuff - A tau)/p SE 0.048, coverage 0.955; MC sd 0.0485. Paper/package SEs ~50% too wide when tau != 0.
- 2026-12-01 Phase 1: derivation-checker: TWFE/staggered correct w/ gaps; factor derivation correct w/ gaps; horizon gap MC 0.1027 vs 0.1036; Sim 3 exact SB at t=g confirmed.
- 2026-12-01 Phase 1: NC2 reproduces by quadrature (gap 0.003346); NC3 exact 0.0256 (earlier 0.0288 unreproducible, M spec reconstructed); ex:mean-reversion drafted (sign fixed, bounded link). Phase 1 complete pending Gate 1.
