#!/usr/bin/env bash
# 可选：把 sheet 图片导出为持久 mp4（调试/复用时方便）
# 正常运行请直接用 run_ingredients_distilled.sh + reference_sheet=xxx.png
set -euo pipefail

SCRIPTS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
input="${1:-}"
output_mp4="${2:-reference_sheet.mp4}"
width="${width:-768}"
height="${height:-448}"
frames="${frames:-121}"
fps="${fps:-24}"

if [[ -z "$input" || ! -f "$input" ]]; then
  echo "用法: bash prepare_reference_sheet.sh sheet.png [out.mp4]" >&2
  echo "提示: 推理可直接 reference_sheet=sheet.png，不必先转 mp4" >&2
  exit 1
fi

python "${SCRIPTS}/sheet_to_video.py" "$input" \
  --width "$width" --height "$height" \
  --num-frames "$frames" --fps "$fps" \
  --output "$output_mp4" >/dev/null

echo "→ $output_mp4 (${frames} frames @ ${fps}fps, ${width}x${height})"
