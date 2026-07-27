#!/usr/bin/env bash
# 顺序生成 10 段 + 拼接完整 60s 视频
set -euo pipefail

SCRIPTS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "${SCRIPTS}/.." && pwd)"
OUT_DIR="${OUT_DIR:-${ROOT}/outputs/soul_postman_60s}"

mkdir -p "$OUT_DIR" "${ROOT}/logs"

export OUT_DIR
export OFFLOAD="${OFFLOAD:-cpu}"
export skip_stage_2="${skip_stage_2:-0}"
export num_frames="${num_frames:-161}"
export fps="${fps:-24}"

START="${START:-01}"
END="${END:-10}"

for seg in $(seq -w "$START" "$END"); do
  start_frame=""
  if [[ "$seg" != "$START" ]]; then
    prev=$((10#$seg - 1))
    prev=$(printf "%02d" "$prev")
    start_frame="${OUT_DIR}/seg${prev}_last.png"
    [[ -f "$start_frame" ]] || {
      echo "缺少上一段末帧: $start_frame（请从 seg${prev} 开始或检查）" >&2
      exit 1
    }
  fi

  echo ""
  echo ">>> [$(date '+%F %T')] Generating segment ${seg}/${END}"
  SEG="$seg" start_frame="$start_frame" bash "${SCRIPTS}/run_segment.sh"
done

echo ""
echo ">>> Concatenating segments..."
bash "${SCRIPTS}/concat.sh"

echo ""
echo "Done. Full video: ${OUT_DIR}/soul_postman_60s_full.mp4"
