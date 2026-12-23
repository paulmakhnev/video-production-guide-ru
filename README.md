# Видеопродакшн, AI и диджитал в РФ — открытый справочник SQBR

[![Web](https://img.shields.io/badge/Веб--витрина-GitHub%20Pages-ff4396.svg)](https://paulmakhnev.github.io/video-production-guide-ru/)
[![Calculator](https://img.shields.io/badge/Калькулятор-Онлайн%20смета-ff4396.svg)](https://paulmakhnev.github.io/video-production-guide-ru/calculator.html)
[![License: MIT](https://img.shields.io/badge/License-MIT-222.svg)](LICENSE)
[![Author: SQBR](https://img.shields.io/badge/Автор-SQBR-101010.svg)](https://sqbr.ru/)

> **Обновлено:** 23 декабря 2026 (ориентиры на сезон 2027).

Открытая практическая база знаний для маркетологов, продюсеров, бренд-директоров и агентств. Собрана на основе реальной работы студии [**SQBR**](https://sqbr.ru/) и адаптирована под российский рынок: сметы, шаблоны, сроки, приёмка видео, субподряд, региональные съёмки и техпроверка файлов.

---

## Быстрые инструменты

- **[Онлайн-калькулятор сметы](https://paulmakhnev.github.io/video-production-guide-ru/calculator.html)** — расчёт вилки бюджета и сроков + экспорт в CSV для Excel
- **[Шаблон сметы `estimate.xlsx`](templates/estimate.xlsx)** — готовый Excel с живыми формулами по 4 блокам (препродакшн, продакшн, пост, права)
- **[Скрипт проверки видео `check_video.sh`](scripts/check_video.sh)** — bash/`ffprobe`-утилита для сдачи и CI (`faststart`, кодек, fps, звук, `LUFS`)

---

## Содержание базы знаний

### Деньги, сметы и тендер
| Материал | Описание |
| :--- | :--- |
| [`pricing/video-production-cost.md`](pricing/video-production-cost.md) | Из чего складывается смета, доли 4 блоков, вилки по форматам и на чём экономить |
| [`templates/estimate.xlsx`](templates/estimate.xlsx) | Бесплатный Excel-шаблон сметы с живыми формулами |
| [`templates/brief.md`](templates/brief.md) | Готовый шаблон брифа на ролик + **10 типичных ошибок брифа** |
| [`templates/tender.md`](templates/tender.md) | Шаблон тендерного задания (RFP) и веса критериев оценки |
| [`checklists/vendor-selection.md`](checklists/vendor-selection.md) | Выбор продакшна, вопросы на созвон, красные флаги и 5 анти-паттернов |

### Производство и процессы
| Материал | Описание |
| :--- | :--- |
| [`guides/shooting-vs-3d-vs-ai.md`](guides/shooting-vs-3d-vs-ai.md) | Живая съёмка vs 3D/VFX vs AI vs гибрид: сроки, риски, вопросы до оплаты |
| [`guides/production-timeline.md`](guides/production-timeline.md) | Сроки производства разных форматов и где чаще всего теряется время |
| [`guides/agency-subcontract.md`](guides/agency-subcontract.md) | Субподряд и white-label продакшн для агентств под NDA |
| [`guides/remote-production.md`](guides/remote-production.md) | Организация съёмок в других городах и регионах |
| [`checklists/video-qc.md`](checklists/video-qc.md) | Чек-лист приёмки ролика перед сдачей (техника, звук, титры, права) |
| [`scripts/check_video.sh`](scripts/check_video.sh) | Автопроверка видеофайла через `ffprobe` / `ffmpeg` |

### Скиллы для AI-агентов (маркетинг, реклама, создание рекламного ролика)
Готовые пакеты в формате `SKILL.md` для Claude Code, Codex, Cursor — не устанавливаются автоматически, берите нужную папку из [`skills/`](skills/README.md):

| Скилл | Задача |
| :--- | :--- |
| [`skills/ad-video-brief`](skills/ad-video-brief/SKILL.md) | Маркетинговый бриф, хук первых 3 сек, раскадровка и вилка бюджета на рекламный ролик |
| [`skills/audio-loudnorm`](skills/audio-loudnorm/SKILL.md) | 2-проходная нормализация громкости (`-14` веб / `-16` подкаст / `-23 LUFS` ТВ) |
| [`skills/video-resize`](skills/video-resize/SKILL.md) | Ресайз и адаптация роликов под `9:16`, `16:9`, `4:5`, `1:1`, `21:9` (`crop` / `blur`) |
| [`skills/ai-video-qc`](skills/ai-video-qc/SKILL.md) | Эвристический детектор технических признаков AI-видео + чек-лист визуальных артефактов |

### Справочники
| Материал | Описание |
| :--- | :--- |
| [`glossary.md`](glossary.md) | Словарь терминов видеопроизводства простым языком |
| [`faq.md`](faq.md) | Частые вопросы корпоративных заказчиков (бюджеты, сроки, права, исходники) |
| [`guides/awesome-stack-ru.md`](guides/awesome-stack-ru.md) | Рабочий стек: монтаж, цвет, 3D/VFX, AI, сайты, аналитика |
| [`guides/studios-ru.md`](guides/studios-ru.md) | Карта форматов продакшнов в РФ и открытый каталог (принимаем PR) |
| [`checklists/seo-geo-ru.md`](checklists/seo-geo-ru.md) | Отдельное направление: адаптация SEO/GEO-чек-листов под Яндекс, Google и `llms.txt` |

---

## Быстрый старт: проверка ролика перед сдачей

Нужен установленный `ffmpeg` / `ffprobe` (`brew install ffmpeg` на macOS):

```bash
chmod +x scripts/check_video.sh
./scripts/check_video.sh path/to/final.mp4

# Строгий режим для мастера + замер громкости (LUFS):
TARGET_HEIGHT=1080 TARGET_FPS=25 LOUDNESS=1 ./scripts/check_video.sh master.mp4

# Для немого фонового видео на сайте:
REQUIRE_AUDIO=0 ./scripts/check_video.sh hero_loop.mp4
```

Скрипт выводит `[OK]` / `[WARN]` / `[FAIL]`, подсказывает готовую команду исправления `ffmpeg -i in.mp4 -c copy -movflags +faststart out.mp4` и возвращает ненулевой код выхода при ошибках (годится для CI).

---

## Материалы и кейсы SQBR

- [SQBR — главная и шоурил](https://sqbr.ru/)
- [Статьи и разборы смет](https://sqbr.ru/blog/)
- [Открытый архив питчей и концепций](https://sqbr.ru/kp/)
- [Партнёрство и субподряд для агентств](https://sqbr.ru/partners.html)

## Вклад и лицензия

Принимаем Pull Request с новыми шаблонами, инструментами и карточками продакшнов — правила в [`CONTRIBUTING.md`](CONTRIBUTING.md). Лицензия [MIT](LICENSE). При цитировании будем рады ссылке на [sqbr.ru](https://sqbr.ru/).
