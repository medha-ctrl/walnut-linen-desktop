import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root

    // ---- tweakables ----
    readonly property bool use24h: false   // true = 24-hour clock
    readonly property bool padHour: true   // true = "08:23", false = " 8:23"

    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    fullRepresentation: Item {
        id: view
        Layout.minimumWidth: 52 * 3
        Layout.minimumHeight: 43 * 3
        Layout.preferredWidth: 52 * 8
        Layout.preferredHeight: 43 * 8

        property date now: new Date()

        Timer {
            interval: 1000
            running: true
            repeat: true
            triggeredOnStart: true
            onTriggered: {
                view.now = new Date()
                canvas.requestPaint()
            }
        }

        Canvas {
            id: canvas
            anchors.fill: parent
            antialiasing: false
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()

            onPaint: {
                var ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)

                // logical pixel grid, scaled by a whole number so pixels stay crisp
                var GW = 52, GH = 43
                var s = Math.max(1, Math.floor(Math.min(width / GW, height / GH)))
                var ox = Math.floor((width - GW * s) / 2)
                var oy = Math.floor((height - GH * s) / 2)

                // palette (taken from the wallpaper)
                var C = {
                    shadow: "rgba(58,36,28,0.35)",
                    outline: "#5b3d30",
                    cream1: "#ecd9c0",
                    cream2: "#e4cdb1",
                    dash: "#c6a283",
                    bezelLine: "#8a6a58",
                    bezel: "#d6bda3",
                    baseShade: "#a98b75",
                    screen: "#3a2f2d",
                    bar: "#4b3e3a",
                    digit: "#f1dfc4",
                    dim: "#c9b199",
                    coral: "#d9774f",
                    amber: "#d9a05b",
                    green: "#8a9a5b",
                    heart: "#9a5a4e"
                }

                function R(x, y, w, h, c) {
                    ctx.fillStyle = c
                    ctx.fillRect(ox + x * s, oy + y * s, w * s, h * s)
                }
                function bmp(rows, x, y, c) {
                    for (var r = 0; r < rows.length; r++)
                        for (var q = 0; q < rows[r].length; q++)
                            if (rows[r].charAt(q) === "1") R(x + q, y + r, 1, 1, c)
                }

                // ---- fonts ----
                var BIG = {}
                function big(ch, str) { BIG[ch] = str.split(" ") }
                big("0", "01110 10001 10001 10001 10001 10001 01110")
                big("1", "00100 01100 00100 00100 00100 00100 01110")
                big("2", "01110 10001 00001 00110 01000 10000 11111")
                big("3", "11110 00001 00001 01110 00001 00001 11110")
                big("4", "00010 00110 01010 10010 11111 00010 00010")
                big("5", "11111 10000 11110 00001 00001 10001 01110")
                big("6", "00110 01000 10000 11110 10001 10001 01110")
                big("7", "11111 00001 00010 00100 01000 01000 01000")
                big("8", "01110 10001 10001 01110 10001 10001 01110")
                big("9", "01110 10001 10001 01111 00001 00010 01100")

                var F = {}
                function f(ch, str) { F[ch] = str.split(" ") }
                f("0", "111 101 101 101 111")
                f("1", "010 110 010 010 111")
                f("2", "111 001 111 100 111")
                f("3", "111 001 111 001 111")
                f("4", "101 101 111 001 001")
                f("5", "111 100 111 001 111")
                f("6", "111 100 111 101 111")
                f("7", "111 001 001 010 010")
                f("8", "111 101 111 101 111")
                f("9", "111 101 111 001 111")
                f("A", "010 101 111 101 101")
                f("B", "110 101 110 101 110")
                f("C", "011 100 100 100 011")
                f("D", "110 101 101 101 110")
                f("E", "111 100 110 100 111")
                f("F", "111 100 110 100 100")
                f("G", "011 100 101 101 011")
                f("H", "101 101 111 101 101")
                f("I", "111 010 010 010 111")
                f("J", "001 001 001 101 010")
                f("L", "100 100 100 100 111")
                f("M", "101 111 111 101 101")
                f("N", "110 101 101 101 101")
                f("O", "010 101 101 101 010")
                f("P", "110 101 110 100 100")
                f("R", "110 101 110 101 101")
                f("S", "011 100 010 001 110")
                f("T", "111 010 010 010 010")
                f("U", "101 101 101 101 111")
                f("V", "101 101 101 101 010")
                f("W", "101 101 111 111 101")
                f("Y", "101 101 010 010 010")

                function tw(str) {
                    var w = 0
                    for (var i = 0; i < str.length; i++) w += (str.charAt(i) === " ") ? 2 : 4
                    return w - 1
                }
                function txt(str, x, y, c) {
                    for (var i = 0; i < str.length; i++) {
                        var ch = str.charAt(i)
                        if (ch === " ") { x += 2; continue }
                        if (F[ch]) bmp(F[ch], x, y, c)
                        x += 4
                    }
                }

                // ---- the mat (shadow, border, gingham, dashed stitching) ----
                R(1, 1, 51, 42, C.shadow)
                R(0, 0, 51, 42, C.outline)
                R(1, 1, 49, 40, C.cream1)
                for (var ty = 0; ty < 10; ty++)
                    for (var tx = 0; tx < 12; tx++)
                        if ((tx + ty) % 2 === 0) {
                            var gx = 1 + tx * 4, gy = 1 + ty * 4
                            R(gx, gy, Math.min(4, 50 - gx), Math.min(4, 41 - gy), C.cream2)
                        }
                for (var i = 3; i < 48; i++) {
                    if (i % 4 < 2) { R(i, 2, 1, 1, C.dash); R(i, 39, 1, 1, C.dash) }
                }
                for (var j = 3; j < 39; j++) {
                    if (j % 4 < 2) { R(2, j, 1, 1, C.dash); R(48, j, 1, 1, C.dash) }
                }

                // ---- laptop-style frame ----
                R(4, 4, 43, 30, C.bezelLine)
                R(5, 5, 41, 28, C.bezel)
                R(7, 7, 37, 24, C.screen)

                // title bar with three dots, a heart and AM/PM
                R(7, 7, 37, 7, C.bar)
                R(9, 10, 1, 1, C.coral)
                R(11, 10, 1, 1, C.amber)
                R(13, 10, 1, 1, C.green)
                bmp(["01010", "11111", "01110", "00100"], 23, 8, C.heart)

                // ---- time ----
                var d = view.now
                var h = d.getHours()
                var ampm = h >= 12 ? "PM" : "AM"
                if (!root.use24h) h = h % 12 || 12
                var hs = ("0" + h).slice(-2)
                if (!root.padHour && hs.charAt(0) === "0") hs = " " + hs.charAt(1)
                var ms = ("0" + d.getMinutes()).slice(-2)

                if (!root.use24h) txt(ampm, 36, 8, C.amber)

                var x0 = 12, y0 = 16
                if (hs.charAt(0) !== " ") bmp(BIG[hs.charAt(0)], x0, y0, C.digit)
                bmp(BIG[hs.charAt(1)], x0 + 6, y0, C.digit)
                if (d.getSeconds() % 2 === 0) {
                    R(x0 + 13, y0 + 1, 1, 2, C.coral)
                    R(x0 + 13, y0 + 4, 1, 2, C.coral)
                }
                bmp(BIG[ms.charAt(0)], x0 + 16, y0, C.digit)
                bmp(BIG[ms.charAt(1)], x0 + 22, y0, C.digit)

                // ---- date ----
                var days = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"]
                var months = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]
                var ds = days[d.getDay()] + " " + ("0" + d.getDate()).slice(-2) + " " + months[d.getMonth()]
                txt(ds, 7 + Math.floor((37 - tw(ds)) / 2), 25, C.dim)

                // ---- keyboard base ----
                R(4, 35, 43, 2, C.bezel)
                R(4, 37, 43, 1, C.baseShade)
                R(21, 36, 9, 1, C.cream1)
            }
        }
    }
}
