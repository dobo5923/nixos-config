import QtQuick
import "../components"
import Quickshell.Services.UPower

GlassCard {
    id: card
    property var shell
    width: 262
    height: 122

    readonly property var dev: UPower.displayDevice
    readonly property bool present: dev !== null && dev.isPresent
    readonly property real pct: present ? Math.round(dev.percentage <= 1.0 ? dev.percentage * 100 : dev.percentage) : 51
    readonly property bool charging: present && (dev.state === UPowerDeviceState.Charging || dev.state === UPowerDeviceState.FullyCharged)
    readonly property real watts: present ? Math.abs(dev.changeRate || 0) : 0.8
    readonly property real timeLeft: present ? (charging ? (dev.timeToFull || 0) : (dev.timeToEmpty || 0)) : (41 * 3600 + 20 * 60)

    function fmtTime(sec) {
        if (!sec || sec <= 0) return "";
        const h = Math.floor(sec / 3600), m = Math.round((sec % 3600) / 60);
        if (h <= 0) return `${m} мин`;
        return `${h} ч ${m} мин`;
    }
    readonly property string stateLabel: !present ? "Батарея" : charging ? "Заряжается" : "Разряжается"
    readonly property string timeLabel: {
        const t = fmtTime(timeLeft);
        if (!t) return "";
        return charging ? `До полной: ${t}` : `Осталось ${t}`;
    }

    CardTitle {
        x: 16; y: 14
        shell: card.shell
        icon: "battery_android_full"
        title: "Батарея"
    }

    Text {
        x: 16; y: 36
        text: card.pct + "%"
        color: "#f7f2ff"
        font.family: card.shell ? card.shell.fontMain : "Google Sans Flex"
        font.pixelSize: 27
        font.weight: Font.DemiBold
    }
    Text {
        x: 16 + 76; y: 50
        text: card.stateLabel
        color: Qt.rgba(0.93, 0.9, 1.0, 0.78)
        font.family: card.shell ? card.shell.fontMain : "Google Sans Flex"
        font.pixelSize: 11
        font.weight: Font.Medium
    }

    // Progress bar
    Rectangle {
        x: 16; y: 76
        width: parent.width - 32
        height: 6
        radius: 3
        color: Qt.rgba(0, 0, 0, 0.30)
        Rectangle {
            width: Math.max(4, parent.width * Math.min(1, card.pct / 100))
            height: parent.height
            radius: 3
            color: "#f4eeff"
        }
    }

    Row {
        x: 16; y: 92
        spacing: 5
        MIcon {
            name: "bolt"
            family: card.shell ? card.shell.iconFont : "Material Symbols Rounded"
            font.pixelSize: 14
            color: Qt.rgba(0.95, 0.92, 1.0, 0.8)
            anchors.verticalCenter: parent.verticalCenter
        }
        Text {
            text: (card.charging ? "+" : "-") + card.watts.toFixed(1) + " Вт"
            color: Qt.rgba(0.93, 0.9, 1.0, 0.82)
            font.family: card.shell ? card.shell.fontMain : "Google Sans Flex"
            font.pixelSize: 11
            font.weight: Font.Medium
            anchors.verticalCenter: parent.verticalCenter
        }
    }
    Text {
        anchors.right: parent.right
        anchors.rightMargin: 16
        y: 92
        text: card.timeLabel
        color: Qt.rgba(0.88, 0.83, 1.0, 0.58)
        font.family: card.shell ? card.shell.fontMain : "Google Sans Flex"
        font.pixelSize: 10
        font.weight: Font.Medium
    }
}
