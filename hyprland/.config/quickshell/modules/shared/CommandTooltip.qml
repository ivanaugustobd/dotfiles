import QtQuick
import Quickshell

Scope {
    id: root

    required property Item target
    required property bool hovering
    required property string text
    property bool delayElapsed: false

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
        grabFocus: false
        mask: Region {}
        anchor.item: root.target
        anchor.edges: Edges.Top | Edges.Right
        anchor.gravity: Edges.Top | Edges.Left
        implicitWidth: tooltipLabel.implicitWidth + 16
        implicitHeight: tooltipLabel.implicitHeight + 16
        color: "transparent"

        CommandMenu {
            anchors { fill: parent; bottomMargin: 6 }

            CommandText {
                id: tooltipLabel
                width: parent.width
                height: implicitHeight + 2
                horizontalAlignment: Text.AlignHCenter
                text: root.text
            }
        }
    }
}
