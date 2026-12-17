import QtQuick
import QtQuick.Window
import "art.js" as Art

Item {
    id: card
    property date now: new Date()
    property int shift: 0   // months away from the current one
    readonly property int today: now.getFullYear() * 10000 + now.getMonth() * 100 + now.getDate()
    readonly property real px: 6 / Screen.devicePixelRatio
    implicitWidth: Art.W * px
    implicitHeight: Art.H * px

    Timer { interval: 20000; running: true; repeat: true; onTriggered: card.now = new Date() }

    Repeater {
        model: Art.draw(card.today, card.shift)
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
        onClicked: { card.now = new Date(); card.shift = 0 }
        onWheel: wheel => card.shift += wheel.angleDelta.y > 0 ? -1 : 1
    }
}
