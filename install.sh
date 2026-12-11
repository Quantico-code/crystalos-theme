#!/usr/bin/env bash
# CrystalOS for KDE Plasma 6
# Copies the theme into your home folder and applies it.
# Safe to run more than once.
#
#   bash install.sh                  install with blur on
#   bash install.sh --no-blur        install with blur off (faster in a virtual machine)
#   bash install.sh --reduce-motion  turn Plasma animations down to a plain fade
#   bash install.sh --undo           remove CrystalOS and go back to Breeze

set -euo pipefail

HERE="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
BIN_DIR="$HOME/.local/bin"

BLUR=1
REDUCE=0
UNDO=0

for arg in "$@"; do
    case "$arg" in
        --undo) UNDO=1 ;;
        --no-blur) BLUR=0 ;;
        --reduce-motion) REDUCE=1 ;;
        -h|--help)
            sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'
            exit 0
            ;;
        *)
            echo "Unknown option: $arg"
            echo "Use --no-blur, --reduce-motion or --undo."
            exit 1
            ;;
    esac
done

say() { printf '\n==> %s\n' "$1"; }
note() { printf '    %s\n' "$1"; }

if [ ! -f "$HERE/color-schemes/CrystalOS.colors" ]; then
    echo "Error: the theme folders are missing next to install.sh."
    echo "Unzip the whole crystalos-theme folder first, then run this script from inside it."
    exit 1
fi

# ---------------------------------------------------------------- undo -----
if [ "$UNDO" = "1" ]; then
    say "Removing the CrystalOS files from your home folder"
    rm -f "$DATA/color-schemes/CrystalOS.colors"
    rm -rf "$DATA/plasma/desktoptheme/CrystalOS"
    rm -rf "$DATA/plasma/look-and-feel/CrystalOS"
    rm -rf "$DATA/wallpapers/CrystalOS" "$DATA/wallpapers/CrystalOSCalm" "$DATA/wallpapers/CrystalOSMotion"
    rm -rf "$DATA/plasma/plasmoids/org.kde.crystalos.launcher"
    rm -f "$DATA/applications/crystalos-find.desktop" \
          "$DATA/applications/crystalos-note.desktop" \
          "$DATA/applications/crystalos-share.desktop" \
          "$DATA/applications/crystalos-record.desktop"
    rm -f "$BIN_DIR/crystalos-note" "$BIN_DIR/crystalos-share" "$BIN_DIR/crystalos-record" \
          "$BIN_DIR/crystalos-apps" "$BIN_DIR/crystalos-recent" \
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
note "Colours: dark teal windows, turquoise selection, warm off-white text."

say "Copying the Plasma style (panels, tooltips, dialogs)"
mkdir -p "$DATA/plasma/desktoptheme"
rm -rf "$DATA/plasma/desktoptheme/CrystalOS"
cp -r "$HERE/desktoptheme/CrystalOS" "$DATA/plasma/desktoptheme/CrystalOS"
note "Style: glass panels with 20 px corners and a bright top edge."

say "Copying the global theme (splash, layout, defaults)"
mkdir -p "$DATA/plasma/look-and-feel"
rm -rf "$DATA/plasma/look-and-feel/CrystalOS"
cp -r "$HERE/look-and-feel/CrystalOS" "$DATA/plasma/look-and-feel/CrystalOS"
note "Layout: thin top bar, narrow left dock, CrystalOS launcher."

say "Copying the launcher"
mkdir -p "$DATA/plasma/plasmoids"
rm -rf "$DATA/plasma/plasmoids/org.kde.crystalos.launcher"
cp -r "$HERE/plasmoids/org.kde.crystalos.launcher" "$DATA/plasma/plasmoids/org.kde.crystalos.launcher"
note "Launcher: full screen, search pill, five groups, app grid."

say "Copying the three backgrounds"
mkdir -p "$DATA/wallpapers"
for name in CrystalOS CrystalOSCalm CrystalOSMotion; do
    rm -rf "$DATA/wallpapers/$name"
    cp -r "$HERE/wallpapers/$name" "$DATA/wallpapers/$name"
done
note "Still (default), calm and motion."

say "Copying the small helper scripts"
mkdir -p "$BIN_DIR"
for helper in crystalos-note crystalos-share crystalos-record crystalos-apps crystalos-recent; do
    install -m 755 "$HERE/bin/$helper" "$BIN_DIR/$helper"
done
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

say "Setting the glass blur"
if command -v kwriteconfig6 >/dev/null 2>&1; then
    if [ "$BLUR" = "1" ]; then
        kwriteconfig6 --file kwinrc --group Effect-blur --key Enabled true
        kwriteconfig6 --file kwinrc --group Effect-backgroundcontrast --key Enabled true
        note "Blur is on. Turn it off later with: bash install.sh --no-blur"
    else
        kwriteconfig6 --file kwinrc --group Effect-blur --key Enabled false
        kwriteconfig6 --file kwinrc --group Effect-backgroundcontrast --key Enabled false
        note "Blur is off. Panels stay translucent, but the wallpaper behind them is not blurred."
    fi
    if command -v qdbus6 >/dev/null 2>&1; then
        qdbus6 org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true
    fi
else
    note "kwriteconfig6 not found. Set blur in System Settings > Desktop Effects."
fi

say "Setting the motion"
if command -v kwriteconfig6 >/dev/null 2>&1; then
    if [ "$REDUCE" = "1" ]; then
        kwriteconfig6 --file kdeglobals --group KDE --key AnimationDurationFactor 0
        note "Reduce motion is on. Plasma animations are a plain fade."
    else
        kwriteconfig6 --file kdeglobals --group KDE --key AnimationDurationFactor 1
        note "Motion is on. Add --reduce-motion next time to turn it off."
    fi
fi

say "Setting the five student shortcuts"
bash "$BIN_DIR/crystalos-set-shortcuts.sh" || true

say "Done"
note "Log out and back in so the splash, panels, launcher and shortcuts all load."
note "The still background is the default. Pick CrystalOS Aurora Motion in"
note "System Settings > Wallpaper if you want the slow drift."
note "To undo: bash install.sh --undo"
