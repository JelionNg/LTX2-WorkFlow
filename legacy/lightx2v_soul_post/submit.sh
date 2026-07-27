#!/usr/bin/env bash
# Submit Soul Postman Ingredients IC-LoRA test via Slurm (cluster partition).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
SBATCH_SCRIPT="${ROOT}/scripts/ltx2/sbatch_soul_post.sh"
SHEET_MP4="${ROOT}/project/soul_post/out/soul_sheet_768x448.mp4"

mkdir -p "${ROOT}/logs"

if [[ ! -f "${SHEET_MP4}" ]]; then
    echo "Reference video missing. Run first:"
    echo "  bash project/soul_post/prepare_sheet.sh"
    exit 1
fi

# Cancel previous job with the same name to avoid duplicate GPU use.
scancel --name=ltx2-soul-post 2>/dev/null || true

JOB_ID="$(sbatch "${SBATCH_SCRIPT}" | awk '{print $NF}')"

echo "Submitted Slurm job: ${JOB_ID}"
echo ""
echo "LTX-2.3 22B + Ingredients IC-LoRA (768×448, 121 frames, 30 steps)"
echo "First run may take a long time to load weights and offload layers."
echo ""
echo "常用命令:"
echo "  sinfo"
echo "  squeue -u wujinglei"
echo "  scancel ${JOB_ID}"
echo "  tail -f ${ROOT}/logs/soul_post.log"
echo "  tail -f ${ROOT}/logs/soul_post.err"
echo ""
echo "Output video:"
echo "  ${ROOT}/save_results/soul_postman_ingredients_test.mp4"
