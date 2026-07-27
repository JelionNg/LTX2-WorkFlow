# Soul Postman × LTX Director 配置指南

## 目标

用 ComfyUI LTX Director 解决原生栈的三个痛点：

| 问题 | Director 做法 |
|------|----------------|
| 错字幕 | negative prompt + prompt 不写中文引号 |
| 音色漂移 | **override_audio** + 外配 TTS |
| sheet 单调 / 衔接差 | 时间轴分段 + motion guide + 末帧 keyframe |

Prompt 源文件：`LTX-2/project/ingredients/segments/seg01.txt` … `seg10.txt`（v2，已按 LTX-2.txt 规范重写）。

---

## 第一步：加载工作流

1. 启动 ComfyUI：`bash ~/workspace/comfy-ltx-director/start.sh`
2. 拖拽加载：`comfy-ltx-director/workflows/LTX_Director_2_Sulphur_Eros_v1.json`

---

## 第二步：模型节点（无 Sulphur/Eros 时的起步配置）

工作流默认：

- Checkpoint: `10Eros_v1.2_bf16.safetensors`
- LoRA: `LTX-2.3-OmniNFT-RL-Lora_bf16.safetensors`

**若尚未下载社区模型**，先改为官方已有权重：

| 节点 | 改为 |
|------|------|
| CheckpointLoaderSimple | `ltx-2.3-22b-dev.safetensors` |
| LoraLoaderModelOnly (OmniNFT) | 暂时 strength=0 或移除 |
| Distilled Lora | `ltx-2.3-22b-distilled-lora-1.1.safetensors`（或 fro90 社区版） |

DualCLIPLoader 需要 Comfy 格式 Gemma + text_projection（见 `link_models.sh` 缺失列表）。

---

## 第三步：Ingredients IC-LoRA

在两个 **LTXDirectorGuide** 节点中：

```
ic_lora_name: ltx-2.3-22b-ic-lora-ingredients-0.9.safetensors
ic_lora_strength: 1.4
```

Reference：在时间轴 **Main track** 每段放入 `LightX2V/project/soul_post/soul.png`（或分段裁剪 sheet）。

---

## 第四步：时间轴（10 段 × ~6.7s）

在 **LTXDirector** 节点 UI 中：

1. `duration_seconds`: 先试 **67**（10 段）或每段单独 **6.7**
2. Main track：每段粘贴 `Generated video` 段落（从 seg01–10.txt 复制，**不要** Reference sheet 头）
3. Motion track：段 2+ 拖入上一段末帧 PNG（`outputs/soul_postman_60s/segNN_last.png`）
4. Global prompt（可选）：Reference sheet 描述放 global，各段只写动作

| 段 | 秒 | TTS 外配（不在 prompt） |
|----|-----|-------------------------|
| 1 | 0–6.7 | 欢迎来到灵魂邮局。 |
| 2 | 6.7–13.4 | 每一封信，都藏着一个愿望。 |
| … | … | 见 shot_list.md |

---

## 第五步：固定音色（override_audio）

1. LTXDirector 面板开启 **override_audio** / **use_custom_audio**
2. Audio track：导入 10 段 TTS mp3/wav（CosyVoice / Fish Speech 等，同一 voice ID）
3. 对齐每段起止时间
4. 生成时模型口型跟音频轨，**不再用 LTX 随机对白**

---

## 第六步：Negative prompt

在 Director 关联的 negative / ConditioningZeroOut 链路上使用（Simple 工作流参考）：

```
subtitles, text, watermark, logo, on-screen captions, readable text,
background music, distorted voice, robotic voice
```

---

## 第七步：Retake 迭代

某段不满意：

1. Director 开 **retake_mode**
2. 框选时间窗口 + 改 prompt
3. 只重生成该段，不必整片 67s 重来

---

## 与原生 Slurm 栈并行

| 用途 | 路径 |
|------|------|
| 批量 seg 生产 | `LTX-2/project/ingredients/segments/submit.sh` |
| 探索 / 音频 / 时间轴 | ComfyUI Director |
| 最终成片 | ffmpeg 拼接 + TTS（两路可 AB 对比） |

---

## 参考

- [WhatDreamsCost-ComfyUI](https://github.com/WhatDreamsCost/WhatDreamsCost-ComfyUI)
- [awesome-ltx2 模型列表](https://github.com/wildminder/awesome-ltx2)
- [LTX-2.3 官方权重](https://huggingface.co/Lightricks/LTX-2.3)
