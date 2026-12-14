#!/usr/bin/env bash
# Clipboard history picker using cliphist + wofi
# Requirements: cliphist, wl-clipboard, wofi (or rofi)

set -euo pipefail

# ── check dependencies ─────────────────────────────────────────────
if ! command -v cliphist &>/dev/null; then
    notify-send "Clipboard" "cliphist is not installed"
    exit 1
fi

if ! command -v wl-copy &>/dev/null; then
    notify-send "Clipboard" "wl-clipboard is not installed"
    exit 1
fi

# ── pick launcher (wofi preferred, fallback to rofi) ──────────────
LAUNCHER=""
LAUNCHER_CMD=""

if command -v rofi &>/dev/null; then
    LAUNCHER="rofi"
    LAUNCHER_CMD="rofi -dmenu -p 'Clipboard' -theme-str 'window { width: 600px; height: 400px; }'"
elif command -v wofi &>/dev/null; then
    LAUNCHER="wofi"
    LAUNCHER_CMD="wofi --dmenu --prompt 'Clipboard' --width 600 --height 400"
else
    notify-send "Clipboard" "No launcher found. Install rofi or wofi."
    exit 1
fi

# ── main: list → pick → copy ──────────────────────────────────────
# List clipboard history via cliphist, pipe to launcher, decode selection and copy to clipboard
cliphist list | eval "$LAUNCHER_CMD" | cliphist decode | wl-copy
