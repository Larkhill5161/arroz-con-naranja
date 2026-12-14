#!/usr/bin/env bash

case $1 in
    poweroff)
        systemctl poweroff
        ;;
    reboot)
        systemctl reboot
        ;;
    windows)
        # Add a confirmation message via notify-send (optional)
        # notify-send "Booting to Windows on next restart..."

        # Get the ID of the Windows Boot Manager (adjust the grep pattern if needed)
        WINDOWS_BOOT_ID=$(efibootmgr | grep -i "Windows Boot Manager" | sed -n 's/^Boot\([0-9A-F]*\)\*.*$/\1/p')

        if [ -n "$WINDOWS_BOOT_ID" ]; then
            # Set it as the one-time boot option for the next restart
            sudo efibootmgr --bootnext "$WINDOWS_BOOT_ID"
            # Now reboot the system
            systemctl reboot
        else
            # Fallback method: using Limine's config (see explanation below)
            echo "[ERROR]: Windows Boot Manager not found. Check the fallback method instead."
            # Exit with an error status, which Waybar can show in a tooltip if needed.
            exit 1
        fi
        ;;
esac
