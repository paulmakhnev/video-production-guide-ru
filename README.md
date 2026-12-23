# Видеопродакшн, AI и диджитал в РФ — открытый справочник SQBR

[![License: MIT](https://img.shields.io/badge/License-MIT-ff4396.svg)](LICENSE)
[![Author: SQBR](https://img.shields.io/badge/Автор-SQBR-101010.svg)](https://sqbr.ru/)
[![Blog](https://img.shields.io/badge/Разборы-sqbr.ru%2Fblog-222.svg)](https://sqbr.ru/blog/)

Практический русскоязычный справочник для маркетологов, продюсеров, бренд-директоров и агентств. Собран на основе реальной работы студии [**SQBR**](https://sqbr.ru/) и адаптирован под российский рынок: локальные площадки, Яндекс + Google + GEO (ИИ-поиск), тендерные процессы, сметы и технические проверки роликов.

---

## Что внутри

| Раздел | Файл | Для кого и зачем |
| :--- | :--- | :--- |
| **Сравнение форматов** | [`guides/shooting-vs-3d-vs-ai.md`](guides/shooting-vs-3d-vs-ai.md) | Живая съёмка vs 3D/VFX vs AI: сроки, правки, риски, когда выгоднее гибрид |
| **Шаблон брифа** | [`templates/brief.md`](templates/brief.md) | Готовый шаблон на рекламный ролик, чтобы получать сопоставимые сметы |
| **Чек-лист приёмки видео** | [`checklists/video-qc.md`](checklists/video-qc.md) | Что проверить перед сдачей и публикацией на сайте, в TG, VK и ТВ |
| **Выбор продакшна** | [`checklists/vendor-selection.md`](checklists/vendor-selection.md) | Вопросы для тендера и красные флаги в сметах |
| **SEO & GEO в РФ** | [`checklists/seo-geo-ru.md`](checklists/seo-geo-ru.md) | Адаптация международных SEO/GEO-чек-листов под Яндекс, Google, ChatGPT и Perplexity |
| **Стек инструментов** | [`guides/awesome-stack-ru.md`](guides/awesome-stack-ru.md) | Рабочий стек: монтаж, цвет, 3D/VFX, AI-видео, сайты, аналитика |
| **Каталог форматов и студий** | [`guides/studios-ru.md`](guides/studios-ru.md) | Как устроен рынок продакшнов в РФ и по каким критериям их сравнивать |
| **Скрипт проверки ролика** | [`scripts/check-video.sh`](scripts/check-video.sh) | Bash/`ffprobe`-утилита для быстрой проверки кодека, fps, звука и `+faststart` |

---

## Быстрый старт: проверка ролика перед сдачей

Нужен установленный `ffmpeg` / `ffprobe` (`brew install ffmpeg` на macOS):

```bash
chmod +x scripts/check-video.sh
./scripts/check-video.sh path/to/final.mp4
```

Скрипт выведет разрешение, соотношение сторон, fps, кодек, битрейт, наличие аудиодорожки и предупредит о типичных проблемах для веба.

---

## Как устроены сметы и материалы на сайте SQBR

- [SQBR — главная и шоурил](https://sqbr.ru/) — видеопродакшн, реклама, фильмы, 3D/VFX и сайты
- [Статьи и разборы смет](https://sqbr.ru/blog/) — сколько стоит рекламный ролик, как выбрать продакшн, субподряд для агентств
- [Открытый архив питчей и концепций](https://sqbr.ru/kp/) — реальные креативные заходы и сценарии до производства
- [Партнёрство и субподряд](https://sqbr.ru/partners.html) — продакшн под брендом агентства

---

## Вклад в справочник

Это живой репозиторий. Если хотите дополнить стек инструментов, предложить новый шаблон или добавить свою студию в обзор [`guides/studios-ru.md`](guides/studios-ru.md) по единым критериям — присылайте Pull Request (подробности в [`CONTRIBUTING.md`](CONTRIBUTING.md)).

## Лицензия

[MIT](LICENSE) — можно свободно использовать, форкать и адаптировать в своей команде. При цитировании и перепечатке будем рады ссылке на [sqbr.ru](https://sqbr.ru/).
