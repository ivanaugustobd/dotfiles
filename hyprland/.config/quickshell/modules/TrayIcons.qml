import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets

import qs

Row {
    id: root
    required property ObjectModel items
    required property real sizeMultiplier
    spacing: 4 * sizeMultiplier

    Repeater {
        model: root.items

        Rectangle {
            id: button
            required property SystemTrayItem modelData
            implicitWidth: implicitHeight
            implicitHeight: 22 * root.sizeMultiplier
            radius: 4 * root.sizeMultiplier
            color: pointer.containsMouse ? Theme.hoverSurface : "transparent"

            IconImage {
                anchors.centerIn: parent
                implicitSize: 16 * root.sizeMultiplier
                source: button.modelData.icon || Quickshell.iconPath("application-x-executable")
            }

            MouseArea {
                id: pointer
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

                onClicked: mouse => {
                    const item = button.modelData
                    if (mouse.button === Qt.MiddleButton) {
                        item.secondaryActivate()
                    } else if (mouse.button === Qt.RightButton || item.onlyMenu) {
                        if (item.hasMenu) {
                            const position = button.mapToItem(null, 0, 0)
                            item.display(button.QsWindow.window, position.x, position.y)
                        }
                    } else {
                        item.activate()
                    }
                }

                onWheel: wheel => {
                    const horizontal = wheel.angleDelta.x !== 0
                    button.modelData.scroll(horizontal ? wheel.angleDelta.x : wheel.angleDelta.y, horizontal)
                }
            }
        }
    }
}
