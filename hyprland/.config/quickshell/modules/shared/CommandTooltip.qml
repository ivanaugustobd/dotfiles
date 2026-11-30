import QtQuick
import Quickshell

import qs

Scope {
    id: root

    required property Item target
    required property bool hovering
    required property string text
    property bool delayElapsed

    onHoveringChanged: {
        if (!hovering)
            delayElapsed = false
    }

    Timer {
        interval: 500
        running: root.hovering
        onTriggered: root.delayElapsed = true
    }

    PopupWindow {
        id: tooltip
        visible: root.hovering && root.delayElapsed
        mask: Region {}
        anchor.item: root.target
        anchor.edges: Edges.Top | Edges.Right
        anchor.gravity: Edges.Top | Edges.Left
        implicitWidth: tooltipLabel.implicitWidth + 16
        implicitHeight: tooltipLabel.implicitHeight + 16
        color: "transparent"

        CommandFrame {
            anchors { fill: parent; bottomMargin: 6 }
            color: Theme.hudSurface
            border.color: Theme.hudHighlight
            border.width: 1

            CommandText {
                id: tooltipLabel
                anchors.fill: parent
                horizontalAlignment: Text.AlignHCenter
                text: root.text
            }
        }
    }
}
