#!/usr/bin/env bash
if tailscale status &>/dev/null; then
    sudo tailscale down
else
    sudo tailscale up
fi
