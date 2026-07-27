#!/bin/bash
# Soul Postman — Ingredients IC-LoRA test (768×448, 30-step dev, with dialogue audio)
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
SHEET_MP4="${ROOT}/project/soul_post/out/soul_sheet_768x448.mp4"
PROMPT_FILE="${ROOT}/project/soul_post/prompt_soul_postman.txt"

if [[ ! -f "${SHEET_MP4}" ]]; then
    echo "Reference video missing. Run: bash project/soul_post/prepare_sheet.sh"
    exit 1
fi

# README two-part prompt in one string (Reference sheet / Generated video)
prompt="$(tr '\n' ' ' < "${PROMPT_FILE}" | sed 's/  */ /g')"

export reference_sheet_video="${SHEET_MP4}"
export prompt
export save_result_path="${ROOT}/save_results/soul_postman_ingredients_test.mp4"
export seed="${seed:-42}"
export CUDA_VISIBLE_DEVICES="${CUDA_VISIBLE_DEVICES:-0}"

bash "${ROOT}/scripts/ltx2/run_ltx2_3_ingredients.sh"
