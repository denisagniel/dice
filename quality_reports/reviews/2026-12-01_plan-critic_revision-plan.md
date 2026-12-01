# plan-critic — Biometrika revision plan v1 (2026-12-01)
Verdict: fix first. All findings applied in plan v2.
1. No contingency gates (audit failure, gdid mismatch, R2 uncovered, prior art, SC unfavorable) -> Gates 1-3 added.
2. Phase 2 literature must gate §3, not only §1 -> Gate 2.
3. Unaudited: C1 identification proposition, generalized factor derivation, ex:mean-reversion -> Phase 1.1-1.3.
4. OZ window/selection check missing -> Phase 3.2.
5. Medicaid fallback and package-not-found contingency -> Phase 3.1, Gate 3.
6. Missing known errors (W=X wording, cDiD label, l.289, variance remark, de-sell list, Sim 1-2 arms) -> Phase 4.
7. No commit/closeout -> Phase 0.4, per-section commits, closeout.
8. Coauthor sign-off, length, Prop M need placing -> Phase 0.3, before §3.
9. Which JASA referee points carry over -> Phase 0.3.
10. Outputs unnamed; quality_score.py not implemented -> outputs named; bar = no open Critical/Major.
11. NC2 needs exact quadrature; spec Q3 omitted -> added.
12. OZ cost -> 3-day time box.

## Re-check of v2 (2026-12-01): fix first, small
1. Spec archetype/Q5 — already decided by Denis (decision study, pooled, point estimates); spec header updated.
2. Biometrika format conversion step — added Phase 0.4.
3. Length check — added to Phase 5 bar.
4. Prop M proof/audit — added to Phase 1.1.
5. Conditional sim rerun + numbers-auditor — added Phase 3.4.
6. C1 proof output file — named.
