import QtQuick 2.15
import "PixelFont.js" as PixelFont

Item {
    id: plant
    implicitWidth: 224
    implicitHeight: 287
    property real cpu: -1
    property real ram: -1
    property int stage: 0

    // Keep the composition and pixel proportions at every widget size.
    readonly property real unit: Math.max(0.01, Math.min(width / 64, height / 82))

    Item {
        id: composition
        width: plant.unit * 64
        height: plant.unit * 82
        anchors.centerIn: parent

        Image {
            x: 0
            y: 0
            width: composition.width
            height: width
            source: Qt.resolvedUrl("../images/plant-" + plant.stage + ".png")
            fillMode: Image.PreserveAspectFit
            smooth: false
            mipmap: false
            cache: true
        }

        Canvas {
            id: tag
            x: 0
            y: plant.unit * 64
            width: composition.width
            height: plant.unit * 18
            antialiasing: false
            property real cpuValue: plant.cpu
            property real ramValue: plant.ram
            property int visualStage: plant.stage
            onCpuValueChanged: requestPaint()
            onRamValueChanged: requestPaint()
            onVisualStageChanged: requestPaint()
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()
            onAvailableChanged: if (available) requestPaint()

            // Draw at logical pixel positions snapped to the display grid.
            function rect(ctx, x, y, w, h, color) {
                var sx = width / 64
                var sy = height / 18
                var x0 = Math.round(x*sx)
                var y0 = Math.round(y*sy)
                ctx.fillStyle = color
                ctx.fillRect(x0, y0, Math.round((x+w)*sx)-x0, Math.round((y+h)*sy)-y0)
            }
            function drawText(ctx, text, x, y, color) {
                for (var i = 0; i < text.length; ++i) {
                    var glyph = PixelFont.glyph(text[i])
                    for (var row = 0; row < 5; ++row)
                        for (var col = 0; col < 3; ++col)
                            if (glyph[row][col] === "1")
                                rect(ctx, x + i*4 + col, y + row, 1, 1, color)
                }
            }
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                rect(ctx, 8, 2, 51, 16, "rgba(65,43,30,0.34)")
                rect(ctx, 6, 0, 51, 16, "#684735")
                rect(ctx, 7, 1, 49, 14, "#D3B390")
                rect(ctx, 8, 2, 47, 12, "#E8D1AE")
                rect(ctx, 8, 2, 47, 1, "#F2DFC1")
                var cpuText = PixelFont.percentText(cpuValue)
                var ramText = PixelFont.percentText(ramValue)
                drawText(ctx, "CPU", 10, 3, "#5A4030")
                drawText(ctx, "RAM", 10, 9, "#5A4030")
                drawText(ctx, cpuText, 53-PixelFont.textWidth(cpuText), 3, "#5A4030")
                drawText(ctx, ramText, 53-PixelFont.textWidth(ramText), 9, "#5A4030")
                var swatches = ["#778358", "#A49A61", "#B78463", "#A65F49"]
                var indicator = cpuValue < 0 || ramValue < 0 ? "#A69A8A" : swatches[visualStage]
                rect(ctx, 28, 7, 2, 2, indicator)
            }
        }
    }
}
