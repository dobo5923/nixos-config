import QtQuick
import Quickshell
import Quickshell.Wayland

// Context menu for real system tray (SNI) items: opens next to the bottom-left
// pillar, supports submenus, checkboxes/radios, disabled entries and closes on
// outside click or Escape.
Variants {
    id: menuLayer
    property var shell
    model: Quickshell.screens

    PanelWindow {
        id: win
        required property var modelData
        screen: modelData
        anchors { top: true; bottom: true; left: true; right: true }
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.namespace: "caelestia-tray-menu"
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        visible: menuLayer.shell ? menuLayer.shell.trayMenuOpen : false

        readonly property var openerMenu: {
            if (!menuLayer.shell) return null;
            const st = menuLayer.shell.trayMenuStack;
            return st.length > 0 ? st[st.length - 1] : menuLayer.shell.trayMenuHandle;
        }

        function clean(t) {
            return (t || "").replace(/__/g, "\u0001").replace(/_/g, "").replace(/\u0001/g, "_");
        }
        function hasLead(entry) {
            return entry.buttonType !== QsMenuButtonType.None || (entry.icon && entry.icon !== "");
        }

        QsMenuOpener { id: opener; menu: win.openerMenu }

        // Click outside closes the menu
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onClicked: (mouse) => {
                mouse.accepted = true;
                if (menuLayer.shell) menuLayer.shell.closeTrayMenu();
            }
            onWheel: (wheel) => wheel.accepted = true
        }

        // Focus sink for Escape
        Item {
            id: keyCatcher
            anchors.fill: parent
            focus: true
            Keys.onEscapePressed: {
                if (menuLayer.shell) menuLayer.shell.closeTrayMenu();
            }
            onVisibleChanged: if (win.visible) forceActiveFocus()
        }

        // The menu panel itself
        Rectangle {
            id: panel
            readonly property int padding: 8
            x: 78
            y: win.height - height - 16
            width: 300
            height: Math.min(col.implicitHeight + padding * 2, win.height - 40)
            radius: 16
            color: Qt.rgba(0.13, 0.095, 0.20, 0.97)
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.13)
            clip: true

            // swallow clicks inside the panel so the outside catcher does not close it
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.AllButtons
                hoverEnabled: true
                onClicked: (mouse) => mouse.accepted = true
            }

            Column {
                id: col
                x: panel.padding
                y: panel.padding
                width: panel.width - panel.padding * 2
                spacing: 0

                // submenu back row
                Item {
                    visible: menuLayer.shell && menuLayer.shell.trayMenuStack.length > 0
                    width: col.width
                    height: visible ? 30 : 0
                    Rectangle {
                        anchors.fill: parent
                        radius: 8
                        color: backMa.containsMouse ? Qt.rgba(1, 1, 1, 0.13) : "transparent"
                    }
                    Text {
                        x: 10
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 20
                        elide: Text.ElideRight
                        text: "\u2039  " + win.clean(menuLayer.shell && menuLayer.shell.trayMenuStack.length > 0
                                                      ? menuLayer.shell.trayMenuStack[menuLayer.shell.trayMenuStack.length - 1].text : "")
                        color: "#f4eeff"
                        font.family: menuLayer.shell ? menuLayer.shell.fontMain : "Google Sans Flex"
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                    }
                    MouseArea {
                        id: backMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            const s = menuLayer.shell;
                            if (s) s.trayMenuStack = s.trayMenuStack.slice(0, s.trayMenuStack.length - 1);
                        }
                    }
                }

                Repeater {
                    model: opener.children
                    delegate: Item {
                        id: entry
                        required property var modelData
                        readonly property bool isSep: modelData.isSeparator
                        readonly property bool live: !isSep && modelData.enabled
                        readonly property bool hot: live && entryMa.containsMouse
                        readonly property bool lead: !isSep && win.hasLead(modelData)
                        width: col.width
                        height: isSep ? 9 : 30

                        Rectangle {
                            visible: entry.isSep
                            anchors.verticalCenter: parent.verticalCenter
                            x: 6; width: parent.width - 12; height: 1
                            color: Qt.rgba(1, 1, 1, 0.12)
                        }
                        Rectangle {
                            visible: entry.hot
                            anchors.fill: parent
                            radius: 8
                            color: Qt.rgba(0.75, 0.63, 1.0, 0.22)
                        }
                        Text {
                            visible: !entry.isSep && entry.modelData.buttonType !== QsMenuButtonType.None
                                     && entry.modelData.checkState === Qt.Checked
                            x: 10
                            anchors.verticalCenter: parent.verticalCenter
                            text: entry.modelData.buttonType === QsMenuButtonType.RadioButton ? "\u25CF" : "\u2713"
                            color: entry.hot ? "#ffffff" : (entry.live ? "#f4eeff" : Qt.rgba(0.95, 0.92, 1.0, 0.4))
                            font.family: menuLayer.shell ? menuLayer.shell.fontMain : "Google Sans Flex"
                            font.pixelSize: entry.modelData.buttonType === QsMenuButtonType.RadioButton ? 8 : 13
                        }
                        Image {
                            visible: !entry.isSep && entry.modelData.buttonType === QsMenuButtonType.None
                                     && entry.modelData.icon && entry.modelData.icon !== ""
                            x: 10
                            anchors.verticalCenter: parent.verticalCenter
                            width: 17; height: 17
                            source: entry.modelData.icon || ""
                            sourceSize: Qt.size(34, 34)
                            fillMode: Image.PreserveAspectFit
                            opacity: entry.live ? 1 : 0.4
                        }
                        Text {
                            visible: !entry.isSep
                            x: entry.lead ? 34 : 12
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - x - 12 - (entry.modelData.hasChildren ? 16 : 0)
                            elide: Text.ElideRight
                            text: entry.isSep ? "" : win.clean(entry.modelData.text)
                            color: entry.hot ? "#ffffff" : (entry.live ? "#f2ecff" : Qt.rgba(0.95, 0.92, 1.0, 0.4))
                            font.family: menuLayer.shell ? menuLayer.shell.fontMain : "Google Sans Flex"
                            font.pixelSize: 13
                            font.weight: Font.Medium
                        }
                        Text {
                            visible: !entry.isSep && entry.modelData.hasChildren
                            anchors.right: parent.right
                            anchors.rightMargin: 10
                            anchors.verticalCenter: parent.verticalCenter
                            text: "\u203A"
                            color: entry.hot ? "#ffffff" : Qt.rgba(0.95, 0.92, 1.0, 0.55)
                            font.family: menuLayer.shell ? menuLayer.shell.fontMain : "Google Sans Flex"
                            font.pixelSize: 15
                        }
                        MouseArea {
                            id: entryMa
                            anchors.fill: parent
                            enabled: entry.live
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                const s = menuLayer.shell;
                                if (!s) return;
                                if (entry.modelData.hasChildren) {
                                    s.trayMenuStack = s.trayMenuStack.concat([entry.modelData]);
                                } else {
                                    entry.modelData.triggered();
                                    s.closeTrayMenu();
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
