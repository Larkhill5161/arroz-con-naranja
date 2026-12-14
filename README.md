# arroz-con-naranja 🍊🍚

My personal **Hyprland** rice (Arch Linux) — dark "Ember" orange theme.

## What's included

- **Hyprland** (Lua config, v0.57+) — `~/.config/hypr/`
  - modular: `appearance`, `keybinds`, `autostart`, `colors` (palette), `monitors`, `input`, `rules`, `environment`
- **Waybar** — bar config, Ember styling, and helper scripts (`~/.config/waybar/`)
- **Rofi** — launcher theme (`~/.config/rofi/`)
- **SwayNC** — notification center theme (`~/.config/swaync/`)
- **Alacritty** — terminal colors/font (`~/.config/alacritty/`)
- **Wallpapers** — `~/Pictures/wallpapers/`

## Install (fresh machine)

```bash
git clone https://github.com/Larkhill5161/arroz-con-naranja.git
cd arroz-con-naranja
./install.sh
```

`install.sh` will:
1. install required packages via `pacman` (Arch/CachyOS)
2. install the bundled `CodeNewRoman Nerd Font`
3. symlink the configs into your `$HOME` (existing files are backed up as `*.bak.<timestamp>`)
4. make Waybar scripts executable
5. ask how you want to configure monitors (single / dual / manual / skip) and write `~/.config/hypr/monitors.lua`

Then log out / back into Hyprland (or reboot).

## Notes

- **Monitor layout is machine-specific.** Edit `~/.config/hypr/monitors.lua` for your displays.
- **Wallpaper:** the daemon (`awww-daemon`) starts via autostart. Set a wallpaper with:
  ```bash
  awww img ~/Pictures/wallpapers/sunset.jpg
  ```
- **Font:** `CodeNewRoman Nerd Font` is bundled in `fonts/` and installed automatically by `install.sh` to `~/.local/share/fonts/CodeNewRomanNerd/`.
- **Key apps referenced by binds/autostart:** alacritty, nautilus, rofi, brave, flatpak (Zen Browser), blueman, nm-applet, grim/slurp, playerctl, brightnessctl.

## Structure

```
.config/
  hypr/        # hyprland lua config
  waybar/      # bar + scripts
  rofi/        # launcher
  swaync/      # notifications
  alacritty/   # terminal
Pictures/
  wallpapers/  # wallpapers
fonts/         # CodeNewRoman Nerd Font (auto-installed)
install.sh
```
