# CrystalOS

A dark teal look for KDE Plasma 6, made for schoolwork.

The screen is a dark aurora. A thin bar sits at the top. A narrow dock sits on the left. Windows are rounded glass. The tagline is "Focus. Research. Create. The OS for Learning."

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

The script copies the files, applies the colours, style and global theme, and sets the five keys.
Then log out and back in. The splash, the top bar, the dock and the shortcuts all load at login.

You can run it again. It does not make doubles.

## Undo

```bash
bash crystalos-theme/install.sh --undo
```

This removes the CrystalOS files and puts Breeze back. Then log out and back in.
Your old panels are still in System Settings > Appearance > Global Theme if you want them again.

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

## What is in this folder

```
crystalos-theme/
├── color-schemes/CrystalOS.colors      colours for apps, buttons, selection and tooltips
├── desktoptheme/CrystalOS/             the Plasma style: glass panels, dialogs, tooltips
├── look-and-feel/CrystalOS/            the global theme: splash, defaults, layout
│   └── contents/layout.js              builds the top bar and the left dock
├── wallpapers/CrystalOS/               the aurora at 1440x900, 1920x1080 and 2560x1440
├── bin/                                helper scripts and the shortcut script
├── install.sh                          copies the files and applies the theme
├── preview.html                        open this on your phone to see the colours
└── README.md                           this page
```

`crystalos-theme.zip` is the whole folder in one file.

## If something looks wrong

- The left dock is empty: some apps on it are not installed. Plasma hides missing icons. To add one, right-click the dock and choose Enter Edit Mode, then Add Widgets.
- The clock shows only the time: right-click the clock, choose Configure Digital Clock, and tick Show date.
- The shortcuts do nothing: log out and back in once. Plasma reads new command shortcuts at login.
- The wallpaper is missing: right-click the desktop, choose Configure Desktop and Wallpaper, and pick CrystalOS Aurora.
- The panels look flat: turn on the Desktop Effects for blur and background contrast in System Settings.

## What I checked, and what I could not check

I built this without a KDE desktop, so I could not look at it on a Plasma screen.

Checks that passed:

- Every `.json` file parses with Python's `json` module.
- Every `.svg` file is well-formed XML, and each panel SVG has the nine frame parts (`topleft`, `top`, `topright`, `left`, `center`, `right`, `bottomleft`, `bottom`, `bottomright`).
- `install.sh`, `bin/crystalos-set-shortcuts.sh` and the three helper scripts pass `bash -n`.
- `contents/layout.js` and `contents/layouts/org.kde.plasma.desktop-layout.js` pass `node --check`.
- The layout script runs in a fake Plasma menu without errors, with the Panel, desktop and widget functions stubbed out.
- No file in the theme folder is empty.
- The three wallpaper files are 1440x900, 1920x1080 and 2560x1440 pixels.
- The colour scheme and the desktop theme `colors` file parse as INI files.

I checked these facts in the KDE developer documentation and in KDE's own packages, because a guessed file name is a file Plasma never reads:

- The colour scheme format and the group names: Window, View, Button, Selection, Tooltip, Header, Complementary.
- Plasma style layout: `metadata.json` with a `KPlugin` block and `X-Plasma-API 5.0`, plus `widgets/` and `dialogs/`.
- The SVG element names for backgrounds: `center`, the eight frame parts, `shadow-*`, `hint-stretch-borders`.
- The look-and-feel package: `metadata.json` with `Id` `org.kde.crystalos.desktop`, `contents/defaults`, `contents/splash/Splash.qml`, and the layout at `contents/layouts/org.kde.plasma.desktop-layout.js`.
- The wallpaper package: `metadata.json` plus `contents/images/<width>x<height>.<ext>`.
- The KWin shortcut for the multi-page view is the action named `Overview` in the `[kwin]` group of `kglobalshortcutsrc`. Plasma 6 also uses `.desktop` files marked `X-KDE-GlobalAccel-CommandShortcut` for command shortcuts, and that is what the shortcut script writes.

Not tested, because this build machine has no Plasma session:

- The look of the panels, dock, dialogs, splash and wallpaper on a real screen.
- Whether the top bar height (30 px) and dock size look right on your screen.
- Whether the dock order and the pinned apps match your installed apps.
- Whether the five shortcuts fire after login, and whether Spectacle is new enough to record an area.
- The QML file `contents/splash/Splash.qml` is not syntax-checked; no QML tool was available here.

Window decorations use Breeze, not a custom decoration. A handmade decoration is easy to make badly, and Plasma 6 is strict about it. Breeze with round buttons set on the left is safe, and the colours still match.
