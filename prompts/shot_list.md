# Soul Postman 60s — Professional Shot List

**Super-objective:** The postman guards every soul's wish — no letter is left behind.

**Global constraints (all segments):**
- Location: Soul Post Office hall, golden pillar center, two-tier sorting tray
- 180° rule: camera stays on the **same side** of the sorting tray
- Style: whimsical cosmic fantasy, glossy animation, purple-blue nebula tones
- Technical: 161 frames @ 24fps (~6.7s), skip_stage_2=0, LoRA 1.4
- Seg 2+: `--image seg{N-1}_last.png 0 0.90` for match-on-action continuity

| Seg | Shot | Beat / Cut point | Dialogue (complete in segment) | Exit frame for next seg |
|-----|------|------------------|-------------------------------|-------------------------|
| 01 | Wide → Medium-wide | Enter hall, approach tray | 「欢迎来到灵魂邮局。」 | Arriving beside tray, facing camera |
| 02 | Medium | Lift letter | 「每一封信，都藏着一个愿望。」 | Hands cradling letter, mid-lift |
| 03 | Medium | Slide into slot (match on action) | 「我会让它们，一个都不落下。」 | Hand finishing slide into blue slot |
| 04 | Medium | Wisps swirl (no dialogue) | — | Postman glances up at golden pillar |
| 05 | Medium | Pick orange envelope | 「有些愿望很轻，像风。」 | Orange letter held at chest |
| 06 | Medium | Place purple letter | 「有些很重，需要被听见。」 | Hand resting on tray edge |
| 07 | Medium-wide | Tray rotation, sorting | 「但每一封，都值得被送达。」 | Postman half-step back, tray in foreground |
| 08 | Medium-wide → drift | Push toward pillar (no dialogue) | — | Postman turning toward golden pillar |
| 09 | Medium | Face camera | 「所以别怕，你的愿望已经在路上了。」 | One hand on messenger strap |
| 10 | Wide | Float toward light (finale) | 「我会替你，把它送到该去的地方。」 | Silhouette into warm pillar glow |

**Edit:** Hard cut on dialogue segments; 0.4s video xfade only on seg 04 and 08 (no dialogue).

**Prompt v2 (2026-06):** seg01–10 rewritten per `Discord/🎬 LTX-2.txt` + `Action & Physics.txt`.
- No quoted Chinese in prompt (reduces on-screen subtitles)
- Explicit: no on-screen text / subtitles / captions
- Lip motion described abstractly; **actual lines go to external TTS**

| Seg | TTS line (外配，不在 prompt 里) |
|-----|--------------------------------|
| 01 | 欢迎来到灵魂邮局。 |
| 02 | 每一封信，都藏着一个愿望。 |
| 03 | 我会让它们，一个都不落下。 |
| 04 | — |
| 05 | 有些愿望很轻，像风。 |
| 06 | 有些很重，需要被听见。 |
| 07 | 但每一封，都值得被送达。 |
| 08 | — |
| 09 | 所以别怕，你的愿望已经在路上了。 |
| 10 | 我会替你，把它送到该去的地方。 |
