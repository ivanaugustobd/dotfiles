import QtQuick
import QtQuick.Controls.Basic

import qs

Control {
    id: root

    default property alias entries: body.data
    property string title
    property string headingStatus
    property string headingIcon
    property int headingSpacing
    readonly property real bottomFrameGap: Math.max(0, bottomPadding - frame.frameWidth)
    implicitHeight: panel.implicitHeight + topPadding + bottomPadding
    padding: 6
    font.family: Theme.menuFont

    palette.window: Theme.menuSurface
    palette.windowText: Theme.menuText
    palette.base: Theme.menuSurface
    palette.button: Theme.menuBorder
    palette.buttonText: Theme.menuText
    palette.text: Theme.menuText
    palette.highlight: Theme.menuSelection
    palette.highlightedText: Theme.menuSelectionText
    palette.light: Theme.menuSelection
    palette.midlight: Theme.menuBorder
    palette.mid: Theme.menuSelection
    palette.dark: Theme.menuSelection
    palette.disabled.buttonText: Theme.menuDisabledText

    background: CommandFrame {
        id: frame
        inset: true
        color: Theme.menuSurface
        border.color: Theme.menuBorder
    }

    contentItem: Column {
        id: panel
        spacing: root.headingSpacing

        Rectangle {
            width: panel.width
            height: 20
            visible: root.title !== "" || root.headingStatus !== "" || root.headingIcon !== ""
            color: Theme.menuHeadingSurface

            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: 1
                color: Theme.menuHeadingText
            }

            CommandText {
                anchors {
                    left: parent.left
                    right: status.visible ? status.left : icon.visible ? icon.left : parent.right
                    top: parent.top
                    bottom: parent.bottom
                }
                leftPadding: 8
                rightPadding: 8
                text: root.title
                font.family: root.font.family
                color: Theme.menuHeadingText
                font.weight: Font.DemiBold
                font.capitalization: Font.AllUppercase
                font.letterSpacing: 1
            }

            CommandText {
                id: status
                anchors {
                    right: icon.visible ? icon.left : parent.right
                    rightMargin: 8
                    verticalCenter: parent.verticalCenter
                }
                visible: text !== ""
                text: root.headingStatus
                color: Theme.menuHeadingText
            }

            CommandText {
                id: icon
                anchors {
                    right: parent.right
                    rightMargin: 8
                    verticalCenter: parent.verticalCenter
                }
                visible: text !== ""
                text: root.headingIcon
                font.family: "Symbols Nerd Font"
                color: Theme.menuHeadingText
            }
        }

        Column {
            id: body
            width: panel.width
        }
    }
}
