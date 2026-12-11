// CrystalOS desktop layout for KDE Plasma 6.
//
// Plasma 6 loads the layout from
//   contents/layouts/org.kde.plasma.desktop-layout.js
// This file is the same code at the short path the CrystalOS spec asks for.
// Both files are kept identical. Change one, change the other.
//
// The layout makes two things:
//   1. a thin top bar with the workspace pager, a small system monitor, the clock and the tray
//   2. a narrow left dock with pinned apps, the CrystalOS launcher and the bin

var plasma = getApiVersion(1);

var TOP_BAR_HEIGHT = 30;
var DOCK_WIDTH = 58;
var DOCK_LENGTH = 470;

// Apps on the dock, in the order the design board shows them.
// If an app is not installed, Plasma simply skips that icon.
var dockFavorites = [
    "applications:system-file-manager.desktop",
    "applications:libreoffice-writer.desktop",
    "applications:gimp.desktop",
    "applications:kdenlive.desktop",
    "applications:falkon.desktop",
    "applications:kwrite.desktop",
    "applications:zoom.desktop",
    "applications:kate.desktop"
];

// Write one option and never stop the layout if a key is unknown.
function setOption(widget, group, key, value) {
    try {
        widget.currentConfigGroup = group;
        widget.writeConfig(key, value);
    } catch (error) {
        print("CrystalOS: skipped option " + key + " (" + error + ")");
    }
}

// ---------------------------------------------------------------------------
// 1. Top bar
// ---------------------------------------------------------------------------
var topBar = new Panel("org.kde.panel");
topBar.location = "top";
topBar.lengthMode = "fill";
topBar.height = TOP_BAR_HEIGHT;
topBar.hiding = "none";

// Workspace name at the left. The pager shows the names of the virtual desktops.
var workspace = topBar.addWidget("org.kde.plasma.pager");
setOption(workspace, ["General"], "showDesktopNames", true);

// A spacer pushes the rest to the right edge.
topBar.addSpacer("center");

// A small, quiet system monitor: CPU and RAM in the corner.
var monitor = topBar.addWidget("org.kde.plasma.systemmonitor");
setOption(monitor, ["General"], "title", "");
setOption(monitor, ["Appearance"], "fontSize", 9);

// Clock and date, for example "Mon 8 Dec 2026".
var clock = topBar.addWidget("org.kde.plasma.digitalclock");
setOption(clock, ["Appearance"], "showDate", true);
setOption(clock, ["Appearance"], "dateFormat", "custom");
setOption(clock, ["Appearance"], "customDateFormat", "ddd d MMM yyyy");

// Network, volume, battery, brightness and clipboard history live in the tray.
topBar.addWidget("org.kde.plasma.systemtray");

// ---------------------------------------------------------------------------
// 2. Left dock
// ---------------------------------------------------------------------------
var dock = new Panel("org.kde.panel");
dock.location = "left";
dock.height = DOCK_WIDTH;
dock.lengthMode = "custom";
dock.length = DOCK_LENGTH;
dock.alignment = "center";
dock.hiding = "none";

var tasks = dock.addWidget("org.kde.plasma.icontasks");
setOption(tasks, ["General"], "launchers", dockFavorites);
setOption(tasks, ["General"], "showOnlyMinimized", false);

// A thin line between the apps and the launcher.
dock.addWidget("org.kde.plasma.marginalsseparator");

// The CrystalOS launcher, then the bin at the bottom.
dock.addWidget("org.kde.crystalos.launcher");
dock.addSpacer("left");
dock.addWidget("org.kde.plasma.trash");

// ---------------------------------------------------------------------------
// 3. Wallpaper for every screen
// ---------------------------------------------------------------------------
var screens = desktops();
for (var i = 0; i < screens.length; i++) {
    var screen = screens[i];
    try {
        screen.wallpaperPlugin = "org.kde.image";
        screen.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
        screen.writeConfig("Image", "CrystalOS");
        screen.writeConfig("FillMode", 2);
    } catch (error) {
        print("CrystalOS: skipped wallpaper (" + error + ")");
    }
}
