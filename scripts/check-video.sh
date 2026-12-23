#!/usr/bin/env bash
# Быстрая техническая проверка видеофайла перед сдачей клиенту или загрузкой на сайт.
# Требуется ffprobe (часть ffmpeg): brew install ffmpeg

set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Использование: $0 <путь-к-видео.mp4>"
  exit 1
fi

FILE="$1"

if [[ ! -f "$FILE" ]]; then
  echo "Файл не найден: $FILE"
  exit 1
fi

if ! command -v ffprobe >/dev/null 2>&1; then
  echo "ffprobe не найден. Установите ffmpeg (например: brew install ffmpeg)"
  exit 1
fi

echo "=== Проверка файла: $FILE ==="

SIZE_BYTES=$(stat -f%z "$FILE" 2>/dev/null || stat -c%s "$FILE")
SIZE_MB=$(awk "BEGIN { printf \"%.2f\", $SIZE_BYTES / 1048576 }")
echo "Размер:       ${SIZE_MB} МБ"

DURATION=$(ffprobe -v error -show_entries format=duration -of default=nw=1:nk=1 "$FILE")
FORMAT=$(ffprobe -v error -show_entries format=format_name -of default=nw=1:nk=1 "$FILE")
BITRATE=$(ffprobe -v error -show_entries format=bit_rate -of default=nw=1:nk=1 "$FILE")
BITRATE_KBPS=$(awk "BEGIN { printf \"%.0f\", (${BITRATE:-0}) / 1000 }")

echo "Контейнер:    ${FORMAT}"
echo "Длительность: ${DURATION} сек"
echo "Общий битрейт: ${BITRATE_KBPS} кбит/с"

V_CODEC=$(ffprobe -v error -select_streams v:0 -show_entries stream=codec_name -of default=nw=1:nk=1 "$FILE")
PIX_FMT=$(ffprobe -v error -select_streams v:0 -show_entries stream=pix_fmt -of default=nw=1:nk=1 "$FILE")
WIDTH=$(ffprobe -v error -select_streams v:0 -show_entries stream=width -of default=nw=1:nk=1 "$FILE")
HEIGHT=$(ffprobe -v error -select_streams v:0 -show_entries stream=height -of default=nw=1:nk=1 "$FILE")
FPS=$(ffprobe -v error -select_streams v:0 -show_entries stream=r_frame_rate -of default=nw=1:nk=1 "$FILE")

echo "Видео:        ${V_CODEC} | ${WIDTH}x${HEIGHT} | ${FPS} fps | ${PIX_FMT}"

A_CODEC=$(ffprobe -v error -select_streams a:0 -show_entries stream=codec_name -of default=nw=1:nk=1 "$FILE" || true)
if [[ -n "$A_CODEC" ]]; then
  echo "Аудио:        ${A_CODEC}"
else
  echo "Аудио:        отсутствует (ок для немых фоновых видео на сайте)"
fi

echo "--- Предупреждения ---"
WARN=0

if [[ "$V_CODEC" != "h264" ]]; then
  echo "[!] Кодек видео '${V_CODEC}'. Для максимальной совместимости в браузерах и Telegram лучше h264."
  WARN=1
fi

if [[ "$PIX_FMT" != "yuv420p" ]]; then
  echo "[!] Формат пикселей '${PIX_FMT}'. Для Safari/iOS рекомендуется yuv420p."
  WARN=1
fi

if [[ "$WIDTH" -gt 1920 && "$BITRATE_KBPS" -gt 20000 ]]; then
  echo "[!] Высокий битрейт для веба (${BITRATE_KBPS} кбит/с). Проверьте размер файла."
  WARN=1
fi

if [[ "$WARN" -eq 0 ]]; then
  echo "[OK] Критичных замечаний не найдено."
fi
