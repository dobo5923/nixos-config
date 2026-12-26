import QtQuick
import "../components"

GlassCard {
    id: card
    property var shell
    width: 262
    height: 242

    readonly property color red: "#ef5350"
    readonly property color green: "#66bb6a"
    readonly property color gold: "#ffd54f"
    readonly property color blue: "#42a5f5"
    readonly property color orange: "#ffa726"
    readonly property var festive: ["#ef5350", "#66bb6a", "#ffd54f", "#42a5f5", "#ef5350", "#66bb6a", "#ffa726", "#42a5f5"]

    readonly property date today: shell ? shell.now : new Date()
    readonly property bool newYearDay: today.getMonth() === 0 && today.getDate() === 1
    readonly property real target: {
        const y = today.getFullYear();
        const thisYear = new Date(y, 0, 1, 0, 0, 0).getTime();
        return today.getTime() < thisYear ? thisYear : new Date(y + 1, 0, 1, 0, 0, 0).getTime();
    }
    readonly property real remaining: Math.max(0, target - today.getTime())
    readonly property int days: Math.floor(remaining / 86400000)
    readonly property int hours: Math.floor(remaining / 3600000) % 24
    readonly property int minutes: Math.floor(remaining / 60000) % 60
    readonly property int seconds: Math.floor(remaining / 1000) % 60
    function pad(n) { return n < 10 ? "0" + n : "" + n; }
    readonly property string bigText: newYearDay ? "🎉" : (days === 0 ? hours : days)
    readonly property string labelText: {
        if (newYearDay) return "С Новым годом!";
        if (days === 0) return hours === 1 ? "час остался" : (hours >= 2 && hours <= 4 ? "часа осталось" : "часов осталось");
        const d10 = days % 10, d100 = days % 100;
        if (d10 === 1 && d100 !== 11) return "день остался";
        if (d10 >= 2 && d10 <= 4 && (d100 < 12 || d100 > 14)) return "дня осталось";
        return "дней осталось";
    }

    CardTitle {
        x: 16; y: 14
        shell: card.shell
        icon: "celebration"
        title: "Новый год"
    }

    // string of little bulbs
    Row {
        x: 16; y: 38
        spacing: 10
        Repeater {
            model: 14
            Rectangle {
                required property int index
                width: 5; height: 5; radius: 2.5
                color: {
                    const cs = ["#ef5350", "#66bb6a", "#ffd54f", "#42a5f5", "#ffa726", "#ab47bc"];
                    return cs[index % cs.length];
                }
                opacity: 0.55 + 0.45 * ((index % 3) / 2.0)
            }
        }
    }
    Rectangle {
        x: 16; y: 40
        width: parent.width - 32
        height: 1
        color: Qt.rgba(1, 1, 1, 0.14)
        z: -1
    }

    Row {
        x: 16; y: 56
        spacing: 10
        Text {
            text: card.bigText
            color: card.gold
            font.family: card.shell ? card.shell.fontMain : "Google Sans Flex"
            font.pixelSize: 44
            font.weight: Font.DemiBold
            anchors.verticalCenter: parent.verticalCenter
        }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 1
            Text {
                text: card.labelText
                color: "#f7f2ff"
                font.family: card.shell ? card.shell.fontMain : "Google Sans Flex"
                font.pixelSize: 13
                font.weight: Font.DemiBold
            }
            Text {
                visible: !card.newYearDay
                text: `${card.pad(card.hours)}:${card.pad(card.minutes)}:${card.pad(card.seconds)}`
                color: card.green
                font.family: card.shell ? card.shell.fontMono : "JetBrains Mono"
                font.pixelSize: 12
                font.weight: Font.Medium
            }
        }
    }

    // December calendar grid 8 x 4 (days 1..31)
    Grid {
        x: 16; y: 130
        columns: 8
        columnSpacing: 3
        rowSpacing: 4
        Repeater {
            model: 31
            Rectangle {
                required property int index
                readonly property int day: index + 1
                readonly property bool december: card.today.getMonth() === 11
                readonly property bool passed: (december && card.today.getDate() > day) || card.today.getMonth() === 0
                readonly property bool isToday: december && card.today.getDate() === day
                readonly property color tint: card.festive[index % card.festive.length]
                width: (card.width - 32 - 7 * 3) / 8
                height: 21
                radius: 6
                color: passed || isToday ? Qt.rgba(tint.r, tint.g, tint.b, isToday ? 0.95 : 0.72) : Qt.rgba(1, 1, 1, 0.09)
                border.width: isToday ? 1.5 : 0
                border.color: "#fff2b0"
                Text {
                    anchors.centerIn: parent
                    text: parent.day
                    color: parent.passed || parent.isToday ? "#ffffff" : Qt.rgba(0.9, 0.85, 1.0, 0.45)
                    font.family: card.shell ? card.shell.fontMain : "Google Sans Flex"
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                }
            }
        }
    }
}
