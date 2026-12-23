# Скиллы для AI-агентов: маркетинг, реклама и видеопродакшн

Открытая коллекция скиллов в формате `SKILL.md` (работают с Claude Code, Codex, Cursor и другими агентами) для задач **маркетинга, рекламы, создания рекламного ролика и технической подготовки видео**.

Собрано и поддерживается студией [**SQBR**](https://sqbr.ru/) — видеопродакшн, 3D/VFX, AI и диджитал в Москве.

| Скилл | Что делает | Скрипт |
| :--- | :--- | :--- |
| [`ad-video-brief`](ad-video-brief/SKILL.md) | Превращает сырую идею в бриф, рекламный хук (первые 3 сек), раскадровку и вилку бюджета | — (воркфлоу) |
| [`audio-loudnorm`](audio-loudnorm/SKILL.md) | 2-проходная нормализация громкости под веб (`-14 LUFS`), соцсети, подкаст (`-16`) или ТВ (`-23`) | [`scripts/normalize_audio.sh`](audio-loudnorm/scripts/normalize_audio.sh) |
| [`video-resize`](video-resize/SKILL.md) | Ресайз и адаптация ролика под `16:9`, `9:16` (Reels/Shorts), `1:1`, `4:5`, `21:9` с `crop` или `blur`-фоном | [`scripts/resize_video.sh`](video-resize/scripts/resize_video.sh) |
| [`ai-video-qc`](ai-video-qc/SKILL.md) | Проверка видео на признаки AI-генерации (метаданные, кодер, битрейт, аномалии кадров) + чек-лист артефактов | [`scripts/analyze_ai_video.py`](ai-video-qc/scripts/analyze_ai_video.py) |

## Как использовать

Скопируйте нужную папку из `skills/<имя-скилла>/` в каталог скиллов вашего агента (например, `~/.claude/skills/` или `.agents/skills/` в проекте), либо запускайте скрипты напрямую из терминала (нужен `ffmpeg` / `ffprobe` и `python3`).

## Полезные ссылки
- [Калькулятор сметы рекламного ролика](https://paulmakhnev.github.io/video-production-guide-ru/calculator.html)
- [Шаблон сметы `estimate.xlsx`](../templates/estimate.xlsx)
- [Статьи SQBR о рекламе и видеопродакшне](https://sqbr.ru/blog/)
