import QtQuick

import qs

Rectangle {
    id: root

    readonly property int leadingInset: 3
    readonly property int trailingInset: 2

    color: Theme.menuBorder
    border.color: Theme.menuFrameShadow

    Rectangle {
        anchors.fill: parent
        anchors.margins: 1
        color: Theme.menuFrameHighlight

        Rectangle {
            anchors.fill: parent
            anchors.leftMargin: root.leadingInset - 1
            anchors.topMargin: root.leadingInset - 1
            anchors.rightMargin: root.trailingInset - 1
            anchors.bottomMargin: root.trailingInset - 1
            color: Theme.menuFrameShadow

            Rectangle {
                anchors.fill: parent
                anchors.margins: 1
                color: Theme.menuSurface
            }
        }
    }
}
