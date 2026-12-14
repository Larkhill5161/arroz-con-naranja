#!/usr/bin/env bash
if systemctl --user is-active syncthing.service &>/dev/null; then
    echo '{"text": "󰓦", "tooltip": "Syncthing: Running\nClick to stop", "class": "running"}'
else
    echo '{"text": "󰓦", "tooltip": "Syncthing: Stopped\nClick to start", "class": "stopped"}'
fi
