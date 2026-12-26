import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import "components"

// Bottom-left pillar: real StatusNotifier (SNI) tray items with their context
// menus, live system status (volume, network, bluetooth, keyboard layout,
// battery, trackpad toggle) and power. Translucent glass, large icons.
Variants {
    id: dockBotLayer
    property var shell
    model: Quickshell.screens

    PanelWindow {
        id: win
        required property var modelData
        screen: modelData
        anchors { bottom: true; left: true }
        implicitWidth: 66
        implicitHeight: col.implicitHeight + 28
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.namespace: "caelestia-dock"
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        visible: dockBotLayer.shell ? !dockBotLayer.shell.fullscreenActive : true

        property bool expanded: true
        readonly property var shellRef: dockBotLayer.shell
        readonly property var trayModel: SystemTray.items
        readonly property int trayCount: SystemTray.items ? SystemTray.items.values.length : 0
        readonly property var batDev: UPower.displayDevice
        readonly property bool hasBat: batDev !== null && batDev.isPresent
        readonly property int batPct: hasBat ? Math.round(batDev.percentage <= 1.0 ? batDev.percentage * 100 : batDev.percentage) : 0
        readonly property bool charging: hasBat && (batDev.state === UPowerDeviceState.Charging || batDev.state === UPowerDeviceState.FullyCharged)
        readonly property string layoutShort: shellRef && shellRef.drift.layout_short ? shellRef.drift.layout_short.toUpperCase() : ""

        function trayClick(item, button) {
            const s = dockBotLayer.shell;
            if (!s) return;
            if (button === Qt.RightButton) {
                if (item.hasMenu) s.openTrayMenu(item);
                else item.secondaryActivate();
            } else if (button === Qt.MiddleButton) {
                item.secondaryActivate();
            } else {
                if (item.onlyMenu && item.hasMenu) s.openTrayMenu(item);
                else item.activate();
            }
        }

        // Translucent dark pill flush to the bottom-left edge, rounded at the top-right
        Rectangle {
            x: -28
            y: 0
            width: parent.width + 28
            height: parent.height + 28
            radius: 29
            color: Qt.rgba(0.075, 0.058, 0.105, 0.62)
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.11)
        }

        Column {
            id: col
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 12
            spacing: 2

            // Collapse / expand the tray contents
            Item {
                id: chevronBtn
                width: 44; height: 22
                Rectangle {
                    anchors.fill: parent
                    radius: 8
                    color: chevMa.containsMouse ? Qt.rgba(1, 1, 1, 0.10) : "transparent"
                }
                MIcon {
                    anchors.centerIn: parent
                    name: win.expanded ? "expand_more" : "expand_less"
                    family: dockBotLayer.shell ? dockBotLayer.shell.iconFont : "Material Symbols Rounded"
                    font.pixelSize: 19
                    color: Qt.rgba(0.95, 0.92, 1.0, 0.78)
                }
                MouseArea {
                    id: chevMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: win.expanded = !win.expanded
                }
            }

            // Real system tray items (StatusNotifierItem)
            Repeater {
                model: win.expanded ? win.trayModel : null
                delegate: Item {
                    id: sniBtn
                    required property var modelData
                    width: 44; height: 32

                    Rectangle {
                        anchors.fill: parent
                        radius: 11
                        color: sniMa.containsMouse ? Qt.rgba(1, 1, 1, 0.12) : "transparent"
                    }
                    Image {
                        anchors.centerIn: parent
                        width: 25; height: 25
                        source: sniBtn.modelData.icon || ""
                        sourceSize: Qt.size(50, 50)
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                        visible: status === Image.Ready
                    }
                    Text {
                        anchors.centerIn: parent
                        visible: !(parent.children[1] && parent.children[1].status === Image.Ready)
                        text: (sniBtn.modelData.title || sniBtn.modelData.id || "?").slice(0, 1).toUpperCase()
                        color: "#f2ecff"
                        font.family: dockBotLayer.shell ? dockBotLayer.shell.fontMain : "Google Sans Flex"
                        font.pixelSize: 15
                        font.weight: Font.DemiBold
                    }
                    MouseArea {
                        id: sniMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                        onClicked: (mouse) => win.trayClick(sniBtn.modelData, mouse.button)
                    }
                }
            }

            Rectangle {
                visible: win.expanded && win.trayCount > 0
                width: 26; height: 1
                color: Qt.rgba(1, 1, 1, 0.13)
                anchors.horizontalCenter: parent.horizontalCenter
            }

            // ---------------------------------------------------------- live status
            Column {
                visible: win.expanded
                spacing: 2

                // Volume: click = mute, wheel = +/-5%, right click = pavucontrol
                Item {
                    id: volBtn
                    width: 44; height: 32
                    Rectangle {
                        anchors.fill: parent
                        radius: 11
                        color: volMa.containsMouse ? Qt.rgba(1, 1, 1, 0.12) : "transparent"
                    }
                    MIcon {
                        anchors.centerIn: parent
                        name: (win.shellRef && (win.shellRef.muted || win.shellRef.volume < 0.005)) ? "volume_off"
                            : (win.shellRef && win.shellRef.volume < 0.5 ? "volume_down" : "volume_up")
                        family: dockBotLayer.shell ? dockBotLayer.shell.iconFont : "Material Symbols Rounded"
                        font.pixelSize: 22
                        color: (win.shellRef && (win.shellRef.muted || win.shellRef.volume < 0.005)) ? "#ff9aa2" : "#f2ecff"
                    }
                    MouseArea {
                        id: volMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: (mouse) => {
                            const s = dockBotLayer.shell;
                            if (!s) return;
                            if (mouse.button === Qt.RightButton)
                                Quickshell.execDetached(["sh", "-c", "exec pavucontrol"]);
                            else
                                s.volumeToggleMute();
                        }
                        onWheel: (wheel) => {
                            const s = dockBotLayer.shell;
                            if (s) s.volumeStep(wheel.angleDelta.y > 0 ? 1 : -1);
                        }
                    }
                }

                // Network: live wifi/ethernet state, click = nmtui, right click = toggle wifi radio
                Item {
                    id: netBtn
                    width: 44; height: 32
                    readonly property var net: win.shellRef ? win.shellRef.net : ({ connected: false, type: "none" })
                    Rectangle {
                        anchors.fill: parent
                        radius: 11
                        color: netMa.containsMouse ? Qt.rgba(1, 1, 1, 0.12) : "transparent"
                    }
                    MIcon {
                        anchors.centerIn: parent
                        name: netBtn.net.connected ? (netBtn.net.type === "ethernet" ? "lan" : "wifi")
                              : (netBtn.net.type === "wifi" ? "wifi_off" : "signal_wifi_off")
                        family: dockBotLayer.shell ? dockBotLayer.shell.iconFont : "Material Symbols Rounded"
                        font.pixelSize: 22
                        color: netBtn.net.connected ? "#f2ecff" : "#ff9aa2"
                    }
                    MouseArea {
                        id: netMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: (mouse) => {
                            const s = dockBotLayer.shell;
                            if (mouse.button === Qt.RightButton) {
                                Quickshell.execDetached(["sh", "-c", "nmcli radio wifi toggle"]);
                                netKick.restart();
                            } else {
                                Quickshell.execDetached(["sh", "-c", "exec foot -e nmtui"]);
                            }
                        }
                    }
                }

                // Bluetooth: live powered state, click = toggle, right click = blueman
                Item {
                    id: btBtn
                    width: 44; height: 32
                    readonly property bool on: win.shellRef ? win.shellRef.btPowered : false
                    Rectangle {
                        anchors.fill: parent
                        radius: 11
                        color: btMa.containsMouse ? Qt.rgba(1, 1, 1, 0.12) : "transparent"
                    }
                    MIcon {
                        anchors.centerIn: parent
                        name: btBtn.on ? "bluetooth" : "bluetooth_disabled"
                        family: dockBotLayer.shell ? dockBotLayer.shell.iconFont : "Material Symbols Rounded"
                        font.pixelSize: 22
                        color: btBtn.on ? "#f2ecff" : Qt.rgba(0.95, 0.92, 1.0, 0.42)
                    }
                    MouseArea {
                        id: btMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: (mouse) => {
                            const s = dockBotLayer.shell;
                            if (mouse.button === Qt.RightButton) {
                                Quickshell.execDetached(["sh", "-c", "exec blueman-manager"]);
                            } else if (s) {
                                s.btToggle();
                            }
                        }
                    }
                }

                // Trackpad toggle (driftwm action)
                Item {
                    id: padBtn
                    width: 44; height: 32
                    Rectangle {
                        anchors.fill: parent
                        radius: 11
                        color: padMa.containsMouse ? Qt.rgba(1, 1, 1, 0.12) : "transparent"
                    }
                    MIcon {
                        anchors.centerIn: parent
                        name: "mouse"
                        family: dockBotLayer.shell ? dockBotLayer.shell.iconFont : "Material Symbols Rounded"
                        font.pixelSize: 22
                        color: "#f2ecff"
                    }
                    MouseArea {
                        id: padMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Quickshell.execDetached(["driftwm", "msg", "action", "set-trackpad toggle"])
                    }
                }

                // Keyboard layout: live layout code, click = next layout
                Item {
                    id: kbdBtn
                    width: 44; height: 30
                    Rectangle {
                        anchors.fill: parent
                        radius: 10
                        color: kbdMa.containsMouse ? Qt.rgba(1, 1, 1, 0.12) : "transparent"
                    }
                    Text {
                        anchors.centerIn: parent
                        text: win.layoutShort || "—"
                        color: "#f2ecff"
                        font.family: dockBotLayer.shell ? dockBotLayer.shell.fontMain : "Google Sans Flex"
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                    }
                    MouseArea {
                        id: kbdMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Quickshell.execDetached(["driftwm", "msg", "action", "switch-layout next"])
                    }
                }

                // Battery: live percentage
                Item {
                    id: batBtn
                    visible: win.hasBat
                    width: 44; height: 30
                    Row {
                        anchors.centerIn: parent
                        spacing: 2
                        MIcon {
                            anchors.verticalCenter: parent.verticalCenter
                            name: win.charging ? "battery_charging_full" : (win.batPct <= 15 ? "battery_alert" : "battery_android_full")
                            family: dockBotLayer.shell ? dockBotLayer.shell.iconFont : "Material Symbols Rounded"
                            font.pixelSize: 15
                            color: win.charging ? "#86e8a8" : (win.batPct <= 15 ? "#ff9aa2" : "#f2ecff")
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: win.batPct + "%"
                            color: win.charging ? "#86e8a8" : (win.batPct <= 15 ? "#ff9aa2" : "#f2ecff")
                            font.family: dockBotLayer.shell ? dockBotLayer.shell.fontMain : "Google Sans Flex"
                            font.pixelSize: 10
                            font.weight: Font.DemiBold
                        }
                    }
                }
            }

            Rectangle {
                visible: win.expanded
                width: 26; height: 1
                color: Qt.rgba(1, 1, 1, 0.13)
                anchors.horizontalCenter: parent.horizontalCenter
            }

            // Power
            Item {
                width: 44; height: 32
                Rectangle {
                    anchors.fill: parent
                    radius: 11
                    color: powerMa.containsMouse ? Qt.rgba(1, 0.42, 0.47, 0.24) : "transparent"
                }
                MIcon {
                    anchors.centerIn: parent
                    name: "power_settings_new"
                    family: dockBotLayer.shell ? dockBotLayer.shell.iconFont : "Material Symbols Rounded"
                    font.pixelSize: 23
                    color: "#ff7f8b"
                }
                MouseArea {
                    id: powerMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Quickshell.execDetached(["sh", "-c", "caelestia-powermenu"])
                }
            }
        }
    }
}
