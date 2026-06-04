#!/bin/bash
# Deploy all simulations to cluster
# Usage: cd /path/to/dice && bash scripts/deploy_sims.sh
#
# This script:
# 1. Pulls latest code
# 2. Clears old sim1/sim2 results and logs (keeps sim3)
# 3. Submits sim1 and sim2 SLURM jobs

set -e

echo "=== Deploying DICE simulations ==="

# Verify we're in the right directory
if [ ! -f "gdid/R/gdid.R" ]; then
  echo "ERROR: Run from the dice/ project root."
  exit 1
fi

# Pull latest
echo ""
echo "--- Pulling latest code ---"
git pull

# Clear old sim1/sim2 results (keep sim3 — those are correct)
echo ""
echo "--- Clearing old sim1/sim2 results and logs ---"
rm -f scripts/results/sim1_*
rm -f scripts/results/sim2_*
rm -f scripts/logs/sim1_*
rm -f scripts/logs/sim2_*
echo "Done. sim3 results preserved."

# Ensure directories exist
mkdir -p scripts/logs scripts/results

# Submit jobs
echo ""
echo "--- Submitting Simulation 1 (72 jobs: 4 zeta x 18 chunks, ~2hr each) ---"
SIM1_JOB=$(sbatch --parsable scripts/slurm_sim1.sh)
echo "Sim 1 submitted: job $SIM1_JOB"

echo ""
echo "--- Submitting Simulation 2 (90 jobs: 10 scenarios x 9 chunks, ~4hr each) ---"
SIM2_JOB=$(sbatch --parsable scripts/slurm_sim2.sh)
echo "Sim 2 submitted: job $SIM2_JOB"

echo ""
echo "=== Deployment complete ==="
echo "Monitor with: sacct -j $SIM1_JOB,$SIM2_JOB --format=JobID,State,Elapsed,MaxRSS"
echo "After completion, run: Rscript scripts/combine_results.R"
