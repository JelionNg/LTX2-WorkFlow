#!/bin/bash
# Loop soul.png → 768×448 mp4, ≥121 frames @ 24fps (Ingredients IC-LoRA requirement)
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
SRC="${ROOT}/project/soul_post/soul.png"
OUT="${ROOT}/project/soul_post/out/soul_sheet_768x448.mp4"

mkdir -p "${ROOT}/project/soul_post/out"
ffmpeg -y -loop 1 -i "${SRC}" \
    -vf "scale=768:448:force_original_aspect_ratio=decrease,pad=768:448:(ow-iw)/2:(oh-ih)/2:black,format=yuv420p" \
    -t 5.1 -r 24 -c:v libx264 -pix_fmt yuv420p "${OUT}"

echo "Wrote ${OUT} (121 frames @ 24fps, 768×448)"
