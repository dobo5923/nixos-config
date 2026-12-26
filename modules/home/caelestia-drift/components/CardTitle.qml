import QtQuick

Row {
    id: row
    property var shell
    property string icon: ""
    property string title: ""
    property color fg: "#f1ebff"
    property real size: 11
    spacing: 6

    MIcon {
        name: row.icon
        family: row.shell ? row.shell.iconFont : "Material Symbols Rounded"
        font.pixelSize: 13
        color: Qt.rgba(0.95, 0.92, 1.0, 0.82)
        anchors.verticalCenter: parent.verticalCenter
    }
    Text {
        text: row.title.toUpperCase()
        color: row.fg
        font.family: row.shell ? row.shell.fontMain : "Google Sans Flex"
        font.pixelSize: row.size
        font.weight: Font.DemiBold
        font.letterSpacing: 0.7
        anchors.verticalCenter: parent.verticalCenter
    }
}
