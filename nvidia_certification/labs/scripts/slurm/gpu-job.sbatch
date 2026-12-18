#!/bin/bash
# Example batch job (Lab 06):  sbatch gpu-job.sbatch   then: squeue, scontrol show job <id>, sacct (if enabled)
#SBATCH --job-name=gpu-demo
#SBATCH --partition=gpu
#SBATCH --gres=gpu:1
#SBATCH --cpus-per-task=2
#SBATCH --mem=4G
#SBATCH --time=00:05:00
#SBATCH --output=%x-%j.out

echo "Job $SLURM_JOB_ID on $(hostname) at $(date)"
echo "CUDA_VISIBLE_DEVICES=$CUDA_VISIBLE_DEVICES   (Slurm set this from the GRES allocation)"
nvidia-smi --query-gpu=index,name,utilization.gpu,memory.used --format=csv
# Hold the GPU for a while so you can watch queueing with a second job:
sleep "${HOLD_SECONDS:-60}"
echo "done"
