import QtQuick
import QtQuick.Controls.Basic

import qs

Button {
    id: root

    property bool selected
    property string iconSource
    property string statusText
    readonly property bool highlightedRow: enabled && (selected || hovered || visualFocus || down)

    hoverEnabled: true
    implicitHeight: Theme.menuRowHeight
    padding: 0
    font.family: Theme.menuFont
    font.pixelSize: 16
    font.weight: Font.Bold

    HoverHandler {
        cursorShape: Qt.PointingHandCursor
    }

    background: Rectangle {
        color: root.highlightedRow ? Theme.menuSelection : "transparent"
        border.width: root.visualFocus ? 1 : 0
        border.color: Theme.menuSelectionText
    }

    contentItem: Item {
        Image {
            anchors.left: parent.left
            anchors.leftMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            width: root.iconSource ? 16 : 0
            height: 16
            source: root.iconSource
        }

        CommandText {
            anchors.fill: parent
            anchors.leftMargin: root.iconSource ? 31 : 8
            anchors.rightMargin: status.visible ? status.implicitWidth + 16 : 8
            text: root.text
            font.family: root.font.family
            font.pixelSize: root.font.pixelSize
            font.weight: root.font.weight
            color: !root.enabled ? Theme.menuDisabledText :
                root.highlightedRow ? Theme.menuSelectionText : Theme.menuText
        }

        CommandText {
            id: status
            anchors.right: parent.right
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            visible: text !== ""
            text: root.statusText
            font.pixelSize: 12
            color: root.highlightedRow ? Theme.menuSelectionText : Theme.mutedText
        }
    }
}
