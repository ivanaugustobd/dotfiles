import QtQuick
import QtQuick.Controls.Basic

import qs

Button {
    id: button
    property bool framed: true
    readonly property bool actionHighlighted: enabled && (down || hovered || visualFocus)

    hoverEnabled: true
    horizontalPadding: 9
    verticalPadding: 4

    HoverHandler {
        cursorShape: Qt.PointingHandCursor
    }

    background: Rectangle {
        color: button.actionHighlighted ? Theme.notificationActionActive
            : button.framed ? Theme.menuSurface : "transparent"
        border.width: button.framed ? 1 : 0
        border.color: button.visualFocus ? Theme.focusRing : Theme.menuBorder

        Rectangle {
            visible: button.framed && button.actionHighlighted
            width: 2
            height: parent.height
            color: Theme.menuSelectionEdge
        }
    }

    contentItem: DialogueText {
        text: button.text
        font.pixelSize: 12
        color: !button.enabled ? Theme.mutedText :
            button.actionHighlighted ? Theme.menuSelectionText : Theme.notificationText
        horizontalAlignment: Text.AlignLeft
        verticalAlignment: Text.AlignVCenter
    }
}
