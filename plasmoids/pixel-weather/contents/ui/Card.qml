import QtQuick
import QtQuick.Window
import "art.js" as Art

Item {
    id: card
    // Change these three lines for another city
    property string city: "MEERUT"
    property real lat: 28.98
    property real lon: 77.71

    property var temp: null
    property int code: -1
    property bool day: true
    property bool failed: false

    // one art pixel = 6 screen pixels, even with display scaling
    readonly property real px: 6 / Screen.devicePixelRatio
    implicitWidth: Art.W * px
    implicitHeight: Art.H * px

    function refresh() {
        var r = new XMLHttpRequest()
        r.onreadystatechange = function() {
            if (r.readyState !== XMLHttpRequest.DONE) return
            try {
                var c = JSON.parse(r.responseText).current
                temp = Math.round(c.temperature_2m)
                code = c.weather_code
                day = c.is_day === 1
                failed = false
            } catch (e) { failed = true }
        }
        r.open("GET", "https://api.open-meteo.com/v1/forecast?latitude=" + lat + "&longitude=" + lon
               + "&current=temperature_2m,weather_code,is_day")
        r.send()
    }

    Component.onCompleted: refresh()
    // every 15 minutes; every minute after a failure
    Timer { interval: card.failed ? 60000 : 900000; running: true; repeat: true; onTriggered: card.refresh() }

    Repeater {
        model: Art.draw(card.city, card.temp, card.code, card.day, card.failed)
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
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.LeftButton; onClicked: card.refresh() }
}
