#!/usr/bin/env bash
# Slurm 提交：顺序生成 10 段 Soul Postman 60s
set -euo pipefail

SCRIPTS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "${SCRIPTS}/.." && pwd)"
SBATCH_SCRIPT="${ROOT}/slurm/sbatch_soul_postman_60s.sh"

mkdir -p "${ROOT}/logs" "${ROOT}/outputs/soul_postman_60s"

scancel --name=ltx2-sp60s 2>/dev/null || true

export START="${START:-01}"
export END="${END:-10}"
export OFFLOAD="${OFFLOAD:-cpu}"
export skip_stage_2="${skip_stage_2:-0}"

JOB_ID="$(sbatch \
  --export=ALL,START,END,OFFLOAD,skip_stage_2,MIN_FREE_MB,WAIT_MAX_SEC,MODELS_ROOT,ENV_NAME \
  "${SBATCH_SCRIPT}" | awk '{print $NF}')"

echo "Submitted Slurm job: ${JOB_ID}"
echo ""
echo "Soul Postman 60s · 10 segments · 161 frames each · skip_stage_2=${skip_stage_2}"
echo "预计总时长: 2～4 小时（10 段顺序生成 + 拼接）"
echo ""
echo "常用命令:"
echo "  squeue -u \$USER"
echo "  scancel ${JOB_ID}"
echo "  tail -f ${ROOT}/logs/soul_postman_60s.log"
echo "  tail -f ${ROOT}/logs/soul_postman_60s.err"
echo ""
echo "输出目录:"
echo "  ${ROOT}/outputs/soul_postman_60s/seg01.mp4 .. seg10.mp4"
echo "  ${ROOT}/outputs/soul_postman_60s/soul_postman_60s_full.mp4"
