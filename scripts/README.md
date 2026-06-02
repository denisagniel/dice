# DICE Simulation Scripts

## Quick Start

```bash
# 1. Install packages (run once on cluster)
Rscript scripts/setup_cluster.R

# 2. Quick local test (from project root)
Rscript scripts/run_sim3_twfe.R 5 500 fast 1.5     # ~10 sec
Rscript scripts/run_sim2.R 2 500 4 fast             # ~3 min
Rscript scripts/run_sim1_csa.R 2 500 fast           # ~5 min

# 3. Submit to cluster (from project root)
sbatch scripts/slurm_sim3.sh   # 36 jobs, ~4 min each
sbatch scripts/slurm_sim2.sh   # 90 jobs, ~1.5 hr each
sbatch scripts/slurm_sim1.sh   # 18 jobs, ~1.5 hr each

# 4. Combine results after all jobs finish
Rscript scripts/combine_results.R
```

## Simulations

| Sim | Script | What It Tests | Jobs | Time/Job |
|-----|--------|---------------|------|----------|
| 3 (TWFE) | `run_sim3_twfe.R` | Unobserved heterogeneity, natural groups | 36 | ~4 min |
| 2 (Flexible) | `run_sim2.R` | Latent confounding, stable bias | 90 | ~1.5 hr |
| 1 (CSA) | `run_sim1_csa.R` | Covariate-based confounding | 18 | ~1.5 hr |

## CLI Arguments

```
run_sim2.R      [n_reps] [sample_size] [scenario_idx] [sl_mode]
run_sim1_csa.R  [n_reps] [sample_size] [sl_mode]
run_sim3_twfe.R [n_reps] [sample_size] [sl_mode] [sigma_alpha]
```

- `sl_mode`: "fast" (SL.glm only) or "full" (SL.glm + ranger + gam)
- `sigma_alpha`: 0.5, 1.0, 1.5, 2.5, or 0 for all scenarios

## Cluster Configuration

Edit the `# === CLUSTER CONFIG ===` section in each `slurm_*.sh`:
- `module load R/4.3.0` → your cluster's R module
- Scripts auto-detect project root via `SLURM_SUBMIT_DIR`
- Run `sbatch` from the `dice/` project root directory

## Required R Packages

tidyverse, sandwich, SuperLearner, gam, ranger, MASS, assertthat

## Output

Results saved to `scripts/results/` as `.rds` files. Run `combine_results.R` to merge chunks and produce paper-ready CSV tables.
