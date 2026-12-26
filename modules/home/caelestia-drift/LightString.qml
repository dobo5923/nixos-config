import QtQuick

// A string of Christmas lights along a horizontal edge, in the spirit of
// cykler-caelestia/shell's festive LightString: a sagging wire with hanging bulbs.
Item {
    id: root

    property bool animate: true
    property real spacing: 20
    property int bulbsPerSpan: 4
    property real sag: 8
    property real bulbSize: 6.4
    property var palette: ["#ff4d4d", "#3ddc6b", "#ffd93d", "#3d9bff", "#ff9d3d", "#c66bff"]
    property real phase: 0

    readonly property int count: Math.max(0, Math.floor((width - spacing / 2) / spacing) + 1)
    readonly property real span: spacing * bulbsPerSpan

    function wireY(x) {
        const t = (x % span) / span;
        return 2 + sag * 4 * t * (1 - t);
    }
    function seedFor(i) {
        const v = Math.sin(i * 12.9898 + 4.1414) * 43758.5453;
        return v - Math.floor(v);
    }
    function brightness(i) {
        const seed = seedFor(i);
        const v = Math.sin(phase * (0.9 + seed * 1.6) + seed * 40);
        return 0.35 + 0.65 * Math.min(1, Math.max(0, v * 0.8 + 0.6));
    }
    function bulbColor(i) {
        return palette[i % palette.length];
    }

    implicitHeight: sag + bulbSize * 2 + 12

    Timer {
        interval: 60
        repeat: true
        running: root.animate && root.visible
        onTriggered: root.phase += 0.055
    }

    Canvas {
        id: wire
        anchors.fill: parent
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            ctx.strokeStyle = "rgba(32, 22, 46, 0.85)";
            ctx.lineWidth = 1.6;
            ctx.lineCap = "round";
            // scalloped wire, a hook every span
            for (let x0 = 0; x0 < width + root.span; x0 += root.span) {
                ctx.beginPath();
                for (let dx = 0; dx <= root.span; dx += 4) {
                    const x = x0 + dx;
                    const y = root.wireY(x);
                    if (dx === 0) ctx.moveTo(x, y);
                    else ctx.lineTo(x, y);
                }
                ctx.stroke();
            }
            // little hooks
            ctx.fillStyle = "rgba(20, 14, 30, 0.9)";
            for (let x0 = 0; x0 < width + root.span; x0 += root.span) {
                ctx.beginPath();
                ctx.arc(x0, 2, 2, 0, Math.PI * 2);
                ctx.fill();
            }
        }
    }

    Repeater {
        model: root.count

        Item {
            id: bulb
            required property int index
            readonly property real bx: root.spacing / 2 + index * root.spacing
            readonly property real wy: root.wireY(bx)
            readonly property color col: root.bulbColor(index)
            readonly property real bright: root.brightness(index)
            x: bx
            y: wy

            // socket
            Rectangle {
                x: -2
                y: -1
                width: 4
                height: 5
                radius: 1.5
                color: "#2a1f3a"
            }
            // glow
            Rectangle {
                x: -root.bulbSize
                y: 2 - root.bulbSize * 0.4
                width: root.bulbSize * 2
                height: root.bulbSize * 2
                radius: width / 2
                color: bulb.col
                opacity: 0.16 + 0.24 * bulb.bright
            }
            // bulb
            Rectangle {
                x: -root.bulbSize / 2
                y: 2
                width: root.bulbSize
                height: root.bulbSize * 1.15
                radius: width / 2
                color: bulb.col
                opacity: 0.55 + 0.45 * bulb.bright
                border.width: 0.6
                border.color: Qt.rgba(1, 1, 1, 0.35)
            }
            // highlight
            Rectangle {
                x: -1.2
                y: 3
                width: 2
                height: 2
                radius: 1
                color: "white"
                opacity: 0.55 * bulb.bright
            }
        }
    }
}
