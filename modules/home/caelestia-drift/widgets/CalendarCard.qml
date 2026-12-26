import QtQuick
import "../components"

GlassCard {
    id: card
    property var shell
    width: 262
    height: 228

    readonly property int monthKey: shell ? shell.now.getFullYear() * 12 + shell.now.getMonth() : 0
    readonly property string monthName: {
        if (!shell) return "";
        const months = ["Январь","Февраль","Март","Апрель","Май","Июнь","Июль","Август","Сентябрь","Октябрь","Ноябрь","Декабрь"];
        return months[shell.now.getMonth()] + " " + shell.now.getFullYear();
    }
    property var cells: []

    function rebuild() {
        if (!shell) return;
        const now = shell.now;
        const y = now.getFullYear(), m = now.getMonth();
        const first = new Date(y, m, 1);
        const offset = (first.getDay() + 6) % 7; // Monday = 0
        const today = now.getDate();
        const out = [];
        for (let i = 0; i < 42; i++) {
            const dayNum = i - offset + 1;
            const d = new Date(y, m, dayNum);
            out.push({
                label: String(d.getDate()),
                dim: d.getMonth() !== m,
                today: d.getMonth() === m && d.getDate() === today
            });
        }
        cells = out;
    }

    Component.onCompleted: rebuild()
    onMonthKeyChanged: rebuild()

    CardTitle {
        x: 16; y: 14
        shell: card.shell
        icon: "calendar_month"
        title: card.monthName
    }

    Row {
        x: 16; y: 42
        width: parent.width - 32
        Repeater {
            model: ["П", "В", "С", "Ч", "П", "С", "В"]
            Text {
                required property string modelData
                width: (card.width - 32) / 7
                height: 18
                text: modelData
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                color: Qt.rgba(0.88, 0.83, 1.0, 0.62)
                font.family: card.shell ? card.shell.fontMain : "Google Sans Flex"
                font.pixelSize: 11
                font.weight: Font.Medium
            }
        }
    }

    Grid {
        x: 16; y: 62
        width: parent.width - 32
        columns: 7
        rowSpacing: 1
        columnSpacing: 0

        Repeater {
            model: card.cells
            Item {
                required property var modelData
                width: (card.width - 32) / 7
                height: 23

                Rectangle {
                    visible: modelData.today
                    anchors.centerIn: parent
                    width: 21; height: 21
                    radius: 11
                    color: "#f4eeff"
                }
                Text {
                    anchors.centerIn: parent
                    text: modelData.label
                    color: modelData.today ? "#3c2c5e" : (modelData.dim ? Qt.rgba(0.8, 0.74, 0.95, 0.32) : "#f2ecff")
                    font.family: card.shell ? card.shell.fontMain : "Google Sans Flex"
                    font.pixelSize: 12
                    font.weight: modelData.today ? Font.DemiBold : Font.Medium
                }
            }
        }
    }
}
