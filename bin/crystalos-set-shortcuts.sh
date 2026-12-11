#!/usr/bin/env bash
# CrystalOS student shortcuts for KDE Plasma 6.
#
# Five shortcuts:
#   Meta+F          find files and apps        (KRunner)
#   Meta+N          new note                   (helper script)
#   Meta+Shift+S    share to group             (region shot to clipboard)
#   Ctrl+Alt+R      record the screen area     (Spectacle region recording)
#   Meta+M          multi-page view            (KWin Overview, all windows)
#
# The script never replaces a shortcut that you set to something else.
# It prints every change it makes.

set -euo pipefail

DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
APPS="$DATA/applications"
BIN_DIR="$HOME/.local/bin"
SRC="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONF="kglobalshortcutsrc"

changed=0
skipped=0

say() { printf '%s\n' "$*"; }
ok() { printf '  set:   %s\n' "$*"; changed=$((changed + 1)); }
skip() { printf '  kept:  %s\n' "$*"; skipped=$((skipped + 1)); }
note() { printf '  note:  %s\n' "$*"; }

# Free a key that a stock KDE action holds, for example Window Fullscreen on Meta+F.
# It never touches a key that the user changed away from its default.
# Returns 0 when the key is free for CrystalOS, 1 when your own binding blocks it.
release_combo() {
    local group="$1" key="$2" combo="$3" label="$4"
    local whole active standard
    whole="$(kreadconfig6 --file "$CONF" --group "$group" --key "$key" 2>/dev/null || true)"
    [ -n "$whole" ] || return 0
    active="${whole%%,*}"
    standard="$(printf '%s' "$whole" | cut -d, -f2)"
    [ "$active" = "$combo" ] || return 0

    if [ "$active" = "$standard" ] || [ -z "$standard" ]; then
        kwriteconfig6 --file "$CONF" --group "$group" --key "$key" "none,$standard,$label"
        note "$combo was the stock shortcut for $label. Moved it off, so CrystalOS can use it."
        return 0
    fi

    skip "$combo is yours (set on $label)"
    return 1
}

if ! command -v kwriteconfig6 >/dev/null 2>&1; then
    say "kwriteconfig6 was not found. Install the KDE Plasma tools first."
    exit 1
fi

mkdir -p "$APPS" "$BIN_DIR"

# Copy the helper scripts that the command shortcuts start.
for helper in crystalos-note crystalos-share crystalos-record; do
    if [ -f "$SRC/$helper" ]; then
        install -m 755 "$SRC/$helper" "$BIN_DIR/$helper"
    fi
done

# Create a hidden launcher. Plasma 6 turns launchers that are marked with
# X-KDE-GlobalAccel-CommandShortcut into command shortcuts.
make_launcher() {
    local id="$1" name="$2" exec_line="$3" comment="$4" icon="$5"
    cat > "$APPS/$id" <<EOF
[Desktop Entry]
Type=Application
Name=$name
Comment=$comment
Exec=$exec_line
Icon=$icon
Terminal=false
NoDisplay=true
StartupNotify=false
X-KDE-GlobalAccel-CommandShortcut=true
EOF
}

# bind <group> <key> <wanted> <default> <label>
# The value format is: active,default,friendly name
bind() {
    local group="$1" key="$2" wanted="$3" default="$4" label="$5"
    local whole active
    whole="$(kreadconfig6 --file "$CONF" --group "$group" --key "$key" 2>/dev/null || true)"
    active="${whole%%,*}"

    if [ -n "$whole" ] && [ "$active" != "none" ] && [ "$active" != "$wanted" ]; then
        skip "$label stays at $active (you set it yourself)"
        return 0
    fi

    kwriteconfig6 --file "$CONF" --group "$group" --key "$key" "$wanted,$default,$label"
    ok "$label now uses $wanted"
}

say "CrystalOS shortcuts"

# 1. Find files on all drives. KRunner searches your files and apps.
make_launcher "crystalos-find.desktop" "CrystalOS Find Files" "krunner" \
    "Search files and apps on all drives" "system-search"
if release_combo kwin "Window Fullscreen" "Meta+F" "Make Window Fullscreen"; then
    bind services crystalos-find.desktop "Meta+F" "none" "CrystalOS Find Files"
fi

# 2. Create a new note in ~/Notes.
make_launcher "crystalos-note.desktop" "CrystalOS New Note" "$BIN_DIR/crystalos-note" \
    "Open a new note in your Notes folder" "document-new"
bind services crystalos-note.desktop "Meta+N" "none" "CrystalOS New Note"

# 3. Share to group: a region screenshot goes to the clipboard.
make_launcher "crystalos-share.desktop" "CrystalOS Share to Group" "$BIN_DIR/crystalos-share" \
    "Copy a region of the screen so you can paste it in a chat" "document-share"
bind services crystalos-share.desktop "Meta+Shift+S" "none" "CrystalOS Share to Group"

# 4. Record the screen area.
make_launcher "crystalos-record.desktop" "CrystalOS Record Screen Area" "$BIN_DIR/crystalos-record" \
    "Start a screen recording of a region" "media-record"
bind services crystalos-record.desktop "Ctrl+Alt+R" "none" "CrystalOS Record Screen Area"

# 5. Multi-page view: KWin Overview shows all windows and desktops.
bind kwin Overview "Meta+M" "Meta+W" "Toggle Overview"

say ""
say "Changes: $changed. Kept as they were: $skipped."

# Ask KWin to read its settings again.
if command -v qdbus6 >/dev/null 2>&1; then
    qdbus6 org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true
    say "KWin was asked to reload."
fi

say "Plasma reads new command shortcuts when you log in."
say "Log out and back in once, then the five keys work."
