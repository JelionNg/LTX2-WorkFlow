#!/usr/bin/env bash
# LTX-2 原生 ICLoraPipeline — 对齐 HF Space (distilled fast)
# https://huggingface.co/spaces/ltx-community/ltx-2.3-ingredients-distilled
#
# 支持 reference_sheet=sheet.png（与 Space 一致，内部 repeat 成 121 帧临时 mp4）
# 也支持 reference_sheet=sheet.mp4（已有参考视频时直传）
set -euo pipefail

SCRIPTS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=paths.sh
source "${SCRIPTS}/paths.sh"

ENV_NAME="${ENV_NAME:-lightx2v}"
CONDA_SH="${CONDA_SH:-/sfs/public/softwares/miniforge3/etc/profile.d/conda.sh}"

# --- 按需修改 ---
# 图片或视频均可；兼容旧变量 reference_sheet_video
reference_sheet="${reference_sheet:-${reference_sheet_video:-/path/to/reference_sheet.png}}"
prompt="${prompt:-Reference sheet: 角色、道具与场景参考图

Generated video: 角色在场景中自然地说话并做轻微动作}"
output_path="${output_path:-${ROOT}/outputs/ingredients_distilled.mp4}"
seed="${seed:-42}"
lora_strength="${lora_strength:-1.4}"
num_frames="${num_frames:-121}"
fps="${fps:-24}"
cuda_device="${CUDA_VISIBLE_DEVICES:-0}"
skip_stage_2="${skip_stage_2:-1}"
offload="${OFFLOAD:-cpu}"
# 段 2+ 衔接：上一段末帧 PNG（ICLoraPipeline --image PATH 0 STRENGTH）
start_frame="${start_frame:-}"
image_strength="${image_strength:-0.90}"
# ----------------

# 与 LightX2V soul_post 一致：共享节点上先等 GPU 空闲再加载（见 sbatch MIN_FREE_MB）
MIN_FREE_MB="${MIN_FREE_MB:-}"
WAIT_MAX_SEC="${WAIT_MAX_SEC:-7200}"

for f in "$LTX23_DISTILLED" "$LTX23_UPSCALER" "$LTX2_GEMMA_ROOT" "$INGREDIENTS_LORA"; do
  [[ -e "$f" ]] || { echo "缺少: $f" >&2; exit 1; }
done
[[ -f "$reference_sheet" ]] || {
  echo "请设置 reference_sheet=你的参考 sheet（PNG/JPG 或 MP4）" >&2
  echo "  例: reference_sheet=~/sheet.png bash scripts/run_ingredients_distilled.sh" >&2
  exit 1
}

source "$CONDA_SH"
conda activate "$ENV_NAME"
export PYTHONNOUSERSITE=1
export CUDA_VISIBLE_DEVICES="$cuda_device"

offload_flag=()
case "$offload" in
  none|cpu|disk) offload_flag=(--offload "$offload") ;;
  *)
    echo "OFFLOAD 必须是 none / cpu / disk，当前: $offload" >&2
    exit 1
    ;;
esac

# LightX2V ltx2_3_ingredients.json: cpu_offload + gemma_cpu_offload + vae_cpu_offload
# sbatch_soul_post.sh: MIN_FREE_MB=45000（22B + 共享节点预留）
if [[ -z "$MIN_FREE_MB" ]]; then
  case "$offload" in
    none) MIN_FREE_MB=55000 ;;
    cpu|disk) MIN_FREE_MB=45000 ;;
  esac
fi
GPU_ID="${cuda_device}"
waited=0
while true; do
  free_mb="$(nvidia-smi --query-gpu=memory.free --format=csv,noheader,nounits -i "${GPU_ID}" 2>/dev/null | tr -d ' ')"
  echo "GPU ${GPU_ID} free: ${free_mb:-?} MiB (need >= ${MIN_FREE_MB}, OFFLOAD=${offload})"
  if [[ -n "${free_mb}" && "${free_mb}" -ge "${MIN_FREE_MB}" ]]; then
    break
  fi
  if (( waited >= WAIT_MAX_SEC )); then
    echo "Timeout: GPU ${GPU_ID} 显存不足（可能被其他进程占用）。可用 nvidia-smi 查看，或 sbatch 提交。" >&2
    exit 1
  fi
  echo "Waiting 60s..."
  sleep 60
  waited=$((waited + 60))
done

mkdir -p "$(dirname "$output_path")"

# HF Space: skip_stage_2 时 pipeline 传 2× 分辨率，输出 768×448；参考 sheet 为 768×448
if [[ "$skip_stage_2" == "1" ]]; then
  pipeline_height=896
  pipeline_width=1536
  ref_width=768
  ref_height=448
  skip_flag=(--skip-stage-2)
else
  pipeline_height=448
  pipeline_width=768
  ref_width=384
  ref_height=224
  skip_flag=()
fi

mapfile -t _ref_info < <(
  python "${SCRIPTS}/sheet_to_video.py" "$reference_sheet" \
    --width "$ref_width" --height "$ref_height" \
    --num-frames "$num_frames" --fps "$fps"
)
ref_video="${_ref_info[0]%%$'\t'*}"
ref_is_temp="${_ref_info[0]##*$'\t'}"

cleanup_ref() {
  if [[ "$ref_is_temp" == "1" && -f "$ref_video" ]]; then
    rm -f "$ref_video"
  fi
}
trap cleanup_ref EXIT

echo ">>> LTX-2 ICLoraPipeline (distilled, 对齐 HF Space)"
echo "    checkpoint: $LTX23_DISTILLED"
echo "    lora:       $INGREDIENTS_LORA @ ${lora_strength}"
echo "    gemma:      $LTX2_GEMMA_ROOT"
echo "    ref input:  $reference_sheet"
echo "    ref video:  $ref_video ($ref_is_temp temp)"
echo "    offload:    ${offload}"
echo "    frames:     ${num_frames} @ ${fps}fps"
echo "    output:     ${ref_width}x${ref_height} ref → ${output_path}"

image_flag=()
if [[ -n "$start_frame" ]]; then
  [[ -f "$start_frame" ]] || { echo "start_frame 不存在: $start_frame" >&2; exit 1; }
  image_flag=(--image "$start_frame" 0 "$image_strength")
  echo "    start_frame: $start_frame @ strength ${image_strength}"
fi

python -m ltx_pipelines.ic_lora \
  --distilled-checkpoint-path "$LTX23_DISTILLED" \
  --spatial-upsampler-path "$LTX23_UPSCALER" \
  --gemma-root "$LTX2_GEMMA_ROOT" \
  --lora "$INGREDIENTS_LORA" "$lora_strength" \
  --height "$pipeline_height" \
  --width "$pipeline_width" \
  --num-frames "$num_frames" \
  --frame-rate "$fps" \
  --video-conditioning "$ref_video" 1.0 \
  --prompt "$prompt" \
  --seed "$seed" \
  --output-path "$output_path" \
  "${skip_flag[@]}" \
  "${image_flag[@]}" \
  "${offload_flag[@]}"

echo "Done → $output_path"
