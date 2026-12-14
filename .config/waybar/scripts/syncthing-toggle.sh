#!/usr/bin/env bash
if systemctl --user is-active syncthing.service &>/dev/null; then
    systemctl --user stop syncthing.service
else
    systemctl --user start syncthing.service
fi
