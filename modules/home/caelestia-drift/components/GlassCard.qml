import QtQuick

// Frosted dark-lavender card used by all desktop widgets (Caelestia style).
Rectangle {
    id: card

    property color tintTop: "#6b579a"
    property color tintBottom: "#473669"
    property real alpha: 0.60
    property real cardRadius: 18
    property real borderAlpha: 0.22

    radius: cardRadius
    color: "transparent"
    border.width: 1
    border.color: Qt.rgba(1, 1, 1, borderAlpha)

    gradient: Gradient {
        GradientStop { position: 0.0; color: Qt.rgba(tintTop.r, tintTop.g, tintTop.b, alpha) }
        GradientStop { position: 1.0; color: Qt.rgba(tintBottom.r, tintBottom.g, tintBottom.b, alpha + 0.06) }
    }

    // soft top highlight
    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 1
        height: cardRadius
        radius: cardRadius
        color: "transparent"
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.10)
        z: 0
    }
}
