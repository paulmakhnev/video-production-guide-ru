---
name: audio-loudnorm
description: Use when preparing an ad video, commercial, Reel/Short, YouTube video, podcast clip, or broadcast master and you need consistent two-pass audio loudness normalization via ffmpeg loudnorm (-14 LUFS web, -16 LUFS podcast, -23 LUFS TV/broadcast).
---

# Нормализатор громкости видео и рекламы (LUFS)

Выполняет **2-проходную нормализацию громкости** по стандарту `EBU R128` через `ffmpeg loudnorm`, сохраняя видеопоток без перекодирования (`-c:v copy`).

## Целевые уровни
- **Веб, YouTube, Telegram, VK, Reels/Shorts:** `-14 LUFS` (по умолчанию), True Peak `-1.0 dBTP`
- **Подкасты, интервью, обучающие видео:** `-16 LUFS`, True Peak `-1.5 dBTP`
- **ТВ и строгие эфирные требования:** `-23 LUFS`, True Peak `-2.0 dBTP`

## Использование скрипта
```bash
chmod +x scripts/normalize_audio.sh

# Под веб / соцсети (-14 LUFS)
./scripts/normalize_audio.sh input.mp4 output_web.mp4

# Под ТВ (-23 LUFS, LRA 11, TP -2.0)
TARGET_I=-23 TARGET_TP=-2.0 TARGET_LRA=11 ./scripts/normalize_audio.sh master.mp4 master_tv.mp4

# Под подкаст (-16 LUFS)
TARGET_I=-16 TARGET_TP=-1.5 ./scripts/normalize_audio.sh interview.mp4 interview_norm.mp4
```

## Проверки после обработки
1. Запусти `../../scripts/check_video.sh output.mp4` с `LOUDNESS=1`, чтобы подтвердить итоговый LUFS.
2. Послушай переход между речью, музыкой и SFX — если в исходнике были сильные пики или перекомпрессия, нормализация не заменит сведение.

*Часть открытого справочника видеопродакшна [SQBR](https://sqbr.ru/) (`video-production-guide-ru`).*
