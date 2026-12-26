import QtQuick
import "../IconMap.js" as IconMap

Text {
    id: icon
    property string name: ""
    property string glyph: IconMap.ico(name)
    property string family: "Material Symbols Rounded"

    text: glyph
    font.family: family
    font.pixelSize: 18
    color: "#f6f1ff"
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
    renderType: Text.NativeRendering
    // Avoid the glyph being clipped by tight line heights
    lineHeight: 1.0
}
