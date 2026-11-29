import QtQuick

import qs

Rectangle {
    id: root

    required property real fraction

    implicitHeight: 8
    color: Theme.meterTrack
    border.color: Theme.menuBorder
    opacity: enabled ? 1 : 0.5

    Item {
        x: 1
        y: 1
        width: Math.max(0, root.width - 2) * Math.max(0, Math.min(1, root.fraction))
        height: root.height - 2
        clip: true

        Rectangle {
            width: Math.max(0, root.width - 2)
            height: parent.height
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.00; color: Theme.meterLow }
                GradientStop { position: 0.25; color: Theme.meterWarm }
                GradientStop { position: 0.50; color: Theme.meterMid }
                GradientStop { position: 0.78; color: Theme.meterCool }
                GradientStop { position: 1.00; color: Theme.meterFull }
            }
        }
    }
}
