import QtQuick

import qs

Rectangle {
    id: root

    property bool inset: false
    readonly property real frameWidth: border.width + (inset ? insetBorder.border.width : 0)

    color: Theme.surface
    border.color: Theme.menuFrameHighlight
    border.width: Theme.borderWidth

    Rectangle {
        id: insetBorder
        visible: root.inset
        anchors.fill: parent
        anchors.margins: root.border.width
        color: "transparent"
        border.color: Theme.menuFrameInset
        border.width: 1
    }
}
