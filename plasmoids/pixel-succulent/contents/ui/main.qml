import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    toolTipMainText: "Pixel Succulent"
    toolTipSubText: "CPU " + (monitor.cpu < 0 ? "unavailable" : Math.round(monitor.cpu) + "%")
                    + " · RAM " + (monitor.ram < 0 ? "unavailable" : Math.round(monitor.ram) + "%")
                    + "\n" + (monitor.load < 0 ? "Waiting for sensors" : ["Thriving", "Thirsty", "Wilting", "Stressed"][monitor.stage])

    MonitorModel { id: monitor }

    fullRepresentation: PlantView {
        Layout.minimumWidth: 112
        Layout.minimumHeight: 144
        Layout.preferredWidth: 224
        Layout.preferredHeight: 287
        cpu: monitor.cpu
        ram: monitor.ram
        stage: monitor.stage
    }
}
