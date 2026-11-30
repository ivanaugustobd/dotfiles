import QtQuick
import QtQuick.Shapes
import Quickshell

import qs
import qs.modules.shared

Item {
    id: root

    implicitWidth: 164
    implicitHeight: 80

    readonly property bool daylight: clock.date.getHours() >= 6 && clock.date.getHours() < 18
    readonly property string periodIcon: {
        const icons = daylight ? ["\uF185", "\uEEF0", "\uEF1E"]
                               : ["\uF186", "\uEEEF", "\uEF1B"]
        return icons[Math.floor(Math.random() * icons.length)]
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: 2
        radius: 7
        border.width: 2
        border.color: Theme.barFrameInset
        gradient: Gradient {
            GradientStop { position: 0; color: Theme.barFrameShadow }
            GradientStop { position: 1; color: Theme.barGradientBottom }
        }
    }

    Shape {
        anchors.fill: parent

        ShapePath {
            strokeWidth: 2
            strokeColor: Theme.barFrameInset
            fillColor: Theme.barGradientTop
            startX: 1; startY: 60
            PathLine { x: 61; y: 60 }
            PathLine { x: 73; y: 48 }
            PathLine { x: root.width - 1; y: 48 }
            PathLine { x: root.width - 1; y: root.height - 1 }
            PathLine { x: 1; y: root.height - 1 }
            PathLine { x: 1; y: 60 }
        }
    }

    Text {
        x: 13
        y: 11
        text: root.periodIcon
        font.family: "Symbols Nerd Font"
        font.pixelSize: 36
        color: root.daylight ? Theme.meterWarm : Theme.barIcon
        Accessible.name: root.daylight ? "Daytime" : "Nighttime"
    }

    CommandText {
        x: 67
        y: 5
        text: Qt.formatTime(clock.date, "HH:mm")
        font.family: Theme.readoutFont
        font.pixelSize: 26
    }

    CommandText {
        anchors.right: parent.right
        anchors.rightMargin: 9
        y: 30
        text: Qt.formatDate(clock.date, "ddd")
        color: Theme.barIcon
        font.bold: true
        font.pixelSize: 16
    }

    CommandText {
        x: 75
        y: 53
        text: Qt.formatDate(clock.date, "MMM")
        color: Theme.mutedText
        font.pixelSize: 21
    }

    CommandText {
        anchors.right: parent.right
        anchors.rightMargin: 12
        y: 52
        text: Qt.formatDate(clock.date, "d")
        color: Theme.menuSelectionText
        font.family: Theme.readoutFont
        font.pixelSize: 22
    }
}
