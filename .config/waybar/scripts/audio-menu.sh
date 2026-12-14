#!/usr/bin/env bash

# Audio output device selector for Waybar
# Requires: pactl (pulseaudio-utils or pipewire-pulse)
# Optional: wofi, fuzzel, rofi, or dmenu

set -euo pipefail

# --- Find menu launcher ---
if command -v rofi &>/dev/null; then
    menu() { rofi -dmenu -p "$1"; }
elif command -v wofi &>/dev/null; then
    menu() { wofi --dmenu --prompt "$1" --width 350 --height 250; }
elif command -v fuzzel &>/dev/null; then
    menu() { fuzzel --dmenu --prompt "$1 "; }
elif command -v dmenu &>/dev/null; then
    menu() { dmenu -p "$1:"; }
else
    notify-send "Waybar Audio" "No menu launcher found. Install rofi, wofi, fuzzel, or dmenu."
    exit 1
fi

# --- Parse sinks ---
declare -a names
declare -a descriptions

while IFS= read -r line; do
    if [[ $line =~ ^[[:space:]]+Name:[[:space:]]+(.+)$ ]]; then
        current_name="${BASH_REMATCH[1]}"
    elif [[ $line =~ ^[[:space:]]+Description:[[:space:]]+(.+)$ ]]; then
        if [ -n "${current_name:-}" ]; then
            names+=("$current_name")
            descriptions+=("${BASH_REMATCH[1]}")
            current_name=""
        fi
    fi
done < <(pactl list sinks)

if [ ${#names[@]} -eq 0 ]; then
    notify-send "Waybar Audio" "No audio output devices found"
    exit 1
fi

# --- Build menu ---
menu_input=""
for desc in "${descriptions[@]}"; do
    menu_input+="$desc"$'\n'
done
menu_input="${menu_input%$'\n'}"

# --- Show menu ---
selected=$(echo "$menu_input" | menu "Audio Output") || true

if [ -z "${selected:-}" ]; then
    exit 0
fi

# --- Set default sink ---
for i in "${!descriptions[@]}"; do
    if [ "${descriptions[$i]}" = "$selected" ]; then
        pactl set-default-sink "${names[$i]}"
        notify-send "Audio Output" "Switched to: ${descriptions[$i]}"
        break
    fi
done
