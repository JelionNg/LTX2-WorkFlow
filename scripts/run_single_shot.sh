#!/usr/bin/env bash
# 单次冒烟：原生 LTX-2 ICLoraPipeline（由 sbatch 或本地调用）
set -euo pipefail

SCRIPTS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "${SCRIPTS}/.." && pwd)"
SHEET="${reference_sheet:-${ROOT}/assets/soul.png}"
PROMPT_FILE="${PROMPT_FILE:-${ROOT}/prompts/prompt_single_shot.txt}"

if [[ ! -f "${SHEET}" ]]; then
    echo "Reference sheet missing: ${SHEET}" >&2
    exit 1
fi

if [[ -f "${PROMPT_FILE}" ]]; then
    prompt="$(cat "${PROMPT_FILE}")"
else
    prompt="Reference sheet: 角色、道具与场景

Generated video: 角色在场景中自然地说话并做轻微动作"
fi

export reference_sheet="${SHEET}"
export prompt
export output_path="${output_path:-${ROOT}/outputs/ingredients_distilled.mp4}"
export seed="${SEED:-${seed:-42}}"
export OFFLOAD="${OFFLOAD:-cpu}"
export skip_stage_2="${skip_stage_2:-1}"
export CUDA_VISIBLE_DEVICES="${CUDA_VISIBLE_DEVICES:-0}"

bash "${SCRIPTS}/run_ingredients_distilled.sh"
