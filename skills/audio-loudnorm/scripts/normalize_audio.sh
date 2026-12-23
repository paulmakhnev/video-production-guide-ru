#!/usr/bin/env bash
# 2-проходная нормализация громкости видео (EBU R128 / ffmpeg loudnorm) без перекодирования видео.
# Использование:
#   ./normalize_audio.sh input.mp4 output.mp4
# Переменные окружения:
#   TARGET_I=-14     целевой Integrated LUFS (веб: -14, подкаст: -16, ТВ: -23)
#   TARGET_TP=-1.0   целевой True Peak (dBTP)
#   TARGET_LRA=11    целевой Loudness Range (LU)

set -euo pipefail
LC_ALL=C

if [[ $# -lt 2 ]]; then
  echo "Использование: $0 <input.mp4> <output.mp4>" >&2
  exit 2
fi

IN="$1"
OUT="$2"
TARGET_I="${TARGET_I:--14}"
TARGET_TP="${TARGET_TP:--1.0}"
TARGET_LRA="${TARGET_LRA:-11}"

if [[ ! -f "$IN" ]]; then
  echo "Файл не найден: $IN" >&2
  exit 2
fi

if ! command -v ffmpeg >/dev/null 2>&1; then
  echo "Нужен ffmpeg (brew install ffmpeg / apt install ffmpeg)" >&2
  exit 2
fi

echo "[1/2] Замер громкости: $IN (цель: ${TARGET_I} LUFS, TP ${TARGET_TP})"
STATS=$(ffmpeg -hide_banner -nostats -i "$IN" -vn \
  -af "loudnorm=I=${TARGET_I}:TP=${TARGET_TP}:LRA=${TARGET_LRA}:print_format=json" \
  -f null - 2>&1)

extract() {
  printf '%s\n' "$STATS" | sed -n "s/.*\"$1\"[[:space:]]*:[[:space:]]*\"\([^\"]*\)\".*/\1/p" | tail -n 1
}

MI=$(extract input_i)
MTP=$(extract input_tp)
MLRA=$(extract input_lra)
MTH=$(extract input_thresh)
OFFSET=$(extract target_offset)

if [[ -z "$MI" || -z "$MTP" || -z "$MLRA" || -z "$MTH" || -z "$OFFSET" ]]; then
  echo "Не удалось прочитать JSON замеров loudnorm (проверьте, есть ли аудиодорожка)." >&2
  exit 1
fi

echo "      Измерено: I=${MI} LUFS | TP=${MTP} dBTP | LRA=${MLRA} | offset=${OFFSET}"
echo "[2/2] Нормализация и запись: $OUT"

ffmpeg -y -hide_banner -loglevel error -i "$IN" \
  -c:v copy \
  -af "loudnorm=I=${TARGET_I}:TP=${TARGET_TP}:LRA=${TARGET_LRA}:measured_I=${MI}:measured_TP=${MTP}:measured_LRA=${MLRA}:measured_thresh=${MTH}:offset=${OFFSET}:linear=true:print_format=summary" \
  -c:a aac -b:a 192k -ar 48000 \
  -movflags +faststart \
  "$OUT"

echo "[OK] Готово: $OUT"
