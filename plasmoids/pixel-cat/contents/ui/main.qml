import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation

    fullRepresentation: MouseArea {
        id: area
        readonly property int cols: 40
        readonly property int rows: 32
        property int tick: 0
        property int purr: 0
        property int idle: 0
        property int blink: 0

        implicitWidth: 80
        implicitHeight: 64
        Layout.minimumWidth: Math.round(height * cols / rows)
        Layout.preferredWidth: Layout.minimumWidth
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton

        function pet() { purr = 20; idle = 0 }
        onPositionChanged: pet()
        onClicked: pet()

        Timer {
            interval: 150; running: true; repeat: true
            onTriggered: {
                area.tick++; area.idle++
                area.purr = Math.max(0, area.purr - 1)
                area.blink = Math.random() < 0.03 ? 2 : Math.max(0, area.blink - 1)
                cat.requestPaint()
            }
        }

        function frame(b, eyes, tailUp) {
            const p = new Map()
            const set = (x, y, c) => p.set(y * 100 + x, c)
            const oval = (cx, cy, rx, ry, c) => {
                for (let y = 0; y < rows; y++)
                    for (let x = 0; x < cols; x++)
                        if (((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1) set(x, y, c)
            }
            const dots = (c, pts, dy = 0) => pts.forEach(q => set(q[0], q[1] + dy, c))

            oval(15, 23, 13, 8 + b * 0.5, "f")
            oval(11, 20, 7, 3, "d")
            oval(14, 21, 7, 3, "f")
            for (const [x, y] of [[6,22],[7,23],[10,17],[11,18],[14,16],[15,17]])
                dots("d", [[x, y], [x+1, y+1]])
            for (let row = 0; row < 4; row++)
                for (let dx = -row; dx <= row; dx++)
                    dots("d", [[19+dx, 7+row], [33+dx, 7+row]], b)
            dots("n", [[19,9],[19,10],[33,9],[33,10]], b)
            oval(26, 17 + b, 10.5, 8.5, "l")
            oval(26, 14 + b, 8, 4, "f")
            oval(26, 23 + b, 9, 4.5, "l")
            for (const x of [23, 26, 29]) dots("d", [[x,10],[x,11],[x,12]], b)
            dots("d", [[17,17],[18,17],[19,18],[35,17],[34,17],[33,18]], b)
            oval(26, 21 + b, 5.5, 3, "c")
            oval(26, 24 + b, 4, 2.5, "c")
            dots("n", [[25,18],[26,18],[27,18],[26,19]], b)
            dots("o", [[26,20],[25,21],[24,21],[27,21],[28,21]], b)

            if (eyes === "happy")
                dots("k", [[20,16],[21,15],[22,15],[23,16],[29,16],[30,15],[31,15],[32,16]], b)
            else if (eyes === "closed")
                dots("k", [[20,15],[21,16],[22,16],[23,16],[29,16],[30,16],[31,16],[32,15]], b)
            else for (const x of [20, 29]) {
                for (let i = 0; i < 4; i++) {
                    dots("k", [[x+i, 14]], b)
                    dots("e", [[x+i, 15], [x+i, 16]], b)
                }
                dots("k", [[x+2,15],[x+1,16],[x+2,16]], b)
                dots("w", [[x+1,15]], b)
            }

            oval(12, 29, 10, 2.2, "d")
            oval(9, 29, 5, 1.5, "k")
            if (tailUp) oval(21, 27, 2, 2, "d")
            else oval(21, 29, 2.5, 1.8, "d")

            const edge = []
            for (const key of p.keys())
                for (const q of [key + 1, key - 1, key + 100, key - 100])
                    if (!p.has(q)) edge.push(q)
            edge.forEach(q => p.set(q, "o"))

            for (const x of [14,15,16,17,18,19,20]) dots("w", [[x, x < 17 ? 20 : 20], [x, 22]], b)
            for (const x of [32,33,34,35,36,37,38]) dots("w", [[x, 20], [x, x > 35 ? 23 : 22]], b)
            return p
        }

        Canvas {
            id: cat
            anchors.fill: parent
            onPaint: {
                const colors = { o:"#3a2b22", f:"#a8906c", l:"#cbb48a", d:"#6b5540", k:"#2e2420",
                    c:"#efe6d2", n:"#9a5a48", w:"#ffffff", e:"#d99a2b", h:"#e0485a", z:"#6f8fd0" }
                const ctx = getContext("2d")
                ctx.reset()
                const s = Math.min(width / area.cols, height / area.rows)
                const left = (width - s * area.cols) / 2, top = height - s * area.rows
                const put = (x, y, c) => {
                    const x0 = Math.round(left + x * s), y0 = Math.round(top + y * s)
                    ctx.fillStyle = colors[c]
                    ctx.fillRect(x0, y0, Math.round(left + (x+1) * s) - x0, Math.round(top + (y+1) * s) - y0)
                }
                const asleep = area.idle > 400 && area.purr === 0
                const eyes = area.purr > 0 ? "happy" : (asleep || area.blink > 0) ? "closed" : "open"
                const period = asleep ? 24 : 14
                const b = area.tick % period < period / 2 ? 1 : 0
                const tailUp = !asleep && area.tick % 40 < 6 && area.tick % 2 === 0
                for (const [key, c] of area.frame(b, eyes, tailUp)) {
                    const x = ((key + 50) % 100) - 50
                    put(x, (key - x) / 100, c)
                }
                const rise = Math.floor(area.tick / 2) % 5
                if (area.purr > 0)
                    for (const [x, y] of [[0,0],[1,0],[3,0],[4,0],[0,1],[1,1],[2,1],[3,1],[4,1],[1,2],[2,2],[3,2],[2,3]])
                        put(x + 7, y + 8 - rise, "h")
                else if (asleep)
                    for (const [x, y] of [[0,0],[1,0],[2,0],[3,0],[2,1],[1,2],[0,3],[1,3],[2,3],[3,3]])
                        put(x + 9, y + 9 - rise, "z")
            }
        }
    }
}
