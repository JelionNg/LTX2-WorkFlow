#!/bin/bash
#SBATCH --job-name=ltx2-soul-post
#SBATCH --error=/sfs/home/wujinglei/workspace/LightX2V/logs/soul_post.err
#SBATCH --output=/sfs/home/wujinglei/workspace/LightX2V/logs/soul_post.log
#SBATCH --partition=cluster
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=1
#SBATCH --gres=gpu:1
#SBATCH --cpus-per-task=16
#SBATCH --time=24:00:00

set -euo pipefail

ENV_NAME="lightx2v"
CONDA_BASE="/sfs/public/softwares/miniforge3"
ROOT="/sfs/home/wujinglei/workspace/LightX2V"

# shellcheck source=/dev/null
source "${CONDA_BASE}/etc/profile.d/conda.sh"
conda activate "${ENV_NAME}"

CONDA_ENV="$(conda env list | awk -v n="${ENV_NAME}" '$1==n {print $NF}')"
export PIP_USER=0
export PYTHONNOUSERSITE=1
export PYTHONUNBUFFERED=1
export PATH="${CONDA_ENV}/bin:/usr/bin:/bin"
export PYTHONPATH="${ROOT}:${PYTHONPATH:-}"

mkdir -p "${ROOT}/logs" "${ROOT}/save_results"
cd "${ROOT}"

echo "========== $(date '+%F %T') LTX-2.3 Ingredients — Soul Postman test =========="
echo "Node: $(hostname)"
echo "CUDA_VISIBLE_DEVICES=${CUDA_VISIBLE_DEVICES:-unset}"
nvidia-smi --query-gpu=index,name,memory.total,memory.free --format=csv 2>/dev/null || true

# Wait until Slurm-assigned GPU has enough free VRAM (22B DiT + shared-node overhead).
GPU_ID="${CUDA_VISIBLE_DEVICES:-0}"
MIN_FREE_MB="${MIN_FREE_MB:-45000}"
WAIT_MAX_SEC="${WAIT_MAX_SEC:-7200}"
waited=0
while true; do
    free_mb="$(nvidia-smi --query-gpu=memory.free --format=csv,noheader,nounits -i "${GPU_ID}" 2>/dev/null | tr -d ' ')"
    echo "GPU ${GPU_ID} free memory: ${free_mb:-?} MiB (need >= ${MIN_FREE_MB})"
    if [[ -n "${free_mb}" && "${free_mb}" -ge "${MIN_FREE_MB}" ]]; then
        break
    fi
    if (( waited >= WAIT_MAX_SEC )); then
        echo "Timeout: GPU ${GPU_ID} still too crowded after ${WAIT_MAX_SEC}s. Try again later."
        exit 1
    fi
    echo "Waiting 60s for GPU ${GPU_ID} to free up..."
    sleep 60
    waited=$((waited + 60))
done
echo "-------------------------------------------------------------------------------"

bash project/soul_post/run_test.sh

echo "========== $(date '+%F %T') Done =========="
