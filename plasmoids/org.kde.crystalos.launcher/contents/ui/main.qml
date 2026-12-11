// CrystalOS Launcher
// A full screen launcher: one search pill, five result groups, an app grid,
// a pinned row and a power cluster. Apps come from the system .desktop files.
// Icons are the Breeze icons Plasma already has. No icon is drawn or animated.

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import QtQuick.Window
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as Plasma5Support
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    // ---------------------------------------------------------------- look --
    readonly property color textColor: "#EAF6F2"
    readonly property color dimColor: "#93B3B0"
    readonly property color accentColor: "#2FD8C0"
    readonly property color accentSoft: "#A8F0DC"
    readonly property color glassColor: Qt.rgba(10 / 255, 34 / 255, 42 / 255, 0.62)
    readonly property color hairlineColor: Qt.rgba(168 / 255, 240 / 255, 220 / 255, 0.22)
    readonly property bool reduceMotion: plasmoid.configuration.reduceMotion

    // --------------------------------------------------------------- state --
    property var apps: []
    property bool appsLoaded: false
    property bool appsLoading: false
    property var recentFiles: []
    property bool recentLoaded: false
    property bool recentLoading: false
    property string query: ""
    property int activeGroup: 0
    property int activeIndex: 0
    property bool wantFocus: false

    readonly property var pinnedNames: [
        "Dolphin", "Files", "LibreOffice Writer", "GIMP", "Kdenlive",
        "Falkon", "KWrite", "Kate", "Zoom"
    ]

    readonly property var settingsItems: [
        { name: "Display and Monitor", icon: "preferences-desktop-display", cmd: "systemsettings kcm_kscreen" },
        { name: "Sound", icon: "audio-volume-high", cmd: "systemsettings kcm_pulseaudio" },
        { name: "Network", icon: "network-wireless", cmd: "systemsettings kcm_networkmanagement" },
        { name: "Keyboard", icon: "input-keyboard", cmd: "systemsettings kcm_keyboard" },
        { name: "Power", icon: "battery-good", cmd: "systemsettings kcm_powerdevilprofilesconfig" },
        { name: "Appearance", icon: "preferences-desktop-theme", cmd: "systemsettings kcm_lookandfeel" },
        { name: "Shortcuts", icon: "preferences-desktop-keyboard", cmd: "systemsettings kcm_keys" },
        { name: "Users", icon: "user-identity", cmd: "systemsettings kcm_users" }
    ]

    // ------------------------------------------------------------ the data --
    readonly property var appResults: filterApps(query)
    readonly property var recentResults: filterRecent(query)
    readonly property var settingResults: filterSettings(query)
    readonly property var webResult: makeWeb(query)
    readonly property var mathResult: makeMath(query)
    readonly property var pinnedApps: buildPinned()

    readonly property var groups: [
        { title: "Apps", items: appResults },
        { title: "Recent files", items: recentResults },
        { title: "Settings", items: settingResults },
        { title: "Web", items: webResult ? [webResult] : [] },
        { title: "Maths", items: mathResult ? [mathResult] : [] }
    ]

    // ------------------------------------------------------------- helpers --
    function filterApps(text) {
        var q = String(text).trim().toLowerCase();
        var out = [];
        for (var i = 0; i < apps.length; ++i) {
            let app = apps[i];
            if (q === "" || app.name.toLowerCase().indexOf(q) !== -1) {
                out.push({
                    label: app.name,
                    icon: app.icon,
                    run: function () { root.launchApp(app); }
                });
            }
            if (out.length >= 24) {
                break;
            }
        }
        return out;
    }

    function filterRecent(text) {
        var q = String(text).trim().toLowerCase();
        var out = [];
        for (var i = 0; i < recentFiles.length; ++i) {
            let file = recentFiles[i];
            if (q === "" || file.name.toLowerCase().indexOf(q) !== -1) {
                out.push({
                    label: file.name,
                    icon: "text-x-generic",
                    run: function () { root.openUrl(file.url); }
                });
            }
            if (out.length >= 8) {
                break;
            }
        }
        return out;
    }

    function filterSettings(text) {
        var q = String(text).trim().toLowerCase();
        var out = [];
        for (var i = 0; i < settingsItems.length; ++i) {
            let item = settingsItems[i];
            if (q === "" || item.name.toLowerCase().indexOf(q) !== -1) {
                out.push({
                    label: item.name,
                    icon: item.icon,
                    run: function () { root.runCommand(item.cmd); }
                });
            }
        }
        return out;
    }

    function makeWeb(text) {
        var t = String(text).trim();
        if (t.length < 2) {
            return null;
        }
        if (/^https?:\/\/\S+$/i.test(t)) {
            return { label: "Open " + t, icon: "internet-web-browser", run: function () { root.openUrl(t); } };
        }
        if (/^[a-z0-9-]+(\.[a-z0-9-]+)+(\/\S*)?$/i.test(t)) {
            return { label: "Open " + t, icon: "internet-web-browser", run: function () { root.openUrl("https://" + t); } };
        }
        return {
            label: "Search the web for \u201C" + t + "\u201D",
            icon: "system-search",
            run: function () { root.openUrl("https://duckduckgo.com/?q=" + encodeURIComponent(t)); }
        };
    }

    function makeMath(text) {
        var value = evalMath(text);
        if (value === null) {
            return null;
        }
        return {
            label: "= " + value,
            icon: "accessories-calculator",
            run: function () { root.copyText(value); }
        };
    }

    // Small maths parser. No eval, so a typed sum cannot run code.
    function evalMath(input) {
        var s = String(input).replace(/\s+/g, "").replace(/,/g, ".");
        if (!/^[0-9+\-*/().^%]+$/.test(s) || !/[0-9]/.test(s) || !/[+\-*/^%]/.test(s)) {
            return null;
        }
        var pos = 0;
        var failed = false;

        function peek() { return s.charAt(pos); }
        function eat(ch) {
            if (s.charAt(pos) === ch) { pos += 1; return true; }
            return false;
        }
        function parseNumber() {
            var start = pos;
            while (pos < s.length && /[0-9.]/.test(s.charAt(pos))) { pos += 1; }
            if (start === pos) { failed = true; return 0; }
            var n = Number(s.slice(start, pos));
            if (isNaN(n)) { failed = true; return 0; }
            return n;
        }
        function parsePrimary() {
            if (eat("(")) {
                var inner = parseExpr();
                if (!eat(")")) { failed = true; }
                return inner;
            }
            return parseNumber();
        }
        function parseUnary() {
            if (eat("-")) { return -parseUnary(); }
            if (eat("+")) { return parseUnary(); }
            return parsePrimary();
        }
        function parsePower() {
            var base = parseUnary();
            if (eat("^")) { return Math.pow(base, parsePower()); }
            return base;
        }
        function parseTerm() {
            var value = parsePower();
            while (!failed && (peek() === "*" || peek() === "/" || peek() === "%")) {
                var op = peek();
                pos += 1;
                var right = parsePower();
                if (op === "*") { value = value * right; }
                else if (op === "/") { value = value / right; }
                else { value = value % right; }
            }
            return value;
        }
        function parseExpr() {
            var value = parseTerm();
            while (!failed && (peek() === "+" || peek() === "-")) {
                var op = peek();
                pos += 1;
                var right = parseTerm();
                value = (op === "+") ? value + right : value - right;
            }
            return value;
        }

        var result = parseExpr();
        if (failed || pos !== s.length || !isFinite(result)) {
            return null;
        }
        var rounded = Math.round(result * 1e6) / 1e6;
        return String(rounded);
    }

    // ------------------------------------------------------------ commands --
    Plasma5Support.DataSource {
        id: execSource
        engine: "executable"
        connectedSources: []
        property var callbacks: ({})
        onNewData: function (sourceName, data) {
            var out = data["stdout"] || "";
            var callback = callbacks[sourceName];
            disconnectSource(sourceName);
            if (callback) {
                delete callbacks[sourceName];
                callback(out);
            }
        }
        function run(command, callback) {
            if (!command) {
                return;
            }
            if (callback) {
                callbacks[command] = callback;
            }
            connectSource(command);
        }
    }

    function runCommand(command) {
        execSource.run("sh -c '" + String(command).replace(/'/g, "'\\''") + "'");
    }

    function openUrl(url) {
        runCommand("xdg-open '" + String(url).replace(/'/g, "'\\''") + "' >/dev/null 2>&1 &");
        close();
    }

    function launchApp(app) {
        var exec = String(app.exec).replace(/%[fFuUdDnNickvm]/g, "").trim();
        if (exec === "") {
            return;
        }
        runCommand("setsid " + exec + " >/dev/null 2>&1 &");
        close();
    }

    function copyText(text) {
        runCommand("qdbus6 org.kde.klipper /klipper setClipboardContents '" + String(text).replace(/'/g, "'\\''") + "'");
    }

    function powerOff() {
        runCommand("systemctl poweroff");
        close();
    }

    function lockScreen() {
        runCommand("loginctl lock-session");
        close();
    }

    function loadApps() {
        if (appsLoaded || appsLoading) {
            return;
        }
        appsLoading = true;
        execSource.run("sh -c '\"$HOME/.local/bin/crystalos-apps\"'", function (out) {
            var list = [];
            var lines = out.split("\n");
            for (var i = 0; i < lines.length; ++i) {
                var parts = lines[i].split("\t");
                if (parts.length >= 3 && parts[0] !== "") {
                    list.push({ name: parts[0], icon: parts[1], exec: parts[2] });
                }
            }
            list.sort(function (a, b) { return a.name.localeCompare(b.name); });
            apps = list;
            appsLoaded = true;
            appsLoading = false;
        });
    }

    function loadRecent() {
        if (recentLoaded || recentLoading) {
            return;
        }
        recentLoading = true;
        execSource.run("sh -c '\"$HOME/.local/bin/crystalos-recent\"'", function (out) {
            var list = [];
            var lines = out.split("\n");
            for (var i = 0; i < lines.length; ++i) {
                var parts = lines[i].split("\t");
                if (parts.length >= 2 && parts[0] !== "") {
                    list.push({ name: parts[0], url: parts[1] });
                }
            }
            recentFiles = list;
            recentLoaded = true;
            recentLoading = false;
        });
    }

    // ------------------------------------------------------------- opening --
    function openLauncher() {
        query = "";
        activeGroup = 0;
        activeIndex = 0;
        loadApps();
        loadRecent();
        wantFocus = true;
        dialog.visible = true;
    }

    function close() {
        if (root.reduceMotion) {
            dialog.visible = false;
            return;
        }
        fadeOut.restart();
    }

    function toggle() {
        if (dialog.visible) {
            close();
        } else {
            openLauncher();
        }
    }

    function groupCount(group) {
        return groups[group] ? groups[group].items.length : 0;
    }

    function moveSelection(step) {
        var count = groupCount(activeGroup);
        if (count === 0) {
            return;
        }
        activeIndex = (activeIndex + step + count) % count;
    }

    function nextGroup(step) {
        var group = activeGroup;
        for (var i = 0; i < groups.length; ++i) {
            group = (group + step + groups.length) % groups.length;
            if (groupCount(group) > 0) {
                activeGroup = group;
                activeIndex = 0;
                return;
            }
        }
    }

    function activateSelection() {
        var group = groups[activeGroup];
        if (!group || group.items.length === 0) {
            return;
        }
        var item = group.items[Math.min(activeIndex, group.items.length - 1)];
        if (item && item.run) {
            item.run();
        }
    }

    function handleKey(event) {
        if (event.key === Qt.Key_Escape) {
            close();
            event.accepted = true;
        } else if (event.key === Qt.Key_Down) {
            moveSelection(1);
            event.accepted = true;
        } else if (event.key === Qt.Key_Up) {
            moveSelection(-1);
            event.accepted = true;
        } else if (event.key === Qt.Key_Tab) {
            nextGroup((event.modifiers & Qt.ShiftModifier) ? -1 : 1);
            event.accepted = true;
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            activateSelection();
            event.accepted = true;
        }
    }

    // ---------------------------------------------------------- the window --
    PlasmaCore.Dialog {
        id: dialog
        type: PlasmaCore.Dialog.Window
        flags: Qt.Window | Qt.FramelessWindowHint
        visible: false
        x: 0
        y: 0

        mainItem: Item {
            id: surface
            width: Screen.width > 0 ? Screen.width : 1280
            height: Screen.height > 0 ? Screen.height : 800
            opacity: 0

            transform: Translate { id: lift; y: 0 }

            // Start the fade and the 6 px lift, and put the cursor in the pill.
            function enter() {
                surface.opacity = 0;
                lift.y = 6;
                fadeIn.restart();
                liftIn.restart();
                if (root.wantFocus) {
                    searchField.text = "";
                    searchField.forceActiveFocus();
                    root.wantFocus = false;
                }
            }

            Component.onCompleted: {
                if (dialog.visible) {
                    enter();
                }
            }

            Connections {
                target: dialog
                function onVisibleChanged() {
                    if (dialog.visible) {
                        enter();
                    }
                }
            }

            Image {
                anchors.fill: parent
                source: "images/backdrop.jpg"
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }

            Rectangle {
                anchors.fill: parent
                color: Qt.rgba(6 / 255, 22 / 255, 28 / 255, 0.55)
            }

            MouseArea {
                anchors.fill: parent
                onClicked: root.close()
            }

            Column {
                id: content
                width: Math.min(surface.width - 120, 1180)
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                anchors.topMargin: Math.round(surface.height * 0.08)
                spacing: 26

                // Search pill.
                Item {
                    width: parent.width
                    height: 58

                    Rectangle {
                        id: pill
                        width: Math.min(parent.width, 720)
                        height: 58
                        anchors.horizontalCenter: parent.horizontalCenter
                        radius: 29
                        color: Qt.rgba(10 / 255, 34 / 255, 42 / 255, 0.72)
                        border.width: 1
                        border.color: searchField.activeFocus
                            ? Qt.rgba(63 / 255, 227 / 255, 196 / 255, 0.55)
                            : root.hairlineColor
                        Behavior on border.color {
                            enabled: !root.reduceMotion
                            ColorAnimation { duration: 140 }
                        }

                        Kirigami.Icon {
                            anchors.left: parent.left
                            anchors.leftMargin: 20
                            anchors.verticalCenter: parent.verticalCenter
                            width: 20
                            height: 20
                            source: "system-search"
                        }

                        QQC2.TextField {
                            id: searchField
                            anchors.fill: parent
                            anchors.leftMargin: 54
                            anchors.rightMargin: 20
                            background: null
                            color: root.textColor
                            placeholderText: "Search apps, files, settings, or type a sum"
                            placeholderTextColor: root.dimColor
                            font.pixelSize: 18
                            font.weight: Font.Light
                            selectByMouse: true
                            onTextChanged: {
                                root.query = text;
                                root.activeIndex = 0;
                            }
                            Keys.onPressed: (event) => root.handleKey(event)
                        }
                    }
                }

                // Result groups.
                Item {
                    width: parent.width
                    height: groupsRow.height

                    Row {
                        id: groupsRow
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 26

                        Repeater {
                            model: root.groups
                            delegate: Column {
                                id: groupColumn
                                required property int index
                                required property var modelData
                                width: 208
                                spacing: 8

                                QQC2.Label {
                                    text: modelData.title.toUpperCase()
                                    color: root.dimColor
                                    font.pixelSize: 10
                                    font.letterSpacing: 1.6
                                    font.weight: Font.DemiBold
                                }

                                Repeater {
                                    model: modelData.items.slice(0, 3)
                                    delegate: Rectangle {
                                        id: resultRow
                                        required property int index
                                        required property var modelData
                                        width: groupColumn.width
                                        height: 40
                                        radius: 12
                                        color: (groupColumn.index === root.activeGroup && index === root.activeIndex)
                                            ? Qt.rgba(47 / 255, 216 / 255, 192 / 255, 0.16)
                                            : "transparent"

                                        Kirigami.Icon {
                                            anchors.left: parent.left
                                            anchors.leftMargin: 8
                                            anchors.verticalCenter: parent.verticalCenter
                                            width: 18
                                            height: 18
                                            source: modelData.icon
                                        }

                                        Text {
                                            anchors.left: parent.left
                                            anchors.leftMargin: 34
                                            anchors.right: parent.right
                                            anchors.rightMargin: 8
                                            anchors.verticalCenter: parent.verticalCenter
                                            text: modelData.label
                                            color: root.textColor
                                            font.pixelSize: 13
                                            elide: Text.ElideRight
                                        }

                                        HoverHandler { id: rowHover }
                                        TapHandler {
                                            onTapped: {
                                                root.activeGroup = groupColumn.index;
                                                root.activeIndex = resultRow.index;
                                                if (resultRow.modelData.run) {
                                                    resultRow.modelData.run();
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // App grid.
                Item {
                    width: parent.width
                    height: appGrid.height

                    Grid {
                        id: appGrid
                        anchors.horizontalCenter: parent.horizontalCenter
                        columns: 6
                        spacing: 14

                        Repeater {
                            model: root.appResults.slice(0, 18)
                            delegate: Rectangle {
                                id: tile
                                required property var modelData
                                width: 104
                                height: 104
                                radius: 20
                                color: Qt.rgba(10 / 255, 34 / 255, 42 / 255, 0.55)
                                border.width: 1
                                border.color: root.hairlineColor
                                scale: tileHover.hovered ? 1.03 : 1.0

                                Behavior on scale {
                                    enabled: !root.reduceMotion
                                    NumberAnimation { duration: 120; easing.type: Easing.OutCubic }
                                }

                                Kirigami.Icon {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.top: parent.top
                                    anchors.topMargin: 20
                                    width: 44
                                    height: 44
                                    source: tile.modelData.icon
                                }

                                Text {
                                    anchors.bottom: parent.bottom
                                    anchors.bottomMargin: 10
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    width: parent.width - 12
                                    text: tile.modelData.label
                                    color: root.textColor
                                    font.pixelSize: 11
                                    horizontalAlignment: Text.AlignHCenter
                                    elide: Text.ElideRight
                                }

                                HoverHandler { id: tileHover }
                                TapHandler {
                                    onTapped: {
                                        if (tile.modelData.run) {
                                            tile.modelData.run();
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // Pinned row and the power cluster.
                Item {
                    width: parent.width
                    height: 56

                    Row {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 10

                        Repeater {
                            model: root.pinnedApps
                            delegate: Rectangle {
                                id: pinnedTile
                                required property var modelData
                                width: 44
                                height: 44
                                radius: 12
                                color: Qt.rgba(10 / 255, 34 / 255, 42 / 255, 0.55)
                                border.width: 1
                                border.color: root.hairlineColor

                                Kirigami.Icon {
                                    anchors.centerIn: parent
                                    width: 24
                                    height: 24
                                    source: pinnedTile.modelData.icon
                                }

                                HoverHandler { id: pinnedHover }
                                TapHandler {
                                    onTapped: {
                                        if (pinnedTile.modelData.run) {
                                            pinnedTile.modelData.run();
                                        }
                                    }
                                }
                            }
                        }
                    }

                    Row {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 10

                        Repeater {
                            model: [
                                { icon: "system-lock-screen", tip: "Lock", run: function () { root.lockScreen(); } },
                                { icon: "system-shutdown", tip: "Power", run: function () { root.powerOff(); } }
                            ]
                            delegate: Rectangle {
                                id: powerButton
                                required property var modelData
                                width: 44
                                height: 44
                                radius: 22
                                color: Qt.rgba(10 / 255, 34 / 255, 42 / 255, 0.62)
                                border.width: 1
                                border.color: root.hairlineColor

                                Kirigami.Icon {
                                    anchors.centerIn: parent
                                    width: 20
                                    height: 20
                                    source: powerButton.modelData.icon
                                }

                                TapHandler {
                                    onTapped: {
                                        if (powerButton.modelData.run) {
                                            powerButton.modelData.run();
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            NumberAnimation {
                id: fadeIn
                target: surface
                property: "opacity"
                to: 1
                duration: root.reduceMotion ? 0 : 180
                easing.type: Easing.OutCubic
            }

            NumberAnimation {
                id: liftIn
                target: lift
                property: "y"
                to: 0
                duration: root.reduceMotion ? 0 : 180
                easing.type: Easing.OutCubic
            }

            NumberAnimation {
                id: fadeOut
                target: surface
                property: "opacity"
                to: 0
                duration: root.reduceMotion ? 0 : 120
                easing.type: Easing.InCubic
                onFinished: dialog.visible = false
            }
        }
    }

    function buildPinned() {
        var out = [];
        for (var i = 0; i < pinnedNames.length && out.length < 6; ++i) {
            for (var j = 0; j < apps.length; ++j) {
                if (apps[j].name.toLowerCase().indexOf(pinnedNames[i].toLowerCase()) !== -1) {
                    let app = apps[j];
                    out.push({
                        label: app.name,
                        icon: app.icon,
                        run: function () { root.launchApp(app); }
                    });
                    break;
                }
            }
        }
        return out;
    }

    // ------------------------------------------------------- representations --
    preferredRepresentation: compactRepresentation

    compactRepresentation: Item {
        Kirigami.Icon {
            anchors.centerIn: parent
            width: Math.min(parent.width, parent.height) * 0.72
            height: width
            source: "system-search"
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.toggle()
        }
    }

    fullRepresentation: Item {
        implicitWidth: 220
        implicitHeight: 60
        Kirigami.Icon {
            anchors.centerIn: parent
            width: 32
            height: 32
            source: "system-search"
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.toggle()
        }
    }
}
