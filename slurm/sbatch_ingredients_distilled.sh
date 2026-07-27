#!/bin/bash
#SBATCH --job-name=ltx2-ingredients
#SBATCH --partition=cluster
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=1
#SBATCH --gres=gpu:1
#SBATCH --cpus-per-task=16
#SBATCH --time=12:00:00

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_NAME="${ENV_NAME:-lightx2v}"
CONDA_BASE="${CONDA_BASE:-/sfs/public/softwares/miniforge3}"

exec > >(tee -a "${ROOT}/logs/ingredients_distilled.log") 2> >(tee -a "${ROOT}/logs/ingredients_distilled.err" >&2)

source "${CONDA_BASE}/etc/profile.d/conda.sh"
conda activate "${ENV_NAME}"

CONDA_ENV="$(conda env list | awk -v n="${ENV_NAME}" '$1==n {print $NF}')"
export PIP_USER=0
export PYTHONNOUSERSITE=1
export PYTHONUNBUFFERED=1
export PATH="${CONDA_ENV}/bin:/usr/bin:/bin"
export LIBRARY_PATH="/usr/local/cuda/lib64/stubs:/usr/lib/x86_64-linux-gnu:${LIBRARY_PATH:-}"
export LD_LIBRARY_PATH="/usr/lib/x86_64-linux-gnu:/usr/local/cuda/lib64:${LD_LIBRARY_PATH:-}"

mkdir -p "${ROOT}/logs" "${ROOT}/outputs"
cd "${ROOT}"

echo "========== $(date '+%F %T') Ingredients distilled smoke test =========="
echo "Node: $(hostname)  ROOT=${ROOT}"
nvidia-smi --query-gpu=index,name,memory.total,memory.free --format=csv 2>/dev/null || true
echo "-------------------------------------------------------------------------------"

bash scripts/run_single_shot.sh

echo "========== $(date '+%F %T') Done =========="
