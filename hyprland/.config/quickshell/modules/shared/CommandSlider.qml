import QtQuick
import QtQuick.Controls.Basic

import qs
import qs.modules.shared

Slider {
    id: root

    implicitHeight: Theme.menuRowHeight
    padding: 0

    HoverHandler {
        cursorShape: Qt.PointingHandCursor
    }

    background: CommandMeter {
        x: root.leftPadding + thumb.width / 2
        y: root.topPadding + (root.availableHeight - height) / 2
        width: Math.max(0, root.availableWidth - thumb.width)
        scale: root.mirrored ? -1 : 1
        fraction: root.position
    }

    handle: Rectangle {
        id: thumb
        x: root.leftPadding + root.visualPosition * (root.availableWidth - width)
        y: root.topPadding + (root.availableHeight - height) / 2
        implicitWidth: 6
        implicitHeight: 14
        color: root.enabled ? Theme.meterFull : Theme.mutedText
        border.color: root.visualFocus || root.pressed ? Theme.focusRing : Theme.menuBorder
        border.width: root.visualFocus ? 2 : 1
    }
}
