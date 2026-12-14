---------------------
---- MY PROGRAMS ----
---------------------

-- Set programs that you use
local terminal    = "alacritty"
local fileManager = "nautilus"
local menu        = "rofi -show drun -show-icons -selected-row 2 -theme ~/.config/rofi/theme.rasi"

-- Export for use in keybinds
_G.terminal    = terminal
_G.fileManager = fileManager
_G.menu        = menu

-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function () 
  hl.exec_cmd("sleep 3 && bluetoothctl connect EC:81:93:A0:AF:03")
  hl.exec_cmd("nm-applet")
  hl.exec_cmd("waybar & systemctl --user start hyprpolkitagent & swaync & awww-daemon")
  hl.exec_cmd("wl-paste --watch cliphist store") -- clipboard history (needs wl-clipboard + cliphist)
end)
