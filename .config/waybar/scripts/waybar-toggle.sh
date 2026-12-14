#!/usr/bin/env bash
# Toggle Waybar visibility (kill it, or relaunch it).
if pgrep -x waybar >/dev/null 2>&1; then
    pkill -x waybar
else
    waybar &
fi
