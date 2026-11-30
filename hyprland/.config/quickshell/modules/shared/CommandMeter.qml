import QtQuick

import qs

Rectangle {
    id: root

    required property real fraction
    property bool animateFill: true
    readonly property real trackWidth: Math.max(0, width - 2 * border.width)

    implicitHeight: 12
    color: Theme.surface
    border.color: Theme.menuBorder
    border.width: 1

    Item {
        x: root.border.width
        y: root.border.width
        width: root.trackWidth * Math.max(0, Math.min(1, root.fraction))
        height: Math.max(0, root.height - 2 * root.border.width)
        clip: true

        Behavior on width {
            enabled: root.animateFill

            NumberAnimation {
                duration: 300
                easing.type: Easing.OutCubic
            }
        }

        Rectangle {
            width: root.trackWidth
            height: parent.height
            color: root.enabled ? Theme.meterFull : Theme.mutedText
            gradient: root.enabled ? volumeGradient : null
        }
    }

    Repeater {
        model: 3

        Rectangle {
            required property int index

            x: Math.round(root.border.width + root.trackWidth * (index + 1) / 4 - width / 2)
            y: root.border.width
            width: Math.min(2, root.trackWidth / 4)
            height: Math.max(0, root.height - 2 * root.border.width)
            color: "black"
        }
    }

    Gradient {
        id: volumeGradient

        orientation: Gradient.Horizontal
        GradientStop { position: 0.00; color: Theme.meterLow }
        GradientStop { position: 0.25; color: Theme.meterWarm }
        GradientStop { position: 0.50; color: Theme.meterMid }
        GradientStop { position: 0.625; color: Theme.meterCyan }
        GradientStop { position: 0.75; color: Theme.meterCool }
        GradientStop { position: 1.00; color: Theme.meterFull }
    }
}
