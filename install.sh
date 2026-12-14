#!/usr/bin/env bash
set -euo pipefail

# arroz-con-naranja — Hyprland rice installer
# Installs required packages (Arch/pacman) and symlinks configs into $HOME.
# Safe to re-run: existing files/dirs are backed up before linking.

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
TS="$(date +%Y%m%d-%H%M%S)"

# ---- packages (Arch Linux / pacman) -----------------------------------------
# Core Hyprland + this rice's dependencies.
PACKAGES=(
  # hyprland stack
  hyprland hyprpolkitagent xdg-desktop-portal-hyprland

  # bar / launcher / notifications / terminal / wallpaper daemon
  waybar rofi swaync alacritty awww

  # screenshot + clipboard
  grim slurp wl-clipboard cliphist

  # audio / brightness / media / network / bluetooth / files
  pipewire wireplumber playerctl brightnessctl
  networkmanager network-manager-applet blueman
  nautilus pavucontrol

  # utilities used by scripts
  jq libnotify
)

install_packages() {
  if ! command -v pacman >/dev/null 2>&1; then
    echo "[warn] pacman not found. Install these packages manually:"
    printf '  - %s\n' "${PACKAGES[@]}"
    return 0
  fi

  echo "==> Installing packages (sudo pacman -S --needed) ..."
  sudo pacman -S --needed --noconfirm "${PACKAGES[@]}"
}

# ---- helpers ----------------------------------------------------------------
backup_then_link() {
  local src="$1" dst="$2"

  mkdir -p "$(dirname "$dst")"

  # Already the correct symlink -> nothing to do
  if [ -L "$dst" ] && [ "$(readlink -f "$dst")" = "$(readlink -f "$src")" ]; then
    echo "  [ok]    $dst"
    return 0
  fi

  # Backup existing file/dir/symlink
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    local backup="${dst}.bak.${TS}"
    echo "  [bak]   $dst -> $backup"
    mv -- "$dst" "$backup"
  fi

  ln -s -- "$src" "$dst"
  echo "  [link]  $dst -> $src"
}

# ---- main -------------------------------------------------------------------
echo "==> arroz-con-naranja"
echo "    repo: $REPO_DIR"
echo

install_packages

echo
echo "==> Linking config files ..."
backup_then_link "$REPO_DIR/.config/hypr"      "$HOME/.config/hypr"
backup_then_link "$REPO_DIR/.config/waybar"    "$HOME/.config/waybar"
backup_then_link "$REPO_DIR/.config/rofi"      "$HOME/.config/rofi"
backup_then_link "$REPO_DIR/.config/swaync"    "$HOME/.config/swaync"
backup_then_link "$REPO_DIR/.config/alacritty" "$HOME/.config/alacritty"

echo
echo "==> Linking wallpapers ..."
backup_then_link "$REPO_DIR/Pictures/wallpapers" "$HOME/Pictures/wallpapers"

echo
echo "==> Making scripts executable ..."
chmod +x "$REPO_DIR/.config/waybar/scripts/"*.sh

echo
echo "Done."
echo "Notes:"
echo "  - Log out and back into Hyprland (or reboot) to pick up everything."
echo "  - Monitor layout is machine-specific: edit ~/.config/hypr/monitors.lua if needed."
echo "  - Set a wallpaper with: awww img ~/Pictures/wallpapers/<file>"
echo "  - Fonts: this rice uses 'CodeNewRoman Nerd Font' (install a Nerd Font if icons look wrong)."
