#!/usr/bin/env python3
"""
Эвристическая проверка видео на косвенные признаки AI-генерации (метаданные, параметры, звук).
Не является 100% детектором: пересжатие в мессенджерах стирает метаданные.
Требуется: python3 + ffprobe.
"""
import json
import shutil
import subprocess
import sys

AI_KEYWORDS = [
    "c2pa", "jumbf", "runway", "sora", "veo", "kling", "luma", "pika",
    "hailuo", "minimax", "comfyui", "wan", "midjourney", "gen-3", "gen-4",
    "ai-generated", "synthesized", "generative", "seedance", "grok",
]

STANDARD_RATIOS = [16/9, 9/16, 1/1, 4/5, 21/9, 4/3, 3/4]


def main():
    if len(sys.argv) < 2:
        print("Использование: python3 analyze_ai_video.py <video.mp4>", file=sys.stderr)
        sys.exit(2)

    path = sys.argv[1]
    if not shutil.which("ffprobe"):
        print("ffprobe не найден. Установите ffmpeg.", file=sys.stderr)
        sys.exit(2)

    cmd = [
        "ffprobe", "-v", "error", "-print_format", "json",
        "-show_format", "-show_streams", path
    ]
    res = subprocess.run(cmd, capture_output=True, text=True)
    if res.returncode != 0:
        print(f"Ошибка ffprobe: {res.stderr.strip()}", file=sys.stderr)
        sys.exit(1)

    data = json.loads(res.stdout)
    fmt = data.get("format", {})
    streams = data.get("streams", [])
    v_stream = next((s for s in streams if s.get("codec_type") == "video"), None)
    a_stream = next((s for s in streams if s.get("codec_type") == "audio"), None)

    if not v_stream:
        print("Видеопоток не найден.", file=sys.stderr)
        sys.exit(1)

    signals = []
    score = 0

    # 1. Метаданные и теги
    blob = json.dumps({
        "format_tags": fmt.get("tags", {}),
        "video_tags": v_stream.get("tags", {}),
        "handler": v_stream.get("tags", {}).get("handler_name", ""),
    }, ensure_ascii=False).lower()

    matched_kw = sorted({kw for kw in AI_KEYWORDS if kw in blob})
    if matched_kw:
        score += 50
        signals.append(f"[HIGH] Найдены ключевые слова AI/генераторов в метаданных: {', '.join(matched_kw)}")

    # 2. Камерные метаданные
    has_camera_meta = any(k in blob for k in ("com.apple", "canon", "sony", "arri", "red ", "blackmagic", "panasonic", "nikon"))
    if not has_camera_meta:
        signals.append("[INFO] Нет явных камерных метаданных (нормально после монтажа или пересжатия в соцсетях).")

    # 3. Параметры кадра
    w = int(v_stream.get("width", 0) or 0)
    h = int(v_stream.get("height", 0) or 0)
    dur = float(fmt.get("duration", 0) or 0)
    fps_raw = v_stream.get("r_frame_rate", "0/1")
    num, den = (fps_raw.split("/") + ["1"])[:2]
    fps = float(num) / float(den) if float(den) else 0

    ratio = (w / h) if h else 0
    if ratio and all(abs(ratio - r) > 0.04 for r in STANDARD_RATIOS):
        score += 15
        signals.append(f"[WARN] Нестандартное соотношение сторон: {w}x{h} ({ratio:.2f}).")

    if 0 < fps < 22:
        score += 20
        signals.append(f"[WARN] Низкий FPS ({fps:.2f}) — часто встречается у сырых AI-генераций (8/12/16 fps).")

    if 0 < dur <= 10.5:
        score += 10
        signals.append(f"[INFO] Короткая длительность ({dur:.1f} с) — типичная длина одного AI-клипа.")

    if not a_stream:
        score += 10
        signals.append("[INFO] Аудиодорожка отсутствует (типично для сырых AI-генераций или веб-лупов).")

    score = min(score, 100)
    print(f"=== AI Video QC: {path} ===")
    print(f"Видео: {w}x{h} | {fps:.2f} fps | {dur:.1f} с | аудио: {'да' if a_stream else 'нет'}")
    print(f"Индекс технических сигналов: {score}/100 (НЕ является 100% детектором)")
    print("--- Сигналы ---")
    if not signals:
        print("[OK] Явных технических признаков AI-генерации не найдено.")
    else:
        for s in signals:
            print(s)
    print("\nОбязательно проверьте глазами: руки/пальцы, текст/логотипы, стабильность фона и бликов.")


if __name__ == "__main__":
    main()
