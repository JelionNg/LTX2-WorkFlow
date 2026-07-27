# ComfyUI LTX Director — 模型下载清单

统一存放：`comfy-ltx-director/models/`（ComfyUI 子目录结构）

## 一键下载

```bash
cd ~/workspace/comfy-ltx-director
chmod +x download_comfy_models.sh link_models.sh download_hf_mirror.sh

# 全部下载（MS + HF 镜像；LightX2V 已有的大文件只软链）
bash download_comfy_models.sh

# 仅 HF 镜像（可拷到其他服务器跑，再 rsync 回 models/）
bash download_hf_mirror.sh
# 或: OUT_DIR=/data/hf_models DOWNLOAD_COMMUNITY=0 bash download_hf_mirror.sh

# 链到 ComfyUI 并检查缺失
bash link_models.sh
```

日志：`logs/download_comfy_models.log`

### 环境变量

| 变量 | 默认 | 说明 |
|------|------|------|
| `MODEL_ROOT` | `./models` | 统一下载目录 |
| `HF_ENDPOINT` | `https://hf-mirror.com` | HuggingFace 镜像 |
| `DOWNLOAD_COMMUNITY` | `1` | `0` 跳过 10Eros + Sulphur（各 ~46GB） |
| `GEMMA_FP8` | `0` | `1` 下 fp8 Gemma（~13GB）并链到 workflow 文件名 |

## 来源对照

| 文件 | 来源 | 脚本 |
|------|------|------|
| `checkpoints/ltx-2.3-22b-dev.safetensors` | LightX2V 已有 → 软链 | link |
| `checkpoints/ltx-2.3-22b-distilled-1.1.safetensors` | LightX2V 已有 → 软链 | link |
| `latent_upscale_models/ltx-2.3-spatial-upscaler-x2-1.1.safetensors` | LightX2V 已有 → 软链 | link |
| `loras/ltx-2.3-22b-ic-lora-ingredients-0.9.safetensors` | LightX2V 已有 → 软链 | link |
| `vae/LTX23_*`, `taeltx2_3`, `text_encoders/ltx-2.3_text_projection*` | **MS** `Kijai/LTX2.3_comfy` | download |
| `loras/LTX-2.3-OmniNFT-RL-Lora_bf16.safetensors` | **MS** `Kijai/LTX2.3_comfy` | download |
| `loras/ltx-2.3-22b-distilled-lora-384-1.1.safetensors` | **MS** `Lightricks/LTX-2.3` | download |
| `text_encoders/gemma_3_12B_it_heretic.safetensors` | **HF** `DreamFast/gemma-3-12b-it-heretic` | download |
| `loras/ltx-2.3-22b-distilled-lora-1.1_fro90_ceil72_condsafe.safetensors` | **HF** `laoK888/LTX2.3_Distilled_Lora_1.1_Experiments` | download |
| `checkpoints/10Eros_v1.2_bf16.safetensors` | **HF** `laoK888/LTX2.3-10Eros` | download（COMMUNITY） |
| `checkpoints/sulphur_dev_bf16.safetensors` | **HF** `SulphurAI/Sulphur-2-base` | download（COMMUNITY） |

## 放置路径（ComfyUI）

```
ComfyUI/models/checkpoints/
ComfyUI/models/loras/
ComfyUI/models/vae/
ComfyUI/models/text_encoders/
ComfyUI/models/latent_upscale_models/
```

由 `link_models.sh` 从 `models/` 自动软链。

## 起步最小集（Soul Postman）

无 10Eros/Sulphur 也可跑：checkpoint 改 `ltx-2.3-22b-dev.safetensors`，必需 VAE + Gemma + text_projection。
