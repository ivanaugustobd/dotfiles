import QtQuick
import Quickshell.Io

Item {
    id: root


    required property bool battery
    required property bool sampling
    property real level: 0

    onSamplingChanged: {
        if (!sampling)
            reader.running = false
    }

    Timer {
        interval: 1000
        running: root.sampling
        repeat: true
        triggeredOnStart: true
        onTriggered: reader.running = true
    }

    Process {
        id: reader
        command: !root.battery
            ? ["cat", "/proc/meminfo"]
            : ["env", "LC_ALL=C", "upower", "-i", "/org/freedesktop/UPower/devices/DisplayDevice"]

        stdout: StdioCollector {
            onStreamFinished: {
                if (!root.sampling)
                    return

                if (root.battery) {
                    const percentage = text.match(/^\s*percentage:\s*([\d.]+)%/m)
                    if (percentage)
                        root.level = Math.min(1, Number(percentage[1]) / 100)
                    else if (/^\s*present:\s*no\s*$/m.test(text))
                        root.level = 0
                    return
                }

                const total = Number(text.match(/^MemTotal:\s+(\d+)/m)?.[1])
                const available = Number(text.match(/^MemAvailable:\s+(\d+)/m)?.[1])
                if (total > 0 && Number.isFinite(available))
                    root.level = Math.max(0, Math.min(1, 1 - available / total))
            }
        }
    }
}
