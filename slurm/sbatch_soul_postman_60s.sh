#!/bin/bash
#SBATCH --job-name=ltx2-sp60s
#SBATCH --partition=cluster
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=1
#SBATCH --gres=gpu:1
#SBATCH --cpus-per-task=16
#SBATCH --time=12:00:00

set -euo pipefail

# 仓库根目录 = 本脚本所在 slurm/ 的上一级
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
#SBATCH 的 --error/--output 在提交时由 sbatch 解析，故用相对仓库的路径在运行时重定向亦可；
# 提交前请确保 logs/ 存在；也可在 submit_60s.sh 里用 --output/--error 覆盖。

ENV_NAME="${ENV_NAME:-lightx2v}"
CONDA_BASE="${CONDA_BASE:-/sfs/public/softwares/miniforge3}"

exec > >(tee -a "${ROOT}/logs/soul_postman_60s.log") 2> >(tee -a "${ROOT}/logs/soul_postman_60s.err" >&2)

source "${CONDA_BASE}/etc/profile.d/conda.sh"
conda activate "${ENV_NAME}"

export PIP_USER=0
export PYTHONNOUSERSITE=1
export PYTHONUNBUFFERED=1
export PATH="$(conda env list | awk -v n="${ENV_NAME}" '$1==n {print $NF}')/bin:/usr/bin:/bin"
export LIBRARY_PATH="/usr/local/cuda/lib64/stubs:/usr/lib/x86_64-linux-gnu:${LIBRARY_PATH:-}"
export LD_LIBRARY_PATH="/usr/lib/x86_64-linux-gnu:/usr/local/cuda/lib64:${LD_LIBRARY_PATH:-}"

mkdir -p "${ROOT}/logs" "${ROOT}/outputs/soul_postman_60s"
cd "${ROOT}"

echo "========== $(date '+%F %T') Soul Postman 60s (segments ${START:-01}-${END:-10}) =========="
echo "Node: $(hostname)"
echo "ROOT=${ROOT}"
nvidia-smi --query-gpu=index,name,memory.total,memory.free --format=csv 2>/dev/null || true
echo "-------------------------------------------------------------------------------"

bash scripts/run_all.sh

echo "========== $(date '+%F %T') Done =========="
