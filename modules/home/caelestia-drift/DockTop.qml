import QtQuick
import Quickshell
import Quickshell.Wayland
import "components"

// Top-left corner pillar: pinned apps as light symbolic glyphs in a translucent
// glassy strip, with two running dots underneath.
Variants {
    id: dockTopLayer
    property var shell
    model: Quickshell.screens

    PanelWindow {
        id: win
        required property var modelData
        screen: modelData
        anchors { top: true; left: true }
        implicitWidth: 64
        implicitHeight: 236
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.namespace: "caelestia-dock"
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        visible: dockTopLayer.shell ? !dockTopLayer.shell.fullscreenActive : true

        readonly property var apps: [
            { id: "firefox",  label: "Firefox",  glyph: "public",         match: ["firefox"],            cmd: "exec firefox" },
            { id: "dolphin",  label: "Dolphin",  glyph: "folder",         match: ["dolphin"],            cmd: "exec dolphin" },
            { id: "kitty",    label: "Terminal", glyph: "terminal",       match: ["kitty", "foot"],      cmd: "exec kitty" },
            { id: "telegram", label: "Telegram", glyph: "send",           match: ["telegram"],           cmd: "exec Telegram" },
            { id: "vesktop",  label: "Vesktop",  glyph: "chat",           match: ["vesktop", "discord"], cmd: "exec vesktop" },
            { id: "steam",    label: "Steam",    glyph: "sports_esports", match: ["steam"],              cmd: "exec steam" }
        ]

        readonly property int runningCount: {
            if (!dockTopLayer.shell) return 0;
            const ws = dockTopLayer.shell.drift.windows || [];
            return ws.filter(w => !w.is_widget).length;
        }
        function windowsFor(app) {
            if (!dockTopLayer.shell) return [];
            const ws = dockTopLayer.shell.drift.windows || [];
            return ws.filter(w => !w.is_widget && w.app_id && app.match.some(m => w.app_id.toLowerCase().indexOf(m) !== -1));
        }
        function isFocused(app) {
            if (!dockTopLayer.shell) return false;
            const f = dockTopLayer.shell.focusedWindow;
            return f !== null && f.app_id && app.match.some(m => f.app_id.toLowerCase().indexOf(m) !== -1);
        }
        function clickApp(app) {
            const wins = windowsFor(app);
            if (wins.length > 0) {
                const f = dockTopLayer.shell ? dockTopLayer.shell.focusedWindow : null;
                let target = wins[0];
                if (f && wins.length > 1) {
                    const idx = wins.findIndex(w => w.id === f.id);
                    target = wins[(idx + 1) % wins.length];
                }
                Quickshell.execDetached(["driftwm", "msg", "focus", "--id", String(target.id)]);
            } else {
                Quickshell.execDetached(["sh", "-c", app.cmd]);
            }
        }
        function launch(app) {
            Quickshell.execDetached(["sh", "-c", app.cmd]);
        }

        // Translucent dark pillar flush to the top-left screen edge, rounded at bottom-right
        Rectangle {
            x: -28
            y: -28
            width: parent.width + 28
            height: parent.height + 28
            radius: 29
            color: Qt.rgba(0.075, 0.058, 0.105, 0.62)
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.11)
        }

        // Glass strip with pinned apps
        Rectangle {
            x: 9; y: 10
            width: 46; height: 196
            radius: 18
            color: Qt.rgba(1, 1, 1, 0.075)
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.07)
        }

        Repeater {
            model: win.apps
            Item {
                id: appBtn
                required property var modelData
                required property int index
                readonly property var wins: win.windowsFor(modelData)
                readonly property bool active: win.isFocused(modelData)
                x: 12
                y: 15 + index * 31.5
                width: 40; height: 30

                Rectangle {
                    anchors.fill: parent
                    radius: 12
                    color: appBtn.active ? "transparent"
                         : (appMa.containsMouse ? Qt.rgba(1, 1, 1, 0.12) : "transparent")
                }
                // selected / focused app: lavender circle with dark glyph
                Rectangle {
                    visible: appBtn.active
                    anchors.centerIn: parent
                    width: 30; height: 30
                    radius: 15
                    color: "#d9c8ff"
                }
                MIcon {
                    anchors.centerIn: parent
                    name: appBtn.modelData.glyph
                    family: dockTopLayer.shell ? dockTopLayer.shell.iconFont : "Material Symbols Rounded"
                    font.pixelSize: 22
                    color: appBtn.active ? "#2a2145"
                         : Qt.rgba(0.96, 0.94, 1.0, appBtn.wins.length > 0 ? 1.0 : 0.86)
                }
                MouseArea {
                    id: appMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: (mouse) => {
                        if (mouse.button === Qt.RightButton) win.launch(appBtn.modelData);
                        else win.clickApp(appBtn.modelData);
                    }
                }
            }
        }

        // Two little running dots under the strip
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 213
            width: 5; height: 5; radius: 2.5
            color: "#f4eeff"
            opacity: win.runningCount > 0 ? 0.92 : 0.42
        }
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 224
            width: 5; height: 5; radius: 2.5
            color: "#f4eeff"
            opacity: win.runningCount > 1 ? 0.92 : 0.42
        }
    }
}
