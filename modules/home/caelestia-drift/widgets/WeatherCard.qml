import QtQuick
import "../components"

GlassCard {
    id: card
    property var shell
    width: 262
    height: 172

    readonly property var w: shell ? shell.weatherData : ({
        city: "Тверь", temp: 1, desc: "Пасмурно", icon: "cloudy",
        humidity: 90, wind: 8,
        days: [
            { label: "Сегодня", icon: "cloudy", hi: 1, lo: -2 },
            { label: "Пн", icon: "cloudy", hi: 0, lo: -3 },
            { label: "Вт", icon: "snowing", hi: -1, lo: -4 },
            { label: "Ср", icon: "snowing", hi: -2, lo: -5 },
            { label: "Чт", icon: "cloudy", hi: -1, lo: -4 }
        ]
    })

    CardTitle {
        x: 16; y: 14
        shell: card.shell
        icon: "location_on"
        title: card.w.city || "Погода"
    }

    Row {
        x: 16; y: 42
        spacing: 8
        MIcon {
            name: card.w.icon || "partly_cloudy_day"
            family: card.shell ? card.shell.iconFont : "Material Symbols Rounded"
            font.pixelSize: 38
            color: "#f6f1ff"
            anchors.verticalCenter: parent.verticalCenter
        }
        Text {
            text: Math.round(card.w.temp) + "°C"
            color: "#f7f2ff"
            font.family: card.shell ? card.shell.fontMain : "Google Sans Flex"
            font.pixelSize: 27
            font.weight: Font.DemiBold
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    Column {
        anchors.right: parent.right
        anchors.rightMargin: 16
        y: 46
        spacing: 4
        Row {
            spacing: 4
            MIcon { name: "water_drop"; family: card.shell ? card.shell.iconFont : "Material Symbols Rounded"; font.pixelSize: 12; color: Qt.rgba(0.95, 0.92, 1.0, 0.7); anchors.verticalCenter: parent.verticalCenter }
            Text { text: card.w.humidity + "%"; color: Qt.rgba(0.93, 0.9, 1.0, 0.82); font.family: card.shell ? card.shell.fontMain : "Google Sans Flex"; font.pixelSize: 10; font.weight: Font.Medium; anchors.verticalCenter: parent.verticalCenter }
        }
        Row {
            spacing: 4
            MIcon { name: "air"; family: card.shell ? card.shell.iconFont : "Material Symbols Rounded"; font.pixelSize: 12; color: Qt.rgba(0.95, 0.92, 1.0, 0.7); anchors.verticalCenter: parent.verticalCenter }
            Text { text: card.w.wind + " км/ч"; color: Qt.rgba(0.93, 0.9, 1.0, 0.82); font.family: card.shell ? card.shell.fontMain : "Google Sans Flex"; font.pixelSize: 10; font.weight: Font.Medium; anchors.verticalCenter: parent.verticalCenter }
        }
    }

    Text {
        x: 16; y: 86
        text: card.w.desc || ""
        color: Qt.rgba(0.93, 0.9, 1.0, 0.8)
        font.family: card.shell ? card.shell.fontMain : "Google Sans Flex"
        font.pixelSize: 11
        font.weight: Font.Medium
    }

    // 5-day forecast strip
    Rectangle {
        x: 12; y: 108
        width: parent.width - 24
        height: 54
        radius: 12
        color: Qt.rgba(0, 0, 0, 0.24)
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.08)

        Row {
            anchors.fill: parent
            anchors.leftMargin: 4
            anchors.rightMargin: 4
            Repeater {
                model: card.w.days || []
                Item {
                    required property var modelData
                    width: (card.width - 24 - 8) / 5
                    height: parent.height
                    Text {
                        x: 0; y: 6; width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: modelData.label
                        color: Qt.rgba(0.93, 0.9, 1.0, 0.75)
                        font.family: card.shell ? card.shell.fontMain : "Google Sans Flex"
                        font.pixelSize: 10
                        font.weight: Font.Medium
                    }
                    MIcon {
                        x: 0; y: 19; width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        name: modelData.icon
                        family: card.shell ? card.shell.iconFont : "Material Symbols Rounded"
                        font.pixelSize: 14
                        color: "#e9e1ff"
                    }
                    Text {
                        x: 0; y: 36; width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: Math.round(modelData.hi) + "°  " + Math.round(modelData.lo) + "°"
                        color: "#f1ebff"
                        font.family: card.shell ? card.shell.fontMain : "Google Sans Flex"
                        font.pixelSize: 10
                        font.weight: Font.DemiBold
                    }
                }
            }
        }
    }
}
