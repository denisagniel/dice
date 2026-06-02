# Session Log: DICE Simulation Suite Implementation
**Date:** 2026-05-27
**Goal:** Implement comprehensive simulation suite for JASA revision
**Plan:** quality_reports/plans/2026-05-27_simulation-suite-plan.md

---

## Phase 0: Understanding Existing Code (Days 1-3)

### Day 1: Access gdid Repository

**Objective:** Clone and explore gdid codebase to understand existing simulation structure

**Actions:**
- Cloning gdid repository from git@code.rand.org:agniel-projects/methods_projects/gdid.git
- Exploring directory structure
- Mapping code to published results

**Status:** Phase 1 COMPLETE - Callaway estimator implemented and committed (ec12ae4)

**Key Finding:** gdid repository successfully cloned, but it contains **NO simulation code** for the paper's Simulation 1 (Sant'Anna) or Simulation 2 (Flexible DGP).

**What exists in gdid:**
- `R/gdid.R` - Core DICE estimation functions (1084 lines)
  - `GDiD.DataProcess()` - Data preprocessing for simultaneous adoption
  - `EstimateNuisanceFunctions()` - SuperLearner-based nuisance estimation
  - `ConstructEIF.ATT()` - Influence function construction
  - `OutputEstimates()` - Final estimates with variance
  - `StaggeredAdoptionEffects()` - Wrapper for staggered adoption
- `R/example.R` - Toy simulation for testing (264 lines)
  - `GenerateFakeData()` - Simple DGP for unit tests
  - `CoverageCheck()` - Basic coverage simulation
  - NOT the paper simulations
- `R/unit-tests/unit-tests.R` - Formal unit tests

**What's missing:**
- Simulation 1 code (Sant'Anna-based DGP with positivity violations)
- Simulation 2 code (Flexible DGP with various functional forms)
- Any simulation result tables or data files

---

## Key Decisions

None yet.

---

## Problems Solved

1. ✓ Successfully cloned gdid repository from RAND GitLab
2. ✓ Mapped directory structure and identified all R files
3. ✓ Understood DICE estimator implementation structure
4. ✓ Extracted complete specifications for Simulation 1 and 2 from paper
5. ✓ Read and understood Callaway et al. (2024) paper
6. ✓ Created formal specification for Callaway estimator implementation
7. ✓ Resolved Simulation 2 applicability: Callaway works by treating each control unit as its own group (outcome-based matching)
8. ✓ Added complete specs for NEW Simulations 3 & 4 to specs document
9. ✓ Fixed attribute-setting bug for empty G* in IdentifyCloseComparisonGroups()
10. ✓ Created comprehensive test script (test_callaway.R) with 8 test cases

---

## Open Questions

1. ~~Where is the code for Simulation 1 and Simulation 2?~~ **RESOLVED**
2. ~~What are the exact DGP specifications?~~ **RESOLVED** - see simulation-specs.md
3. ~~What estimators were compared?~~ **RESOLVED** - see simulation-specs.md
4. ~~How does Callaway estimator work?~~ **RESOLVED** - see callaway-estimator-spec.md
5. What threshold should we use for "close" comparison groups? (δ = 0.1, 0.25, or 0.5?)
6. Should we use KS test, quantile matching, or mean matching for distributional similarity?
7. What are the exact parameter values (c, d, β) in Simulation 2?
8. Cluster submission: What resources are available?

---

## Key Deliverables Created

### Day 1:
1. **simulation-specs.md** - Complete DGP specifications extracted from paper
   - Simulation 1: Sant'Anna-based with positivity violations
   - Simulation 2: Flexible DGP with various functional forms
   - All parameter values and estimator details

2. **callaway-estimator-spec.md** - Formal specification for Callaway implementation
   - Mathematical definitions (G*, G*_mean, G*_dist)
   - Algorithm for identification and estimation
   - Relationship to DICE
   - Implementation pseudocode

### Day 2:
3. **callaway-implementation-design.md** - Complete implementation design
   - 5 design decisions with rationale
   - 4 function specifications with full pseudocode
   - Integration strategy for simulation framework
   - Data structure requirements
   - Diagnostic outputs and implementation checklist

### Day 3:
4. **callaway.R** - Skeleton R code for all functions (500 lines)
   - IdentifyCloseComparisonGroups(), EstimateCallaway()
   - CallawayBootstrapSE(), Callaway.Estimate()
   - Complete roxygen2 documentation
   - Input validation and error handling

5. **parallelization-strategy.md** - Cluster submission strategy
   - Workload: 112-225 hours single-threaded
   - Recommendation: 50-100 cores → 6-13 hours
   - SLURM templates and checkpointing
   - Memory requirements (2 GB per core)

6. **data-flow-diagram.md** - Pipeline documentation
   - Complete data flow visualization
   - Structure specifications at each stage
   - Memory footprint (~250 MB per rep)
   - File size estimates (~30 MB total)

7. **phase0-complete-summary.md** - Comprehensive wrap-up
   - All deliverables and decisions summarized
   - Implementation roadmap (Phases 1-5)
   - Risk assessment and mitigation
   - Success criteria and next steps

---

## Phase 0 Day 2 Accomplishments

### Design Decisions Made:
1. **Three methods**: Implement G*_mean(1), G*_mean(S), G*_dist(S) - all three!
2. **Distance metrics**:
   - Mean-based: δ = 0.25 SD (with sensitivity to 0.1, 0.5)
   - Dist-based: Component-wise KS test with α = 0.10
3. **Weighting**: Equal weights across G* (default)
4. **Inference**: Cluster bootstrap with B = 500
5. **Multivariate**: Component-wise tests for multiple pre-periods

### Functions Designed:
1. `IdentifyCloseComparisonGroups()` - Find G* using chosen method
2. `EstimateCallaway()` - Compute point estimate from G*
3. `CallawayBootstrapSE()` - Bootstrap inference
4. `Callaway.Estimate()` - Main user-facing wrapper

### Integration Plan:
- **Simulation 1**: Create state-level group structure OR treat each unit as its own group
- **Simulation 2**: Treat each control unit as its own group (unit-level matching)
  - Makes Callaway equivalent to outcome-based matching
  - Use G*_mean(1) and G*_mean(S) (skip G*_dist since n=1 per group)
  - Interesting contrast: Callaway selects close controls vs DICE uses all controls
- All functions follow gdid coding patterns (roxygen2 docs, tibble outputs, cross-fitting style)

### Key Insight from User Question:
**Callaway IS applicable to Simulation 2!** Each control unit can be its own "group", turning Callaway into a matching estimator that selects controls with similar pre-treatment outcomes.

---

## Next Steps (Phase 0 Day 3)

**Tomorrow (Day 3):**
1. Address open questions with user
2. Create skeleton R code for all 4 functions
3. Design parallelization strategy for cluster submission
4. Create data flow diagrams
5. Finalize Phase 0 deliverables and handoff to Phase 1

**Open Questions for User:**
1. ~~Should we add group structure to Simulation 2, or skip Callaway there?~~ **RESOLVED**: Each control unit is its own group!
2. Threshold default δ = 0.25 OK, or want different default?
3. Bootstrap B = 500 sufficient?
4. Cluster resources: How many cores? Parallelize strategy?
5. For Simulation 1: State-level groups OR unit-level groups (like Sim 2)?

**Then Phase 1 (Days 4-8):** Begin coding and unit testing Callaway estimator

---

## Phase 1 Completion (2026-06-02)

### Callaway Implementation Committed (ec12ae4)

**Files created:**
- `gdid/R/callaway.R` - Group-level Callaway with tau_mr (multiply robust)
- `gdid/R/callaway_unit.R` - Unit-level adaptation for Sim 2
- `gdid/R/sim_callaway_integration.R` - Pipeline wrappers for all 3 simulations
- `gdid/R/test_callaway_group.R` - TWFE validation (ATT=2.046, true=2)
- `gdid/R/test_callaway_unit.R` - Unit-level scenarios + threshold sensitivity
- `gdid/R/test_sim2_integration.R` - 20-rep mini simulation

**Key findings:**
1. Group-level tau_mr works well: error 0.046 averaged across treated groups
2. Unit-level Callaway has persistent bias (~0.3) - expected since method needs groups
3. gDiD (DICE without ML) outperforms unit-level Callaway when stable bias holds
4. These findings are useful for paper positioning

**Next:** Bring original simulation code into active project, wire up Callaway into the full simulation pipeline
