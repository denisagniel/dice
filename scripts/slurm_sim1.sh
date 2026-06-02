#!/bin/bash
#SBATCH --job-name=dice_sim1
#SBATCH --output=scripts/logs/sim1_%a.out
#SBATCH --error=scripts/logs/sim1_%a.err
#SBATCH --array=1-18
#SBATCH --time=02:00:00
#SBATCH --mem=8G
#SBATCH --cpus-per-task=1
#SBATCH --partition=standard

# Run Simulation 1 (CSA) - 18 chunks of 28 reps each ≈ 1.5 hours/job
# Sim 1 is slower than Sim 2 due to covariate-based ML (X1-X3)
# Total: 504 reps (28 x 18) across 2 models (Linear, Nonlinear)
# Timing: ~3 min/rep (2 models) with full SL → 28 reps ≈ 84 min
#
# Usage: cd /path/to/dice && sbatch scripts/slurm_sim1.sh

# === CLUSTER CONFIG (edit for your environment) ===
module load R/4.3.0  # adjust: e.g., module load r/4.4.0

cd "${SLURM_SUBMIT_DIR}"

N_REPS=28
SAMPLE_SIZE=1000

# Different seed per chunk
export DICE_SEED_OFFSET=$(( ($SLURM_ARRAY_TASK_ID - 1) * 100 ))

mkdir -p scripts/logs scripts/results

Rscript scripts/run_sim1_csa.R $N_REPS $SAMPLE_SIZE
