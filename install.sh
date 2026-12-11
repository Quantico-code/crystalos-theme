#!/usr/bin/env bash
# CrystalOS for KDE Plasma 6
# Copies the theme into your home folder and applies it.
# Safe to run more than once.
#
#   bash install.sh          install
#   bash install.sh --undo   remove CrystalOS and go back to Breeze

set -euo pipefail

HERE="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
BIN_DIR="$HOME/.local/bin"

say() { printf '\n==> %s\n' "$1"; }
note() { printf '    %s\n' "$1"; }

if [ ! -f "$HERE/color-schemes/CrystalOS.colors" ]; then
    echo "Error: the theme folders are missing next to install.sh."
    echo "Unzip the whole crystalos-theme folder first, then run this script from inside it."
    exit 1
fi

# ---------------------------------------------------------------- undo -----
if [ "${1:-}" = "--undo" ]; then
    say "Removing the CrystalOS files from your home folder"
    rm -rf "$DATA/color-schemes/CrystalOS.colors"
    rm -rf "$DATA/plasma/desktoptheme/CrystalOS"
    rm -rf "$DATA/plasma/look-and-feel/CrystalOS"
    rm -rf "$DATA/wallpapers/CrystalOS"
    rm -f "$DATA/applications/crystalos-find.desktop" \
          "$DATA/applications/crystalos-note.desktop" \
          "$DATA/applications/crystalos-share.desktop" \
          "$DATA/applications/crystalos-record.desktop"
    rm -f "$BIN_DIR/crystalos-note" "$BIN_DIR/crystalos-share" "$BIN_DIR/crystalos-record" \
          "$BIN_DIR/crystalos-set-shortcuts.sh"
    note "CrystalOS files removed."

    if command -v plasma-apply-colorscheme >/dev/null 2>&1; then
        say "Going back to the Breeze colours and theme"
        plasma-apply-colorscheme BreezeDark || true
        plasma-apply-desktoptheme breeze-dark || plasma-apply-desktoptheme default || true
    fi
    if command -v plasma-apply-lookandfeel >/dev/null 2>&1; then
        plasma-apply-lookandfeel -a org.kde.breeze.desktop || true
    fi
    note "Log out and back in to finish."
    exit 0
fi

# ----------------------------------------------------------- install ------
say "Checking your Plasma version"
if command -v plasmashell >/dev/null 2>&1; then
    note "$(plasmashell --version 2>/dev/null || echo 'Plasma found')"
else
    note "Warning: plasmashell was not found. The files will still be copied."
fi

say "Copying the colour scheme"
mkdir -p "$DATA/color-schemes"
cp -f "$HERE/color-schemes/CrystalOS.colors" "$DATA/color-schemes/CrystalOS.colors"
note "Colours: dark teal windows, turquoise selection, warm yellow for due dates."

say "Copying the Plasma style (panels, tooltips, dialogs)"
mkdir -p "$DATA/plasma/desktoptheme"
rm -rf "$DATA/plasma/desktoptheme/CrystalOS"
cp -r "$HERE/desktoptheme/CrystalOS" "$DATA/plasma/desktoptheme/CrystalOS"
note "Style: glass panels with 18 px corners."

say "Copying the global theme (splash, layout, defaults)"
mkdir -p "$DATA/plasma/look-and-feel"
rm -rf "$DATA/plasma/look-and-feel/CrystalOS"
cp -r "$HERE/look-and-feel/CrystalOS" "$DATA/plasma/look-and-feel/CrystalOS"
note "Layout: thin top bar, narrow left dock."

say "Copying the wallpaper"
mkdir -p "$DATA/wallpapers"
rm -rf "$DATA/wallpapers/CrystalOS"
cp -r "$HERE/wallpapers/CrystalOS" "$DATA/wallpapers/CrystalOS"
note "Wallpaper: CrystalOS Aurora at 1440x900, 1920x1080 and 2560x1440."

say "Copying the small helper scripts"
mkdir -p "$BIN_DIR"
install -m 755 "$HERE/bin/crystalos-note" "$BIN_DIR/crystalos-note"
install -m 755 "$HERE/bin/crystalos-share" "$BIN_DIR/crystalos-share"
install -m 755 "$HERE/bin/crystalos-record" "$BIN_DIR/crystalos-record"
install -m 755 "$HERE/bin/crystalos-set-shortcuts.sh" "$BIN_DIR/crystalos-set-shortcuts.sh"
note "Helpers in $BIN_DIR"

say "Applying the colours"
if command -v plasma-apply-colorscheme >/dev/null 2>&1; then
    plasma-apply-colorscheme CrystalOS
else
    note "plasma-apply-colorscheme not found. Set the colours in System Settings."
fi

say "Applying the Plasma style"
if command -v plasma-apply-desktoptheme >/dev/null 2>&1; then
    plasma-apply-desktoptheme CrystalOS
else
    note "plasma-apply-desktoptheme not found. Set the style in System Settings."
fi

say "Applying the global theme and its layout"
note "This replaces your current panels with the CrystalOS top bar and left dock."
note "Your old panels stay in System Settings > Appearance > Global Theme."
if command -v plasma-apply-lookandfeel >/dev/null 2>&1; then
    plasma-apply-lookandfeel -a org.kde.crystalos.desktop || true
else
    note "plasma-apply-lookandfeel not found. Use System Settings instead."
fi

say "Setting the five student shortcuts"
bash "$BIN_DIR/crystalos-set-shortcuts.sh" || true

say "Done"
note "Log out and back in so the splash screen, panels and shortcuts all load."
note "To undo: bash install.sh --undo"
