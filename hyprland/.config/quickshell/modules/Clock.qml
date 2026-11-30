import QtQuick
import QtQuick.Layouts
import Quickshell

import qs
import qs.modules.shared

Rectangle {
    id: root
    required property real sizeMultiplier
    readonly property real contentPadding: Math.round(4 * sizeMultiplier)
    readonly property string hour: Qt.formatDateTime(clock.date, "yyyy-MM-dd hh")
    property bool showDate
    property string previousHour
    signal hourRolledOver()

    onHourChanged: {
        const rolledOver = previousHour !== "" && hour !== "" && hour !== previousHour
        previousHour = hour
        if (rolledOver)
            hourRolledOver()
    }

    implicitWidth: face.implicitWidth + 2 * contentPadding
    implicitHeight: face.implicitHeight + 2 * contentPadding
    color: pointer.hovered ? Theme.menuSelection : "transparent"

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    TapHandler {
        onTapped: root.showDate = !root.showDate
    }

    HoverHandler {
        id: pointer
        cursorShape: Qt.PointingHandCursor
    }

    RowLayout {
        id: face
        anchors.centerIn: parent
        spacing: 6 * root.sizeMultiplier

        Text {
            text: root.showDate ? "\uF133" : "\uF017"
            color: pointer.hovered ? Theme.menuSelectionText : Theme.menuText
            font.family: "Symbols Nerd Font"
            font.pixelSize: 16 * root.sizeMultiplier
        }

        CommandText {
            text: root.showDate ? Qt.formatDate(clock.date, "MM/dd/yyyy")
                                : Qt.formatTime(clock.date, "HH:mm")
            color: pointer.hovered ? Theme.menuSelectionText : Theme.menuText
            font.pixelSize: 14 * root.sizeMultiplier
        }
    }
}
