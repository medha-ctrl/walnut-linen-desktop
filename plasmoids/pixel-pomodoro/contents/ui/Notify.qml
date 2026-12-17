import QtQuick
import org.kde.notification
Item {
    function send() { n.sendEvent() }
    Notification {
        id: n
        componentName: "plasma_workspace"
        eventId: "notification"
        title: "Coffee's finished"
        text: "25 minutes done. Take a short break."
    }
}
