# CrystalOS

A dark teal look for KDE Plasma 6, made for schoolwork.

The screen is a dark aurora. Panels are glass with a bright top edge and a soft shadow. A thin bar sits at the top. A narrow dock sits on the left. The launcher is full screen. The tagline is "Focus. Research. Create. The OS for Learning."

Made for Kubuntu 26.04 with KDE Plasma 6.6 on Wayland. It also works on a newer MacBook that runs Plasma 6.

## Install

You need internet and `git`.

```bash
git clone https://github.com/Quantico-code/crystalos-theme.git && bash crystalos-theme/install.sh
```

No git? Open the repo page, download `crystalos-theme.zip`, unzip it, then run:

```bash
bash crystalos-theme/install.sh
```

The script copies the files, applies the colours, style and global theme, turns on the glass blur, and sets the five keys.
Then log out and back in. The splash, the panels, the launcher and the shortcuts all load at login.

You can run it again. It does not make doubles.

## Undo

```bash
bash crystalos-theme/install.sh --undo
```

This removes the CrystalOS files and puts Breeze back. Then log out and back in.

## The launcher

Click the search icon at the bottom of the dock. The launcher opens over a blurred copy of the wallpaper.

- One search pill sits at the top. Type there.
- Results are in five groups: apps, recent files, settings, web and maths.
- Type a sum, for example `12*8+4`, and the answer shows in the maths group. Press Enter to copy it.
- Type a web address to open it. Type words to search the web.
- The app grid below shows large glass tiles with the icons Plasma already has.
- The bottom row holds pinned apps, and the lock and power buttons.

Keys:

| Key | What it does |
| --- | --- |
| Up and Down | Move inside the current group |
| Tab and Shift + Tab | Move between groups |
| Enter | Open the selected thing |
| Escape | Close the launcher |

The launcher reads your apps from the system once, then keeps them in memory. The second open is instant.

## Motion and the three backgrounds

There are three backgrounds:

- **CrystalOS Aurora** is still. It is the default, because a virtual machine cannot afford constant motion.
- **CrystalOS Aurora Calm** is still, softer and dimmer.
- **CrystalOS Aurora Motion** drifts and breathes over 40 seconds. It moves one image a few pixels. It uses no shader and no particles.

Pick one in System Settings > Wallpaper.

Small motion is built in. Tiles scale by 1.03 on hover. The launcher fades in over 180 ms and closes in 120 ms. Nothing spins, nothing bounces, and every animation is under 200 ms.

## Blur and reduce motion

Blur is a plain switch. Turn it off with:

```bash
bash crystalos-theme/install.sh --no-blur
```

With blur off, panels stay translucent but the wallpaper behind them is not blurred. This is the fastest choice in a virtual machine.

Reduce motion is also a plain switch:

```bash
bash crystalos-theme/install.sh --reduce-motion
```

This sets Plasma animations to a plain fade. The launcher also has its own switch: right-click the launcher icon, choose Configure CrystalOS Launcher, and tick Reduce motion.

## The five student shortcuts

| Keys | What it does |
| --- | --- |
| Super + F | Find files on all drives, and open apps. Opens KRunner, the Plasma search box. |
| Super + N | Make a new note in your `Notes` folder, named with the date and time. |
| Super + Shift + S | Copy part of the screen. Paste it into a group chat with Control + V. |
| Control + Alt + R | Record an area of the screen. Click the Spectacle tray icon to stop. |
| Super + M | Multi-page view: every window and desktop in one place. |

Super is the key with the Windows logo on most keyboards. KDE also calls it Meta.

The shortcut script never replaces a key you set to something else. It prints `set:` for each change and `kept:` for each key it leaves alone.

## Linux power stays

Nothing was removed to make the desktop look simple.

- Right-click menus work on the desktop, the panels, the dock and every window.
- Window tiling works by keyboard and by dragging a window to an edge.
- The pager in the top bar switches workspaces.
- The tray holds network, sound, battery, brightness and clipboard history.
- A small system monitor sits in the top bar.
- KRunner is still on Alt + Space.

## What is in this folder

```
crystalos-theme/
├── color-schemes/CrystalOS.colors      colours for apps, buttons, selection and tooltips
├── desktoptheme/CrystalOS/             the Plasma style: glass panels, dialogs, tooltips
├── look-and-feel/CrystalOS/            the global theme: splash, defaults, layout
│   └── contents/layout.js              builds the top bar and the left dock
├── plasmoids/org.kde.crystalos.launcher/   the full screen launcher
├── wallpapers/CrystalOS/               the still aurora, the default
├── wallpapers/CrystalOSCalm/           the calm aurora
├── wallpapers/CrystalOSMotion/         the slow moving aurora
├── bin/                                helper scripts and the shortcut script
├── install.sh                          copies the files and applies the theme
├── preview.html                        open this on your phone to see the colours
└── README.md                           this page
```

`crystalos-theme.zip` is the whole folder in one file.

## What is slower in a virtual machine

- Blur costs the most. Turn it off with `--no-blur` if the desktop feels heavy.
- The moving background costs a little all the time. The still one is the default for that reason.
- The launcher is cheap. It shows a pre-blurred picture, not a live blur.
- The system monitor in the top bar updates a few times a second. Remove it if you need the last bit of speed.

## Icons

No icon was drawn, shipped or changed. The theme uses the Breeze icons that Plasma already has. Icons do not move, glow or scale. Only tiles, rows and panels move.

## What I checked, and what I could not check

I built this without a KDE desktop, so I could not look at it on a Plasma screen.

Checks that passed:

- Every `.json` file parses with Python's `json` module.
- Every `.svg` file is well-formed XML, and each panel SVG has the nine frame parts.
- `install.sh`, `bin/crystalos-set-shortcuts.sh` and the helper scripts pass `bash -n`.
- `contents/layout.js` and `contents/layouts/org.kde.plasma.desktop-layout.js` pass `node --check`.
- The layout script runs in a fake Plasma menu without errors: two panels, the top bar order, the dock order, the launcher in the dock, the wallpaper.
- The launcher's maths parser is tested with normal sums and with bad input.
- The four QML files parse with `qmllint` from Qt 6.9. The only warnings are the KDE modules that are not installed on this build machine.
- No file in the theme folder is empty.
- The wallpapers are 1440x900, 1920x1080 and 2560x1440 pixels.
- The colour scheme and the theme `colors` file parse as INI files.
- The zip passes `unzip -t`, and a fresh clone of the repo matches this folder.

I checked these facts in the KDE developer documentation and in KDE's own source, because a guessed name is a file Plasma never reads:

- The colour scheme format and the group names.
- The Plasma style layout, the SVG element names and the `hint-stretch-borders` hint.
- The look-and-feel package: `metadata.json`, `contents/defaults`, `contents/splash/Splash.qml`, and the layout at `contents/layouts/org.kde.plasma.desktop-layout.js`.
- The applet package: `PlasmoidItem` as the root, `KPackageStructure: Plasma/Applet`, `contents/config/main.xml`, and `contents/ui/configGeneral.qml`.
- `PlasmaCore.Dialog` for the full screen window, and `org.kde.plasma.plasma5support` `DataSource` with the `executable` engine for the helper commands.
- The wallpaper package: `metadata.json` plus `contents/images/<width>x<height>.<ext>`.

Not tested, because this build machine has no Plasma session:

- The look of the glass, the launcher, the splash and the wallpapers on a real screen.
- Whether the launcher opens full screen on your screen, and whether every key works.
- Whether the launcher's app list finds every app on your system.
- Whether the moving wallpaper plugin loads.
- The QML files parse, but no Plasma module was loaded here, so their types and properties are not checked.
- The five shortcuts are not fired. Plasma reads command shortcuts at login.

Window decorations use Breeze, not a custom decoration. A handmade decoration is easy to make badly, and Plasma 6 is strict about it.
