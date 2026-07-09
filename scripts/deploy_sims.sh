#!/bin/bash
# Deploy DICE simulations to cluster
# Usage: cd /path/to/dice && bash scripts/deploy_sims.sh
#
# This script:
# 1. Pulls latest code
# 2. Clears old sim1/sim3 results and logs (keeps sim2 — its code is unchanged)
# 3. Submits sim1 and sim3 SLURM jobs
#
# Why sim1 + sim3 (not sim2): the 2026-07-09 audit remediation changed the
# Simulation 1 conditioning set (X2/X3/X4; X1 omitted) and fully rewrote
# Simulation 3 (staggered adoption with individual heterogeneity), so both must
# be regenerated. Simulation 2's code is unchanged, so its existing results
# remain valid and are preserved. To re-run sim2 as well, submit
# `sbatch scripts/slurm_sim2.sh` separately.

set -e

echo "=== Deploying DICE simulations (Sim 1 + Sim 3) ==="

# Verify we're in the right directory
if [ ! -f "dice/R/gdid.R" ]; then
  echo "ERROR: Run from the dice/ project root."
  exit 1
fi

# Pull latest
echo ""
echo "--- Pulling latest code ---"
git pull

# Clear old sim1/sim3 results (keep sim2 — its code is unchanged)
echo ""
echo "--- Clearing old sim1/sim3 results and logs ---"
rm -f scripts/results/sim1_*
rm -f scripts/results/sim3_*
rm -f scripts/logs/sim1_*
rm -f scripts/logs/sim3_*
echo "Done. sim2 results preserved."

# Ensure directories exist
mkdir -p scripts/logs scripts/results

# Submit jobs
echo ""
echo "--- Submitting Simulation 1 (72 jobs: 4 zeta x 18 chunks, ~2hr each) ---"
SIM1_JOB=$(sbatch --parsable scripts/slurm_sim1.sh)
echo "Sim 1 submitted: job $SIM1_JOB"

echo ""
echo "--- Submitting Simulation 3 (36 jobs: 4 sigma_alpha x 9 chunks) ---"
SIM3_JOB=$(sbatch --parsable scripts/slurm_sim3.sh)
echo "Sim 3 submitted: job $SIM3_JOB"

echo ""
echo "=== Deployment complete ==="
echo "Monitor with: sacct -j $SIM1_JOB,$SIM3_JOB --format=JobID,State,Elapsed,MaxRSS"
echo "After completion, run: Rscript scripts/combine_results.R"
