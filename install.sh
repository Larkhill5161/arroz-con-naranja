#!/usr/bin/env bash
set -euo pipefail

# arroz-con-naranja — Hyprland rice installer
# Installs required packages (Arch/pacman), installs the bundled font,
# symlinks configs into $HOME, and optionally configures monitors.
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

# ---- fonts ------------------------------------------------------------------
install_fonts() {
  local src="$REPO_DIR/fonts"
  local dst="$HOME/.local/share/fonts/CodeNewRomanNerd"

  if [ ! -d "$src" ] || ! ls "$src"/*.otf >/dev/null 2>&1; then
    echo "  [warn]  No fonts found in $src, skipping font install."
    return 0
  fi

  mkdir -p "$dst"
  cp -f "$src"/*.otf "$dst"/
  echo "  [ok]    Installed CodeNewRoman Nerd Font -> $dst"

  if command -v fc-cache >/dev/null 2>&1; then
    fc-cache -f "$HOME/.local/share/fonts" >/dev/null 2>&1 || true
    echo "  [ok]    Font cache refreshed"
  fi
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

# ---- monitor configuration --------------------------------------------------
detect_monitors() {
  # Prints lines: NAME|WIDTHxHEIGHT@HZ|XxY (best-effort)
  if command -v hyprctl >/dev/null 2>&1 && hyprctl monitors -j >/dev/null 2>&1; then
    hyprctl monitors -j | python3 -c '
import sys, json
try:
    mons = json.load(sys.stdin)
except Exception:
    sys.exit(0)
for m in mons:
    name = m.get("name","")
    w = m.get("width",1920); h = m.get("height",1080)
    rr = m.get("refreshRate",60)
    x = m.get("x",0); y = m.get("y",0)
    print(f"{name}|{w}x{h}@{rr:.2f}|{x}x{y}")
' 2>/dev/null && return 0
  fi
  if command -v hyprctl >/dev/null 2>&1; then
    hyprctl monitors 2>/dev/null | awk '/^Monitor /{name=$2} /@/{gsub(/@/,"@",$1); res=$1; rate=$2; gsub(/Hz/,"",rate); print name"|"res"@"rate"|0x0"}'
    return 0
  fi
  return 1
}

write_monitors() {
  local content="$1"
  local target="$REPO_DIR/.config/hypr/monitors.lua"
  printf '%s\n' "$content" > "$target"
  echo "  [ok]    Wrote $target"
}

configure_monitors() {
  echo
  echo "==> Monitor configuration"
  echo "    (This writes .config/hypr/monitors.lua in the repo.)"

  local detected
  detected="$(detect_monitors || true)"

  if [ -n "$detected" ]; then
    echo "    Detected monitors:"
    local i=1
    while IFS='|' read -r name mode pos; do
      [ -n "$name" ] || continue
      printf "      %d) %s  %s  pos %s\n" "$i" "$name" "$mode" "$pos"
      i=$((i+1))
    done <<< "$detected"
  else
    echo "    (Could not auto-detect monitors — hyprctl not available or no session.)"
  fi

  echo
  echo "    How do you want to configure monitors?"
  echo "      1) Single monitor (auto-detect / generic fallback)"
  echo "      2) Dual monitors side-by-side (auto-detect first two)"
  echo "      3) Manual — I'll enter the config myself"
  echo "      4) Skip — keep the repo's default monitors.lua"
  printf "    Choose [1-4] (default: 4): "
  local choice
  read -r choice || choice=""
  choice="${choice:-4}"

  case "$choice" in
    1)
      local name mode
      if [ -n "$detected" ]; then
        name="$(echo "$detected" | head -n1 | cut -d'|' -f1)"
        mode="$(echo "$detected" | head -n1 | cut -d'|' -f2)"
      fi
      name="${name:-eDP-1}"
      mode="${mode:-1920x1080@60.00}"
      printf "    Monitor name [%s]: " "$name"; local in_name; read -r in_name || true
      printf "    Mode [%s] (e.g. 1920x1080@144.00): " "$mode"; local in_mode; read -r in_mode || true
      name="${in_name:-$name}"; mode="${in_mode:-$mode}"
      write_monitors "hl.monitor({ output = \"${name}\", mode = \"${mode}\", scale = \"1\", position = \"0x0\" })"
      echo "  [ok]    Single-monitor config set."
      ;;
    2)
      local n1 m1 n2 m2 w1
      if [ -n "$detected" ]; then
        n1="$(echo "$detected" | sed -n '1p' | cut -d'|' -f1)"
        m1="$(echo "$detected" | sed -n '1p' | cut -d'|' -f2)"
        n2="$(echo "$detected" | sed -n '2p' | cut -d'|' -f1)"
        m2="$(echo "$detected" | sed -n '2p' | cut -d'|' -f2)"
      fi
      n1="${n1:-DP-1}"; m1="${m1:-1920x1080@144.00}"
      n2="${n2:-DP-2}"; m2="${m2:-1920x1080@60.00}"
      # derive width for positioning the second monitor
      w1="$(echo "$m1" | sed -E 's/^([0-9]+)x.*/\1/')" ; [[ "$w1" =~ ^[0-9]+$ ]] || w1=1920

      printf "    Monitor 1 name [%s]: " "$n1"; local a; read -r a || true; n1="${a:-$n1}"
      printf "    Monitor 1 mode [%s]: " "$m1"; read -r a || true; m1="${a:-$m1}"
      w1="$(echo "$m1" | sed -E 's/^([0-9]+)x.*/\1/')" ; [[ "$w1" =~ ^[0-9]+$ ]] || w1=1920
      printf "    Monitor 2 name [%s]: " "$n2"; read -r a || true; n2="${a:-$n2}"
      printf "    Monitor 2 mode [%s]: " "$m2"; read -r a || true; m2="${a:-$m2}"

      write_monitors "hl.monitor({ output = \"${n1}\", mode = \"${m1}\", scale = \"1\", position = \"0x0\" })
hl.monitor({ output = \"${n2}\", mode = \"${m2}\", scale = \"1\", position = \"${w1}x0\" })"
      echo "  [ok]    Dual-monitor config set (${n1} left, ${n2} right)."
      ;;
    3)
      local target="$REPO_DIR/.config/hypr/monitors.lua"
      local editor="${EDITOR:-nano}"
      echo "    Opening $target in ${editor} (save and close when done)..."
      "$editor" "$target"
      echo "  [ok]    Manual monitor config saved."
      ;;
    4|*)
      echo "  [skip]  Keeping existing monitors.lua."
      ;;
  esac
}

# ---- main -------------------------------------------------------------------
echo "==> arroz-con-naranja"
echo "    repo: $REPO_DIR"
echo

install_packages

echo
echo "==> Installing font (CodeNewRoman Nerd Font) ..."
install_fonts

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

configure_monitors

echo
echo "Done."
echo "Notes:"
echo "  - Log out and back into Hyprland (or reboot) to pick up everything."
echo "  - Re-run monitor setup anytime by editing ~/.config/hypr/monitors.lua"
echo "    (it's a symlink into this repo) or re-running this script."
echo "  - Set a wallpaper with: awww img ~/Pictures/wallpapers/<file>"
