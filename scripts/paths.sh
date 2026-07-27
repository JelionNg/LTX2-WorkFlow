# 模型路径：通过 MODELS_ROOT 指向权重目录（不含本仓库）
# 默认兼容原实验布局：与 LightX2V 同级时可用 ../LightX2V/models
SCRIPTS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "${SCRIPTS}/.." && pwd)"
export ROOT
MODELS_ROOT="${MODELS_ROOT:-${ROOT}/../LightX2V/models}"
export MODELS_ROOT

export LTX23_DISTILLED="${MODELS_ROOT}/LTX-2.3/ltx-2.3-22b-distilled-1.1.safetensors"
export LTX23_UPSCALER="${MODELS_ROOT}/LTX-2.3/ltx-2.3-spatial-upscaler-x2-1.1.safetensors"
export LTX2_GEMMA_ROOT="${MODELS_ROOT}/LTX-2"
export INGREDIENTS_LORA="${MODELS_ROOT}/LTX-2.3-22b-IC-LoRA-Ingredients/ltx-2.3-22b-ic-lora-ingredients-0.9.safetensors"
