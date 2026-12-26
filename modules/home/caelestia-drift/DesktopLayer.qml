import QtQuick
import Quickshell
import Quickshell.Wayland
import "widgets"

// Bottom layer: the wallpaper and the two columns of desktop widgets.
// Click-through (mask is empty), so the infinite canvas stays fully usable.
Variants {
    id: desktopLayer
    property var shell
    model: Quickshell.screens

    PanelWindow {
        id: win
        required property var modelData
        screen: modelData
        anchors { top: true; left: true; right: true; bottom: true }
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.namespace: "caelestia-desktop"
        WlrLayershell.layer: WlrLayer.Background
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        mask: Region {}

        Image {
            anchors.fill: parent
            source: desktopLayer.shell ? desktopLayer.shell.wallpaperUrl : ""
            fillMode: Image.PreserveAspectCrop
            asynchronous: false
            cache: true
        }

        // subtle vignette so the glass cards read better
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: Qt.rgba(0.05, 0.03, 0.12, 0.0) }
                GradientStop { position: 0.62; color: Qt.rgba(0.05, 0.03, 0.12, 0.0) }
                GradientStop { position: 1.0; color: Qt.rgba(0.05, 0.03, 0.12, 0.16) }
            }
        }

        Item {
            id: widgets
            anchors.fill: parent
            readonly property real colW: 262
            readonly property real gap: 10
            readonly property real rightMargin: 16
            readonly property real leftX: width - rightMargin - colW * 2 - gap
            readonly property real rightX: width - rightMargin - colW

            CalendarCard  { shell: desktopLayer.shell; x: widgets.leftX;  y: 24;  width: widgets.colW }

            BatteryCard   { shell: desktopLayer.shell; x: widgets.rightX; y: 24;  width: widgets.colW }
            WeatherCard   { shell: desktopLayer.shell; x: widgets.rightX; y: 154; width: widgets.colW }
            NewYearCard   { shell: desktopLayer.shell; x: widgets.rightX; y: 334; width: widgets.colW }
        }

        // Snow lives in the desktop (background) layer, above the wallpaper and widget
        // cards but under every window: piles on cards never draw over windows.
        Snow {
            id: snowLayer
            anchors.fill: parent
            z: 10
            running: true
            settle: true
            ground: true
            amount: 120
            speed: 1.0
            wind: 0.10
            ledgeRadius: 18
            ledgeSource: desktopLayer.shell ? desktopLayer.shell.ledgesFor(snowLayer.width) : []
            pointerActive: desktopLayer.shell ? desktopLayer.shell.pointerT > 0 : false
            pointer: Qt.point(desktopLayer.shell ? desktopLayer.shell.pointerX : -1000,
                              desktopLayer.shell ? desktopLayer.shell.pointerY : -1000)
        }
    }
}
