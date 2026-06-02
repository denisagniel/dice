# Parallelization Strategy for DICE Simulations
**Date:** 2026-05-27 (Phase 0 Day 3)
**Purpose:** Design parallel execution strategy for cluster submission

---

## Simulation Workload Estimate

### Total Computational Load

**Simulation 1 (Sant'Anna):**
- 2 settings (Linear, Nonlinear) × 4 ζ values = 8 scenarios
- 500 replications per scenario = 4,000 total replications
- 8 estimators per replication
- Estimated time per rep: ~30-60 seconds (with SuperLearner)
- **Total: 33-67 hours single-threaded**

**Simulation 2 (Flexible DGP):**
- 3 functional forms (Linear, Additive, Nonlinear)
- 3 γ_t specs × 2 β_t specs = 6 scenarios per form
- 18 total scenarios
- 500 replications per scenario = 9,000 total replications
- 8-10 estimators per replication (including Callaway variants)
- Estimated time per rep: ~30-60 seconds
- **Total: 75-150 hours single-threaded**

**Simulation 3 (Two-Way FE - NEW):**
- 1 scenario (unobserved heterogeneity)
- 500 replications
- 8-10 estimators per replication
- Estimated time per rep: ~30-60 seconds
- **Total: 4-8 hours single-threaded**

**Grand Total: 112-225 hours single-threaded** (~5-10 days)

---

## Parallelization Options

### Option 1: Parallelize Across Replications (RECOMMENDED)

**Strategy:** Run each simulation replication on separate core

```R
# Master script runs on login node
library(parallel)
library(foreach)
library(doParallel)

# Setup cluster
n_cores <- 50  # User to confirm available cores
cl <- makeCluster(n_cores)
registerDoParallel(cl)

# Export functions to workers
clusterExport(cl, c("GDiD.DataProcess", "GenerateEIFs",
                     "Callaway.Estimate", "GenerateSimulationData"))

# Parallel loop over replications
results <- foreach(rep = 1:500, .combine = rbind) %dopar% {

  # Generate data for this replication
  data <- GenerateSimulationData(seed = rep, ...)

  # Run all estimators
  dice_result <- RunDICE(data)
  callaway_result <- RunCallaway(data)

  # Combine and return
  bind_rows(dice_result, callaway_result) %>%
    mutate(rep = rep)
}

stopCluster(cl)
```

**Pros:**
- Simplest to implement
- Each replication is independent
- Easy to checkpoint and resume
- Scales linearly with cores

**Cons:**
- Each worker must load all packages/functions
- Memory usage: n_cores × size_per_worker

**Time Estimate:**
- With 50 cores: 112-225 hours / 50 = 2.2-4.5 hours
- With 100 cores: 112-225 hours / 100 = 1.1-2.3 hours

---

### Option 2: Parallelize Across Scenarios

**Strategy:** Run each scenario (ζ value, functional form, etc.) on separate core

```R
# Define all scenarios
scenarios <- expand.grid(
  simulation = c("sim1", "sim2", "sim3"),
  setting = c("linear", "nonlinear", ...),
  parameter = c(0, 0.1, 0.3, 0.5)
)

# Parallelize across scenarios
results <- foreach(s = 1:nrow(scenarios), .combine = rbind) %dopar% {

  scenario <- scenarios[s, ]

  # Run 500 reps for this scenario (sequential within worker)
  scenario_results <- lapply(1:500, function(rep) {
    data <- GenerateSimulationData(scenario, rep)
    RunAllEstimators(data)
  })

  bind_rows(scenario_results)
}
```

**Pros:**
- Better for heterogeneous scenarios (some slower than others)
- Lower total memory usage

**Cons:**
- Doesn't fully utilize parallelism (only ~27 scenarios total)
- Some workers idle if scenarios finish at different times
- Less efficient than Option 1

---

### Option 3: Nested Parallelization (ADVANCED)

**Strategy:** Outer loop over scenarios, inner loop over replications

```R
# Outer: scenarios across nodes/job array
# Inner: replications within each node

# For each scenario, submit separate SLURM job
for scenario in scenarios:
  sbatch --array=1-500 run_scenario.sh scenario
```

**Pros:**
- Maximum parallelization
- Can use SLURM job arrays
- Efficient for large-scale clusters

**Cons:**
- Complex to implement
- Requires SLURM/batch system
- Harder to debug

---

## Recommended Approach: Option 1 with Chunking

### Implementation Strategy

**Step 1: Chunk replications for easier checkpointing**

```R
# Instead of all 500 reps at once, do chunks of 100
n_chunks <- 5
chunk_size <- 100

for (chunk in 1:n_chunks) {

  reps_start <- (chunk - 1) * chunk_size + 1
  reps_end <- chunk * chunk_size

  results_chunk <- foreach(rep = reps_start:reps_end, .combine = rbind) %dopar% {
    RunSimulation(rep)
  }

  # Save checkpoint
  saveRDS(results_chunk, file = paste0("results_chunk_", chunk, ".rds"))
}

# Combine all chunks
all_results <- map(1:n_chunks, ~readRDS(paste0("results_chunk_", .x, ".rds"))) %>%
  bind_rows()
```

**Step 2: Error handling and recovery**

```R
results <- foreach(rep = 1:500, .combine = rbind,
                   .errorhandling = "pass") %dopar% {

  tryCatch({
    # Run simulation
    result <- RunSimulation(rep)
    result$status <- "success"
    result

  }, error = function(e) {
    # Return error info instead of crashing
    tibble(
      rep = rep,
      status = "error",
      error_message = as.character(e)
    )
  })
}

# Check for errors
errors <- results %>% filter(status == "error")
if (nrow(errors) > 0) {
  warning(paste(nrow(errors), "replications failed"))
  print(errors)
}
```

---

## File Organization for Cluster

### Directory Structure

```
dice/
├── simulations/
│   ├── sim1_santanna.R           # Sim 1 runner script
│   ├── sim2_flexible.R           # Sim 2 runner script
│   ├── sim3_twowayfe.R           # Sim 3 runner script
│   ├── dgp_functions.R           # Data generation functions
│   ├── estimator_wrappers.R     # Wrapper functions for all estimators
│   └── utils.R                   # Utility functions
├── cluster_scripts/
│   ├── run_sim1.sh               # SLURM script for Sim 1
│   ├── run_sim2.sh               # SLURM script for Sim 2
│   ├── run_sim3.sh               # SLURM script for Sim 3
│   └── combine_results.R         # Aggregate results from all chunks
├── results/
│   ├── sim1/
│   │   ├── chunk_001.rds
│   │   ├── chunk_002.rds
│   │   └── ...
│   ├── sim2/
│   └── sim3/
└── tables/
    ├── sim1_table.tex
    ├── sim2_table.tex
    └── sim3_table.tex
```

---

## SLURM Script Template

```bash
#!/bin/bash
#SBATCH --job-name=dice_sim1
#SBATCH --output=logs/sim1_%A_%a.out
#SBATCH --error=logs/sim1_%A_%a.err
#SBATCH --time=04:00:00
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=50
#SBATCH --mem=100G
#SBATCH --array=1-5  # 5 chunks of 100 reps each

# Load R module
module load R/4.2.0

# Set environment
export OMP_NUM_THREADS=1
export OPENBLAS_NUM_THREADS=1

# Run simulation for this chunk
Rscript --vanilla simulations/sim1_santanna.R \
  --chunk=${SLURM_ARRAY_TASK_ID} \
  --n_cores=50 \
  --output_dir=results/sim1/

echo "Chunk ${SLURM_ARRAY_TASK_ID} complete"
```

---

## R Script Template

```R
#!/usr/bin/env Rscript

# Parse command line arguments
args <- commandArgs(trailingOnly = TRUE)
chunk_id <- as.integer(args[1])
n_cores <- as.integer(args[2])
output_dir <- args[3]

# Setup
library(tidyverse)
library(parallel)
library(doParallel)
source("simulations/dgp_functions.R")
source("simulations/estimator_wrappers.R")
source("gdid/R/gdid.R")
source("gdid/R/callaway.R")

# Chunk parameters
chunk_size <- 100
reps_start <- (chunk_id - 1) * chunk_size + 1
reps_end <- chunk_id * chunk_size

# Setup parallel cluster
cl <- makeCluster(n_cores)
registerDoParallel(cl)

# Export to workers
clusterEvalQ(cl, {
  library(tidyverse)
  library(SuperLearner)
  source("simulations/dgp_functions.R")
  source("simulations/estimator_wrappers.R")
  source("gdid/R/gdid.R")
  source("gdid/R/callaway.R")
})

# Run simulations
cat("Running replications", reps_start, "to", reps_end, "\n")

results <- foreach(rep = reps_start:reps_end,
                   .combine = rbind,
                   .errorhandling = "pass") %dopar% {

  # Set seed for reproducibility
  set.seed(rep)

  # Generate data
  data <- GenerateSim1Data(zeta = 0.1, setting = "linear", n = 1000)

  # Run estimators
  dice_results <- RunDICEEstimators(data)
  callaway_results <- RunCallawayEstimators(data)

  # Combine
  bind_rows(dice_results, callaway_results) %>%
    mutate(
      rep = rep,
      zeta = 0.1,
      setting = "linear"
    )
}

# Stop cluster
stopCluster(cl)

# Save results
output_file <- file.path(output_dir, paste0("chunk_", sprintf("%03d", chunk_id), ".rds"))
saveRDS(results, output_file)

cat("Saved results to", output_file, "\n")
cat("Chunk", chunk_id, "complete!\n")
```

---

## Resource Requirements

### Per-Core Requirements

**Memory:**
- Base R: ~500 MB
- SuperLearner: ~1 GB per model fit
- Data: ~100 MB per replication
- **Total per core: ~2 GB**

**With 50 cores: 100 GB RAM total**

### Time Estimates by Configuration

| Cores | Time per Sim | Total Time (3 sims) |
|-------|--------------|---------------------|
| 25    | 4-9 hours    | 12-27 hours         |
| 50    | 2-4.5 hours  | 6-13.5 hours        |
| 100   | 1-2.3 hours  | 3-7 hours           |
| 200   | 0.5-1.2 hrs  | 1.5-3.5 hours       |

**Recommendation: 50-100 cores for reasonable runtime (~6-13 hours total)**

---

## Checkpointing Strategy

### Why Checkpoint?
- Long-running jobs may be preempted
- Hardware failures
- Need to modify estimators mid-run
- Incremental progress monitoring

### How to Checkpoint

**Option A: Chunk-based (RECOMMENDED)**
- Save results after each chunk (100 reps)
- Resume from last completed chunk if interrupted

**Option B: Replication-based**
- Save each replication result immediately
- More I/O overhead, but maximum recovery

**Option C: Periodic saves**
- Save every N minutes regardless of completion
- Use flock or similar to prevent concurrent writes

---

## Testing Plan

**Phase 1: Single replication**
```R
# Test all estimators on one dataset
result <- RunSimulation(rep = 1)
```

**Phase 2: Small parallel test**
```R
# Test parallelization with 10 reps on 5 cores
cl <- makeCluster(5)
results <- foreach(rep = 1:10) %dopar% RunSimulation(rep)
stopCluster(cl)
```

**Phase 3: Full chunk test**
```R
# Test one complete chunk (100 reps)
results_chunk <- RunChunk(chunk_id = 1, n_cores = 50)
```

**Phase 4: Full simulation**
```R
# Submit all chunks to cluster
sbatch --array=1-5 run_sim1.sh
```

---

## Monitoring and Diagnostics

### While Running

**Check progress:**
```bash
# Count completed replications
ls results/sim1/*.rds | wc -l

# Check for errors in logs
grep -i error logs/*.err

# Monitor resource usage
squeue -u $USER
sacct -j <job_id> --format=JobID,Elapsed,MaxRSS,State
```

**Check intermediate results:**
```R
# Load and inspect partial results
results_so_far <- list.files("results/sim1", full.names = TRUE) %>%
  map(readRDS) %>%
  bind_rows()

# Quick summary
results_so_far %>%
  group_by(estimator) %>%
  summarize(
    n_reps = n(),
    mean_estimate = mean(estimate),
    mean_rmse = mean((estimate - true_tau)^2)
  )
```

### After Completion

**Aggregate results:**
```R
# Combine all chunks
source("cluster_scripts/combine_results.R")
final_results <- CombineAllChunks("results/sim1")

# Generate tables
GenerateTables(final_results, "tables/sim1_table.tex")
```

---

## Questions for User

1. **How many cores available?** (Determines parallelization strategy)
   - If < 50: Use chunking with smaller chunks
   - If 50-100: Recommended configuration (SLURM array job)
   - If > 100: Can finish faster or run larger simulations

2. **Time limits?** (Determines chunk size)
   - 4 hour limit → chunks of 50-75 reps
   - 8 hour limit → chunks of 100 reps
   - 24 hour limit → chunks of 200+ reps

3. **Memory per node?** (Determines cores per node)
   - 100 GB → max 50 cores
   - 200 GB → max 100 cores
   - 500 GB → max 200 cores

4. **SLURM or other batch system?** (Determines submission strategy)
   - SLURM → Use job arrays and sbatch
   - PBS → Use qsub with array
   - None → Use R parallel directly on large machine

5. **Storage limits?** (Determines result storage strategy)
   - Each chunk file: ~10-50 MB
   - Total for all simulations: ~5-10 GB
