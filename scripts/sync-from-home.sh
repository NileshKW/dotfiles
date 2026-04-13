#!/usr/bin/env bash

set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_root"

mkdir -p home/.config home/.local/share/icons inventory

rsync -a --delete --exclude 'plugins/' "$HOME/.config/noctalia/" home/.config/noctalia/
rm -rf home/.config/noctalia/plugins
mkdir -p home/.config/noctalia/plugins
cp -aL "$HOME/.config/noctalia/plugins/." home/.config/noctalia/plugins/

if [[ -d "$HOME/.config/quickshell/noctalia-shell" ]]; then
  rsync -a --delete "$HOME/.config/quickshell/noctalia-shell/" home/.config/quickshell/noctalia-shell/
else
  rm -rf home/.config/quickshell/noctalia-shell
fi

rsync -a --delete "$HOME/.config/niri/" home/.config/niri/
rsync -a --delete --exclude '.git/' "$HOME/.config/yazi/" home/.config/yazi/
rsync -a --delete "$HOME/.config/nvim/" home/.config/nvim/
rsync -a --delete "$HOME/.icons/" home/.icons/
rsync -a --delete --exclude 'icon-theme.cache' \
  "$HOME/.local/share/icons/Custom-Proxy/" \
  home/.local/share/icons/Custom-Proxy/

mkdir -p home/AppImages
rsync -a --delete "$HOME/AppImages/.icons/" home/AppImages/.icons/
install -Dm644 "$HOME/.wezterm.lua" home/.wezterm.lua

{
  printf 'Generated: %s\n' "$(date -Iseconds)"
  printf '\n'
  printf '[AppImages]\n'
  find "$HOME/AppImages" -maxdepth 1 -type f \
    \( -iname '*.AppImage' -o -iname '*.appimage' \) \
    -printf '%f\n' | sort
  printf '\n'
  printf '[Flatpaks]\n'
  if command -v flatpak >/dev/null 2>&1; then
    while IFS=$'\t' read -r app_id app_name app_origin; do
      [[ -n "${app_id:-}" ]] || continue
      printf '%s - %s (%s)\n' "$app_id" "$app_name" "$app_origin"
    done < <(flatpak list --app --columns=application,name,origin 2>/dev/null)
  fi
  printf '\n'
  printf '[Native packages]\n'
  printf '# Curated user-facing native apps; excludes libraries and system components.\n'
  native_packages=(
    btop
    code
    fastfetch
    fuzzel
    ghostty
    gnome-boxes
    gnome-disk-utility
    nautilus
    neovim
    niri
    nnn
    noctalia-shell
    nwg-look
    qt6ct
    wezterm
    yazi
  )
  for pkg in "${native_packages[@]}"; do
    rpm -q "$pkg" 2>/dev/null || true
  done
} > inventory/apps.txt
