#!/bin/bash
#SBATCH --job-name=dice_sim2
#SBATCH -o scripts/logs/sim2_%A_%a.out
#SBATCH -e scripts/logs/sim2_%A_%a.err
#SBATCH --array=1-90
#SBATCH -t 0-04:00
#SBATCH --mem=4G
#SBATCH -c 1
#SBATCH -p short

# Run Simulation 2
#
# Timing estimates per rep (3 models, n=1000):
#   "full" (SL.glm + ranger + gam): ~54s/rep → 100 reps = ~1.5 hr per model
#   "fast" (SL.glm only):           ~5s/rep  → 100 reps = ~8 min per model
#
# Empirical timing (O2 cluster, n=1000, 1 scenario, all 3 models):
#   "fast" (glm only): ~107s/rep including cDiD+Callaway overhead
#   57 reps x 107s = ~6100s = ~1.7 hr/job
#
# With 4-hour time limit: 57 reps/chunk is safe
# Total reps per scenario: 57 x 9 = 513
# 500 reps in fast mode is recommended for initial results
#
# Usage: cd /path/to/dice && sbatch scripts/slurm_sim2.sh

# === CLUSTER CONFIG (edit for your environment) ===
module load gcc/14.2.0 R/4.4.2

# Change to project root (SLURM_SUBMIT_DIR is where sbatch was called)
cd "${SLURM_SUBMIT_DIR}"

# Map array task to scenario (1-10) and chunk (1-9)
SCENARIO=$(( (($SLURM_ARRAY_TASK_ID - 1) / 9) + 1 ))
CHUNK=$(( (($SLURM_ARRAY_TASK_ID - 1) % 9) + 1 ))

# === CONFIGURE HERE ===
SL_MODE="fast"        # "full" or "fast"
N_REPS=57             # 57 x 9 chunks = 513 total reps, ~1.5 hr/job (fast)
SAMPLE_SIZE=1000
# For full mode: N_REPS=33, ~1.5 hr/job
# ======================

mkdir -p scripts/logs scripts/results

export DICE_SEED_OFFSET=$(( ($CHUNK - 1) * 200 ))

R CMD BATCH --no-save --no-restore "--args $N_REPS $SAMPLE_SIZE $SCENARIO $SL_MODE" scripts/run_sim2.R scripts/logs/sim2_${SLURM_ARRAY_TASK_ID}.Rout
