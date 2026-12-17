import QtQuick
import QtQuick.Window
import "art.js" as Art

Item {
    id: card
    readonly property int total: 25 * 60   // change the session length here
    property int secs: total
    property bool running: false
    property double endAt: 0
    readonly property real px: 6 / Screen.devicePixelRatio
    implicitWidth: Art.W * px
    implicitHeight: Art.H * px

    function toggle() {
        if (secs === 0) { secs = total; return }
        running = !running
        if (running) endAt = Date.now() + secs * 1000
    }
    function reset() { running = false; secs = total }

    // counts from the clock, so it stays right after the laptop sleeps
    Timer {
        interval: 250; running: card.running; repeat: true
        onTriggered: {
            card.secs = Math.max(0, Math.ceil((card.endAt - Date.now()) / 1000))
            if (card.secs === 0) {
                card.running = false
                if (notifier.item) notifier.item.send()
            }
        }
    }
    // loaded separately so the cup still works if notifications are missing
    Loader { id: notifier; source: "Notify.qml" }

    Repeater {
        model: Art.draw(card.secs, card.total, card.running)
        Rectangle {
            required property var modelData
            x: modelData.x * card.px
            y: modelData.y * card.px
            width: modelData.w * card.px
            height: card.px
            color: modelData.c
            antialiasing: false
        }
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton
        onClicked: card.toggle()
        onDoubleClicked: card.reset()
    }
}
