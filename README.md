# Soul Postman Workflow

「灵魂邮局」视频生成工作流：10 段 × ~6.7s → 拼接约 60s 成片。  
基于 LTX-2.3 Ingredients IC-LoRA（原生 `ICLoraPipeline`）。

本仓库从本地实验目录整理而来，**只含 prompt / 脚本 / 参考图 / 文档**，不含模型权重。

---

## 目录结构

```
soul-postman-workflow/
├── assets/soul.png                 # 角色参考 sheet
├── prompts/
│   ├── shot_list.md                # 分镜表 + TTS 台词
│   ├── prompt_single_shot.txt      # 单次冒烟测试 prompt
│   └── segments/seg01.txt … seg10.txt
├── scripts/                        # 本地 / 集群共用脚本
├── slurm/                          # Slurm sbatch 模板
├── docs/comfy/                     # ComfyUI Director 配置说明
└── legacy/lightx2v_soul_post/      # 早期 LightX2V 单次测试（归档）
```

---

## 依赖

| 项 | 说明 |
|----|------|
| LTX-2 Python 包 | 可 `import ltx_pipelines`（装过官方 LTX-2 即可） |
| Conda 环境 | 默认名 `lightx2v`，可用 `ENV_NAME` 覆盖 |
| 模型权重 | 通过 `MODELS_ROOT` 指向（默认 `../LightX2V/models`） |
| ffmpeg | 抽末帧、拼接成片 |

需要的权重文件（相对 `MODELS_ROOT`）：

```
LTX-2.3/ltx-2.3-22b-distilled-1.1.safetensors
LTX-2.3/ltx-2.3-spatial-upscaler-x2-1.1.safetensors
LTX-2/                                      # Gemma / tokenizer 等
LTX-2.3-22b-IC-LoRA-Ingredients/ltx-2.3-22b-ic-lora-ingredients-0.9.safetensors
```

---

## 快速开始（60s 分段）

```bash
cd soul-postman-workflow

# 可选：指定模型根目录
export MODELS_ROOT=/path/to/LightX2V/models

# 单段试跑
SEG=01 bash scripts/run_segment.sh

# 顺序生成 01–10 并拼接
bash scripts/run_all.sh

# 集群提交（需 Slurm）
bash scripts/submit_60s.sh
```

成片输出：`outputs/soul_postman_60s/soul_postman_60s_full.mp4`

常用环境变量：

| 变量 | 默认 | 含义 |
|------|------|------|
| `MODELS_ROOT` | `../LightX2V/models` | 权重根目录 |
| `OFFLOAD` | `cpu` | `none` / `cpu` / `disk` |
| `skip_stage_2` | `0`（60s 分段） | `1` 可加速但画质略降 |
| `START` / `END` | `01` / `10` | 分段范围 |
| `reference_sheet` | `assets/soul.png` | 参考图 |

---

## 单次冒烟（legacy 同款）

```bash
bash scripts/submit_single_shot.sh
# 或本地：
bash scripts/run_single_shot.sh
```

---

## ComfyUI Director

见 [`docs/comfy/SOUL_POSTMAN_DIRECTOR.md`](docs/comfy/SOUL_POSTMAN_DIRECTOR.md)。  
Prompt 源文件即本仓库 `prompts/segments/seg01.txt` … `seg10.txt`。

---

## 来源对照

| 本仓库路径 | 原位置 |
|------------|--------|
| `prompts/segments/` | `LTX-2/project/ingredients/segments/` |
| `scripts/run_*.sh` 等 | `LTX-2/project/ingredients/` + `LTX-2/scripts/` |
| `assets/soul.png` | `LightX2V/project/soul_post/soul.png` |
| `legacy/lightx2v_soul_post/` | `LightX2V/project/soul_post/` |
| `docs/comfy/` | `comfy-ltx-director/docs/` |

---

## 建库建议

```bash
cd ~/workspace/soul-postman-workflow
git init
git add .
git commit -m "Initial commit: Soul Postman 60s workflow (prompts + scripts)"
# 在 GitHub 建空库后：
git remote add origin git@github.com:<you>/soul-postman-workflow.git
git push -u origin main
```

**不要提交**：模型权重、`outputs/`、`logs/`、成片 mp4（已在 `.gitignore`）。
