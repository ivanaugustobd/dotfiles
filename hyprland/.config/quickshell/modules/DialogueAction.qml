import QtQuick
import QtQuick.Controls.Basic

import qs

Button {
    id: button

    hoverEnabled: true
    horizontalPadding: 9
    verticalPadding: 4

    HoverHandler {
        cursorShape: Qt.PointingHandCursor
    }

    background: Rectangle {
        color: button.down || button.hovered || button.visualFocus
            ? Theme.notificationActionActive : "transparent"
    }

    contentItem: DialogueText {
        text: button.text
        font.pixelSize: 12
        horizontalAlignment: Text.AlignLeft
        verticalAlignment: Text.AlignVCenter
    }
}
