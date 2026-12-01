# Application search (general-purpose agent), 2026-12-01

WebSearch down; [V] = verified by WebFetch this session, [M] = memory.

| Rank | Candidate | Fit | Score |
|---|---|---|---|
| 1 | Medicaid expansion, county mortality + SAHIE uninsurance (Baker et al. 2025 practitioner's guide, arXiv:2503.13323 [V]; replication package claimed [V], URL not found) | (a) state politics | 4.5 |
| 2 | Opportunity Zones 2018, tract LODES outcomes (CDFI lists [V]) | (b) lagged ACS selection; selection years partly BEFORE both windows | 4 |
| 3 | mpdta (did package [V]; 500 counties 2003-07) | (a) | 3.5 (vignette) |
| 4 | SNAP ABAWD waivers (LSA lag 9-33 months [M]) | (b); non-absorbing | 3.5 |
| 5 | HACRP penalties [M] | (b) timing; rolling outcomes overlap | 3 |
| 6 | Powell-Griffin-Wolfson CPS placebo panels | designable validation | 3 (supplement) |
| 7 | HRRP [M] | boundary (rolling 3-yr rates) | 2.5 |
| 8 | Castle Doctrine (bacondecomp::castle [V]) | (a); 50 units too few | 2.5 |
| 9 | Nursing home SFF / Five-Star [M] | boundary | 2.5 |
| 10 | School accountability [M] | boundary | 2 |
| 11 | NSW/LaLonde [V] | boundary; only T = 1 possible | 2 |

Medicaid caveats: ~40-50 effective state clusters; noisy small-county mortality; opioid-era trends strain stationarity;
late expanders may respond to recent conditions (boundary risk for late cohorts). Benchmarks: Baker et al.; Borgschulte &
Vogler 2020 [V]; Miller, Johnson & Wherry 2021 [M].
OZ caveat (main session): the Gaussian proof requires selection lags inside both windows (Step 2b); selection on outcomes
before both windows is NOT covered and likely breaks SB — OZ selection is on ACS poverty (a covariate), so treat it as
selection on (X, alpha) unless poverty is the outcome.
Unverified: Baker et al. package URL; Rev. Proc. 2018-16 ACS years; HRRP/HACRP periods; benchmark estimates [M].
