import QtQuick
import QtQuick.Controls.Basic

import qs

Control {
    id: root

    default property alias entries: body.data
    property string title
    property color surfaceColor: Theme.menuSurface
    property int headingSpacing: 0
    implicitHeight: panel.implicitHeight + topPadding + bottomPadding
    padding: 4

    palette.window: Qt.rgba(Theme.menuSurface.r, Theme.menuSurface.g, Theme.menuSurface.b, 1)
    palette.windowText: Theme.menuText
    palette.base: Theme.menuSurface
    palette.button: Theme.menuBorder
    palette.buttonText: Theme.menuText
    palette.text: Theme.menuText
    palette.highlight: Theme.focusRing
    palette.highlightedText: Theme.menuSelectionText
    palette.light: Theme.menuSelection
    palette.midlight: Theme.menuBorder
    palette.mid: Theme.menuSelection
    palette.dark: Theme.menuSelection
    palette.disabled.buttonText: Theme.mutedText

    background: Rectangle {
        color: root.surfaceColor
        border.color: Theme.menuBorder
        border.width: 3
    }

    contentItem: Column {
        id: panel
        spacing: root.headingSpacing

        Rectangle {
            width: panel.width
            height: 20
            visible: root.title !== ""
            color: Theme.menuHeading

            CommandText {
                anchors.fill: parent
                leftPadding: 8
                text: root.title
                color: Theme.menuHeadingText
                font.weight: Font.DemiBold
                font.letterSpacing: 2
            }
        }

        Column {
            id: body
            width: panel.width
        }
    }
}
