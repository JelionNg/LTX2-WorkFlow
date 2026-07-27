#!/usr/bin/env bash
# 生成单段 Soul Postman 视频
# 用法: SEG=01 bash scripts/run_segment.sh
#       SEG=03 start_frame=outputs/soul_postman_60s/seg02_last.png bash scripts/run_segment.sh
set -euo pipefail

SCRIPTS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "${SCRIPTS}/.." && pwd)"
SEG_DIR="${ROOT}/prompts/segments"

SEG="${SEG:-}"
if [[ -z "$SEG" ]]; then
  echo "请设置 SEG=01..10" >&2
  exit 1
fi

PROMPT_FILE="${PROMPT_FILE:-${SEG_DIR}/seg${SEG}.txt}"
OUT_DIR="${OUT_DIR:-${ROOT}/outputs/soul_postman_60s}"
SHEET="${reference_sheet:-${ROOT}/assets/soul.png}"

[[ -f "$PROMPT_FILE" ]] || { echo "缺少 prompt: $PROMPT_FILE" >&2; exit 1; }
[[ -f "$SHEET" ]] || { echo "缺少 reference sheet: $SHEET" >&2; exit 1; }

mkdir -p "$OUT_DIR"
prompt="$(cat "$PROMPT_FILE")"

# 段号 → seed（固定可复现，各段略有差异）
seg_num=$((10#${SEG}))
seed="${seed:-$((41 + seg_num))}"

export reference_sheet="$SHEET"
export prompt
export output_path="${output_path:-${OUT_DIR}/seg${SEG}.mp4}"
export seed
export num_frames="${num_frames:-161}"
export fps="${fps:-24}"
export skip_stage_2="${skip_stage_2:-0}"
export OFFLOAD="${OFFLOAD:-cpu}"
export lora_strength="${lora_strength:-1.4}"
export start_frame="${start_frame:-}"
export image_strength="${image_strength:-0.90}"
export CUDA_VISIBLE_DEVICES="${CUDA_VISIBLE_DEVICES:-0}"

echo "========== Segment ${SEG} =========="
echo "  prompt:  ${PROMPT_FILE}"
echo "  output:  ${output_path}"
echo "  seed:    ${seed}"
echo "  frames:  ${num_frames} @ ${fps}fps"
echo "  start:   ${start_frame:-none}"

bash "${SCRIPTS}/run_ingredients_distilled.sh"

# 抽取末帧供下一段衔接
last_png="${OUT_DIR}/seg${SEG}_last.png"
ffmpeg -y -sseof -0.05 -i "$output_path" -frames:v 1 -q:v 2 "$last_png" 2>/dev/null
echo "  last frame → ${last_png}"
