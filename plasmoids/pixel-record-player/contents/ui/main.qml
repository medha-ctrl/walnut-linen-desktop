import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support

PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    property string status: ""
    property string title: "Spotify is not open"
    property string artist: "Click the record to open it"
    property string art: ""
    property real progress: 0
    readonly property bool playing: status === "Playing"
    readonly property string query: "playerctl -p spotify metadata --format '{{status}}\n{{title}}\n{{artist}}\n{{mpris:artUrl}}\n{{position}}\n{{mpris:length}}'"

    function run(cmd) { shell.connectSource(cmd) }

    P5Support.DataSource {
        id: shell
        engine: "executable"
        onNewData: (source, data) => {
            disconnectSource(source)
            if (source !== root.query) { root.run(root.query); return }
            const v = data["stdout"].split("\n")
            if (data["exit code"] === 0 && v.length >= 6) {
                root.status = v[0]; root.title = v[1]; root.artist = v[2]; root.art = v[3]
                root.progress = Number(v[5]) > 0 ? Math.min(1, Number(v[4]) / Number(v[5])) : 0
            } else {
                const missing = data["exit code"] === 127
                root.status = ""; root.art = ""; root.progress = 0
                root.title = missing ? "playerctl is missing" : "Spotify is not open"
                root.artist = missing ? "sudo apt install playerctl" : "Click the record to open it"
            }
        }
    }
    Timer { interval: 1000; running: true; repeat: true; triggeredOnStart: true; onTriggered: root.run(root.query) }

    fullRepresentation: Item {
        id: view
        Layout.preferredWidth: 384
        Layout.preferredHeight: 344
        Layout.minimumWidth: 192
        Layout.minimumHeight: 172
        readonly property real s: Math.min(width / 64, height / 57)
        property real spin: 0

        Timer {
            interval: 100; running: root.playing; repeat: true
            onTriggered: { view.spin = (view.spin + 0.35) % (2 * Math.PI); deck.requestPaint() }
        }
        Connections {
            target: root
            function onStatusChanged() { deck.requestPaint() }
            function onProgressChanged() { deck.requestPaint() }
        }

        Canvas {
            id: deck
            width: 64 * view.s; height: 48 * view.s
            anchors.horizontalCenter: parent.horizontalCenter
            onWidthChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d"), s = view.s
                ctx.reset()
                const box = (x, y, w, h, c) => {
                    const x0 = Math.round(x * s), y0 = Math.round(y * s)
                    ctx.fillStyle = c
                    ctx.fillRect(x0, y0, Math.round((x + w) * s) - x0, Math.round((y + h) * s) - y0)
                }
                box(1, 0, 62, 48, "#3b2416"); box(0, 1, 64, 46, "#3b2416")
                box(1, 1, 62, 46, "#9c6236"); box(2, 2, 60, 38, "#b57a47")
                for (let y = 5; y < 40; y += 7) box(3, y, 58, 1, "#a96f3f")

                for (let y = 1; y <= 41; y++)
                    for (let x = 5; x <= 47; x++) {
                        const dx = x - 26, dy = y - 21, r = Math.sqrt(dx * dx + dy * dy)
                        if (r > 19.5) continue
                        const a = Math.atan2(dy, dx) - view.spin
                        const shine = Math.cos(2 * a) > 0.9
                        let c = Math.floor(r) % 3 === 0 ? "#2c2a30" : "#17161a"
                        if (shine && r > 8) c = "#55525e"
                        if (r > 18.5) c = "#08080a"
                        if (r <= 7) c = Math.cos(a) > 0.75 && r > 3 ? "#f3e3bd" : "#c8463d"
                        if (r <= 1) c = "#dddddd"
                        box(x, y, 1, 1, c)
                    }

                // tonearm: rests on the right, moves inward as the song plays
                const on = root.status !== ""  && root.status !== "Stopped"
                const tx = on ? 43 - 8 * root.progress : 55
                const ty = on ? 29 - 4 * root.progress : 33
                for (let i = 0; i <= 40; i++)
                    box(Math.round(55 + (tx - 55) * i / 40), Math.round(8 + (ty - 8) * i / 40), 2, 2, "#d9d9de")
                box(52, 5, 8, 8, "#5a5a64"); box(54, 7, 4, 4, "#d9d9de")
                box(Math.round(tx) - 1, Math.round(ty), 4, 4, "#2e2e36")

                // buttons: previous, play/pause, next
                for (const x of [5, 15, 25]) box(x, 41, 8, 5, "#3b2416")
                const w = "#f3e3bd"
                box(7, 42, 1, 3, w); box(10, 42, 1, 3, w); box(9, 43, 1, 1, w)
                if (root.playing) { box(17, 42, 1, 3, w); box(20, 42, 1, 3, w) }
                else { box(18, 42, 1, 3, w); box(19, 43, 1, 1, w) }
                box(30, 42, 1, 3, w); box(27, 42, 1, 3, w); box(28, 43, 1, 1, w)
                box(56, 42, 3, 3, root.playing ? "#1db954" : "#5a2a22")
            }
        }

        // pixelated album cover
        Image {
            x: deck.x + 49 * view.s; y: 27 * view.s
            width: 12 * view.s; height: width
            visible: root.art !== ""
            source: root.art
            sourceSize: Qt.size(24, 24)
            smooth: false
        }

        MouseArea {
            anchors.fill: deck
            onClicked: (m) => {
                const x = m.x / view.s, y = m.y / view.s
                if (root.status === "") root.run("xdg-open spotify:")
                else if (y >= 40 && x >= 5 && x < 13) root.run("playerctl -p spotify previous")
                else if (y >= 40 && x >= 25 && x < 33) root.run("playerctl -p spotify next")
                else root.run("playerctl -p spotify play-pause")
            }
        }

        Column {
            anchors.top: deck.bottom
            width: parent.width
            Repeater {
                model: [root.title, root.artist]
                Rectangle {
                    width: parent.width; height: 4.5 * view.s; color: "#3b2416"
                    Text {
                        anchors.fill: parent
                        text: modelData; textFormat: Text.PlainText; color: "#f3e3bd"
                        font.family: "monospace"; font.bold: true; font.pixelSize: 3 * view.s
                        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
                        elide: Text.ElideRight
                    }
                }
            }
        }
    }
}
