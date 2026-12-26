import QtQuick
import Quickshell
import Quickshell.Wayland

// Top layer, click-through: Christmas lights along the top edge.
Variants {
    id: festiveLayer
    property var shell
    model: Quickshell.screens

    PanelWindow {
        id: win
        required property var modelData
        screen: modelData
        anchors { top: true; left: true; right: true; bottom: true }
        color: "transparent"
        visible: festiveLayer.shell ? !festiveLayer.shell.fullscreenActive : true
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.namespace: "caelestia-festive"
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        mask: Region {}

        LightString {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            height: 28
            z: 3
            spacing: 20
            sag: 8
            bulbSize: 6.4
            animate: true
        }
    }
}
