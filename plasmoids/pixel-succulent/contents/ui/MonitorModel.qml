import QtQuick 2.15
import org.kde.ksysguard.sensors 1.0 as Sensors
import "Health.js" as Health

Item {
    id: monitor
    visible: false
    readonly property real cpu: cpuSensor.status === Sensors.Sensor.Ready ? Health.percent(cpuSensor.value) : -1
    readonly property real ram: ramSensor.status === Sensors.Sensor.Ready ? Health.percent(ramSensor.value) : -1
    property real load: -1
    property int stage: 0

    Sensors.Sensor {
        id: cpuSensor
        sensorId: "cpu/all/usage"
        updateRateLimit: 1500
    }
    Sensors.Sensor {
        id: ramSensor
        sensorId: "memory/physical/usedPercent"
        updateRateLimit: 1500
    }

    function sample() {
        var next = Health.step(cpu, ram, load, stage)
        load = next.load
        stage = next.stage
    }

    Timer {
        // Native sensor updates are asynchronous. The timer smooths the
        // peak of CPU and RAM pressure and does not spawn processes.
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: monitor.sample()
    }
}
