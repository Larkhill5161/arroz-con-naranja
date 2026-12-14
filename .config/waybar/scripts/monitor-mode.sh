#!/bin/bash

STATE_FILE="$HOME/.config/hypr/.monitor_mode"
MONITORS_DIR="$HOME/.config/hypr/monitors"
CURRENT_CONF="$HOME/.config/hypr/monitors.lua"

mkdir -p "$MONITORS_DIR" "$(dirname "$STATE_FILE")"

# Default to dual if no state file exists
[ ! -f "$STATE_FILE" ] && echo "dual" > "$STATE_FILE"

MODE=$(cat "$STATE_FILE")

signal_waybar() {
    pkill -RTMIN+8 waybar 2>/dev/null
}

case "$1" in
    toggle)
        if [ "$MODE" = "dual" ]; then
            MODE="single"
        else
            MODE="dual"
        fi
        echo "$MODE" > "$STATE_FILE"
        cp -f "$MONITORS_DIR/mode_$MODE.lua" "$CURRENT_CONF"
        hyprctl reload
        signal_waybar
        ;;
    all)
        MODE="all"
        echo "$MODE" > "$STATE_FILE"
        cp -f "$MONITORS_DIR/mode_all.lua" "$CURRENT_CONF"
        hyprctl reload
        signal_waybar
        ;;
    status)
        case "$MODE" in
            dual)   echo '{"text": "󰍺  dual",  "class": "dual",   "tooltip": "Mode: Dual DP (DP-1 + DP-2)"}' ;;
            single) echo '{"text": "󰍹  4k",   "class": "single", "tooltip": "Mode: 4K HDMI (HDMI-A-1)"}' ;;
            all)    echo '{"text": "󰍹󰍺  all", "class": "all",    "tooltip": "Mode: All Monitors"}' ;;
            *)      echo '{"text": "?",      "class": "unknown","tooltip": "Unknown mode"}' ;;
        esac
        ;;
esac
