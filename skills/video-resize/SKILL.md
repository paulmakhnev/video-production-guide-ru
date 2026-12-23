---
name: video-resize
description: Use when adapting a commercial, promo, or social video between aspect ratios (16:9, 9:16 Reels/Shorts/TikTok, 4:5 Instagram/VK feed, 1:1 square, 21:9 ultrawide) using either center crop or blurred background fill, ready for web with H.264, yuv420p, and +faststart.
---

# Ресайз и адаптация рекламных роликов под площадки

Быстро готовит адаптации из одного мастера под разные площадки с корректным `H.264`, `yuv420p` и `+faststart`.

## Поддерживаемые пресеты
- `9:16` → `1080×1920` (Reels, Shorts, VK Клипы, Stories)
- `16:9` → `1920×1080` (сайт, YouTube, форумы)
- `4:5` → `1080×1350` (лента Instagram / VK)
- `1:1` → `1080×1080` (квадратный пост)
- `21:9` → `1680×720` (широкий баннер / промосайт)

## Режимы заполнения кадра
- `crop` *(по умолчанию)* — заполнение всего экрана с обрезкой краёв по центру.
- `blur` — полный кадр без потери титров/логотипов поверх аккуратно размытого фона.

## Использование
```bash
chmod +x scripts/resize_video.sh

# Кроп в вертикаль 9:16 для Reels/Shorts
./scripts/resize_video.sh master_16x9.mp4 reel_9x16.mp4 9:16 crop

# Сохранить весь кадр и титры поверх размытого фона
./scripts/resize_video.sh master_16x9.mp4 reel_blur.mp4 9:16 blur

# Квадрат 1:1 для ленты
./scripts/resize_video.sh master_16x9.mp4 feed_1x1.mp4 1:1 crop
```

## Совет перед публикацией
После `crop` обязательно проверьте безопасные зоны: логотип, субтитры и лица не должны уходить за край или под кнопки интерфейса Reels/Shorts.

*Часть открытого справочника видеопродакшна [SQBR](https://sqbr.ru/) (`video-production-guide-ru`).*
