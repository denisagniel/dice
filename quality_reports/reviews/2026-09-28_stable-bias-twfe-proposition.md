# Review: TWFE derivation of the stable bias assumption (main.tex, "Understanding the stable bias assumption")

Reviewed: `paper_source/main.tex`, subsection "Understanding the stable bias assumption"
(previously lines ~271-291), at repo state `66412c5` (2026-09-18), in response to JASA
Reviewer 2's critique that the stable bias assumption (Assumption 4) may not hold in
typical data-generating processes and that the manuscript's supporting TWFE argument
does not establish this. Three Oracle consultations (`oracle` agent, read-only) were run
against the candidate rewrite before any manuscript edit was made. Full reports below,
preserved verbatim per `quality_reports/reviews/README.md` §2 and §4.

---

## Consultation 1 — `bg_36bf4f58` (session `ses_f2622ef98ffea4vnb3NtQEwzsS`)

Task: "Verify stable-bias-under-TWFE derivation." Duration 6m23s.

### Bottom line

The argument is **valid and non‑circular**, but the three‑piece decomposition originally
proposed is doing more work than needed and is strictly weaker than it has to be. There is
a three‑line version that (a) never touches α‑conditional expectations, (b) covers
serially correlated errors, and (c) localizes failure to exactly two places. However:
condition (ii) as originally stated is **redundant given (i)**, counterexample (a)
**violates overlap** rather than stable bias if written with a sharp threshold,
counterexample (b) **has genuine null cases where the assumption holds anyway**, and a
**third failure mode was missing** (time‑varying error variance) that breaks Assumption 4
with a perfectly clean deterministic‑λ_t TWFE mean model.

### Q1. Is the shift‑invariance argument valid? Yes — and do it in one step, not three

Each of the three original pieces (deterministic λ_s cancels across arms;
ε_is⟂(H_s,A) kills the shock term; the α‑gap is handled by joint invariance) verified
correct. But the decomposition is unnecessary. Write, for s∈{0,1}, H_s=(X_i,Y_{i,s-T},…,Y_{i,s-1}),
so H_1=W_i0, H_0=W_i,-1, and θ(s)=E[E{Y_is(0)|H_s,A=1}−E{Y_is(0)|H_s,A=0}|A=1]. Assumption 4
⟺ θ(1)=θ(0). Define the primitive window V_s=(α_i,X_i,A_i,ε_{i,s-T},…,ε_is).

**Step 1 (Lemma).** V_1 =^d V_0. Proof: conditional on (X_i,α_i), the law of the ε path is
its marginal law (by ε⟂(X,α)) and is unaffected by A_i (by the selection condition); hence
for bounded φ, E[φ(α,X,A,ε_{s-T:s})]=E[∫φ(α,X,A,e)dF_{T+1}(e)], with F_{T+1} the law of any
length‑(T+1) block — s‑free under iid *or* merely strict stationarity.

**Step 2 (the model enters here, and only here).** With Ỹ_s:=Y_is(0)−λ_s=α_i+ε_is and
H̃_s:=(X_i,α_i+ε_{i,s-T},…,α_i+ε_{i,s-1}), (Ỹ_s,H̃_s,A_i)=Ψ(V_s) for a single measurable Ψ
not indexed by s — exactly where additive separability, deterministic λ_t, time‑invariant
X_i, and absence of an α‑t interaction are used.

**Step 3.** σ(H_s)=σ(H̃_s) (bijection by deterministic constants — needs λ *non‑random*, not
*known*), so λ_s cancels across arms and θ(s) is a functional of the law of (Ỹ_s,H̃_s,A_i)
alone. Hence θ(1)=θ(0).

Specific findings:
- Multi‑coordinate conditioning is fine, and for the reason suspected: the *joint* law of
  (Ỹ_s,H̃_s,A) must be shift‑invariant, not just the marginal of H̃_s.
- No T→∞, no asymptotics, no edge effects — windows are fixed length T inside {-T,…,1} by
  construction.
- Two regularity conditions must be added to the Proposition: (1) overlap
  0<P(A=1|H_s)<1 a.s. (invariance means overlap at s=1 iff at s=0, so one condition
  suffices); (2) integrability E|α_i|,E|ε_it|<∞. Also invoke no‑anticipation explicitly to
  bridge Assumption 4's observed-Y statement to the Proposition's Y(0) statement.
- Anticipated referee objection ("you've assumed what you wanted to prove") and rebuttal:
  the selection condition is a restriction on the *assignment mechanism and error process*
  — primitives — with no reference to conditional means of potential outcomes or to any
  pre/post gap; Assumption 4 is an equality of two conditional‑mean functionals. It is
  falsifiable from design knowledge (e.g. "eligibility was set by last year's outcome" ⟹
  the condition fails by construction). The old proof asserted the Lemma as a fact; the
  new proof derives it.

### Q2. Condition (ii) as written is redundant — split it

If (ε_it)_t⟂(X_i,α_i,A_i) jointly (condition (i)), then ε⟂A|(X,α) follows immediately, so
(ii) adds nothing — and counterexample (a) then violates (i), not (ii). Restate as:

- **(A1)** Y_it(0)=α_i+λ_t+ε_it, t=-T,…,1, with λ_t non‑random and X_i time‑invariant.
- **(A2)** (ε_it)_{t=-T}^{1} is strictly stationary with E|ε|<∞ and independent of
  (X_i,α_i) — no mention of A_i.
- **(A3)** A_i⟂(ε_it)_{t=-T}^{1}|(X_i,α_i).

(A3) is the whole content: selection may depend arbitrarily on time‑invariant
heterogeneity, never on realized transitory shocks. Two free refinements: generalize
(X_i,α_i) to an arbitrary time‑invariant U_i; weaken (A2) from iid to strict stationarity
(covers serially correlated errors — real panels have these — for free in the one‑step
proof; the three‑piece decomposition could not deliver this).

### Q3. A failure mode that was missing — the dangerous one

**Time‑varying error variance.** If errors are independent across t but heteroskedastic in
t, Assumption 4 fails even with deterministic λ_t, additive α_i, no α‑t interaction, and
selection only on α_i. Verified analytically (T=1, α|A=a~N(μ_a,σ_α²), Var ε_it=σ_t²):
LHS=(μ_1−μ_0)σ_0²/(σ_α²+σ_0²), RHS=(μ_1−μ_0)σ_{-1}²/(σ_α²+σ_{-1}²). These differ whenever
σ_0≠σ_{-1}. Dangerous because it is invisible in the mean model and *unconditional*
parallel trends still holds here — an artifact of DICE's conditioning on the outcome
history specifically. Pre‑empt in the Proposition's conditions and in a remark.

Other boundary items flagged (one line each): interactive fixed effects / factor structure
with time-varying loadings (general form of counterexample (b); also the model synthetic
control targets — route to the Reviewer‑1 synthetic‑control discussion); time‑varying
covariates (need X_i time‑invariant); attrition/unbalanced panels (reintroduces
shock‑dependent selection, violates (A3) in effect); multiple post periods/staggered
adoption (scope the Proposition to single‑post‑period explicitly). Also: the iid‑λ_t device
in the original draft does not actually break the math but answers a question nobody
asked, since it is not TWFE — fix both the model and the lemma; the correct framing is
that the theorem is **false without (A3)**, not merely that the old proof was incomplete.

### Counterexample audit — one broken as stated, one fragile

**(a) Selection on lagged outcomes — must be smoothed, then it is devastating.** With
A_i=1{Y_i0>c} (sharp threshold), E{Y_i1|W_i0=y,A=0} is undefined on the support of
W_i0|A=1 — this violates **overlap**, not stable bias. Smoothed minimal analytic version
verified: T=1, no X, α_i≡0, λ≡0, ε_it~iid N(0,1), A_i=1{γε_i0>η_i}, η_i~N(0,1) independent.
LHS=0 exactly; RHS=2√(2/π)·γ/√(1+γ²)→1.596 as γ→∞. Overlap holds everywhere, no
anticipation, errors iid Gaussian, mean model *is* TWFE. **The manuscript's original claim
is not merely unproven — it is false as stated.** Secondary point: LHS=0 here means
ignorability‑given‑W_i0 holds exactly while DiD‑type bias does not — the canonical case
where the two estimators DICE bridges disagree.

**(b) α‑interacted trend — real but has null cases.** For Y_it(0)=α_i(1+βt)+ε_it, T=1,
α|A=a~N(μ_a,σ_α²) (selection on α only, so (A3) holds), Var ε=σ_ε²:
LHS=(1+β)Δμ·σ_ε²/(σ_α²+σ_ε²), RHS=Δμ·σ_ε²/((1−β)²σ_α²+σ_ε²). β=0 ⟹ equality (consistent).
Failure requires Δμ≠0 *and* σ_ε²>0. Nonzero‑β null cases exist at
β=½(1±√(5−4σ_ε²/σ_α²)) — e.g. σ_α²=σ_ε²=1,β=1 gives exact equality. Parameters must be
chosen deliberately (e.g. σ_α²=4,σ_ε²=1,β=0.5, or β=−1) and the computation must be shown,
not asserted from "shift‑invariance breaks."

### Q4. Literature — align, don't claim novelty for the core insight

The unconditional version of the result is known: **Ghanem, Sant'Anna & Wüthrich,
"Selection and Parallel Trends"** — same dichotomy (selection on time‑invariant
unobservables fine; on transitory shocks not). (A3) is, in panel‑econometrics language,
strict exogeneity of treatment conditional on the fixed effect (Chamberlain 1982/1984;
Wooldridge 2010 Ch.10–11); its violation is the classic Ashenfelter's dip/feedback problem
(Ashenfelter 1978; Heckman & Robb 1985; Heckman, Ichimura & Todd 1997/98). **Chabé‑Ferret
(2015, J. Econometrics)** is directly on point — counterexample (a) is essentially his
result. **Ding & Li (2019, Political Analysis)** bracketing relationship is the natural
framing for DICE as a bridge. **Roth & Sant'Anna (2023, Econometrica)** is the right cite
for invariance‑style characterizations. *(Flagged at the time as "from recall" — later
verified by a librarian pass, see below.)* Recommended positioning: claim novelty only for
the *conditional* extension (Assumption 4 conditions on a length‑T history; the known
results are unconditional‑PT statements).

### Action plan given

Restate primitives as (A1)-(A3); rewrite proof in one‑step form; label the Proposition
"sufficient conditions" with a note they are not necessary; replace the counterexample with
the smoothed‑propensity version and state the original claim is false, not merely unproven;
add the heterogeneous‑trend example with explicit formula and deliberately‑chosen
parameters; add a short boundary remark; reuse (γ_1,β) as simulation design axes.

---

## Consultation 2 — follow-up in the same session (`ses_f2622ef98ffea4vnb3NtQEwzsS`)

Prompted by the question: does classical (unconditional) parallel trends also fail in the
smoothed counterexample (a), and is the coincidence with stable bias's failure general?

**1. Yes, unconditional PT fails.** With Y_it=ε_it and c_γ:=E[ε_i0|A=1]=√(2/π)γ/√(1+γ²),
E[ε_i1−ε_i0|A=1]−E[ε_i1−ε_i0|A=0]=−2c_γ≠0. Labelling correction: with γ>0 selection is on
*high* Y_i0, so mean reversion makes DiD *understate* the effect; γ<0 is the
"Ashenfelter's dip" branch specifically — call it "mean reversion / selection on the
transitory shock," of which Ashenfelter's dip is one branch.

**2. Exact relationship: θ(0)=−(PT gap)=2c_γ — numerically identical, but an artifact.**
θ(0)=2c_γ and the PT gap is −2c_γ: equal magnitude, opposite sign, and since θ(1)=0, the
stable‑bias violation θ(1)−θ(0)=−2c_γ is numerically equal to the DiD bias, sign included.
But this collapse happens because α_i≡0 makes the coordinate Y_{i,−1} *ancillary*
(independent of (ε_i0,A_i)), so conditioning on W_i,−1 buys nothing and DICE's pre‑period
term collapses to the unconditional DiD quantity. Restore α_i≠0 and this coincidence
disappears — it is an artifact of the engineered example, not a structural fact.

**3. Framing check — two overstatements to repair.** "DICE has no unique failure mode" is
false in general: the heteroskedasticity example (Consultation 1, Q3) has unconditional PT
*holding* while stable bias *fails* — a genuine DICE‑only failure mode created by
conditioning on the outcome history. The honest statement is "neither assumption nests the
other." Also, "ignorability given W_i0 survives" is itself an artifact of α_i≡0: with
α_i≠0, Y_i0=α_i+ε_i0 does not reveal ε_i0, and ignorability given W_i0 generally fails too.
Suggested replacement sentence: "In this example the stable‑bias violation coincides
exactly with the parallel‑trends violation — both comparisons are contaminated by the same
realized t=0 shock — while ignorability given W_i0 happens to hold because selection
depends on ε_i0 only through the observed Y_i0 and α_i is degenerate. The coincidence is
not general: Assumption 4 neither implies nor is implied by unconditional parallel trends."

---

## Consultation 3 — `bg_f8b62ea7` (session `ses_f25fdcf02ffe4A0iM07cBb1b4e`)

Task: "Verify TWFE/factor-model grid for stable bias, PT, ignorability." Duration 9m17s.
Extends Consultation 1-2 to a full TWFE-vs-factor-model comparison against parallel trends
and ignorability, and to an open construction problem (find a DGP where PT fails but stable
bias holds). Full corrections, the recommended three-row comparison grid (conditioning
set / factor contrast / moment requirement, across PT / stable bias / ignorability), and
three constructions (C1: AR(1) errors + administrative-lag selection, main text; C2:
loading-channel companion tying to the synthetic-control connection; C3: adversarial case
where ignorability also fails) are preserved in full in the saved background-task output
at the time of this review; see session `ses_f25fdcf02ffe4A0iM07cBb1b4e` for the complete
verbatim report if needed. Headline results used in this edit:

- The **model-free Proposition**: if A_i=f(X_i,Y_{i,−j},η_i) for an interior lag
  j∈{1,…,T−1} with independent η_i, then Y_{i,−j} is a shared coordinate of both W_i0 and
  W_i,−1, giving θ(1)=θ(0)=0 exactly, for an arbitrary (possibly nonlinear, dynamic,
  factor) outcome process, with strict overlap by construction.
- **C1**: under this Proposition with j=1 (selection on the *penultimate* period via an
  administrative processing lag) and AR(1) errors, stable bias holds exactly while DiD
  fails via mean reversion, closed form
  PT bias = 2√(2/π)·γσ_u²ρ(1−ρ)/√(1+γ²τ²), vanishing at ρ∈{0,1}, maximized at ρ=½.
- **Referee weapon pre-empted**: selection on the outcome in the period *immediately
  preceding* treatment (boundary lag j=0 — this is counterexample (a) again) breaks stable
  bias generally, *not merely as an artifact of α≡0* as Consultation 2 had flagged;
  ignorability survives in this specific boundary case. This is the single most realistic
  selection rule in program evaluation and sits exactly at the boundary where the
  Proposition breaks.

---

## Citation verification (librarian pass, following Consultation 1's Q4 "from recall" flag)

- Ghanem, Sant'Anna & Wüthrich, "Selection and Parallel Trends" — confirmed as an arXiv
  working paper (arXiv:2203.09001), **not yet published in a journal**; cite as
  `@misc`/`@unpublished`, not `@article`. Content match directional, not a strict binary —
  the paper characterizes a spectrum of selection mechanisms (fixed effects, Roy-selection,
  imperfect-foresight/lagged-outcome selection with a martingale-type restriction), so the
  dichotomy framing above should be softened accordingly.
- Chabé-Ferret (2015), *Journal of Econometrics* 185(1):110–123,
  DOI 10.1016/j.jeconom.2014.09.013 — confirmed, exact content match.
- Ding & Li (2019), *Political Analysis* 27(4):605–615, DOI 10.1017/pan.2019.25 —
  confirmed, exact match.
- Roth & Sant'Anna (2023), *Econometrica* 91(2):737–747, DOI 10.3982/ecta19402 —
  confirmed, exact match.

---

## Resulting edits (this session)

- `paper_source/main.tex`, "Understanding the stable bias assumption": replaced the
  original iid-λ_t TWFE derivation and its circular final step with the corrected
  Assumption (selection on time-invariant heterogeneity, A_i⟂(ε_it)_t|(X_i,α_i)), a
  Proposition (label `prop:twfe-stable-bias`) stating the TWFE model implies Assumption 4
  under that condition plus overlap, and a proof sketch pointing to the Supplement for the
  full one-step argument. Forward reference to `ex:mean-reversion` (C1) left in place,
  pending.
- `paper_source/story.md`: S4 revised to replace the "regression-to-the-mean is just a
  positivity failure" framing (contradicted by counterexample (a), which has exact overlap
  and a real closed-form bias) with the boundary-lag-vs-interior-lag distinction
  (Consultation 3's referee-weapon finding and model-free Proposition). Scope-boundary
  bullet revised to attach the selection condition to the TWFE plausibility claim.

## Still open

- `main.tex`: model-free Proposition + C1 (main text), C2 (synthetic-control connection),
  heteroskedasticity example, non-nesting remark, comparison grid (existing "previous
  approaches" subsection), Related Work citations, full proofs and C3 (Supplement).
- `did-bib.bib`: add the four verified references above.
