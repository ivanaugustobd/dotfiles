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
        height: implicitHeight
        scale: root.mirrored ? -1 : 1
        fraction: root.position
        animateFill: false
        border.color: root.visualFocus ? Theme.focusRing : Theme.menuBorder
    }

    handle: Rectangle {
        id: thumb

        width: 8
        height: 16
        x: root.leftPadding + root.visualPosition * Math.max(0, root.availableWidth - width)
        y: root.topPadding + (root.availableHeight - height) / 2
        color: !root.enabled ? Theme.mutedText :
            root.pressed || root.visualFocus ? Theme.menuSelectionEdge : Theme.menuSelectionText
        border.color: Theme.menuSelection
        border.width: 1
    }
}
