#!/usr/bin/env bash
# 拼接 seg01..seg10 → soul_postman_60s_full.mp4
# 无对白段 (04, 08) 分镜表建议 0.4s xfade；当前实现为硬切 concat（稳定）
set -euo pipefail

SCRIPTS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "${SCRIPTS}/.." && pwd)"
OUT_DIR="${OUT_DIR:-${ROOT}/outputs/soul_postman_60s}"
FINAL="${OUT_DIR}/soul_postman_60s_full.mp4"

cd "$OUT_DIR"

for i in $(seq -w 1 10); do
  f="seg${i}.mp4"
  [[ -f "$f" ]] || { echo "缺少: ${OUT_DIR}/${f}" >&2; exit 1; }
done

LIST="${OUT_DIR}/concat_list.txt"
: > "$LIST"
for i in $(seq -w 1 10); do
  echo "file 'seg${i}.mp4'" >> "$LIST"
done

ffmpeg -y -f concat -safe 0 -i "$LIST" -c copy "${FINAL}.tmp.mp4" 2>/dev/null || \
ffmpeg -y -f concat -safe 0 -i "$LIST" -c:v libx264 -crf 18 -c:a aac -b:a 192k "${FINAL}.tmp.mp4"

mv -f "${FINAL}.tmp.mp4" "$FINAL"
rm -f "$LIST"

echo "Wrote ${FINAL}"
ffprobe -v quiet -show_entries format=duration -of default=noprint_wrappers=1:nokey=1 "$FINAL" 2>/dev/null | \
  xargs -I{} echo "  duration: {}s"
