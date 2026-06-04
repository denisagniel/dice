#!/bin/bash
#SBATCH --job-name=dice_sim1
#SBATCH -o scripts/logs/sim1_%A_%a.out
#SBATCH -e scripts/logs/sim1_%A_%a.err
#SBATCH --array=1-72
#SBATCH -t 0-02:00
#SBATCH --mem=8G
#SBATCH -c 1
#SBATCH -p short

# Run Simulation 1 (CSA) across 4 zeta values x 18 chunks = 72 jobs
#
# Paper tests zeta = {0, 0.1, 0.3, 0.5}
# Each zeta: 18 chunks of 28 reps = 504 reps total
# Timing: ~3 min/rep (2 models) with full SL → 28 reps ≈ 84 min
#
# Array mapping:
#   Tasks 1-18:  zeta = 0
#   Tasks 19-36: zeta = 0.1
#   Tasks 37-54: zeta = 0.3
#   Tasks 55-72: zeta = 0.5
#
# Usage: cd /path/to/dice && sbatch scripts/slurm_sim1.sh

# === CLUSTER CONFIG (edit for your environment) ===
module load gcc/14.2.0 R/4.4.2

cd "${SLURM_SUBMIT_DIR}"

# === CONFIGURE HERE ===
N_REPS=28
SAMPLE_SIZE=1000
SL_MODE="full"
# ======================

# Map array task to zeta and chunk
ZETA_IDX=$(( ($SLURM_ARRAY_TASK_ID - 1) / 18 ))
CHUNK=$(( ($SLURM_ARRAY_TASK_ID - 1) % 18 + 1 ))

# Zeta values: 0, 0.1, 0.3, 0.5
ZETA_VALS=(0 0.1 0.3 0.5)
ZETA=${ZETA_VALS[$ZETA_IDX]}

# Different seed per chunk
export DICE_SEED_OFFSET=$(( ($CHUNK - 1) * 100 ))

mkdir -p scripts/logs scripts/results

R CMD BATCH --no-save --no-restore "--args $N_REPS $SAMPLE_SIZE $SL_MODE $ZETA" scripts/run_sim1_csa.R scripts/logs/sim1_${SLURM_ARRAY_TASK_ID}.Rout
