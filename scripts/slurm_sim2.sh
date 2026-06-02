#!/bin/bash
#SBATCH --job-name=dice_sim2
#SBATCH --output=scripts/logs/sim2_%a.out
#SBATCH --error=scripts/logs/sim2_%a.err
#SBATCH --array=1-90
#SBATCH --time=02:00:00
#SBATCH --mem=4G
#SBATCH --cpus-per-task=1
#SBATCH --partition=standard

# Run Simulation 2
#
# Timing estimates per rep (3 models, n=1000):
#   "full" (SL.glm + ranger + gam): ~54s/rep → 100 reps = ~1.5 hr per model
#   "fast" (SL.glm only):           ~5s/rep  → 100 reps = ~8 min per model
#
# Empirical timing (MacBook, n=1000, 1 scenario, all 3 models):
#   "full" (glm+ranger+gam): ~2.7 min/rep (54s/model)
#   "fast" (glm only):       ~1.6 min/rep (31s/model)
#
# For 1.5-hour target:
#   full mode: 33 reps/chunk  → 10 scenarios x 9 chunks = 90 jobs
#   fast mode: 57 reps/chunk  → 10 scenarios x 9 chunks = 90 jobs
#
# Total reps per scenario: 33 x 9 = 297 (full) or 57 x 9 = 513 (fast)
# 500 reps in fast mode is recommended for initial results
#
# Usage: cd /path/to/dice && sbatch scripts/slurm_sim2.sh

# === CLUSTER CONFIG (edit for your environment) ===
module load R/4.3.0  # adjust: e.g., module load r/4.4.0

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

Rscript scripts/run_sim2.R $N_REPS $SAMPLE_SIZE $SCENARIO $SL_MODE
