import QtQuick
import QtQuick.Layouts
import Quickshell

import qs
import qs.modules.shared

RowLayout {
    id: root
    required property real sizeMultiplier
    readonly property string hour: Qt.formatDateTime(clock.date, "yyyy-MM-dd hh")
    property bool showDate

    spacing: 6 * sizeMultiplier
    implicitHeight: 22 * sizeMultiplier

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    TapHandler {
        onTapped: root.showDate = !root.showDate
    }

    HoverHandler {
        cursorShape: Qt.PointingHandCursor
    }

    Text {
        text: root.showDate ? "\uF133" : "\uF017"
        color: Theme.menuText
        font.family: "Symbols Nerd Font"
        font.pixelSize: 16 * root.sizeMultiplier
    }

    CommandText {
        text: root.showDate ? Qt.formatDate(clock.date, "MM/dd/yyyy")
                            : Qt.formatTime(clock.date, "HH:mm")
        font.pixelSize: 14 * root.sizeMultiplier
    }
}
