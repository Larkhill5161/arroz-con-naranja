#!/usr/bin/env bash
if tailscale status &>/dev/null; then
    echo '{"text": "󰌘", "tooltip": "Tailscale: Connected\nClick to disconnect", "class": "connected"}'
else
    echo '{"text": "󰌙", "tooltip": "Tailscale: Disconnected\nClick to connect", "class": "disconnected"}'
fi
