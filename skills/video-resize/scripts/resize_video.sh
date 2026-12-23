#!/usr/bin/env bash
# Ресайз/адаптация видео под 16:9, 9:16, 4:5, 1:1, 21:9 (режимы crop и blur).
# Использование:
#   ./resize_video.sh input.mp4 output.mp4 [9:16|16:9|4:5|1:1|21:9] [crop|blur]
#   CRF=20 PRESET=medium ./resize_video.sh in.mp4 out.mp4 9:16 crop

set -euo pipefail

if [[ $# -lt 3 ]]; then
  echo "Использование: $0 <input.mp4> <output.mp4> <9:16|16:9|4:5|1:1|21:9> [crop|blur]" >&2
  exit 2
fi

IN="$1"
OUT="$2"
RATIO="$3"
MODE="${4:-crop}"
CRF="${CRF:-20}"
PRESET="${PRESET:-medium}"

if [[ ! -f "$IN" ]]; then
  echo "Файл не найден: $IN" >&2
  exit 2
fi

case "$RATIO" in
  9:16) W=1080; H=1920 ;;
  16:9) W=1920; H=1080 ;;
  4:5)  W=1080; H=1350 ;;
  1:1)  W=1080; H=1080 ;;
  21:9) W=1680; H=720 ;;
  *)
    echo "Неизвестный формат '$RATIO'. Допустимо: 9:16, 16:9, 4:5, 1:1, 21:9" >&2
    exit 2
    ;;
esac

echo "[INFO] $IN -> $OUT (${W}x${H}, режим: ${MODE}, CRF=${CRF})"

if [[ "$MODE" == "crop" ]]; then
  ffmpeg -y -hide_banner -loglevel error -i "$IN" \
    -vf "scale=${W}:${H}:force_original_aspect_ratio=increase,crop=${W}:${H},setsar=1" \
    -c:v libx264 -preset "$PRESET" -crf "$CRF" -pix_fmt yuv420p \
    -c:a aac -b:a 192k \
    -movflags +faststart \
    "$OUT"
elif [[ "$MODE" == "blur" ]]; then
  ffmpeg -y -hide_banner -loglevel error -i "$IN" \
    -filter_complex "[0:v]scale=${W}:${H}:force_original_aspect_ratio=increase,crop=${W}:${H},boxblur=24:6[bg];[0:v]scale=${W}:${H}:force_original_aspect_ratio=decrease[fg];[bg][fg]overlay=(W-w)/2:(H-h)/2,setsar=1" \
    -c:v libx264 -preset "$PRESET" -crf "$CRF" -pix_fmt yuv420p \
    -c:a aac -b:a 192k \
    -movflags +faststart \
    "$OUT"
else
  echo "Неизвестный режим '$MODE'. Допустимо: crop, blur" >&2
  exit 2
fi

echo "[OK] Готово: $OUT"
