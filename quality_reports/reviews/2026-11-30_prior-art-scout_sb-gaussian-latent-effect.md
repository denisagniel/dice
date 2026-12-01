# prior-art-scout — Gaussian latent-effect stable-bias result (2026-11-30)

Coverage: arXiv + Crossref only (OpenAlex unavailable, WebSearch disabled). No full texts read.

Verdict: partially known, leaning novel. No paper found stating SB holds exactly while PT and
ignorability both fail under stationary Gaussian noise + selection on latent alpha and interior lags.
Known pieces: DiD vs LDV biases under FE + lag selection; placebo as bias proxy; Gaussian reversibility.

Must read in full before claiming novelty:
- Chabé-Ferret (2015) J. Econometrics 185(1):110-123, doi 10.1016/j.jeconom.2014.09.013 (most likely prior art; content from memory).
- Ghanem, Sant'Anna & Wüthrich, Selection and Parallel Trends, arXiv:2203.09001 (PT-only characterization; channel decomposition may subsume ours).

Closest others: Ding & Li 2019 (bracketing; does not apply when neither assumption holds — say so);
Arkhangelsky & Hirshberg arXiv:2311.13575 (SC under selection on unobservables; referee will name it);
Ham & Miratrix 2024 AOAS doi 10.1214/24-aoas1872; Daw & Hatfield 2018; Kellogg et al. 2021 JASA;
Cattaneo et al. multi-cutoff RD arXiv:1808.04416; Mora & Reggio 2019; Viviano & Bradic 2023 Synthetic Learner
J. Econometrics 234(2):691-713 (not cited yet); Chang 2020; Dube et al. 2025 JAE 40(7):741-758.

Weiss (1975) J. Appl. Prob. 12(4):831-836 verified, but only needed for the converse (non-Gaussian ARMA not reversible);
under the sufficient-statistic mechanism it is likely unnecessary.

Safe claim: "To our knowledge, we give an explicit stationary-Gaussian latent-effect model with selection on the
unit effect and on interior lagged outcomes in which stable bias holds exactly while parallel trends and
ignorability given the outcome window both fail."
Do not claim: placebo-as-bias idea, PT failure under lag selection, first FE+LDV analysis.

Unverified: Callaway et al. (2024) close-comparison-group paper per MEMORY.md not found in Crossref; Imai-Kim-Wang not found.
