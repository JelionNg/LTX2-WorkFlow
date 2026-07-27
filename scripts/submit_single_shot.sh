#!/usr/bin/env bash
# Submit 单次 Ingredients distilled 冒烟测试
set -euo pipefail

SCRIPTS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "${SCRIPTS}/.." && pwd)"
SBATCH_SCRIPT="${ROOT}/slurm/sbatch_ingredients_distilled.sh"
DEFAULT_SHEET="${ROOT}/assets/soul.png"

mkdir -p "${ROOT}/logs" "${ROOT}/outputs"

if [[ -z "${reference_sheet:-}" && ! -f "${DEFAULT_SHEET}" ]]; then
    echo "Reference sheet missing: ${DEFAULT_SHEET}" >&2
    exit 1
fi

scancel --name=ltx2-ingredients 2>/dev/null || true

export reference_sheet="${reference_sheet:-${DEFAULT_SHEET}}"
export SEED="${SEED:-42}"
export OFFLOAD="${OFFLOAD:-cpu}"
export skip_stage_2="${skip_stage_2:-1}"
export output_path="${output_path:-${ROOT}/outputs/ingredients_distilled.mp4}"

JOB_ID="$(sbatch \
    --export=ALL,reference_sheet,SEED,OFFLOAD,skip_stage_2,output_path,MIN_FREE_MB,WAIT_MAX_SEC,MODELS_ROOT,ENV_NAME \
    "${SBATCH_SCRIPT}" | awk '{print $NF}')"

echo "Submitted Slurm job: ${JOB_ID}"
echo "Output: ${output_path}"
