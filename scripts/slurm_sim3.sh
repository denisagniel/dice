#!/bin/bash
#SBATCH --job-name=dice_sim3
#SBATCH --output=scripts/logs/sim3_%a.out
#SBATCH --error=scripts/logs/sim3_%a.err
#SBATCH --array=1-36
#SBATCH --time=02:00:00
#SBATCH --mem=4G
#SBATCH --cpus-per-task=1
#SBATCH --partition=standard

# Run Simulation 3 (TWFE with groups)
#
# Timing: ~2 sec/rep in fast mode (very fast due to simple DGP)
# Split: 4 sigma_alpha values x 9 chunks = 36 jobs
# Each job: 56 reps x 4s ≈ 4 min (fast) or 56 reps x 30s ≈ 28 min (full)
# Total: 56 x 9 = 504 reps per sigma_alpha
#
# Usage: cd /path/to/dice && sbatch scripts/slurm_sim3.sh

# === CLUSTER CONFIG (edit for your environment) ===
module load R/4.3.0  # adjust: e.g., module load r/4.4.0

cd "${SLURM_SUBMIT_DIR}"

# Map array task to sigma_alpha scenario (1-4) and chunk (1-9)
SCENARIO_IDX=$(( (($SLURM_ARRAY_TASK_ID - 1) / 9) + 1 ))
CHUNK=$(( (($SLURM_ARRAY_TASK_ID - 1) % 9) + 1 ))

# Map scenario index to sigma_alpha value
case $SCENARIO_IDX in
  1) SIGMA_ALPHA="0.5" ;;
  2) SIGMA_ALPHA="1.0" ;;
  3) SIGMA_ALPHA="1.5" ;;
  4) SIGMA_ALPHA="2.5" ;;
esac

N_REPS=56
SAMPLE_SIZE=1000
SL_MODE="fast"  # "fast" (~4 min/job) or "full" (~28 min/job)

mkdir -p scripts/logs scripts/results

export DICE_SEED_OFFSET=$(( ($CHUNK - 1) * 200 ))

Rscript scripts/run_sim3_twfe.R $N_REPS $SAMPLE_SIZE $SL_MODE $SIGMA_ALPHA
