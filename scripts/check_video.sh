#!/usr/bin/env bash
# check_video.sh — техпроверка готового ролика перед сдачей клиенту.
#
# Проверяет: кодек, разрешение, fps, битрейт, наличие звука (кодек/частота/каналы),
# +faststart для MP4/MOV, громкость LUFS (опционально), длительность.
#
# Зависимости: ffprobe (входит в ffmpeg). Для LOUDNESS=1 дополнительно нужен ffmpeg.
#
# Использование:
#   ./check_video.sh ролик.mp4
#
# Настройка целей через переменные окружения:
#   TARGET_HEIGHT=1080     минимальная высота картинки (по умолчанию 720)
#   TARGET_FPS=25          ожидаемый fps (по умолчанию не задан — допускается 23–60)
#   TARGET_LUFS=-14        целевая громкость для LOUDNESS=1 (по умолчанию -14, веб)
#   REQUIRE_AUDIO=1        требовать звуковую дорожку (по умолчанию 1; 0 — для беззвучных версий)
#   REQUIRE_FASTSTART=1    требовать +faststart для MP4/MOV (по умолчанию 1)
#   LOUDNESS=1             замер LUFS через ffmpeg (медленнее, по умолчанию 0)
#
# Примеры:
#   TARGET_HEIGHT=1080 TARGET_FPS=25 LOUDNESS=1 ./check_video.sh master_deliver.mp4
#   REQUIRE_AUDIO=0 ./check_video.sh stories_silent.mp4
#
# Коды выхода: 0 — нет FAIL; 1 — есть FAIL; 2 — ошибка запуска. WARN на код выхода не влияет.
#
# Примечание: проверка +faststart эвристическая (сравнивается порядок атомов moov/mdat
# в первых 100 МБ файла). Для типичных MP4 этого достаточно.

set -u
LC_ALL=C

FILE="${1:-}"
TARGET_HEIGHT="${TARGET_HEIGHT:-720}"
TARGET_FPS="${TARGET_FPS:-}"
TARGET_LUFS="${TARGET_LUFS:--14}"
REQUIRE_AUDIO="${REQUIRE_AUDIO:-1}"
REQUIRE_FASTSTART="${REQUIRE_FASTSTART:-1}"
LOUDNESS="${LOUDNESS:-0}"

FAILS=0
WARNS=0

ok()   { printf '[OK]   %s\n' "$*"; }
info() { printf '[INFO] %s\n' "$*"; }
warn() { printf '[WARN] %s\n' "$*"; WARNS=$((WARNS+1)); }
fail() { printf '[FAIL] %s\n' "$*"; FAILS=$((FAILS+1)); }

if [ -z "$FILE" ]; then
  echo "Использование: $0 <файл>" >&2
  exit 2
fi
if [ ! -r "$FILE" ]; then
  echo "Файл не найден или не читается: $FILE" >&2
  exit 2
fi
if ! command -v ffprobe >/dev/null 2>&1; then
  echo "Нужен ffprobe (apt install ffmpeg / brew install ffmpeg)" >&2
  exit 2
fi

info "Файл: $FILE"

# --- видеопоток ---
V=$(ffprobe -v error -select_streams v:0 \
      -show_entries stream=codec_name,width,height,r_frame_rate,pix_fmt \
      -of default=nw=1 "$FILE") || true
get_v() { printf '%s\n' "$V" | sed -n "s/^$1=//p" | head -n 1; }

CODEC=$(get_v codec_name)
WIDTH=$(get_v width)
HEIGHT=$(get_v height)
PIXFMT=$(get_v pix_fmt)
FPS_RAW=$(get_v r_frame_rate)   # например "25/1" или "30000/1001"

if [ -z "$CODEC" ] || [ -z "$HEIGHT" ]; then
  fail "ffprobe не прочитал видеопоток — файл битый или не видео"
  exit 1
fi

# fps в число
FPS=$(awk -v a="$FPS_RAW" 'BEGIN {
  n = split(a, p, "/");
  if (n == 2 && p[2] + 0 > 0) printf "%.3f", p[1] / p[2];
  else if (a + 0 > 0) printf "%.3f", a + 0;
  else print "0";
}')

# --- контейнер, длительность, битрейт ---
EXT="${FILE##*.}"
EXT=$(printf '%s' "$EXT" | tr '[:upper:]' '[:lower:]')
F=$(ffprobe -v error -show_entries format=duration,bit_rate -of default=nw=1 "$FILE") || true
get_f() { printf '%s\n' "$F" | sed -n "s/^$1=//p" | head -n 1; }
DURATION=$(get_f duration)
BITRATE=$(get_f bit_rate)

# --- кодек ---
case "$CODEC" in
  h264|hevc|av1|prores|vp9) ok "кодек: $CODEC" ;;
  *) fail "кодек: $CODEC — нестандартный для деливери (ждём h264/hevc/av1/prores/vp9)" ;;
esac

# --- разрешение ---
HEIGHT_OK=$(awk -v h="$HEIGHT" -v t="$TARGET_HEIGHT" 'BEGIN { print (h + 0 >= t + 0) ? 1 : 0 }')
if [ "$HEIGHT_OK" = "1" ]; then
  ok "разрешение: ${WIDTH}x${HEIGHT} (цель >= ${TARGET_HEIGHT}p)"
else
  fail "разрешение: ${WIDTH}x${HEIGHT} — ниже цели ${TARGET_HEIGHT}p"
fi

# --- частота кадров ---
if [ -n "$TARGET_FPS" ]; then
  FPS_OK=$(awk -v f="$FPS" -v t="$TARGET_FPS" 'BEGIN { d = f - t; if (d < 0) d = -d; print (d <= 0.05) ? 1 : 0 }')
  if [ "$FPS_OK" = "1" ]; then
    ok "fps: $FPS (цель $TARGET_FPS)"
  else
    fail "fps: $FPS — не совпадает с целью $TARGET_FPS"
  fi
else
  if awk -v f="$FPS" 'BEGIN { exit !(f + 0 >= 23 && f + 0 <= 60) }'; then
    ok "fps: $FPS"
  else
    warn "fps: $FPS — вне типичного диапазона 23–60"
  fi
fi

# --- пиксельный формат (совместимость с площадками) ---
case "$CODEC" in
  h264|hevc|av1)
    case "$PIXFMT" in
      yuv420p|yuv420p10le) ok "pix_fmt: $PIXFMT" ;;
      *) warn "pix_fmt: $PIXFMT — для h264/hevc/av1 площадки обычно ждут yuv420p" ;;
    esac
    ;;
  *) ok "pix_fmt: $PIXFMT" ;;
esac

# --- битрейт ---
if [ -n "$BITRATE" ] && [ "$BITRATE" != "N/A" ]; then
  MBPS=$(awk -v b="$BITRATE" 'BEGIN { printf "%.2f", b / 1000000 }')
  if awk -v b="$BITRATE" -v h="$HEIGHT" 'BEGIN { exit !(h + 0 >= 720 && b + 0 < 800000) }'; then
    warn "битрейт: ${MBPS} Мбит/с — низкий для ${HEIGHT}p, будут артефакты"
  else
    info "битрейт: ${MBPS} Мбит/с"
  fi
fi

# --- длительность ---
if [ -n "$DURATION" ] && [ "$DURATION" != "N/A" ]; then
  SECS=$(awk -v d="$DURATION" 'BEGIN { printf "%.1f", d }')
  info "длительность: ${SECS} с"
fi

# --- звук ---
A=$(ffprobe -v error -select_streams a:0 \
      -show_entries stream=codec_name,sample_rate,channels \
      -of default=nw=1 "$FILE") || true
get_a() { printf '%s\n' "$A" | sed -n "s/^$1=//p" | head -n 1; }

if [ -z "$(get_a codec_name)" ]; then
  if [ "$REQUIRE_AUDIO" = "1" ]; then
    fail "звук: дорожки нет (а REQUIRE_AUDIO=1; для беззвучной версии запустите с REQUIRE_AUDIO=0)"
  else
    warn "звук: дорожки нет (REQUIRE_AUDIO=0)"
  fi
else
  ACODEC=$(get_a codec_name); ASR=$(get_a sample_rate); ACH=$(get_a channels)
  ok "звук: $ACODEC, ${ASR} Гц, ${ACH} кан."
fi

# --- +faststart (только MP4/MOV/M4V) ---
case "$EXT" in
  mp4|mov|m4v)
    MOOV=$(head -c 104857600 "$FILE" 2>/dev/null | grep -abo -m1 moov | cut -d: -f1 | head -n 1)
    MDAT=$(head -c 104857600 "$FILE" 2>/dev/null | grep -abo -m1 mdat | cut -d: -f1 | head -n 1)
    if [ -z "$MOOV" ]; then
      warn "faststart: не удалось найти атом moov в первых 100 МБ — проверьте вручную"
    elif [ -z "$MDAT" ] || [ "$MOOV" -lt "$MDAT" ]; then
      ok "faststart: moov впереди mdat — старт с веба без задержки"
    else
      if [ "$REQUIRE_FASTSTART" = "1" ]; then
        fail "faststart: moov в конце файла — видео не стартует до полной загрузки.
       Исправление: ffmpeg -i in.mp4 -c copy -movflags +faststart out.mp4"
      else
        warn "faststart: moov в конце файла (REQUIRE_FASTSTART=0)"
      fi
    fi
    ;;
  *) info "faststart: контейнер .$EXT — проверка не требуется" ;;
esac

# --- громкость (опционально) ---
if [ "$LOUDNESS" = "1" ]; then
  if ! command -v ffmpeg >/dev/null 2>&1; then
    warn "громкость: ffmpeg не найден — LUFS не замеряем"
  elif [ -z "$(get_a codec_name)" ]; then
    info "громкость: звука нет — LUFS не замеряем"
  else
    L=$(ffmpeg -hide_banner -nostats -i "$FILE" -map 0:a:0 \
         -af loudnorm=print_format=summary -f null - 2>&1 \
         | sed -n 's/.*Input Integrated: *//p' | head -n 1 | awk '{print $1}')
    if [ -n "$L" ]; then
      DIFF=$(awk -v l="$L" -v t="$TARGET_LUFS" 'BEGIN { d = l - t; if (d < 0) d = -d; printf "%.1f", d }')
      if awk -v d="$DIFF" 'BEGIN { exit !(d + 0 <= 2.5) }'; then
        ok "громкость: ${L} LUFS (цель ${TARGET_LUFS})"
      else
        warn "громкость: ${L} LUFS — сильно отходит от цели ${TARGET_LUFS} (веб ≈ −14, ТВ ≈ −23)"
      fi
    else
      warn "громкость: не удалось замерить LUFS"
    fi
  fi
fi

# --- итог ---
printf '\nИтог: FAIL=%d WARN=%d\n' "$FAILS" "$WARNS"
if [ "$FAILS" -gt 0 ]; then
  exit 1
fi
exit 0
